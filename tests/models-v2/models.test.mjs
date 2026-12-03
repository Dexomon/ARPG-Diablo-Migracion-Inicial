import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
import {bases} from '../../js/balance-v2/loot.mjs';
import {CLASS_MODELS,WEAPON_LABELS,ACCESSORY_LABELS,TWO_HANDED,classId,characterModel,weaponModel,accessoryModel,walkNodes} from '../../js/models-v2/catalog.mjs';
import {SHAPES} from '../../js/models-v2/geometry.mjs';
import {CLIPS,JOINTS,pose,quaternion} from '../../js/models-v2/animation.mjs';
import {createModelFactory,applyPose,modelStats} from '../../js/models-v2/runtime.mjs';
import {collection,exportGltf} from '../../tools/models-v2/export.mjs';
import {compareGltfAsset,readText} from './gltf-compare.mjs';

const near=(a,b)=>Math.abs(a-b)<1e-5;
const paths=Object.keys(CLASS_MODELS);
const src=file=>readText(new URL(file,import.meta.url));

test('catálogo reproduce las siete clases y las once familias de Loot 2.0',()=>{
 assert.equal(paths.length,7);assert.equal(classId('paladín'),'paladin');
 const weapons=bases.filter(b=>b.slot==='arma');
 assert.deepEqual(Object.keys(WEAPON_LABELS).sort(),weapons.map(b=>b.id).sort());
 assert.equal(Object.keys(ACCESSORY_LABELS).length,4);
 for(const id of paths)assert.deepEqual([...CLASS_MODELS[id].weapons].sort(),weapons.filter(b=>b.classes.map(classId).includes(id)).map(b=>b.id).sort());
 assert.equal(collection().length,22);
});

