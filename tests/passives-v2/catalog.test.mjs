import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {classes,createAtlas} from '../../js/passives-v2/atlas.mjs';
import {pilotAtlas} from '../../js/passives-v2/pilot.mjs';
import {classCatalog,classCatalogDefinition,describeEffect,validateClassCatalog} from '../../js/passives-v2/catalog.mjs';
import {disciplines} from '../../js/passives-v2/disciplines.mjs';
import {limits} from '../../js/passives-v2/progression.mjs';
import {indexAtlas,matches,statuses,stressAtlas} from '../../atlas-lab/model.mjs';
import {layout} from '../../atlas-lab/map.mjs';

const {atlas,metadata,regions,semanticHash}=await classCatalog(), index=indexAtlas(atlas,metadata,regions);
const authority=cls=>({cls,characterId:'atlas-lab/'+cls,earned:Object.entries(limits).flatMap(([k,v])=>Array.from({length:v},(_,i)=>k+'/'+(i+1))),jewels:['ambar','onice']});
const key=(d,b,slot)=>'disc-'+d.id+'-'+d.branches[b].id+'-'+slot;
const allocateRoute=(s,id,a)=>atlas.quote(s,id,a).path.reduce((state,node)=>atlas.allocate(state,node,a),s);

test('PAS-03A: 7 disciplinas de 60, seis ramas de diez, tipos exactos y raíces gratuitas',()=>{
  assert.equal(atlas.nodes.length,427);assert.equal(atlas.edges.length,532);
  assert.deepEqual(atlas.regions.map(r=>r.id),[1,4,7,10,13,16,19]);
  const counts={menor:252,notable:84,especialización:42,engarce:21,maestría:14,clave:7,raíz:7};
  for(const [kind,n] of Object.entries(counts))assert.equal(atlas.nodes.filter(x=>x.kind===kind).length,n);
  for(const d of disciplines){
    assert.equal(d.branches.length,6);
    for(let b=0;b<6;b++)for(let slot=1;slot<=10;slot++)assert.ok(index.nodes.has(key(d,b,slot)));
  }
  assert.match(semanticHash,/^[a-f0-9]{64}$/);
  assert.ok(Object.isFrozen(metadata)&&Object.isFrozen(metadata[key(disciplines[0],0,9)].effect.window));
  assert.ok(Object.isFrozen(disciplines[0].branches[0].stats));
});

test('las intenciones son legibles, no se repiten dentro de un territorio y los contextos exclusivos no cambian la ruta',()=>{
  for(const region of regions){
    const seen=new Set();
    for(const n of atlas.nodes.filter(n=>n.region===region.id&&!n.root)){
      const effect=metadata[n.id].effect;
      assert.ok(describeEffect(effect).length>20,n.id);
      if(n.kind==='engarce')continue;
      const signature=JSON.stringify(effect);
      assert.ok(!seen.has(signature),n.id);
      seen.add(signature);
    }
  }
  const n=key(disciplines[5],0,1),e=metadata[n].effect;
  assert.deepEqual(e.compatibility,['nigromante']);
  const a=authority('guerrero'),s=atlas.empty(a.cls,a);
  assert.ok(atlas.quote(s,n,a).affordable);
  assert.ok(allocateRoute(s,n,a).allocated.includes(n));
});

test('validador rechaza efectos duplicados, contextos sin compatibilidad y ventanas inseguras',()=>{
  const d=disciplines[0],n=disciplines[5];
  const invalid=mutate=>{const copy=structuredClone(classCatalogDefinition());mutate(copy);assert.throws(()=>validateClassCatalog(copy),RangeError);};
  invalid(c=>{c.metadata[key(d,0,2)].effect=c.metadata[key(d,0,1)].effect;});
  invalid(c=>{c.metadata[key(n,0,1)].effect.compatibility=[...classes];});
  invalid(c=>{c.metadata[key(d,0,9)].effect.window.canTrigger=true;});
  invalid(c=>{c.metadata[key(d,0,9)].effect.window.cooldownMs=1;});
  invalid(c=>{c.metadata[key(d,0,9)].effect.window.maxStacks=2;});
  invalid(c=>{c.metadata[key(d,5,10)].effect.mods[1].direction=1;});
  invalid(c=>{c.metadata[key(d,5,10)].effect.penaltyContext='flanco';});
  invalid(c=>{c.metadata[key(d,3,10)].effect.options[1].effect=c.metadata[key(d,3,10)].effect.options[0].effect;});
  invalid(c=>{c.metadata[key(d,0,1)].effect.mods[0].stat='inventado';});
  invalid(c=>{c.metadata[key(d,0,1)].effect.mods[0].grade='keystone';});
  invalid(c=>{c.nodes.pop();});
});

test('2.940 rutas: coste cotejado contra relajación de aristas independiente para siete clases',()=>{
  for(const cls of classes){
    const a=authority(cls),s=atlas.empty(cls,a),root=atlas.roots[cls],distance=new Map([[root,0]]);
    // Relajación de Bellman-Ford sobre todo el grafo; otras raíces excluidas.
    // Las claves son hojas: ningún destino requiere más de una clave.
    for(let round=0;round<atlas.nodes.length;round++){
      let changed=false;
      for(const edge of atlas.edges)for(const [from,to] of [edge,[edge[1],edge[0]]]){
        if(index.nodes.get(to).root||!distance.has(from))continue;
        const cost=distance.get(from)+index.nodes.get(to).cost;
        if(cost<(distance.get(to)??Infinity)){distance.set(to,cost);changed=true;}
      }
      if(!changed)break;
    }
    for(const n of atlas.nodes.filter(n=>!n.root)){
      const q=atlas.quote(s,n.id,a);
      assert.equal(q.cost,distance.get(n.id),cls+'/'+n.id);
      assert.ok(q.affordable);
      assert.equal(q.path.at(-1),n.id);
      assert.equal(new Set(q.path).size,q.path.length);
      assert.equal(q.path.reduce((sum,id)=>sum+index.nodes.get(id).cost,0),q.cost);
      let last=root;
      for(const id of q.path){assert.ok(index.adjacent.get(last).includes(id));last=id;}
    }
  }
});

