"""Optional WebGL2 probe: translate the three spatial programs and read normals.
Synthetic geometry and identity view, independent of Godot's importer and lighting.
"""
from pathlib import Path
import base64
import re
from playwright.sync_api import sync_playwright
from generate_normals import OUT
from verify_textures import decode

SHADERS = Path(__file__).resolve().parents[2]/'scripts/world_detail'


def stages(name):
    text = (SHADERS/(name+'.gdshader')).read_text()
    text = text.replace('#include "res://scripts/world_detail/normal_projection.gdshaderinc"',
                        (SHADERS/'normal_projection.gdshaderinc').read_text())
    text = re.sub(r'^(?:shader_type|render_mode).*$', '', text, flags=re.M)
    text = re.sub(r'^(uniform \w+ \w+).*?;', r'\1;', text, flags=re.M)
    common, body = text.split('void vertex()')
    vertex, fragment = body.split('void fragment()')
    header = """#version 300 es
precision highp float;
precision highp int;
const mat4 MODEL_MATRIX = mat4(1.0), VIEW_MATRIX = mat4(1.0);
const mat3 MODEL_NORMAL_MATRIX = mat3(1.0);
const vec4 COLOR = vec4(.5,.6,.3,1.);
uniform vec3 face;
uniform vec4 INSTANCE_CUSTOM;
vec3 NORMAL, ALBEDO;
float ROUGHNESS;
"""
    vs = header+common.replace('varying flat','flat out').replace('varying','out')+"""
vec3 VERTEX;
void project()"""+vertex+"""
void main(){
    vec2 uv = vec2(gl_VertexID==1?2.:0., gl_VertexID==2?2.:0.);
    gl_Position = vec4(uv*2.-1.,0.,1.);
    VERTEX = vec3(uv.x, 4.-uv.y, uv.x+uv.y);
    NORMAL = face;
    project();
}"""
    fs = header+common.replace('varying flat','flat in').replace('varying','in')+"""
#define FRONT_FACING gl_FrontFacing
out vec4 result;
void shade()"""+fragment+"""
void main(){
    NORMAL = face;
    shade();
    result = vec4(NORMAL*.5+.5, ALBEDO.r*.5+ROUGHNESS*.1);
}"""
    return vs, fs


with sync_playwright() as runtime:
    browser = runtime.chromium.launch(executable_path='/usr/bin/chromium',
        args=['--no-sandbox','--disable-dev-shm-usage','--disable-background-networking',
              '--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    page = browser.new_page()
    for name in ('prop_surface','terrain','architecture'):
        rgb = b''.join(decode((OUT/'stone.png').read_bytes(),512))
        count = page.evaluate("""([vs,fs,png])=>{
            const canvas=document.createElement('canvas');canvas.width=canvas.height=128;
            const gl=canvas.getContext('webgl2'), p=gl.createProgram();
            for (let [type,source] of [[gl.VERTEX_SHADER,vs],[gl.FRAGMENT_SHADER,fs]]) {
                let s=gl.createShader(type);gl.shaderSource(s,source);gl.compileShader(s);
                if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s));
                gl.attachShader(p,s);
            }
            gl.linkProgram(p);
            if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
            gl.useProgram(p);
            gl.bindTexture(gl.TEXTURE_2D,gl.createTexture());
            gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,512,512,0,gl.RGB,gl.UNSIGNED_BYTE,
                          Uint8Array.from(atob(png),x=>x.charCodeAt(0)));
            gl.generateMipmap(gl.TEXTURE_2D);
            const loc=n=>gl.getUniformLocation(p,n);
            gl.uniform3f(loc("tile_metres"),1,1,1);
            gl.uniform1f(loc("texture_span"),1);
            gl.uniform1f(loc("tile_size"),9);
            gl.uniform2f(loc("grid_size"),5,5);
            gl.uniform1i(loc("detail_texture_available"),1);
            gl.uniform4f(loc("INSTANCE_CUSTOM"),1/3,0,0,1);
            let runs=0;
            const modes=loc('kind')?[0,1,2,3,4,5]:loc('style')?[0,1,2]:[0];
            for(let mode of modes)for(let f of [[1,0,0],[0,1,0],[0,0,1],[-1,0,0],[.6,.8,0]]){
                gl.uniform3fv(loc("face"),f);
                gl.uniform1i(loc('kind')||loc('style'),mode);
                for(let [enabled,flat] of [[0,0],[1,0],[1,1]]){
                    gl.uniform1i(loc('flat_detail'),flat);
                    gl.uniform1i(loc('relief_enabled'),enabled);
                    gl.drawArrays(gl.TRIANGLES,0,3);
                    let buf=new Uint8Array(128*128*4), changed=0;
                    gl.readPixels(0,0,128,128,gl.RGBA,gl.UNSIGNED_BYTE,buf);
                    if(gl.getError())throw Error('WebGL');
                    for(let i=0;i<buf.length;i+=4){
                        let v=f.map((c,j)=>buf[i+j]/127.5-1);
                        if(Math.abs(Math.hypot(...v)-1)>.008 || v.reduce((s,x,j)=>s+x*f[j],0)<.65)
                            throw Error('invalid normal');
                        if(v.some((x,j)=>Math.abs(x-f[j])>.02))changed++;
                    }
                    if(enabled && !flat && (mode||!loc("kind")) ? changed<100 : changed!==0)
                        throw Error('unexpected relief '+[mode,f,enabled,changed]);
                    runs++;
                }
            }
            return runs;
        }""",[*stages(name),base64.b64encode(rgb).decode()])
        print(name,count,'passes')
    browser.close()
