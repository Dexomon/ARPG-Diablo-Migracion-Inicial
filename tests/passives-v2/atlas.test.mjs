import test from 'node:test';
import assert from 'node:assert/strict';
import {classes,createAtlas} from '../../js/passives-v2/atlas.mjs';
import {pilotDefinition,pilotAtlas} from '../../js/passives-v2/pilot.mjs';
import {limits} from '../../js/passives-v2/progression.mjs';

const atlas=await pilotAtlas();
const earned=Object.entries(limits).flatMap(([type,n])=>Array.from({length:n},(_,i)=>type+'/'+(i+1)));
const authority={characterId:'personaje-A',cls:'guerrero',earned,jewels:['joya-A','joya-B']};
const empty=()=>atlas.empty('guerrero',authority);
function buy(s,goal){
  for(const key of atlas.quote(s,goal,authority).path)s=atlas.allocate(s,key,authority);
  return s;
}
test('siete raíces y nueve grupos con los tamaños del piloto',()=>{
  const groups=Map.groupBy(atlas.nodes.filter(n=>!n.root),n=>n.region);
  assert.deepEqual([...groups.entries()].sort(([a],[b])=>a-b).map(([,nodes])=>nodes).map(nodes=>nodes.length),[12,12,12,12,12,12,12,18,18]);
  for(const cls of classes){
    const owner={...authority,cls};
    const state=atlas.empty(cls,owner);
    assert.equal(atlas.quote(state,'resguardo-18',owner).affordable,true);
    for(const other of classes)assert.throws(()=>atlas.allocate(state,'raiz-'+other,owner));
  }
});
test('recibos finitos no se duplican ni se inventan al importar o sincronizar',()=>{
  const a={...authority,cls:'monje',earned:['nivel/1']}, b={...a,earned:['nivel/1','campaña/1']};
  const s=atlas.empty('monje',a), next=atlas.syncPoints(s,b);
  assert.equal(atlas.balance(atlas.syncPoints(next,b),b).remaining,2);
  assert.throws(()=>atlas.deserialize(JSON.stringify(next),a));
  for(const invalid of [[...earned,'endgame/21'],['nivel/1','nivel/1'],['nivel/0'],['paragon/1'],[Infinity]])
    assert.throws(()=>atlas.empty('monje',{...a,earned:invalid}));
});
test('ruta ponderada reproducible; compra y reembolso atómicos y con saldo',async()=>{
  const def=pilotDefinition();def.nodes.find(n=>n.id==='hierro-2').cost=10;
  def.edges.push(['hierro-1','hierro-4']);
  const a=await createAtlas(def), s=a.empty('guerrero',{...authority,earned:[]});
  const q=a.quote(s,'hierro-3',{...authority,earned:[]});
  assert.deepEqual(q,{path:['hierro-1','hierro-4','hierro-3'],cost:3,affordable:false});
  assert.throws(()=>a.allocate(s,'hierro-1',{...authority,earned:[]}));
  assert.throws(()=>atlas.allocate(empty(),'hierro-2',authority));
  const state=buy(empty(),'hierro-3');
  assert.throws(()=>atlas.refund(state,'hierro-1',authority));
  assert.throws(()=>atlas.allocate(state,'hierro-1',authority));
  assert.equal(atlas.balance(atlas.refund(state,'hierro-3',authority),authority).spent,2);
  assert.equal(atlas.balance(state,authority).spent,3);
});
test('límite de claves, maestría elegible y referencia de joya única',()=>{
  let s=buy(empty(),'hierro-11');
  assert.throws(()=>atlas.mastery(s,'hierro-11','precisión',authority));
  s=buy(s,'hierro-8');
  s=atlas.mastery(s,'hierro-11','precisión',authority);
  s=atlas.mastery(s,'hierro-11','continuidad',authority);
  assert.equal(s.masteries.length,1);
  assert.throws(()=>atlas.refund(s,'hierro-8',authority));
  s=buy(buy(s,'hierro-10'),'resguardo-10');
  assert.throws(()=>atlas.socket(s,'hierro-10','inventada',authority));
  s=atlas.socket(s,'hierro-10','joya-A',authority);
  assert.throws(()=>atlas.socket(s,'resguardo-10','joya-A',authority));
  for(const goal of ['hierro-12','resguardo-12','vitalidad-12'])s=buy(s,goal);
  s=buy(s,'egida-11');
  assert.throws(()=>atlas.allocate(s,'egida-12',authority));
  assert.throws(()=>atlas.quote(s,'egida-12',authority));
});
test('planes y reset conservan recibos y liberan referencias',()=>{
  const s=atlas.socket(buy(empty(),'hierro-10'),'hierro-10','joya-A',authority);
  const p=atlas.plan(s,['egida-12'],authority);
  assert.deepEqual(atlas.balance(s,authority),atlas.balance(p,authority));
  assert.deepEqual(s.plan,[]);
  const reset=atlas.reset(p,authority);
  assert.deepEqual(reset.plan,['egida-12']);
  assert.deepEqual(reset.jewels,[]);
  assert.equal(atlas.balance(reset,authority).remaining,120);
  assert.deepEqual(authority.jewels,['joya-A','joya-B']);
});
test('versión, huella y revisión, orden de datos y roundtrip',async()=>{
  const def=pilotDefinition();def.nodes.reverse();def.edges.reverse().forEach(e=>e.reverse());
  const other=await createAtlas(def);
  const s=buy(empty(),'vitalidad-3'), raw=atlas.serialize(s,authority);
  assert.equal(other.serialize(other.deserialize(raw,authority,s.revision),authority),raw);
  assert.deepEqual(other.quote(s,'resguardo-2',authority),atlas.quote(s,'resguardo-2',authority));
  assert.throws(()=>other.deserialize(raw,authority,0));
  for(const change of [{hash:'x'},{version:1},{revision:-1},{revision:2**53},{allocated:['x']},{cls:'otra'}])
    assert.throws(()=>atlas.deserialize(JSON.stringify({...s,...change}),authority));
  def.nodes.find(n=>n.cost===1).cost=2;
  const changed=await createAtlas(def);
  assert.throws(()=>changed.deserialize(raw,authority));
});
test('integridad de estructura, topología y límites numéricos',async()=>{
  for(const damage of [d=>d.edges.push(['?','hierro-1']),d=>d.edges.push(['hierro-1','hierro-1']),
    d=>d.edges.push([...d.edges[0]].reverse()),d=>d.nodes.push({...d.nodes[0]}),
    d=>d.edges=d.edges.filter(e=>!e.includes('raiz-monje')),d=>d.nodes[0].cost=NaN,
    d=>d.nodes[0].cost=Infinity,d=>d.nodes[0].cost=2**53]){
    const def=pilotDefinition();damage(def);await assert.rejects(createAtlas(def));
  }
});
test('estrés topológico de 1.680 asignables en 28 regiones con presupuesto real',async()=>{
  const nodes=[], edges=[];
  for(let i=0;i<1680;i++){
    nodes.push({id:'n'+i,region:1+Math.floor(i/60),cost:1,kind:'menor',label:'Ensayo '+i,discipline:'Sintética'});
    if(i)edges.push(['n'+(i-1),'n'+i]);
  }
  for(const [i,root] of classes.entries()){
    nodes.push({id:root,region:1+4*i,cost:0,kind:'raíz',root,label:root,discipline:'Sintética'});
    edges.push([root,'n'+(240*i)]);
  }
  const a=await createAtlas({id:'estrés',nodes,edges});
  let s=a.empty('guerrero',authority);
  const q=a.quote(s,'n1679',authority);
  assert.equal(q.cost,1680);assert.equal(q.affordable,false);
  for(const id of q.path.slice(0,120))s=a.allocate(s,id,authority);
  assert.throws(()=>a.allocate(s,'n120',authority));
  s=a.deserialize(a.serialize(s,authority),authority);
  assert.throws(()=>a.refund(s,'n59',authority));
  for(const id of q.path.slice(0,120).reverse())s=a.refund(s,id,authority);
  assert.deepEqual(a.balance(s,authority),{spent:0,remaining:120});
});
test('una ruta alternativa permite retirar un puente anterior',()=>{
  let s=buy(empty(),'hierro-7');
  for(const goal of ['hierro-4','hierro-5','hierro-6'])s=buy(s,goal);
  const next=atlas.refund(s,'hierro-5',authority);
  assert.ok(next.allocated.includes('hierro-6'));
  assert.ok(!next.allocated.includes('hierro-5'));
});
test('una raíz ajena no puede ser atajo ni único paso a una región',async()=>{
  const def=pilotDefinition();
  def.edges.push(['raiz-monje','hierro-1']);
  const a=await createAtlas(def),s=a.empty('guerrero',authority);
  assert.ok(a.quote(s,'cadencia-1',authority).cost>2);
  def.nodes.push({...def.nodes[0],id:'isla'});
  def.edges.push(['raiz-monje','isla']);
  await assert.rejects(createAtlas(def));
});

