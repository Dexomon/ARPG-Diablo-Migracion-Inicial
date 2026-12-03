import test from 'node:test';
import assert from 'node:assert/strict';
import {BOSS_MODELS,ENEMY_MODELS,THARUN_MODELS,CREATURE_MODELS,creatureModel} from '../../js/models-v2/creatures.mjs';
import {walkNodes} from '../../js/models-v2/catalog.mjs';
import {SHAPES} from '../../js/models-v2/geometry.mjs';
import {CREATURE_CLIPS,RIG_JOINTS,creaturePose,quaternion} from '../../js/models-v2/animation.mjs';
import {createModelFactory,applyPose,modelStats} from '../../js/models-v2/runtime.mjs';
import {creatureCollection,exportGltf} from '../../tools/models-v2/export.mjs';

import {compareGltfAsset,gltfDiff,readText,COLOR_TOLERANCE} from './gltf-compare.mjs';

const near=(a,b)=>Math.abs(a-b)<1e-5;
const src=file=>readText(new URL(file,import.meta.url));

test('catálogo 008C2 conserva los 5 jefes de main.js, 4 familias enemigas con variantes y 2 Tharun 3x',()=>{
  const mainJs=src('../../js/main.js');
  const expectedBosses=['Rey Esqueleto','Matriarca Araña','Coloso de Magma','Señor del Vacío','Dragón Ancestral'];
  assert.ok(mainJs.includes("const BOSSES=['Rey Esqueleto','Matriarca Araña','Coloso de Magma','Señor del Vacío','Dragón Ancestral']"));

  const bosses=Object.values(BOSS_MODELS);
  assert.equal(bosses.length,5);
  assert.deepEqual(bosses.sort((a,b)=>a.bossIndex-b.bossIndex).map(b=>b.gameId),expectedBosses);

  const enemies=Object.values(ENEMY_MODELS);
  assert.equal(enemies.length,8);
  const families=[...new Set(enemies.map(e=>e.family))].sort();
  assert.deepEqual(families,['goblin','golem','skeleton','spider']);
  for(const fam of families){
    assert.ok(mainJs.includes(fam+':()=>'),`Familia ${fam} debe existir en EN3`);
    assert.equal(enemies.filter(e=>e.family===fam).length,2);
  }

  const tharun=Object.values(THARUN_MODELS);
  assert.equal(tharun.length,2);
  for(const t of tharun){assert.ok(t.scale>=2.85&&t.scale<=3.15);}

  assert.equal(Object.keys(CREATURE_MODELS).length,15);
  assert.equal(creatureCollection().length,15);
  assert.throws(()=>creatureModel('no-existe'),RangeError);
});

