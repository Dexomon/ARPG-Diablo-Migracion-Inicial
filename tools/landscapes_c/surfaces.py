"""Optional CPU art review with locally available Chromium and Playwright.
Render the terrain fragment math under WebGL2 on a synthetic junction.
This does not compile Godot shaders or run an engine scene.
"""
import sys
import base64
import json
from pathlib import Path
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT/'scripts/landscapes_c'
OUT = Path(sys.argv[sys.argv.index('--output')+1]) if '--output' in sys.argv else ROOT/'docs/landscapes_c'
OUT.mkdir(parents=True, exist_ok=True)
PBR = (SRC/'pbr.gd').read_text()
def table(name):
    return json.JSONDecoder().raw_decode(PBR.split('const '+name+' := ')[1])[0]
regions = json.loads((ROOT/'scripts/world_v2/world_data.gd').read_text().split('const DATA :=')[1])


def profiles(key):
    return json.JSONDecoder().raw_decode((SRC/'profiles.gd').read_text().split('const '+key+' := ')[1])[0]


def card(key, wall=False):
    label = regions['regions'].get(key, regions['hubs'].get(key))['name']
    path, _, _, _, finish, _ = profiles('DISTRICTS')[key]
    bed = list(table('SOILS').values())[int(key[-1])]
    if key.startswith('hub/') or key in ('c0','l0','s0'):
        bed = 'limestone'
    elif key in ('m0','c1','m2','f3','m3'):
        bed = 'basalt'
    track = 'limestone' if key.startswith('hub/') else table('TRACKS')[path]
    if path==0 and key.endswith('2'):
        track = 'frost'
    return dict(key=key, wall=wall, layers=[bed,track], label=label, tones=profiles('FINISH')[finish], path=path,
                act=int(key[-1]), hub=key.startswith('hub/'), tile=9 if key=='f0' else 6)


SOURCES = {p.stem: p.read_text() for p in sorted(SRC.glob('*.gdshader'))}
TEXTURES = ['data:image/png;base64,'+base64.b64encode((ROOT/'assets/edran_world_textures'/
            (k+'_ground.png')).read_bytes()).decode() for k in ['forest', 'ash', 'frost', 'citadel', 'abyss']]
for name in ('strata','relief','patina'):
    TEXTURES.append('data:image/png;base64,'+base64.b64encode((ROOT/'assets/edran_landscapes_c'/(name+'.png')).read_bytes()).decode())

HTML = """<style>
body{background:#0d1a18;font:20px Georgia;color:#efdbb2;margin:0;padding:26px}
header{font:bold 15px sans-serif;letter-spacing:2px;color:#d6ba7b;margin:4px 0 22px}
section{display:grid;grid-template-columns:1fr 1fr;gap:18px}
article{background:#142522;border:1px solid #726344}
canvas{display:block;width:100%;height:auto}
p{margin:11px 16px 13px}
section article:last-child:nth-child(odd){width:555px;grid-column:1/-1;justify-self:center}
footer{font:15px sans-serif;color:#adc6b7;margin-top:22px}
</style><header>EDRAN　 /　 MUESTRAS DE TERRENO</header><section></section>
<footer>Prueba de materiales en WebGL 2 sobre geometría sintética. La iluminación del juego puede variar.</footer>"""