test('una maestría exige exactamente dos notables distintos de su región',async()=>{
  for(const requirements of [undefined,null,[],['hierro-7'],['hierro-7','hierro-8','hierro-1'],
    ['hierro-7','hierro-7'],['hierro-7','hierro-1'],['hierro-7','rastreo-7'],
    ['hierro-7','hierro-11'],['hierro-7','hierro-10'],['hierro-7','raiz-guerrero'],['hierro-7','ausente']]){
    const def=pilotDefinition();
    def.nodes.find(n=>n.kind==='maestría').requirements=requirements;
    await assert.rejects(createAtlas(def),RangeError);
  }
  const def=pilotDefinition();
  def.nodes[0].requirements=['hierro-7','hierro-8'];
  await assert.rejects(createAtlas(def),RangeError);
});
test('identidad y clase externas obligatorias en creación, importación y comandos',()=>{
  const s=empty(), raw=atlas.serialize(s,authority);
  for(const a of [{...authority,characterId:'otro'},{...authority,cls:'monje'},
    {...authority,cls:undefined},{...authority,characterId:undefined}]){
    assert.throws(()=>atlas.deserialize(raw,a));
    assert.throws(()=>atlas.quote(s,'hierro-1',a));
    assert.throws(()=>atlas.reset(s,a));
    assert.throws(()=>atlas.serialize(s,a));
  }
  for(const changed of [{characterId:'otro'},{cls:'monje'},{characterId:undefined},{version:2}]){
    assert.throws(()=>atlas.deserialize(JSON.stringify({...s,...changed}),authority));
  }
  assert.throws(()=>atlas.empty('monje',authority));
  assert.throws(()=>atlas.empty('guerrero',{...authority,characterId:'  '}));
  assert.deepEqual(atlas.deserialize(raw,authority),s);
});
test('API de topología completa, estable y profundamente inmutable',async()=>{
  const def=pilotDefinition(), a=await createAtlas(def);
  const b=await createAtlas({...def,nodes:def.nodes.slice().reverse(),edges:def.edges.map(([x,y])=>[y,x]).reverse()});
  const ids=new Set(a.nodes.map(n=>n.id));
  const expected=def.edges.map(edge=>[...edge].sort().join(':')).sort();
  assert.deepEqual(a.edges.map(edge=>edge.join(':')).sort(),expected);
  assert.deepEqual(a.regions.flatMap(r=>r.nodeIds).sort(),[...ids].sort());
  for(const r of a.regions)for(const key of r.nodeIds)assert.equal(a.nodes.find(n=>n.id===key).region,r.id);
  for(const cls of classes)assert.equal(a.nodes.find(n=>n.id===a.roots[cls]).root,cls);
  for(const name of ['nodes','edges','regions','roots'])assert.deepEqual(a[name],b[name]);
  for(const obj of [a,a.nodes,a.nodes[0],a.nodes[0].options,a.nodes[0].requirements,a.edges,a.edges[0],
    a.regions,a.regions[0],a.regions[0].nodeIds,a.roots])assert.ok(Object.isFrozen(obj));
  def.edges[0][0]='otro';def.nodes[0].label='alterada';
  assert.deepEqual(a.edges,b.edges);assert.deepEqual(a.nodes,b.nodes);
});

