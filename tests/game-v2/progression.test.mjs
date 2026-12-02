import test from 'node:test';
import assert from 'node:assert/strict';
import { classes, createProgress, verifyProgress, beginSession, syncLevel, snapshotEncounter, receiveReward, operate, preview, capacity } from '../../js/game-v2/progression.mjs';
import { createController, saveKey, classId } from '../../js/game-v2/controller.mjs';
import { installRewardHooks } from '../../js/game-v2/hooks.mjs';
import { uniqueFor } from '../../js/balance-v2/powers.mjs';
import { setFor, setSlots } from '../../js/balance-v2/sets.mjs';
import { cubeFamily } from '../../js/balance-v2/cube.mjs';
const json=x=>JSON.parse(JSON.stringify(x));
const start=(cls='guerrero',seed=20261202)=>beginSession(createProgress(cls,seed));
function reward(s,ordinal,source='jefe',diff=0,options={}){
  return receiveReward(s,snapshotEncounter(s,diff,source.startsWith('fisura')?'rift':'mob',ordinal),source,options).state;
}
test('siete clases, arma inicial canónica, guardado reversible y monedas independientes',()=>{
  for(const cls of classes){
    const p=start(cls);assert.equal(p.shop.items.length,1);assert.equal(p.shop.wallet.gold,0);
    assert.equal(p.equipped.length,1);assert.equal(p.shop.items[0].original.slot,'arma');
    assert.deepEqual(verifyProgress(json(p)),p);assert.ok(preview(p,0).control.dps>0);
  }
  assert.equal(classId('paladin'),'paladín');assert.notEqual(saveKey(true),saveKey(false));assert.equal(saveKey(false),'arpg-fase5');
});
test('contexto congelado, sesión obligatoria, Tormento desbloqueado por jefe real y reclamo único',()=>{
  let p=start(),tag=snapshotEncounter(p,3,'mob',1);
  p=syncLevel(p,'guerrero',20);
  const r=receiveReward(p,tag,'jefe');
  assert.equal(r.items[0].original.origin.playerLevel,1);assert.equal(r.items[0].original.origin.difficultyIndex,3);
  assert.equal(r.state.kills,1);assert.throws(()=>receiveReward(r.state,tag,'jefe'),/cobrada/);
  p=syncLevel(r.state,'guerrero',70);assert.equal(p.unlockedTorment,1);assert.throws(()=>snapshotEncounter(p,5,'mob',2),/Tormento/);
  p=reward(p,2,'jefe',4);assert.equal(p.unlockedTorment,2);
  assert.throws(()=>receiveReward(beginSession(p),snapshotEncounter(p,4,'mob',3),'jefe'),/sesión/);
  assert.throws(()=>syncLevel(p,'monje',70),/Clase/);
  assert.throws(()=>verifyProgress({...json(p),kills:99}),/Contabilidad/);
});
test('inventario lleno no crea ni duplica piezas: monedas y desbordamiento explícitos',()=>{
  let p=start();
  for(let i=1;i<=41;i++)p=reward(p,i);
  assert.equal(p.shop.items.length,capacity);assert.equal(p.overflow,1+41*3-capacity);
  assert.equal(p.kills,41);assert.equal(p.shop.wallet.gold,41*216);
  assert.equal(new Set(p.shop.items.map(i=>i.original.id)).size,capacity);
});
test('herrero y joyero operan sobre recursos ganados y no ofrecen ingresos arbitrarios',()=>{
  let p=syncLevel(start(),'guerrero',70);
  for(let i=1;i<=10;i++)p=reward(p,i,'jefe',3);
  const itemId=p.equipped[0],before=p;
  p=operate(p,3,{type:'star',itemId}).state;assert.ok(p.shop.wallet.gold<before.shop.wallet.gold);
  assert.equal(p.economy.history.find(h=>h.itemId===itemId).ops[0].type,'star');
  const made=operate(p,3,{type:'fabricate',slot:'pecho',seed:0,id:'fake'}).state;
  const armor=made.shop.items.at(-1);assert.equal(armor.original.slot,'pecho');
  p=operate(made,3,{type:'equip',itemId:armor.original.id}).state;
  assert.throws(()=>operate(p,3,{type:'salvage',itemId:armor.original.id}),/Desequipá/);
  p=operate(p,3,{type:'unequip',itemId:armor.original.id}).state;
  p=operate(p,3,{type:'salvage',itemId:armor.original.id}).state;
  assert.ok(!p.shop.items.some(i=>i.original.id===armor.original.id));
  assert.throws(()=>operate(p,3,{type:'income',claimId:'unearned'}),/no permitida/);
  assert.throws(()=>operate(p,3,{type:'unequip',itemId}),/Reemplazá/);
  const g=p.shop.loose[0],weapon=p.shop.items.find(i=>i.original.id===itemId);
  if(!weapon.sockets.length)p=operate(p,3,{type:'add',itemId}).state;
  p=operate(p,3,{type:'insert',itemId,index:0,gemId:g.id}).state;
  assert.ok(!p.shop.loose.find(x=>x.id===g.id));
  p=operate(p,3,{type:'remove',itemId,index:0}).state;
  assert.ok(p.shop.loose.find(x=>x.id===g.id));
  assert.deepEqual(verifyProgress(json(p)),p);
});
test('Cubo sobre botín real de prueba: extracción destruye pieza, asigna catálogo y conserva presupuesto',()=>{
  let p=syncLevel(start('guerrero',98),'guerrero',70);
  for(let i=1;i<=30;i++)p=reward(p,i,'jefe',4);
  const u=p.shop.items.find(i=>{const x=uniqueFor(i.original);return x&&(!x.cls||x.cls===p.cls);});
  assert.ok(u,'muestra reproducible de único');const power=uniqueFor(u.original);
  p=operate(p,4,{type:'extract',itemId:u.original.id}).state;
  assert.ok(!p.shop.items.some(i=>i.original.id===u.original.id));
  p=operate(p,4,{type:'assign',family:cubeFamily(power.slot),powerId:power.id}).state;
  assert.equal(p.cube.assigned[cubeFamily(power.slot)],power.id);
  const set=p.shop.items.find(i=>setFor(i.original)),epic=p.shop.items.find(i=>i.original.rarity==='épico');
  assert.ok(set&&epic);
  p=operate(p,4,{type:'transmute',itemId:set.original.id,slot:setSlots.find(x=>x!==set.original.slot)}).state;
  p=operate(p,4,{type:'ascend',itemId:epic.original.id}).state;
  p=operate(p,4,{type:'distill'}).state;
  assert.ok(preview(p,4).budget.spent<=100);
  assert.deepEqual(verifyProgress(json(p)),p);
});
test('fisura extrema válida concede una gema y una XP reclamable, sin XP inventada ni repetida',()=>{
  let p=syncLevel(start(),'guerrero',70);
  assert.throws(()=>operate(p,3,{type:'riftXp',riftId:'live/1/rift/1',gemId:'fake'}),/pendiente/);
  const tag=snapshotEncounter(p,3,'rift',1);
  assert.throws(()=>receiveReward(p,tag,'fisura-extrema',{tier:25,inTime:false}),/inválido/);
  p=receiveReward(p,tag,'fisura-extrema',{tier:25,inTime:true}).state;
  assert.equal(p.highestRift,25);assert.equal(p.rifts,1);assert.equal(p.pendingRifts.length,1);
  const g=p.shop.loose.find(g=>g.kind==='legendary');assert.ok(g&&g.rank===0);
  p=operate(p,3,{type:'riftXp',riftId:tag.id,gemId:g.id,tier:100,inTime:true}).state;
  const after=p.shop.loose.find(x=>x.id===g.id);assert.equal(after.rank,2);assert.equal(after.xp,1);
  assert.equal(p.pendingRifts.length,0);assert.throws(()=>operate(p,3,{type:'riftXp',riftId:tag.id,gemId:g.id}),/pendiente/);
});
function harness({level=1,cls='guerrero'}={}){
  let stored,fail=false,safe=true,town=true,player={cls,level,difficultyIndex:0};
  const port={read:()=>stored,persist:s=>{if(fail)throw Error('disco');stored=json(s);},player:()=>player,safe:()=>safe,canOperate:()=>town};
  let controller=createController(port,88);controller.initialize();
  return {port,controller,player,stored:()=>stored,setFail:v=>fail=v,setSafe:v=>safe=v,setTown:v=>town=v,reload(){controller=createController(port,123);controller.initialize();return controller;}};
}
test('controlador local: persistir antes de exponer, fallos bloquean y recarga recupera estado anterior',()=>{
  const h=harness(),c=h.controller,e={};assert.ok(c.registerEnemy(e));e.dead=1;
  h.setFail(true);assert.throws(()=>c.killEnemy(e,'jefe'),/disco/);assert.equal(c.blocked(),true);
  assert.equal(h.stored().kills,0);assert.throws(()=>c.state(),/bloqueado/);
  h.setFail(false);const fresh=h.reload();assert.equal(fresh.state().kills,0);assert.equal(fresh.state().session,2);
  assert.equal(fresh.killEnemy(e,'jefe'),null);
  h.setTown(false);assert.throws(()=>fresh.command({type:'equip',itemId:fresh.state().equipped[0]}),/Refugio/);
});
test('hooks: cadena del motor, identidad congelada, bajas reales, reentrada, esbirros y rift ganador',()=>{
  const h=harness({level:70}),c=h.controller;let q={zone:true},enemies=[],zone=true,legacy=0,errors=[],rewards=[];
  const api={
    mk(){return {hp:10,dead:0};},mkT(){return {hp:10,dead:0};},
    loadZone(){return 'loaded';},kill(e){legacy++;e.dead=1;if(q&&!zone&&e.boss)q.fin=1;return 'killed';},
    riftQ(tier){q={txt:'Fisura',t:900,fin:0};zone=false;enemies=[];},end(){legacy++;return 'end';},
    enemies:()=>enemies,quest:()=>q,eligibleZone:()=>zone,activeEnemy:e=>enemies.includes(e)&&!e.dead&&e.hp<=0&&!e.own&&!e.mi,
    isRift:x=>x.txt==='Fisura',error:e=>errors.push(e),reward:r=>rewards.push(r)
  };
  installRewardHooks(api,c);
  const mob=api.mkT();enemies.push(mob);h.player.difficultyIndex=3;api.loadZone();mob.hp=0;
  assert.equal(api.kill(mob),'killed');api.kill(mob);assert.equal(legacy,2);assert.equal(c.state().kills,1);
  assert.equal(rewards[0].gain.gold,225); // dificultad de generación 0, no la nueva.
  const summon=api.mk();summon.own=mob;summon.hp=0;enemies.push(summon);api.kill(summon);assert.equal(c.state().kills,1);
  const phantom={hp:0,dead:0};api.kill(phantom);assert.equal(c.state().kills,1);
  api.riftQ(25);let g=api.mk();g.boss=1;g.hp=0;enemies.push(g);api.kill(g);api.end(false);assert.equal(c.state().rifts,0);
  api.riftQ(25);g=api.mk();g.boss=1;g.hp=0;enemies.push(g);api.kill(g);api.end(true);api.end(true);
  assert.equal(c.state().rifts,1);assert.equal(c.state().highestRift,25);
  api.riftQ(30);g=api.mk();g.boss=1;g.hp=0;enemies.push(g);api.kill(g);q.t=0;api.end(true);assert.equal(c.state().rifts,1);
  assert.equal(errors.length,0);assert.equal(rewards.length,2);
});
