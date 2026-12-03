import test from 'node:test';
import assert from 'node:assert/strict';
import {classes,createAtlas} from '../../js/passives-v2/atlas.mjs';
import {pilotAtlas,pilotDefinition} from '../../js/passives-v2/pilot.mjs';

test('120 posiciones asignables, 28 regiones y siete raíces independientes',()=>{
  const atlas=pilotAtlas();
  assert.equal(atlas.nodes.filter(n=>!n.root).length,120);
  assert.equal(new Set(atlas.nodes.map(n=>n.region)).size,28);
  for(const cls of classes){
    const empty=atlas.empty(cls), [first]=atlas.adjacent('root-'+cls);
    assert.deepEqual(atlas.validate(empty,0),{spent:0,remaining:0});
    assert.equal(atlas.allocate(empty,first,1).allocated.length,1);
    assert.throws(()=>atlas.allocate(empty,'root-'+cls,1));
  }
});
test('presupuesto autorizado por el llamador y reembolso atómico',()=>{
  const atlas=pilotAtlas(), empty=atlas.empty('guerrero');
  assert.throws(()=>atlas.allocate(empty,'r1-n1',0));
  assert.throws(()=>atlas.allocate(empty,'r1-n2',10));
  const one=atlas.allocate(empty,'r1-n1',2), two=atlas.allocate(one,'r1-n2',2);
  assert.throws(()=>atlas.allocate(one,'r1-n1',2));
  assert.throws(()=>atlas.refund(two,'r1-n1',2));
  assert.deepEqual(atlas.refund(two,'r1-n2',2),one);
  assert.deepEqual(two.allocated,['r1-n1','r1-n2']);
  for(const n of [null,-1,0.5,Infinity,NaN,2**53])assert.throws(()=>atlas.validate(empty,n));
});
test('reembolso admite una ruta alternativa',()=>{
  const def=pilotDefinition();def.edges.push(['r1-n1','r1-n3']);
  const atlas=createAtlas(def);
  let state=atlas.empty('guerrero');
  for(const n of [1,2,3])state=atlas.allocate(state,'r1-n'+n,3);
  assert.deepEqual(atlas.refund(state,'r1-n2',3).allocated,['r1-n1','r1-n3']);
});
test('serialización determinista y rechazo de progreso manipulado',()=>{
  const atlas=pilotAtlas(), state=atlas.allocate(atlas.empty('guerrero'),'r1-n1',2);
  const raw=atlas.serialize(state,2);
  assert.equal(atlas.serialize(atlas.deserialize(raw,2),2),raw);
  for(const changes of [{version:2},{atlas:'otro'},{cls:'otro'},{allocated:['extra']},
    {allocated:['r1-n1','r1-n1']},{cls:'monje'},{allocated:['root-monje']}])
    assert.throws(()=>atlas.deserialize(JSON.stringify({...state,...changes}),2));
  assert.throws(()=>atlas.deserialize('{',2));
  assert.throws(()=>atlas.deserialize(JSON.stringify({...state,budget:999}),0));
});
test('catálogo rechaza referencias colgantes, duplicados y posiciones aisladas',()=>{
  for(const damage of [d=>d.edges.push(['?','r1-n1']),d=>d.edges.push([...d.edges[0]].reverse()),
    d=>d.nodes.push({...d.nodes[0]}),d=>d.edges.splice(0,1),d=>d.nodes[0].cost=NaN]){
    const def=pilotDefinition();damage(def);assert.throws(()=>createAtlas(def));
  }
});
test('1.680 posiciones sintéticas: asignación completa, recarga y reembolso completo',()=>{
  const nodes=[],edges=[];
  for(let i=0;i<1680;i++){
    nodes.push({id:'n'+i,region:1+Math.floor(i/60),cost:1});
    if(i)edges.push(['n'+(i-1),'n'+i]);
  }
  for(const [i,root] of classes.entries()){
    nodes.push({id:root,region:1+i*4,cost:0,root});edges.push([root,'n'+(i*240)]);
  }
  const atlas=createAtlas({id:'ensayo',nodes,edges});
  let s=atlas.empty('guerrero');
  for(let i=0;i<1680;i++)s=atlas.allocate(s,'n'+i,1680);
  assert.equal(atlas.validate(s,1680).remaining,0);
  s=atlas.deserialize(atlas.serialize(s,1680),1680);
  assert.throws(()=>atlas.refund(s,'n839',1680));
  for(let i=1679;i>=0;i--)s=atlas.refund(s,'n'+i,1680);
  assert.equal(atlas.validate(s,1680).remaining,1680);
});
test('costes variables y saldo exacto después de reembolsar',()=>{
  const def=pilotDefinition();def.nodes.find(n=>n.id==='r1-n2').cost=3;
  const atlas=createAtlas(def);
  const a=atlas.allocate(atlas.empty('guerrero'),'r1-n1',4);
  assert.throws(()=>atlas.allocate(a,'r1-n2',3));
  const b=atlas.allocate(a,'r1-n2',4);
  assert.deepEqual(atlas.validate(b,4),{spent:4,remaining:0});
  assert.deepEqual(atlas.validate(atlas.refund(b,'r1-n2',4),4),{spent:1,remaining:3});
});