test('840 rutas del piloto coinciden con un oráculo independiente de relajación de aristas',()=>{
  const nodes=new Map(atlas.nodes.map(n=>[n.id,n]));
  for(const cls of classes){
    const a={...authority,cls}, state=atlas.empty(cls,a);
    const costs=Array.from({length:4},()=>new Map());
    costs[0].set(atlas.roots[cls],0);
    let changed;
    do{
      changed=false;
      for(const [x,y] of atlas.edges)for(const [from,to] of [[x,y],[y,x]]){
        const n=nodes.get(to);
        if(n.root)continue;
        for(let k=0;k<=3;k++){
          const total=k+Number(n.kind==='clave');
          const cost=(costs[k].get(from)??Infinity)+n.cost;
          if(total<=3 && cost<(costs[total].get(to)??Infinity)){
            costs[total].set(to,cost);changed=true;
          }
        }
      }
    }while(changed);
    for(const n of nodes.values()){
      if(n.root)continue;
      const route=atlas.quote(state,n.id,a);
      assert.equal(route.cost,Math.min(...costs.map(row=>row.get(n.id)??Infinity)));
      let allocated=state;
      for(const id of route.path)allocated=atlas.allocate(allocated,id,a);
      assert.equal(route.path.at(-1),n.id);
      assert.equal(atlas.balance(allocated,a).spent,route.cost);
    }
  }
});

test('la búsqueda conserva caminos alternativos con distinto consumo de claves',async()=>{
  const {cheapestRoute}=await import('../../js/passives-v2/graph.mjs');
  const nodes=new Map(Object.entries({r:{root:'guerrero'},a:{cost:1,kind:'clave'},
    b:{cost:4},c:{cost:1},t:{cost:2,kind:'clave'}}));
  const adj=new Map(Object.entries({r:['a','b'],a:['c','r'],b:['c','r'],c:['a','b','t'],t:['c']}));
  assert.deepEqual(cheapestRoute('r','t',new Set(),nodes,adj,1),{cost:7,path:['b','c','t']});
  assert.deepEqual(cheapestRoute('r','t',new Set(),nodes,adj,2),{cost:4,path:['a','c','t']});
  assert.throws(()=>cheapestRoute('r','t',new Set(),nodes,adj,0));
});
