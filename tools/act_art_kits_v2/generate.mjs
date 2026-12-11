function generate(source) {
 const tex=JSON.parse(source).textures;
 const biomes=["forest","ash","frost","citadel","abyss"];
 const palette=[["#839265","#c2b18b","#243b2b"],["#d4a365","#c7ab82","#62462f"],["#b1c9d7","#d9e8e9","#405d77"],["#9a879b","#baa2a0","#3c3548"],["#ad685b","#c28169","#342835"]];
 const light=[["#b7ca96","#7d9e91",0.65,0.018],["#ffd3a0","#dba875",1.05,0.012],["#c2e4ff","#8da9cc",0.80,0.025],["#e8b7a6","#77718a",0.62,0.022],["#e99978","#754b78",0.52,0.026]];
 const files={}, entries={}, acts=[];
 const fmt=x=>String(Math.round(x*10000)/10000||0);
 const texture=(b,s)=>s==="ground"||s==="stone"&&b!=="forest"?b+"_"+s:s;
 const hash=s=>{let h=2166136261;for(let i=0;i<s.length;i++){h=Math.imul(h^s.charCodeAt(i),16777619)>>>0;}return h.toString(16).padStart(8,"0")};
 const rgb=hex=>[1,3,5].map(i=>parseInt(hex.slice(i,i+2),16)/255).map(fmt).join(" ");
 let checks=0;function check(ok,msg){checks++;if(!ok)throw Error(msg);}
 for(let a=0;a<5;a++){
  const b=biomes[a];const kinds=["vegetation","rock","building","ruin","path","landmark","fence",...(a===0?["root_arch","willow","mine_beam","swamp_walkway"]:[])];
  const mat={};for(const s of ["bark","leaves","stone","wood","roof","plaster","ground"]){const id=texture(b,s);const t=tex[id];check(!!t,id);mat[s]={id,hex:t.fallback,tile:t.tileMeters};}
  mat.accent={hex:palette[a][0],tile:1};mat.metal={hex:palette[a][1],tile:1};mat.dark={hex:palette[a][2],tile:1};
  let mtl="# Edran original; texture links to GODOT-014D\n";for(const [s,t] of Object.entries(mat)){mtl+=`newmtl ${s}\nKd ${rgb(t.id?"#ffffff":t.hex)}\nKs 0.02 0.02 0.02\nNs 8\nillum 2\n`+(t.id?`map_Kd ../edran_world_textures/${t.id}.png\n`:"")+"\n";}
  files[`${b}.mtl`]=mtl;
  acts.push({actIndex:a,biome:b,sky:light[a][0],ambient:light[a][1],sunEnergy:light[a][2],fogDensity:light[a][3],ambientReference:b,kitIds:kinds.map(k=>`art-v2/${b}/${k}`)});
  for(const k of kinds){
   const lods=[];
   for(let lod=0;lod<2;lod++){
    const faces=[];
    const tri=(s,p,q,r)=>faces.push({s,v:[p,q,r]});
    const quad=(s,p,q,r,t)=>{tri(s,p,q,r);tri(s,p,r,t)};
    const rings=(s,lo,hi)=>{let n=lo.length;for(let i=1;i<n-1;i++){tri(s,lo[0],lo[i],lo[i+1]);tri(s,hi[0],hi[i+1],hi[i])}for(let i=0;i<n;i++){let j=(i+1)%n;quad(s,lo[i],hi[i],hi[j],lo[j])}};
    const cone=(s,x,y,z,rx,rz,h,tx,tz,n=8,dx=0,dz=0)=>{const ring=(yy,xx,zz,r1,r2)=>Array.from({length:n},(_,i)=>[xx+Math.cos(2*Math.PI*i/n)*r1,yy,zz+Math.sin(2*Math.PI*i/n)*r2]);rings(s,ring(y,x,z,rx,rz),ring(y+h,x+dx,z+dz,tx,tz))};
    const box=(s,x,y,z,w,h,d,tw=w,td=d,dx=0,dz=0)=>{const ring=(yy,xx,zz,ww,dd)=>[[-1,-1],[1,-1],[1,1],[-1,1]].map(([i,j])=>[xx+i*ww/2,yy,zz+j*dd/2]);rings(s,ring(y,x,z,w,d),ring(y+h,x+dx,z+dz,tw,td))};
    const n=lod?5:9;
    if(k==="vegetation"||k==="willow"){
      if(a===0){cone("bark",0,0,0,.37,.32,3,.15,.13,n,.35,0);cone("leaves",.25,2.3,0,1.45,1.2,1.9,.24,.2,n);if(!lod){cone("leaves",-.75,2,0,.85,.8,1.65,.12,.12,7);cone("leaves",1.05,2.4,.2,.8,.68,1.25,.1,.1,7)}if(k==="willow")for(const side of [-1,1])cone("leaves",side*1.1,1.05,0,.22,.30,2.4,.47,.55,n,side*-.35,0);}
      if(a===1){cone("accent",0,0,0,.28,.27,2.75,.18,.18,n);for(const side of [-1,1]){box("accent",side*.55,.9,0,.7,.25,.3);cone("accent",side*.85,1.1,0,.18,.18,1,.13,.13,n)}}
      if(a===2){cone("bark",0,0,0,.22,.22,3.7,.1,.1,n);for(let i=0;i<(lod?2:3);i++)cone("leaves",0,.55+i*.92,0,1.35-i*.31,1.35-i*.31,2,.04,.04,n);cone("metal",0,3,0,.45,.45,1,.03,.03,n)}
      if(a===3){cone("bark",0,0,0,.31,.25,3.15,.10,.09,n,-.15,0);for(const side of [-1,1])box("dark",side*.45,1.65,0,.28,1.4,.26,.1,.12,side*.7,.1)}
      if(a===4){for(let i=0;i<(lod?2:4);i++)cone(i%2?"accent":"dark",(i%2-.5)*.85,0,(i>1?.6:0),.42,.42,2.1+i*.48,.035,.035,n,(i%2-.5)*.45,0)}
    }else if(k==="rock"){
      for(let i=0;i<(lod?1:3);i++)cone("stone",i*.52-.48,0,(i%2)*.55-.25,.85-i*.11,.73-i*.07,1.15-i*.19,.38,.32,n,(i%2-.5)*.26,.12);
    }else if(k==="building"){
      box(a===0?"plaster":"stone",0,0,0,4.3,2.35,3.5);
      if(a===0||a===2){box("roof",0,2.35,0,4.75,1.3,3.95,.18,3.95);box("wood",-1.95,0,1.78,.25,2.35,.25);box("wood",1.95,0,1.78,.25,2.35,.25)}
      if(a===1){cone("roof",0,2.35,0,2.2,1.8,1.22,.65,.6,n);box("accent",0,2.28,0,4.5,.25,3.7)}
      if(a===3){box("stone",0,2.35,0,4.55,.28,3.75);for(const x of [-1.7,0,1.7])box("metal",x,2.63,0,.38,.75,3.65)}
      if(a===4){box("dark",0,2.35,0,4.6,1.1,3.75,2.1,1.7);for(const x of [-1.55,1.55])cone("accent",x,3.05,0,.28,.28,.9,.05,.05,n)}
      box("dark",0,.04,1.77,.96,1.7,.07);if(!lod)for(const x of [-1.35,1.35])box("accent",x,1.25,1.78,.52,.62,.08);
    }else if(k==="ruin"||k==="mine_beam"||k==="root_arch"){
      const s=k==="mine_beam"?"wood":k==="root_arch"?"bark":"stone";
      for(const side of [-1,1]){box(s,side*1.45,0,0,.69,2.7+(a===3?.55:0),.85,.48,.66,side*-.14,0);box("stone",side*1.45,0,0,.94,.24,1.03)}
      box(s,0,2.5,0,3.6,.62,.85,2.65,.7);if(!lod)for(const x of [-.95,0,.95])box("accent",x,2.68,.45,.19,.38,.07);
    }else if(k==="path"||k==="swamp_walkway"){
      const s=k==="swamp_walkway"?"wood":"ground";
      box(s,0,0,0,3.1,.035,4.2);
      if(!lod){for(const side of [-1,1])box(k==="swamp_walkway"?"wood":"stone",side*1.43,.035,0,.21,.035,4.15);for(let z=-1.65;z<1.8;z+=.55)box(k==="swamp_walkway"?"wood":"stone",0,.035,z,2.65,.018,.11)}
    }else if(k==="landmark"){
      box("stone",0,0,0,2.9,.28,2.5);
      if(a===0){cone("bark",0,.28,0,.44,.38,3,.16,.13,n);for(const side of [-1,1])cone("bark",side*.9,.28,0,.39,.35,2.3,.12,.12,n,-side*.65,0);cone("metal",0,2.75,0,.62,.62,.53,.22,.22,n)}
      if(a===1){box("stone",0,.28,0,1.8,1.05,1.8,1.4,1.4);box("stone",0,1.33,0,1.35,2.2,1.35,.38,.38);box("accent",0,3.53,0,.38,.45,.38,.08,.08)}
      if(a===2){for(let i=0;i<(lod?3:5);i++)cone(i%2?"metal":"accent",(i-2)*.47,.28,0,.45,.42,2.1+(2-Math.abs(i-2))*.64,.025,.025,n)}
      if(a===3){box("stone",0,.28,0,1.8,2.7,1.6,1.25,1.1);box("metal",0,2.98,0,2,.27,1.8);box("accent",0,3.25,0,.45,.85,.45)}
      if(a===4){for(const side of [-1,1])box("dark",side*.8,.28,0,.72,3.3,.9,.46,.53,side*-.28,0);cone("accent",0,1.35,0,.5,.5,1.8,.03,.03,n)}
    }else if(k==="fence"){
      const s=a===0?"wood":a===1?"plaster":a===2?"stone":a===3?"metal":"dark";
      for(const side of [-1,1])box(s,side*1.5,0,0,.27,1.15,.3,.17,.2);
      box(s,0,.32,0,3.25,.18,.22);if(!lod)box(s,0,.81,0,3.25,.15,.19);
    }
    // Normalize all vertices to a common ground-centered pivot. Explicit normals and metre UVs.
    const all=faces.flatMap(f=>f.v);let mn=[0,1e9,0],mx=[0,-1e9,0];for(const p of all){for(let j=0;j<3;j++){mn[j]=Math.min(mn[j],p[j]);mx[j]=Math.max(mx[j],p[j])}}
    const shift=[(mn[0]+mx[0])/2,mn[1],(mn[2]+mx[2])/2];const low=[mn[0]-shift[0],0,mn[2]-shift[2]].map(x=>+fmt(x)),high=mx.map((x,j)=>+fmt(x-shift[j]));
    let obj=`# Edran original ${b}/${k} LOD${lod}\nmtllib ${b}.mtl\no ${b}_${k}_${lod}\ns off\n`,verts=[],uvs=[],norms=[],groups={},idx=0;
    const norm=v=>{const len=Math.hypot(...v);check(len>1e-8,"degenerate "+b+k);return v.map(x=>x/len)};
    const cross=(u,v)=>[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]];
    const sub=(u,v)=>u.map((x,j)=>x-v[j]);const dot=(u,v)=>u.reduce((acc,x,j)=>acc+x*v[j],0);
    for(const f of faces){const [p,q,r]=f.v;const u=norm(sub(q,p)),nn=norm(cross(sub(q,p),sub(r,p))),v=cross(nn,u);let ids=[];for(const point of f.v){const pos=sub(point,shift);check(pos.every(Number.isFinite),"finite");verts.push("v "+pos.map(fmt).join(" "));uvs.push("vt "+[dot(point,u)/mat[f.s].tile,dot(point,v)/mat[f.s].tile].map(fmt).join(" "));norms.push("vn "+nn.map(fmt).join(" "));++idx;ids.push(`${idx}/${idx}/${idx}`);} (groups[f.s]??=[]).push("f "+ids.join(" "));}
    obj+=verts.join("\n")+"\n"+uvs.join("\n")+"\n"+norms.join("\n")+"\n";for(const [s,rows] of Object.entries(groups))obj+=`usemtl ${s}\n`+rows.join("\n")+"\n";
    const file=`${b}_${k}_lod${lod}.obj`;files[file]=obj;
    check(faces.length>0&&faces.length<=350,"tri cap");check(high[1]>0&&low[1]===0,"pivot");check(low[0]>=-2.6&&high[0]<=2.6&&low[2]>=-2.6&&high[2]<=2.6,"footprint");
    lods.push({file,triangles:faces.length,surfaces:Object.keys(groups).length,bounds:{min:low,max:high},fnv1a:hash(obj),bytes:obj.length});
   }
   check(lods[1].triangles<=lods[0].triangles,"lod");
   const bounds=lods[0].bounds;const footprint=[0,2].map(j=>+fmt(Math.max(lods[0].bounds.max[j],lods[1].bounds.max[j])-Math.min(lods[0].bounds.min[j],lods[1].bounds.min[j])));
   entries[`art-v2/${b}/${k}`]={biome:b,kind:k,pivot:"ground_center",footprint,clearance:k==="path"||k==="swamp_walkway"?0:.75,walkableDecoration:k==="path"||k==="swamp_walkway",lods};
  }
 }
 const manifest={version:"edran-act-art-kits-1",provenance:"Edran original procedural geometry; existing GODOT-014D textures; no external assets",acts,entries,sourceTextures:Object.fromEntries(Object.entries(tex).map(([id,t])=>[id,t.sha256])),materials:Object.fromEntries(Object.entries(files).filter(([k])=>k.endsWith(".mtl")).map(([k,v])=>[k,hash(v)]))};
 files["manifest.json"]=JSON.stringify(manifest,null,2)+"\n";return {files,manifest,checks};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..');
const src=fs.readFileSync(path.join(root,'assets/edran_world_textures/manifest.json'),'utf8');
const result=generate(src); const dir=path.join(root,'assets/edran_world_v2');
fs.mkdirSync(dir,{recursive:true});
for(const [name,content] of Object.entries(result.files)){const p=path.join(dir,name);if(process.argv.includes('--check')){if(fs.readFileSync(p,'utf8')!==content)throw Error('Mismatch '+name);}else fs.writeFileSync(p,content);}
console.log('ACT_ART_KITS',result.checks,'geometry checks;',Object.keys(result.files).length,'files');
