"""Static contracts plus optional WebGL2 measurement of the actual colour expressions."""
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parents[2]/'scripts'
def src(path):
    return (ROOT/path).read_text(encoding='utf8')


def data(path, key):
    return json.JSONDecoder().raw_decode(src(path).split('const '+key+' := ')[1])[0]


profiles = data('landscapes_c/radiance.gd','PROFILES')
colors = data('expeditions_c/skills/score.gd','COLORS')
radiance = src('landscapes_c/radiance.gd')
arena = src('arena.gd')
stroke = src('expeditions_c/skills/radiant_stroke.gdshader')
scenic = src('landscapes_c/scenic.gdshader')
assert set(profiles) == {'base','forest','ash','frost','citadel','abyss'}
assert 'env.glow_bloom = 0.0' in radiance and '"--no-bloom"' in radiance
assert 'Radiance.configure(env)' in arena and 'Radiance.configure(env,biome)' in arena
assert '_set_region_environment(region_layout.paletteId)' in arena
assert '_set_region_environment(["forest"' in arena
assert '_world_env.environment = _base_environment' in arena
assert arena.count('WorldEnvironment.new()')==1
assert 'ALPHA = COLOR.a;' in stroke and 'depth_draw_never' in stroke
assert 'radiant_stroke.gdshader' in src('expeditions_c/skills/strokes.gd')
assert 'hint_screen_texture' not in stroke+scenic
assert len(colors)==17
for zone, (threshold,width,intensity,cap) in profiles.items():
    assert 0.9 < threshold < threshold+width < cap <= 2.5
    assert 0.2 < intensity < 0.4
    assert all(1.78*max(bytes.fromhex(pair[1][1:]))/255>threshold for pair in colors.values())
assert profiles['frost'][0] == max(r[0] for r in profiles.values())
print('OK 6 glow profiles, 17 palettes, arena transitions and transparent stroke contract')


def webgl():
    from playwright.sync_api import sync_playwright
    # Execute shader fragments on synthetic vertex colours. RGB/4 retains
    # headroom on the RGBA8 readback buffer. No blur is simulated here.
    with sync_playwright() as runtime:
        browser = runtime.chromium.launch(executable_path='/usr/bin/chromium',
            args=['--no-sandbox','--disable-dev-shm-usage','--disable-background-networking',
                  '--use-angle=swiftshader','--enable-unsafe-swiftshader'])
        page = browser.new_page()
        values = page.evaluate(r"""([skill, deco, colors])=>{
          const c = document.createElement('canvas'); c.width=c.height=1;
          const gl=c.getContext('webgl2',{antialias:false,premultipliedAlpha:false});
          function compile(kind,code){
            const s=gl.createShader(kind);
            gl.shaderSource(s,'#version 300 es\nprecision highp float;\n'+code);
            gl.compileShader(s);
            if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s));
            return s;
          }
          function sample(body) {
            const p=gl.createProgram();
            gl.attachShader(p,compile(gl.VERTEX_SHADER,`void main(){
              gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0.,1.);
            }`));
            gl.attachShader(p,compile(gl.FRAGMENT_SHADER,`
              uniform vec4 COLOR;
              uniform float flash_gain;
              uniform bool OUTPUT_IS_SRGB;
              float TIME=0.; vec3 point=vec3(0.);
              vec3 ALBEDO, EMISSION=vec3(0.);float ALPHA=1., ROUGHNESS;
              out vec4 value;
              void shade()${body.split('void fragment()')[1]}
              void main(){shade();value=vec4((ALBEDO+EMISSION)*0.25,ALPHA);}
            `));
            gl.linkProgram(p);
            if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
            gl.useProgram(p);
            return (rgb,a,srgb=false,gain=1)=>{
              gl.uniform1f(gl.getUniformLocation(p,'flash_gain'),gain);
              gl.uniform4f(gl.getUniformLocation(p,'COLOR'),...rgb,a);
              gl.uniform1i(gl.getUniformLocation(p,'OUTPUT_IS_SRGB'),+srgb);
              gl.drawArrays(gl.TRIANGLES,0,3);
              const x=new Uint8Array(4);
              gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,x);
              if(gl.getError())throw Error('readback');
              return [Math.max(...x.slice(0,3))*4/255,x[3]/255];
            };
          }
          const test=sample(skill);
          const spells=colors.map(rgb=>[test(rgb,.97),test(rgb,.105),test(rgb,.97,false,0),test(rgb,.97,false,.5)]);
          const light=sample(deco);
          return [spells,[true,false].map(s=>[light([1,.63,.18],1,s),light([.31,.94,.71],1,s),light([.86,.89,.96],1,s)])];
        }""", [stroke,scenic,[[x/255 for x in bytes.fromhex(v[1][1:])] for v in colors.values()]])
        browser.close()
    for (peak,alpha),(edge,veil),(base,a0),(half,a1) in values[0]:
        assert base < half < peak and abs((base+peak)*.5-half) < .02
        assert a0 == a1 == alpha
        assert 1.70<peak<1.81 and edge<1.02
        assert abs(alpha-.97)<.005 and abs(veil-.105)<.005
    for lamp,gem,snow in values[1]:
        assert lamp[0]>2 and gem[0]>1.2 and snow[0]<1.02
    print('WebGL2: 68 stroke samples + 6 scenery samples OK. Native glow pending.')


if '--webgl' in sys.argv:
    webgl()
