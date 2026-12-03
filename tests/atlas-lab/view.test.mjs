import test from 'node:test';
import assert from 'node:assert/strict';
import {pilotAtlas} from '../../js/passives-v2/pilot.mjs';
import {indexAtlas,grant,statuses,status,matches,pathEdges,edgeState,stressAtlas} from '../../atlas-lab/model.mjs';
import {layout,zoomAt} from '../../atlas-lab/map.mjs';

const atlas=await pilotAtlas(),index=indexAtlas(atlas);
const authority={characterId:'atlas-lab/guerrero',cls:'guerrero',earned:['nivel/1']};
const initial=atlas.empty(authority.cls,authority);
test('filtros combinados y búsqueda tolerante a tildes',()=>{
  const s=statuses(atlas,index,initial,authority);
  const filter={q:'empunadura',kind:'menor',owner:'guerrero',region:'1',state:'disponible'};
  assert.deepEqual(atlas.nodes.filter(n=>matches(n,filter,index,s)).map(n=>n.id),['hierro-1']);
  assert.equal(matches(index.nodes.get('hierro-1'),{...filter,owner:'compartida'},index,s),false);
  assert.equal(matches(index.nodes.get('resguardo-8'),{owner:'compartida',q:'resguardo'},index,s),true);
});
test('selección y ruta son consultas; plan, compra y reembolso reflejan estados distintos',()=>{
  const id='hierro-1',root=atlas.roots.guerrero;
  const s=atlas.plan(initial,[id],authority),view=statuses(atlas,index,s,authority);
  const quote=atlas.quote(s,'hierro-2',authority);
  assert.equal(edgeState(root,id,view,pathEdges(quote.path,index,view.active)),'ruta');
  assert.equal(edgeState(root,id,view,new Set()),'planificado');
  assert.equal(atlas.balance(s,authority).spent,0);
  const bought=atlas.allocate(s,id,authority),v=statuses(atlas,index,bought,authority);
  assert.equal(edgeState(root,id,v,new Set()),'asignado');
  assert.equal(status('hierro-2',v),'bloqueado');
  assert.equal(status(id,statuses(atlas,index,atlas.refund(bought,id,authority),authority)),'disponible');
});
test('recibos e importación requieren autoridad previa',()=>{
  const next=grant(authority,'campaña'),state=atlas.syncPoints(initial,next);
  const raw=atlas.serialize(state,next);
  assert.throws(()=>atlas.deserialize(raw,authority));
  assert.throws(()=>atlas.deserialize(raw,{...next,characterId:'otro'}));
  assert.deepEqual(atlas.deserialize(raw,next),state);
  assert.equal(authority.earned.length,1);
});
test('zoom conserva el punto de anclaje y el layout ubica los 1687 nodos sintéticos',async()=>{
  const c={x:10,y:30,z:1,min:.1};
  zoomAt(c,40,-50,1.5);assert.equal(c.x+40/c.z,50);assert.ok(Math.abs(c.y-50/c.z+20)<1e-12);
  const a=await stressAtlas(),d=layout(a,indexAtlas(a));
  assert.equal(d.points.size,1687);assert.equal(d.edges.length,4818);
  assert.equal(new Set([...d.points.values()].map(p=>p.x+','+p.y)).size,1687);
  assert.notEqual((await pilotAtlas()).empty('guerrero',authority).hash,a.empty('guerrero',authority).hash);
});
