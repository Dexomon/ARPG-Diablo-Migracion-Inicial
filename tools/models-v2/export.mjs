// Dependency-free glTF 2.0 exporter for the shared model catalog.
// Usage: node tools/models-v2/export.mjs [character|weapon|accessory:id]
import {writeFileSync,mkdirSync} from 'node:fs';
import {resolve,dirname} from 'node:path';
import {classId,CLASS_MODELS,WEAPON_LABELS,ACCESSORY_LABELS,characterModel,weaponModel,accessoryModel} from '../../js/models-v2/catalog.mjs';
import {SHAPES} from '../../js/models-v2/geometry.mjs';
import {CLIPS,JOINTS,pose,quaternion} from '../../js/models-v2/animation.mjs';

export function exportGltf(specs){
 const doc={asset:{version:'2.0',generator:'ARPG 008C1 original model workshop'},scene:0,scenes:[],nodes:[],meshes:[],materials:[],buffers:[],bufferViews:[],accessors:[],animations:[]};
 let bytes=0;const chunks=[],geometries=new Map(),matMap=new Map(),meshMap=new Map(),times=new Map();
 const add=(a,o)=>{const idx=a.length;a.push(o);return idx;};
 function accessor(values,type,extents=false,target){
   const components={SCALAR:1,VEC3:3,VEC4:4}[type];
   const b=Buffer.alloc(values.length*4);values.forEach((v,i)=>b.writeFloatLE(v,i*4));
   const view=add(doc.bufferViews,{buffer:0,byteOffset:bytes,byteLength:b.length,...(target?{target}:{})});bytes+=b.length;chunks.push(b);
   const acc={bufferView:view,componentType:5126,count:values.length/components,type};
   if(extents){acc.min=Array(components).fill(Infinity);acc.max=Array(components).fill(-Infinity);
     values.forEach((v,i)=>{const j=i%components;acc.min[j]=Math.min(acc.min[j],Math.fround(v));acc.max[j]=Math.max(acc.max[j],Math.fround(v));});}
   return add(doc.accessors,acc);
 }
 function geometry(id){
   if(!geometries.has(id)){const s=SHAPES[id];geometries.set(id,{POSITION:accessor(s.positions,'VEC3',true,34962),NORMAL:accessor(s.normals,'VEC3',false,34962)});}
   return geometries.get(id);
 }
 const linear=v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4;
 function material(color){
   if(!matMap.has(color)){
     const rgb=[1,3,5].map(i=>linear(parseInt(color.slice(i,i+2),16)/255));
     matMap.set(color,add(doc.materials,{name:color,pbrMetallicRoughness:{baseColorFactor:[...rgb,1],metallicFactor:0,roughnessFactor:.85}}));
   }return matMap.get(color);
 }
 function mesh(n,spec){
   const key=n.shape+':'+spec.materials[n.material];
   if(!meshMap.has(key))meshMap.set(key,add(doc.meshes,{name:key,primitives:[{attributes:geometry(n.shape),material:material(spec.materials[n.material]),mode:4}]}));
   return meshMap.get(key);
 }
 const roots=[];
 for(const [i,spec] of specs.entries()){
   const joints=new Map();
   const rest=spec.kind==='character'?pose('idle',0,spec.weapon):{};
   function build(n){
     const rotations=rest[n.name]||n.rot||[0,0,0],node={name:n.name,translation:n.pos,rotation:quaternion(rotations)};
     if(n.shape){node.mesh=mesh(n,spec);node.scale=n.size;}
     else if(n.scale)node.scale=n.scale;
     const id=add(doc.nodes,node);
     if(JOINTS.includes(n.name))joints.set(n.name,id);
     if(n.children.length)node.children=n.children.map(build);
     return id;
   }
   const child=build(spec.root),row=spec.kind==='character'?0:spec.kind==='weapon'?1:2;
   const col=specs.slice(0,i).filter(s=>s.kind===spec.kind).length;
   // glTF uses meters; the game uses engine units.
   const node=add(doc.nodes,{name:spec.kind+'-'+spec.id,translation:specs.length===1?[0,0,0]:[0,row===0?0:.35,col*2.45-row*0.3],scale:[.0625,.0625,.0625],children:[child],extras:{modelId:spec.id,kind:spec.kind}});
   // Place collection rows on X, so default scene is a browsable lineup.
   if(specs.length!==1)doc.nodes[node].translation[0]=-row*2.6;
   roots.push(node);
   if(spec.kind!=='character')continue;
   for(const [clip,cfg] of Object.entries(CLIPS)){
     const sample=Array.from({length:17},(_,k)=>cfg.duration*k/16);
     if(!times.has(clip))times.set(clip,accessor(sample,'SCALAR',true));
     const states=sample.map(t=>pose(clip,t,spec.weapon));
     const animation={name:spec.id+'/'+clip,channels:[],samplers:[],extras:{loop:cfg.loop}};
     for(const [name,target] of joints){
       const rotations=states.map(p=>p[name]);
       if(rotations.every(r=>r.every((v,j)=>Math.abs(v-rest[name][j])<1e-8)))continue;
       const s=add(animation.samplers,{input:times.get(clip),output:accessor(rotations.flatMap(quaternion),'VEC4'),interpolation:'LINEAR'});
       animation.channels.push({sampler:s,target:{node:target,path:'rotation'}});
     }
     if(animation.channels.length)doc.animations.push(animation);
   }
 }
 doc.scenes.push({name:'ARPG · colección original',nodes:roots});
 doc.buffers.push({byteLength:bytes,uri:'data:application/octet-stream;base64,'+Buffer.concat(chunks).toString('base64')});
 if(!doc.animations.length)delete doc.animations;
 return doc;
}
export function collection(){return [
 ...Object.keys(CLASS_MODELS).map(id=>characterModel(id)),
 ...Object.keys(WEAPON_LABELS).map(weaponModel),
 ...Object.keys(ACCESSORY_LABELS).map(accessoryModel)
];}
if(process.argv[1]&&resolve(process.argv[1])===resolve(new URL(import.meta.url).pathname)){
 const selected=process.argv[2];let specs=collection(),file='assets/models-v2/collection.gltf';
 if(selected){const [kind,id]=selected.split(':');specs=specs.filter(s=>s.kind===kind&&s.id===classId(id));if(specs.length!==1)throw new Error('Modelo no encontrado');file=process.argv[3]||'assets/models-v2/'+specs[0].id+'.gltf';}
 const data=JSON.stringify(exportGltf(specs));mkdirSync(dirname(file),{recursive:true});writeFileSync(file,data+'\n');console.log(file, specs.length,'modelos',Buffer.byteLength(data),'bytes');
}
