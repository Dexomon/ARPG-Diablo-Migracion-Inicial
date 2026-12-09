// Mathematical/static QA only, NOT a shader compiler, render or Godot test.
import fs from 'node:fs';import path from 'node:path';import {fileURLToPath} from 'node:url';
function oracle(visual,shader,reg){
 let count=0;function ok(v,m){count++;if(!v)throw Error(m)}
 ok(visual.includes("VERTEX += NORMAL * 0.035"),"baseline exact local offset");ok(visual.includes("cull_front, depth_draw_never"),"baseline depth");ok(shader.includes("world_vertex_coords")&&shader.includes("normalize(NORMAL) * width_m"),"candidate world offset");ok(shader.includes("cull_front")&&shader.includes("depth_draw_never")&&!shader.includes("depth_test_disabled")&&!shader.includes("ALPHA ="),"depth intended");
 const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0),len=a=>Math.hypot(...a),mul=(a,b)=>a.map((x,i)=>x*b[i]);
 const samples=[[1,0,0],[0,1,0],[0,0,1],[.577350269,.577350269,.577350269],[.707106781,0,.707106781]];
 const scales=[[.0625,.0625,.0625],[1,1,1],[2,.4,1.5],[.25,3,.8],[4,4,4]];
 let results=[];
 for(let height of [540,720,1080])for(let size of [13,18])for(let scale of scales)for(let n of samples){const old=len(mul(n,scale))*.035,normal=mul(n,scale.map(x=>1/x)),world=normal.map(x=>x/len(normal)*.055);ok(Math.abs(len(world)-.055)<1e-9,"invariant");ok(old>0&&Number.isFinite(old),"old finite");ok(Math.abs(dot(world,normal)/len(normal)-.055)<1e-9,"outward");let px=len(world)*height/size;ok(px>=1.65-1e-9&&px<=4.57+1e-9,"nominal projection");if(scale[0]===.0625&&scale[1]===.0625&&scale[2]===.0625)ok(old*height/size<.2,"small local scaled nominal");}
 for(let height of [540,720,1080])for(let size of [13,18])results.push({height,size,baseline_at_1_16_px:.035*.0625*height/size,candidate_nominal_px:.055*height/size});
 const entries=Object.values(reg.entries),keys=new Set(entries.map(x=>x.modelKey));ok(entries.length===79&&keys.size>=22,"registry coverage");for(let row of entries){const m=reg.models[row.modelKey];ok(!!m&&m.lods.length>0,"model");for(let l of m.lods){ok(l.bounds.min.every(Number.isFinite)&&l.bounds.max.every(Number.isFinite),"bounds");ok(l.clips.length>=4,"clips");ok(l.resourcePath.startsWith("res://assets/"),"allowlist metadata")}}
 return {checks:count,projection:results,identities:entries.length,uniqueUsedModelKeys:keys.size};
}
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');const read=p=>fs.readFileSync(path.join(root,p),'utf8');console.log(JSON.stringify(oracle(read('scripts/visual.gd'),read('scripts/presentation_v2/target_readability/outline_world.gdshader'),JSON.parse(read('assets/edran_creatures_v2/registry.json'))),null,2));