test('todas las combinaciones válidas de equipo y tintes tienen estructura y coste acotados',()=>{
 let count=0;
 for(const [id,c] of Object.entries(CLASS_MODELS)){
  for(const w of [null,...c.weapons])for(const off of [null,...c.off])for(let skin=0;skin<5;skin++){
   if(off&&TWO_HANDED.includes(w)){assert.throws(()=>characterModel(id,{weapon:w,off,skin}));continue;}
   const s=characterModel(id,{weapon:w,off,skin}),joints=[];
   walkNodes(s.root,n=>{
    assert.ok(n.pos.length===3&&n.pos.every(Number.isFinite));
    assert.ok((n.rot||[0,0,0]).every(Number.isFinite));
    if(n.shape){assert.ok(SHAPES[n.shape]);assert.match(s.materials[n.material],/^#[0-9a-f]{6}$/);assert.ok(n.size.every(v=>Number.isFinite(v)&&v>0));}
    if(JOINTS.includes(n.name))joints.push(n.name);
   });
   assert.deepEqual(joints.sort(),[...JOINTS].sort());
   const stats=modelStats(s);assert.ok(stats.meshes<=75&&stats.triangles<=4000);
   count++;
  }
  for(const w of Object.keys(WEAPON_LABELS).filter(w=>!c.weapons.includes(w)))assert.throws(()=>characterModel(id,{weapon:w}),RangeError);
  for(const off of Object.keys(ACCESSORY_LABELS).filter(o=>!c.off.includes(o)))assert.throws(()=>characterModel(id,{off}),RangeError);
 }
 assert.equal(count,245);
 assert.throws(()=>characterModel('x'),RangeError);assert.throws(()=>weaponModel('x'),RangeError);assert.throws(()=>accessoryModel('x'),RangeError);
});

test('apariencia guardada respeta pelo y piel, el tinte tiene prioridad sobre la ropa',()=>{
 const appearance={cloth:'#abcdef',hair:'#123456',skin:'#987654',pts:{str:10}};
 const s=characterModel('monje',{appearance});assert.equal(s.materials.cloth,appearance.cloth);
 assert.equal(s.materials.hair,appearance.hair);assert.equal(s.materials.skin,appearance.skin);
 assert.notEqual(characterModel('monje',{appearance,skin:1}).materials.cloth,appearance.cloth);
 assert.equal(characterModel('monje',{appearance,skin:1}).materials.skin,appearance.skin);
 assert.match(characterModel('monje',{appearance:{cloth:'bogus'}}).materials.cloth,/^#[0-9a-f]{6}$/);
 assert.deepEqual(appearance,{cloth:'#abcdef',hair:'#123456',skin:'#987654',pts:{str:10}});
});

test('las seis topologías tienen caras no degeneradas, normales unitarias hacia afuera',()=>{
 for(const shape of Object.values(SHAPES)){
  assert.equal(shape.positions.length,shape.normals.length);assert.equal(shape.triangles,shape.positions.length/9);
  for(let i=0;i<shape.positions.length;i+=9){
   const p=shape.positions.slice(i,i+9),n=shape.normals.slice(i,i+3);assert.ok(p.every(Number.isFinite));
   assert.ok(near(Math.hypot(...n),1));
   assert.deepEqual(shape.normals.slice(i+3,i+6),n);assert.deepEqual(shape.normals.slice(i+6,i+9),n);
   const a=p.slice(0,3),u=p.slice(3,6).map((v,j)=>v-a[j]),v=p.slice(6).map((v,j)=>v-a[j]);
   const cross=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]];
   assert.ok(Math.hypot(...cross)>0);assert.ok(near(cross.reduce((s,v,j)=>s+v*n[j],0)/Math.hypot(...cross),1));
   assert.ok(n.reduce((s,v,j)=>s+v*(p[j]+p[j+3]+p[j+6])/3,0)>0);
  }
 }
});

test('poses finitas, cíclicas en reposo/marcha y orientadas al objetivo por familia',()=>{
 for(const weapon of [null,...Object.keys(WEAPON_LABELS)])for(const [clip,c] of Object.entries(CLIPS)){
  for(let i=0;i<=40;i++){
   const sample=pose(clip,c.duration*i/40,weapon);assert.deepEqual(Object.keys(sample),JOINTS);
   for(const r of Object.values(sample)){assert.ok(r.every(Number.isFinite));assert.ok(near(Math.hypot(...quaternion(r)),1));}
  }
  if(c.loop)assert.deepEqual(pose(clip,0,weapon),pose(clip,c.duration,weapon));
  else assert.deepEqual(pose(clip,2*c.duration,weapon),pose(clip,c.duration,weapon));
 }
 assert.notDeepEqual(pose('attack',.2,'arco'),pose('attack',.2,'mandoble'));
 assert.ok(pose('attack',.2,'mandoble').armR[2]>0);
 assert.notDeepEqual(pose('defeat',.8),pose('defeat',0));
 assert.throws(()=>pose('invalid',0),RangeError);
});

class Vec{set(...v){this.v=v;}}
class Group{constructor(){this.userData={};this.children=[];this.position=new Vec();this.rotation=new Vec();this.scale=new Vec();}add(...x){this.children.push(...x);}}
class Mesh extends Group{constructor(geometry,material){super();this.geometry=geometry;this.material=material;}}
class Resource{constructor(...args){this.args=args;this.disposals=0;}dispose(){this.disposals++;}}
class BufferGeometry extends Resource{setAttribute(k,v){this[k]=v;}}
const T={Group,Mesh,BufferGeometry,Float32BufferAttribute:Resource,MeshLambertMaterial:Resource};
test('fábrica comparte recursos, instancia juntas independientes y aplica poses sin mover la raíz',()=>{
 const f=createModelFactory(T),s=characterModel('guerrero'),a=f.create(s),counts=f.counts(),b=f.create(s);
 assert.deepEqual(f.counts(),counts);assert.ok(counts.geometries<=6);
 const jointA=a.userData.modelV2.joints.get('armR'),jointB=b.userData.modelV2.joints.get('armR');
 assert.notEqual(jointA,jointB);const pos=a.position.v.slice(),scale=a.scale.v.slice();
 applyPose(a,'attack',.2);
 assert.notDeepEqual(jointA.rotation.v,jointB.rotation.v);assert.deepEqual(a.position.v,pos);assert.deepEqual(a.scale.v,scale);
 const geo=new Set(),mats=new Set();function collect(n){if(n.geometry){geo.add(n.geometry);mats.add(n.material);}n.children.forEach(collect);}collect(a);collect(b);
 assert.equal(geo.size,counts.geometries);assert.equal(mats.size,counts.materials);
 f.dispose();assert.ok([...geo,...mats].every(r=>r.disposals===1));assert.deepEqual(f.counts(),{geometries:0,materials:0});
});

test('glTF 2.0 reproducible: jerarquía de 22 modelos, buffers válidos y 35 clips normalizados',()=>{
 const spec=collection(),g=exportGltf(spec),asset=src('../../assets/models-v2/collection.gltf');
 assert.deepEqual(compareGltfAsset(g,asset),[]);assert.equal(g.asset.version,'2.0');
 const data=Buffer.from(g.buffers[0].uri.split(',')[1],'base64');assert.equal(data.length,g.buffers[0].byteLength);
 const widths={SCALAR:1,VEC3:3,VEC4:4};
 const read=i=>{const a=g.accessors[i],v=g.bufferViews[a.bufferView],n=a.count*widths[a.type];return Array.from({length:n},(_,j)=>data.readFloatLE(v.byteOffset+j*4));};
 for(const v of g.bufferViews){assert.equal(v.byteOffset%4,0);assert.ok(v.byteOffset+v.byteLength<=data.length);}
 for(const [i,a] of g.accessors.entries()){
  assert.equal(a.componentType,5126);const data=read(i);assert.ok(data.every(Number.isFinite));assert.ok(a.count>0);
  assert.equal(g.bufferViews[a.bufferView].byteLength,data.length*4);
  if(a.min)for(let j=0;j<widths[a.type];j++){const v=data.filter((_,i)=>i%widths[a.type]===j);assert.equal(a.min[j],Math.min(...v));assert.equal(a.max[j],Math.max(...v));}
 }
 const visited=new Set();
 function inspect(i){assert.ok(g.nodes[i]);assert.ok(!visited.has(i));visited.add(i);const n=g.nodes[i];assert.ok(near(Math.hypot(...n.rotation||[0,0,0,1]),1));if(n.mesh!==undefined)assert.ok(g.meshes[n.mesh]);(n.children||[]).forEach(inspect);}
 for(const i of g.scenes[0].nodes){assert.deepEqual(g.nodes[i].scale,[.0625,.0625,.0625]);inspect(i);}
 assert.equal(visited.size,g.nodes.length);assert.equal(g.scenes[0].nodes.length,22);
 for(const mesh of g.meshes){const p=mesh.primitives[0];assert.equal(p.mode,4);assert.ok(g.materials[p.material]);assert.equal(g.accessors[p.attributes.POSITION].count,g.accessors[p.attributes.NORMAL].count);}
 assert.equal(g.animations.length,35);assert.equal(new Set(g.animations.map(a=>a.name)).size,35);
 for(const a of g.animations){
  const [id,clip]=a.name.split('/');assert.ok(paths.includes(id));assert.equal(a.extras.loop,CLIPS[clip].loop);
  for(const {sampler,target} of a.channels){
   assert.equal(target.path,'rotation');assert.ok(JOINTS.includes(g.nodes[target.node].name));const s=a.samplers[sampler],t=read(s.input),q=read(s.output);
   assert.equal(t[0],0);assert.ok(near(t.at(-1),CLIPS[clip].duration));assert.ok(t.every((v,i)=>i===0||v>t[i-1]));assert.equal(q.length,t.length*4);
   for(let i=0;i<q.length;i+=4)assert.ok(near(Math.hypot(...q.slice(i,i+4)),1));
  }
 }
 const one=exportGltf([weaponModel('arco')]);assert.deepEqual(one.nodes[one.scenes[0].nodes[0]].translation,[0,0,0]);assert.equal(one.animations,undefined);
 for(const f of ['characters.png','equipment.png']){const png=readFileSync(new URL('../../assets/models-v2/'+f,import.meta.url));assert.equal(png.subarray(1,4).toString(),'PNG');assert.ok(png.readUInt32BE(16)>=1000);}
});

test('puente es opt-in, mantiene el motor, genera visual y vuelve al clásico ante incompatibilidad',()=>{
 const bridge=src('../../js/models-v2/game-bridge.mjs').replace(/^import .*;\r?\n/gm,'').replace('export function','function')+'\ninstallModels()';
 function start(search,safe=false){
  const oldMk=()=>({legacy:true}),oldAnimate=()=>42,S={cls:'guerrero',eq:{arma:{wt:'mandoble'}},cc:{cloth:'#112233'}},C={x:0,y:0,rc:0,hp:10},PL={cls:'guerrero',atk:0};
  const c=vm.createContext({window:{__ready:true,__arpgSafe2D:safe},location:{search},URLSearchParams,document:{documentElement:{dataset:{}}},mkPl:oldMk,animate3:oldAnimate,
   S,C,PL,THREE:T,P:()=>new Group(),PAUSE:0,performance:{now:()=>1000},characterModel,CLASS_MODELS,classId,TWO_HANDED,createModelFactory,applyPose,console});
  const enabled=vm.runInContext(bridge,c);return {c,enabled,oldMk,oldAnimate};
 }
 for(const args of [[''],['?models=1',true]]){const {c,enabled,oldMk,oldAnimate}=start(...args);assert.equal(enabled,false);assert.equal(c.mkPl,oldMk);assert.equal(c.animate3,oldAnimate);}
 const {c,enabled}=start('?loot2=1&models=1');assert.equal(enabled,true);assert.equal(c.document.documentElement.dataset.modelPreview,'v2');assert.equal(c.PL.cls,null);
 const before=JSON.stringify([c.C,c.S]);c.PL.g=c.mkPl('guerrero');assert.ok(c.PL.g.userData.articulated);assert.equal(c.animate3(),42);
 assert.equal(JSON.stringify([c.C,c.S]),before);
 c.S.cc.cloth='#ffffff';c.PL.cls='guerrero';c.animate3();assert.equal(c.PL.cls,null);
 assert.equal(c.mkPl('unknown').legacy,true);c.S.eq.arma.wt='arco';assert.equal(c.mkPl('guerrero').legacy,true);
});