test('todas las criaturas tienen geometría válida, juntas completas y presupuesto acotado',()=>{
  for(const id of Object.keys(CREATURE_MODELS)){
    const s=creatureModel(id),joints=[];
    const expectedJoints=RIG_JOINTS[s.rig];
    assert.ok(expectedJoints,`Rig válido para ${id}`);
    walkNodes(s.root,n=>{
      assert.ok(n.pos.length===3&&n.pos.every(Number.isFinite));
      assert.ok((n.rot||[0,0,0]).every(Number.isFinite));
      if(n.shape){
        assert.ok(SHAPES[n.shape],`Forma válida ${n.shape}`);
        assert.match(s.materials[n.material],/^#[0-9a-f]{6}$/);
        assert.ok(n.size.every(v=>Number.isFinite(v)&&v>0));
      }
      if(expectedJoints.includes(n.name))joints.push(n.name);
    });
    assert.deepEqual(joints.sort(),[...expectedJoints].sort(),`Juntas completas en ${id}`);
    const stats=modelStats(s);
    assert.ok(stats.meshes<=110,`Mallas acotadas en ${id}: ${stats.meshes}`);
    assert.ok(stats.triangles<=5000,`Triángulos acotados en ${id}: ${stats.triangles}`);
  }
});

test('animaciones de criaturas: 5 clips válidos, periódicos y con cuaterniones unitarios',()=>{
  for(const rig of Object.keys(RIG_JOINTS)){
    for(const [clip,cfg] of Object.entries(CREATURE_CLIPS)){
      for(let i=0;i<=40;i++){
        const p=creaturePose(rig,clip,cfg.duration*i/40);
        assert.deepEqual(Object.keys(p),RIG_JOINTS[rig]);
        for(const r of Object.values(p)){
          assert.ok(r.every(Number.isFinite));
          assert.ok(near(Math.hypot(...quaternion(r)),1));
        }
      }
      if(cfg.loop)assert.deepEqual(creaturePose(rig,clip,0),creaturePose(rig,clip,cfg.duration));
      else assert.deepEqual(creaturePose(rig,clip,2*cfg.duration),creaturePose(rig,clip,cfg.duration));
    }
    assert.notDeepEqual(creaturePose(rig,'attack',.25),creaturePose(rig,'idle',0));
    assert.notDeepEqual(creaturePose(rig,'hit',.175),creaturePose(rig,'idle',0));
    assert.notDeepEqual(creaturePose(rig,'defeat',.9),creaturePose(rig,'idle',0));
  }
  assert.throws(()=>creaturePose('invalido','idle',0),RangeError);
  assert.throws(()=>creaturePose('biped','invalido',0),RangeError);
});

class Vec{set(...v){this.v=v;}}
class Group{constructor(){this.userData={};this.children=[];this.position=new Vec();this.rotation=new Vec();this.scale=new Vec();}add(...x){this.children.push(...x);}}
class Mesh extends Group{constructor(geometry,material){super();this.geometry=geometry;this.material=material;}}
class Resource{constructor(...args){this.args=args;this.disposals=0;}dispose(){this.disposals++;}}
class BufferGeometry extends Resource{setAttribute(k,v){this[k]=v;}}
const T={Group,Mesh,BufferGeometry,Float32BufferAttribute:Resource,MeshLambertMaterial:Resource};

test('fábrica runtime comparte recursos e instancia juntas de criaturas sin mover la raíz',()=>{
  const f=createModelFactory(T);
  const s=creatureModel('dragon-ancestral');
  const a=f.create(s),counts=f.counts(),b=f.create(s);
  assert.deepEqual(f.counts(),counts);
  assert.ok(counts.geometries<=6);
  const wingA=a.userData.modelV2.joints.get('wingR'),wingB=b.userData.modelV2.joints.get('wingR');
  assert.ok(wingA&&wingB&&wingA!==wingB);
  const pos=a.position.v.slice(),scale=a.scale.v.slice();
  applyPose(a,'attack',.25);
  assert.notDeepEqual(wingA.rotation.v,wingB.rotation.v);
  assert.deepEqual(a.position.v,pos);
  assert.deepEqual(a.scale.v,scale);
  f.dispose();
  assert.deepEqual(f.counts(),{geometries:0,materials:0});
});

test('glTF 2.0 reproducible de criaturas: 15 modelos, buffers válidos y 75 animaciones',()=>{
  const specs=creatureCollection(),g=exportGltf(specs);
  assert.deepEqual(compareGltfAsset(g,src('../../assets/models-v2/creatures.gltf')),[]);
  assert.equal(g.asset.version,'2.0');
  const data=Buffer.from(g.buffers[0].uri.split(',')[1],'base64');
  assert.equal(data.length,g.buffers[0].byteLength);
  const widths={SCALAR:1,VEC3:3,VEC4:4};
  const read=i=>{const a=g.accessors[i],v=g.bufferViews[a.bufferView],n=a.count*widths[a.type];return Array.from({length:n},(_,j)=>data.readFloatLE(v.byteOffset+j*4));};
  for(const v of g.bufferViews){assert.equal(v.byteOffset%4,0);assert.ok(v.byteOffset+v.byteLength<=data.length);}
  for(const [i,a] of g.accessors.entries()){
    assert.equal(a.componentType,5126);
    const arr=read(i);assert.ok(arr.every(Number.isFinite));assert.ok(a.count>0);
    if(a.min)for(let j=0;j<widths[a.type];j++){const vals=arr.filter((_,k)=>k%widths[a.type]===j);assert.equal(a.min[j],Math.min(...vals));assert.equal(a.max[j],Math.max(...vals));}
  }
  const visited=new Set();
  function inspect(i){assert.ok(g.nodes[i]);assert.ok(!visited.has(i));visited.add(i);const n=g.nodes[i];assert.ok(near(Math.hypot(...n.rotation||[0,0,0,1]),1));(n.children||[]).forEach(inspect);}
  for(const i of g.scenes[0].nodes){assert.deepEqual(g.nodes[i].scale,[.0625,.0625,.0625]);inspect(i);}
  assert.equal(visited.size,g.nodes.length);
  assert.equal(g.scenes[0].nodes.length,15);
  assert.equal(g.animations.length,75);
  assert.equal(new Set(g.animations.map(a=>a.name)).size,75);
});

test('comparación semántica glTF: tolerancia sólo en RGB de baseColorFactor, exacta en el resto',()=>{
  const base=exportGltf([creatureModel('goblin-forest')]);
  const clone=()=>JSON.parse(JSON.stringify(base));
  assert.deepEqual(gltfDiff(clone(),base),[]);
  // Deriva tipo Node 24/26 (~3.47e-18) en RGB: aceptada.
  const drift=clone();drift.materials[0].pbrMetallicRoughness.baseColorFactor[0]+=3.47e-18;
  drift.materials[1].pbrMetallicRoughness.baseColorFactor[2]-=3.47e-18;
  assert.deepEqual(gltfDiff(drift,base),[]);
  // Diferencia de color por encima del umbral estricto: rechazada.
  const far=clone();far.materials[0].pbrMetallicRoughness.baseColorFactor[1]+=COLOR_TOLERANCE*10;
  assert.equal(gltfDiff(far,base).length,1);
  // Alfa, otros campos del material y datos no cromáticos: comparación exacta.
  const alpha=clone();alpha.materials[0].pbrMetallicRoughness.baseColorFactor[3]-=1e-16;
  assert.equal(gltfDiff(alpha,base).length,1);
  const rough=clone();rough.materials[0].pbrMetallicRoughness.roughnessFactor+=1e-16;
  assert.equal(gltfDiff(rough,base).length,1);
  const node=clone();node.nodes[1].translation[0]+=1e-15;
  assert.equal(gltfDiff(node,base).length,1);
  const acc=clone();acc.accessors[0].max[0]+=1e-15;
  assert.equal(gltfDiff(acc,base).length,1);
  const uri=clone();uri.buffers[0].uri=uri.buffers[0].uri.slice(0,-4)+'AAAA';
  assert.equal(gltfDiff(uri,base).length,1);
  const extra=clone();extra.materials[0].name+='x';delete extra.asset.generator;
  assert.equal(gltfDiff(extra,base).length,2);
  // Formato del activo: JSON de una línea, CRLF de Windows tolerado.
  const text=JSON.stringify(base)+'\n';
  assert.deepEqual(compareGltfAsset(base,text),[]);
  assert.deepEqual(compareGltfAsset(base,text.replace('\n','\r\n')),[]);
  assert.equal(compareGltfAsset(base,JSON.stringify(base,null,1)+'\n')[0].path,'<format>');
});