RENDER = r"""async ([sources,textures,cards,banks,spans]) => {
 const canvas = document.createElement('canvas');
 canvas.width = 720;
 canvas.height = 384;
 const gl = canvas.getContext('webgl2', {preserveDrawingBuffer:true, antialias:false});
 if (!gl) throw Error('WebGL 2 unavailable');
 function compile(type, source) {
   const s = gl.createShader(type);
   gl.shaderSource(s, source);
   gl.compileShader(s);
   if (!gl.getShaderParameter(s,gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(s));
   return s;
 }
 const globals = '#version 300 es\nprecision highp float;\nprecision highp int;\n';
 const uniforms = 'uniform float TIME; uniform mat4 MODEL_MATRIX,VIEW_MATRIX,INV_VIEW_MATRIX,PROJECTION_MATRIX; uniform mat3 MODEL_NORMAL_MATRIX;\n';
 function program(raw) {
   const [common,body] = raw.replace(/^(shader_type|render_mode).*$/gm,'')
     .replace(/(uniform .+?) : [^;]+;/g,'$1;').split('void vertex()');
   const [v,f] = body.split('void fragment()');
   const relief = banks && raw==sources.terrain;
   const vertex = globals+uniforms+common.replaceAll('varying ','out ')+
      'vec3 VERTEX, NORMAL; vec4 POSITION, INSTANCE_CUSTOM, COLOR;\nvoid vertex()'+v+
      (relief ? `
        uniform float mask;
        void main() {
          // Match the eight subdivisions and instance data of banks.gd.
          int id = gl_VertexID/6;
          int tri = gl_VertexID%6;
          vec2 coord = vec2(id%8,id/8)+vec2(tri==1||tri>=4,tri>=2&&tri<5);
          VERTEX=vec3(coord.x-4.,0.,coord.y-4.)*tile_size/8.;
          NORMAL=vec3(0,1,0);
          INSTANCE_CUSTOM=vec4(mask/255.,0.,0.,0.);
          vertex();
          gl_Position=vec4(world_pos.x/12., (world_pos.y*.64-world_pos.z*.8)/6.4,
                           -world_pos.y/10.-world_pos.z/32.,1.);
        }` :
      'void main(){ VERTEX=vec3(0.0); NORMAL=vec3(0,1,0); vertex(); gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0.,1.); }');
   const fragment = globals+uniforms+common.replaceAll('varying ','in ')+
      'out vec4 final_col;uniform float view_size; uniform bool sample_wall; bool OUTPUT_IS_SRGB=false; vec2 UV;vec4 COLOR; vec3 ALBEDO, EMISSION, NORMAL;float ROUGHNESS,SPECULAR,ALPHA,AO,METALLIC;\nvoid shade()'+
      (relief ? f : f.replaceAll('world_pos','local_point').replaceAll('world_normal','(sample_wall?vec3(0,0,1):vec3(0,1,0))').replace('{','{vec3 local_point=vec3((gl_FragCoord.x-360.)/720.,0.,(192.-gl_FragCoord.y)/720.)*view_size;if(sample_wall)local_point=vec3(local_point.x,gl_FragCoord.y/720.*view_size,0.);'))+
      `// Reference light only. Godot supplies its own BRDF in play.
      void main(){
        EMISSION=vec3(0);shade();
        vec3 l=normalize(vec3(-0.75,0.75,0.40));
        vec3 v=normalize(vec3(0.,0.82,0.57));
        float nl=max(dot(NORMAL,l),0.);
        float nh=max(dot(NORMAL,normalize(l+v)),0.);
        float a=pow(max(ROUGHNESS,.15),4.);
        float d=a/pow(nh*nh*(a-1.)+1.,2.);
        vec3 f=mix(vec3(SPECULAR*.08),ALBEDO,METALLIC);
        vec3 color=ALBEDO*(1.-METALLIC)*(.32*AO+nl*1.09)+f*(.12+.21*d*nl)+EMISSION;
        final_col=vec4(pow(max(vec3(0),color),vec3(1./2.2)),1.);
      }`;
   const prog = gl.createProgram();
   gl.attachShader(prog,compile(gl.VERTEX_SHADER,vertex));
   gl.attachShader(prog,compile(gl.FRAGMENT_SHADER,fragment));
   gl.linkProgram(prog);
   if(!gl.getProgramParameter(prog,gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(prog));
   return prog;
 }
 const programs = Object.fromEntries(Object.entries(sources).map(([k,s])=>[k,program(s)]));
 const p=programs.terrain;
 gl.useProgram(p);
 function set(k,t,...v){gl['uniform'+t](gl.getUniformLocation(p,k),...v)}
 const mask=[];
 for(let j=-4;j<=4;j++)for(let i=-4;i<=4;i++){
   // South-to-east bend with a continuous west branch.
   mask.push(j==0?(i==0?14:10):i==0&&j>0?5:0,0,i+8,j+8);
 }
 gl.activeTexture(gl.TEXTURE0);
 gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
 gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,9,9,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array(mask));
 for(let f of [gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D,f,gl.NEAREST);
 for (let [i,key] of ['strata','relief','patina'].entries()){
   gl.activeTexture(gl.TEXTURE2+i);
   gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
   const mask = new Image(); mask.src=textures[5+i]; await mask.decode();
   gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,gl.RGBA,gl.UNSIGNED_BYTE,mask);
   gl.generateMipmap(gl.TEXTURE_2D);
   set(key,'1i',2+i);
 }
 gl.activeTexture(gl.TEXTURE1);
 gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
 set('atlas','1i',0); set('grain','1i',1); set('grid_size','2f',9,9);
 set('has_grain','1i',1); set('TIME','1f',7); set('span','1f',3);
 set('shift','2f',42,0);
 gl.uniformMatrix4fv(gl.getUniformLocation(p,'VIEW_MATRIX'),false,[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]);
 const loaded={};
 for(let row of cards){
   set('pbr_span','2f',...row.layers.map(x=>spans[x]));
   for(const [layer,kind] of row.layers.entries()){
     for(const [i,channel] of ['albedo','normal','orm'].entries()){
       const unit=5+layer*3+i;
       gl.activeTexture(gl.TEXTURE0+unit);
       const key=kind+'_'+channel;
       if(!loaded[key]){
         loaded[key]=gl.createTexture();
         gl.bindTexture(gl.TEXTURE_2D,loaded[key]);
         gl.texImage2D(gl.TEXTURE_2D,0,i==0?gl.SRGB8_ALPHA8:gl.RGBA8,gl.RGBA,gl.UNSIGNED_BYTE,window.maps[key]);
         gl.generateMipmap(gl.TEXTURE_2D);
       }
       gl.bindTexture(gl.TEXTURE_2D,loaded[key]);
       set((layer?'track_':'bed_')+channel,'1i',unit);
     }
   }
   gl.activeTexture(gl.TEXTURE1);
   const img=new Image(); img.src=textures[row.act]; await img.decode();
   gl.texImage2D(gl.TEXTURE_2D,0,gl.SRGB8_ALPHA8,gl.RGBA,gl.UNSIGNED_BYTE,img);
   gl.generateMipmap(gl.TEXTURE_2D);
   set('sample_wall','1i',+row.wall);
   set('wall_surface','1i',+row.wall);
   if(row.wall)row.tones[0]=row.tones[3];
   ['base_tone','patch_tone','paving','','inlay'].forEach((k,i)=>{
     if(k)set(k,'4f',...row.tones[i].match(/../g).map(c=>Math.pow(parseInt(c,16)/255,2.2)),1);
   });
   set('masonry','1i',row.hub||[1,3,5].includes(row.path)?1:0);
   set('trail','1i',row.path);set('court','1i',row.hub?row.act:0);
   set('province','1i',row.act);
   set('canyon','1i',row.key=='c1'?1:0);
   set('foundry','1i',['m2','f3','m3'].includes(row.key)?1:0);
   set('undercroft','1i',['c0','s0','l0'].includes(row.key)?1:0);
   set('damp','1f',row.tones[5]);set('tile_size','1f',row.tile);
   set('view_size','1f',row.wall?10:row.hub?52:19);
   if(!banks) gl.drawArrays(gl.TRIANGLES,0,3);
   else {
     gl.enable(gl.DEPTH_TEST);
     gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
     const dirs=[[0,-1],[1,0],[0,1],[-1,0],[-1,-1],[1,-1],[1,1],[-1,1]];
     const open=(x,y)=>x>=0 && y<=0;
     set('bank_height','1f',1.7);
     function tone(name,i) {
       set(name,'4f',...row.tones[i].match(/../g).map(c=>Math.pow(parseInt(c,16)/255,2.2)),1);
     }
     tone('earth',0);
     gl.uniformMatrix3fv(gl.getUniformLocation(p,'MODEL_NORMAL_MATRIX'),false,[1,0,0,0,1,0,0,0,1]);
     for(const bank of [false,true]) {
       set('wall_surface','1i',+bank);
       tone('base_tone',bank?3:0);
       for(let z=-2;z<=2;z++) for(let x=-2;x<=2;x++) {
         if(bank && open(x,z))continue;
         const flags=dirs.reduce((m,[dx,dz],i)=>m | (+open(x+dx,z+dz)<<i),0);
         set('mask','1f',flags);
         gl.uniformMatrix4fv(gl.getUniformLocation(p,'MODEL_MATRIX'),false,
              [1,0,0,0,0,1,0,0,0,0,1,0,x*row.tile,0,z*row.tile,1]);
         gl.drawArrays(gl.TRIANGLES,0,384);
       }
     }
   }
   if(gl.getError())throw Error('draw');
   let el=document.createElement('article');
   let c=document.createElement('canvas');c.width=canvas.width;c.height=canvas.height;
   let ctx=c.getContext('2d');ctx.drawImage(canvas,0,0);
   const pixels=ctx.getImageData(0,0,c.width,c.height).data;
   if(new Set(pixels).size<20)throw Error('flat sample '+row.label);
   const label=document.createElement('p');label.textContent=row.label;
   el.append(c,label);document.querySelector('section').append(el);
 }
 return [Object.keys(programs),cards.length];
}"""