test('las siete regiones tienen dos rutas de salida, no dependen de terminales ni raíces ajenas',async()=>{
  const d=classCatalogDefinition();
  const terminal=new Set(d.nodes.filter(n=>['clave','engarce','maestría'].includes(n.kind)).map(n=>n.id));
  for(const id of terminal)assert.equal(index.adjacent.get(id).length,1,id);
  for(const r of regions){
    const borders=atlas.edges.filter(([a,b])=>(index.nodes.get(a).region===r.id)!==(index.nodes.get(b).region===r.id));
    assert.equal(borders.length,4);
  }
  // Retirar cada frontera individual no desconecta el catálogo.
  for(const [a,b] of atlas.edges.filter(([a,b])=>index.nodes.get(a).region!==index.nodes.get(b).region)){
    await createAtlas({...d,edges:d.edges.filter(([x,y])=>!((x===a&&y===b)||(x===b&&y===a)))});
  }
});

test('21 configuraciones candidatas, decisiones explícitas, engarce, maestría y presupuesto',()=>{
  for(const d of disciplines){
    const a=authority(d.owner),empty=atlas.empty(a.cls,a);
    // Tres rutas distintas por clase, no son builds de DPS calibradas.
    for(const branch of [0,3,5]){
      const goal=key(d,branch,10),target=key(d,branch,9);
      let s=atlas.plan(empty,[goal],a);
      assert.equal(atlas.balance(s,a).spent,0);
      s=allocateRoute(s,target,a);s=allocateRoute(s,goal,a);
      if(branch===0){
        s=atlas.socket(s,goal,'ambar',a);
        assert.deepEqual(s.jewels,[[goal,'ambar']]);
        s=atlas.refund(s,goal,a);assert.equal(s.jewels.length,0);
      }else if(branch===3){
        s=allocateRoute(s,key(d,branch,7),a);s=allocateRoute(s,key(d,branch,8),a);
        s=atlas.mastery(s,goal,'intencion',a);
        assert.throws(()=>atlas.refund(s,key(d,branch,7),a));
      }else assert.equal(index.nodes.get(goal).cost,2);
      assert.ok(atlas.balance(s,a).spent<=120);
      assert.deepEqual(atlas.deserialize(atlas.serialize(s,a),a),s);
      const reset=atlas.reset(s,a);assert.equal(atlas.balance(reset,a).spent,0);assert.deepEqual(reset.plan,[goal]);
    }
  }
});

test('límite de tres claves, identidad del catálogo y recibos no se pueden saltar',async()=>{
  const a=authority('guerrero'),initial=atlas.empty(a.cls,a);
  let s=initial;
  for(const d of disciplines.slice(0,3))s=allocateRoute(s,key(d,5,10),a);
  assert.throws(()=>atlas.quote(s,key(disciplines[3],5,10),a));
  const raw=atlas.serialize(s,a);
  assert.throws(()=>atlas.deserialize(raw,{...a,characterId:'otro'}));
  assert.throws(()=>atlas.deserialize(raw,{...a,earned:[]}));
  assert.throws(()=>(atlas.deserialize(JSON.stringify({...s,atlas:'atlas-disciplinas-03a/alterado'}),a)));
  for(const other of [await pilotAtlas(),await stressAtlas()]){
    assert.throws(()=>other.deserialize(raw,a));
    assert.throws(()=>atlas.deserialize(other.serialize(other.empty(a.cls,a),a),a));
  }
  assert.equal((await classCatalog()).semanticHash,semanticHash);
});

test('el visor filtra disciplinas, tipos y texto de efectos; layout y modo separados',()=>{
  const a=authority('guerrero'),s=atlas.empty(a.cls,a),view=statuses(atlas,index,s,a);
  assert.equal(atlas.nodes.filter(n=>matches(n,{owner:'monje',kind:'menor'},index,view)).length,36);
  assert.equal(atlas.nodes.filter(n=>matches(n,{owner:'compartida'},index,view)).length,0);
  assert.ok(matches(index.nodes.get(key(disciplines[5],0,1)),{q:'vida de invocacion',owner:'nigromante'},index,view));
  assert.ok(matches(index.nodes.get(key(disciplines[1],0,9)),{q:'critico directo confirmado'},index,view));
  const map=layout(atlas,index);
  assert.equal(map.points.size,427);
  assert.equal(new Set([...map.points.values()].map(p=>p.x+','+p.y)).size,427);
  for(const d of disciplines){
    const root=map.points.get(atlas.roots[d.owner]),angles=new Set();
    for(let branch=0;branch<6;branch++){
      const points=Array.from({length:10},(_,i)=>map.points.get(key(d,branch,i+1)));
      const angle=p=>Math.atan2(p.y-root.y,p.x-root.x);
      const direction=angle(points[0]);
      assert.ok(points.every(p=>Math.abs(Math.sin(angle(p)-direction))<1e-8));
      angles.add(Math.round(direction*100));
      assert.equal(new Set(points.map(p=>Math.round(Math.hypot(p.x-root.x,p.y-root.y)))).size,10);
    }
    assert.equal(angles.size,6);
  }
  const html=readFileSync(new URL('../../atlas-lab/index.html',import.meta.url),'utf8');
  for(const part of ['value="classes"','value="pilot"','value="stress"','id="effect"','id="compatibility"'])assert.ok(html.includes(part));
});