with sync_playwright() as runtime:
    browser = runtime.chromium.launch(executable_path='/usr/bin/chromium', headless=True,
        args=['--no-sandbox','--disable-dev-shm-usage','--disable-background-networking',
              '--disable-crashpad-for-testing','--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    page = browser.new_page(viewport={'width':1140, 'height':600}, device_scale_factor=1.2)
    page.set_content(HTML)
    page.evaluate("window.maps={}")
    for png in sorted((ROOT/'assets/edran_landscapes_c/pbr').glob('*.png')):
        page.evaluate("""async ([key,raw])=>{
          const img=new Image(); img.src='data:image/png;base64,'+raw;
          await img.decode(); window.maps[key]=img;
        }""",[png.stem,base64.b64encode(png.read_bytes()).decode()])
    first = ['f0','c0','h0','l0','r0','m0','s0']
    climates = ['f1','c1','f2','c2','c3','m3','f4','m4']
    other = [k for k in profiles('DISTRICTS') if k not in first+climates]
    sheets = [('pisos',first),('climas',climates),('plazas',[x for x in other if x.startswith('hub/')]),
                     ('muros',['f0','c0','c1','c2','c3','f4']),
                     (None,[x for x in other if not x.startswith('hub/')])]
    if '--banks' in sys.argv:
        sheets = [('bordes',['f0','c0','f1','f2','f3','f4'])]
    for key, ids in sheets:
        page.evaluate("document.querySelector('section').replaceChildren()")
        print(page.evaluate(RENDER,[SOURCES,TEXTURES,[card(x, key=='muros') for x in ids],key=='bordes',table('REPEAT_METRES')]))
        if key:
            page.screenshot(path=str(OUT/(key+'.jpg')),quality=95,full_page=True)
    browser.close()
