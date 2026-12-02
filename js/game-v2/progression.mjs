// ARPG-007I1: autoridad local experimental. No importa ni convierte objetos del motor clásico.
import { mainAttribute } from '../balance-v2/character.mjs';
import { slots } from '../balance-v2/equipment.mjs';
import { bases, lootContext, generateLoot } from '../balance-v2/loot.mjs';
import { ordinary, legendary, gem, socketedItem, workshop, transact, socketQuote } from '../balance-v2/gems.mjs';
import { createEconomy, verifyEconomy, economyQuote, economyTransact, materialize, historyFor } from '../balance-v2/economy.mjs';
import { createCube, verifyCube, cubeQuote, cubeTransact, evaluateCubeCharacter } from '../balance-v2/cube.mjs';
import { prepareAudit, auditStats, evaluateAuditCandidate, measureStats } from '../balance-v2/audit.mjs';

export const version='2.0-007I1.1';
export const capacity=120, gemCapacity=200, claimLimit=5000, pendingLimit=100;
export const classes=Object.freeze(Object.keys(mainAttribute));
const sources=['normal','élite','minijefe','jefe','fisura','fisura-extrema'];
const check=(ok,message)=>{if(!ok)throw new RangeError(message);};
const int=(n,min,max)=>Number.isSafeInteger(n)&&n>=min&&n<=max;
const idOk=id=>typeof id==='string'&&/^live\/\d+\/(mob|rift)\/\d+$/.test(id)&&id.length<=100;
const txId=s=>'v2-tx/'+s.serial;
const equipItems=s=>s.equipped.map(id=>s.shop.items.find(i=>i.original.id===id));
const char=s=>({cls:s.cls,level:s.level,equipment:equipItems(s)});
const hash=(seed,text)=>{let n=seed^2166136261;for(const c of text)n=Math.imul(n^c.charCodeAt(0),16777619);n=Math.imul(n^(n>>>16),0x85ebca6b);n=Math.imul(n^(n>>>13),0xc2b2ae35);return (n^(n>>>16))>>>0;};
const uniform=(seed,label)=>hash(seed,label)/4294967296;
const stable=(s,changes)=>({...s,...changes,revision:s.revision+1});
export const getItem=(s,id)=>{const i=s.shop.items.find(x=>x.original.id===id);check(i,'Pieza inexistente');return i;};
export const improved=(s,id)=>materialize(getItem(s,id),historyFor(s.economy,id));

// Todo se serializa dentro de una única partida experimental. El motor clásico no lee estos campos.
export function verifyProgress(input){
  check(input?.version===version&&classes.includes(input.cls)&&int(input.seed,0,0xffffffff),'Perfil de Loot 2.0 inválido');
  for(const k of ['session','serial','revision','kills','rifts','overflow'])check(int(input[k],0,Number.MAX_SAFE_INTEGER),'Contador inválido: '+k);
  check(int(input.level,1,70)&&int(input.unlockedTorment,0,20)&&int(input.highestRift,0,100),'Progreso inválido');
  check(input.level===70||input.unlockedTorment===0&&input.highestRift===0,'Endgame prematuro');
  const shop=workshop(input.shop),economy=verifyEconomy(input.economy,shop),cube=verifyCube(input.cube,shop,economy);
  check(shop.items.length<=capacity&&shop.loose.length<=gemCapacity&&economy.claims.length<=claimLimit,'Capacidad superada');
  const claims=new Set(economy.claims),receipts=new Set(economy.receipts);
  check(economy.claims.every(id=>idOk(id)&&+id.split('/')[1]<=input.session&&receipts.has('income/'+id))&&input.kills+input.rifts===claims.size&&shop.rifts.every(id=>claims.has(id)&&id.includes('/rift/')),'Contabilidad de recompensas inválida');
  const equipped=input.equipped;
  check(Array.isArray(equipped)&&new Set(equipped).size===equipped.length&&equipped.every(id=>shop.items.some(i=>i.original.id===id)),'Equipo inválido');
  check(Array.isArray(input.pendingRifts)&&input.pendingRifts.length<=pendingLimit,'Fisuras pendientes inválidas');
  const pendingRifts=input.pendingRifts.map(p=>{
    check(idOk(p.id)&&p.id.includes('/rift/')&&claims.has(p.id)&&int(p.tier,1,input.highestRift)&&p.inTime===true&&!shop.rifts.includes(p.id),'Premio de fisura inválido');
    return {id:p.id,tier:p.tier,inTime:true};
  });
  check(new Set(pendingRifts.map(p=>p.id)).size===pendingRifts.length,'Fisura duplicada');
  const s={version,cls:input.cls,level:input.level,seed:input.seed,session:input.session,serial:input.serial,revision:input.revision,
    unlockedTorment:input.unlockedTorment,highestRift:input.highestRift,kills:input.kills,rifts:input.rifts,overflow:input.overflow,
    equipped:[...equipped],pendingRifts,shop,economy,cube};
  check(equipItems(s).filter(i=>i.original.slot==='arma').length===1,'Arma inicial ausente');
  evaluateCubeCharacter(char(s),economy,cube,{});
  return Object.freeze({...s,equipped:Object.freeze(s.equipped),pendingRifts:Object.freeze(s.pendingRifts.map(Object.freeze))});
}
export function createProgress(cls,seed){
  check(classes.includes(cls)&&int(seed,0,0xffffffff),'Clase o semilla inválida');
  const c=lootContext({encounterId:'live-starter',rewardId:'starter/'+cls,source:'normal',encounterLevel:1,playerLevel:1,cls,difficultyIndex:0});
  let weapon;
  for(let n=0;n<512;n++){const o=generateLoot(c,seed,n);if(o.slot==='arma'&&bases.find(b=>b.id===o.baseId).classes.includes(cls)){weapon=socketedItem(o);break;}}
  check(weapon,'Arma inicial no disponible');
  return verifyProgress({version,cls,level:1,seed,session:0,serial:0,revision:0,unlockedTorment:0,highestRift:0,kills:0,rifts:0,overflow:0,
    equipped:[weapon.original.id],pendingRifts:[],shop:workshop({items:[weapon],loose:[],wallet:{}}),economy:createEconomy(),cube:createCube()});
}
export function beginSession(s){return verifyProgress(stable(s,{session:s.session+1}));}
export function syncLevel(s,cls,level){
  check(cls===s.cls&&int(level,s.level,70),'Clase o nivel del motor no coincide con el perfil');
  if(level===s.level)return s;
  return verifyProgress(stable(s,{level,unlockedTorment:level===70?Math.max(1,s.unlockedTorment):0}));
}
function context(s,difficultyIndex,source,encounterId,rewardId){
  return lootContext({encounterId,rewardId,source,encounterLevel:s.level,playerLevel:s.level,cls:s.cls,difficultyIndex,
    unlockedTorment:s.unlockedTorment,highestRift:s.highestRift});
}
export function snapshotEncounter(s,difficultyIndex,kind,ordinal){
  check(s.session>0&&['mob','rift'].includes(kind)&&int(ordinal,1,0xffffffff),'Identidad de encuentro inválida');
  const id='live/'+s.session+'/'+kind+'/'+ordinal;
  const c=context(s,difficultyIndex,'normal','live-session/'+s.seed+'/'+s.session,id);
  return Object.freeze({id,kind,context:c});
}
function eventContext(s,snapshot,source){
  check(idOk(snapshot?.id)&&snapshot.id.startsWith('live/'+s.session+'/')&&snapshot.id.includes('/'+snapshot.kind+'/'),'Encuentro ajeno a la sesión');
  check(sources.includes(source)&&(snapshot.kind==='rift')===source.startsWith('fisura'),'Fuente incoherente');
  const c=lootContext({...snapshot.context,source});
  check(c.cls===s.cls&&c.encounterId==='live-session/'+s.seed+'/'+s.session&&c.rewardId===snapshot.id&&c.playerLevel===c.encounterLevel&&c.playerLevel<=s.level&&c.unlockedTorment<=s.unlockedTorment&&c.highestRift<=s.highestRift,'Contexto de encuentro inválido');
  return c;
}
const ownedLegs=shop=>new Set([...shop.loose,...shop.items.flatMap(i=>i.sockets.filter(Boolean))].filter(g=>g.kind==='legendary').map(g=>g.type));
export function receiveReward(s,snapshot,source,{tier=0,inTime=false}={}){
  const c=eventContext(s,snapshot,source);
  check(s.economy.claims.length<claimLimit,'Límite de la prueba alcanzado: conservá la partida para revisión');
  check(!s.economy.claims.includes(snapshot.id),'Recompensa ya cobrada');
  const extreme=source==='fisura-extrema';
  check(extreme?int(tier,1,100)&&inTime===true:tier===0&&inTime===false,'Resultado de fisura inválido');
  const id=snapshot.id;
  // Ingreso y botín son una única transición. Nunca entregar un segundo premio por el mismo encuentro.
  const income=economyTransact({shop:s.shop,economy:s.economy,equipped:s.equipped,context:c,capacity},
    {type:'income',id:'income/'+id,claimId:id});
  let count=source==='normal'?(uniform(s.seed,id+'/loot')<.10?1:0):source==='fisura'?4:extreme?Math.min(10,6+Math.floor(tier/5)):source==='jefe'?3:1;
  const items=Array.from({length:Math.min(count,capacity-income.shop.items.length)},(_,i)=>socketedItem(generateLoot(c,s.seed,i)));
  const loose=[...income.shop.loose],isRift=snapshot.kind==='rift';
  const roll=uniform(s.seed,id+'/gem');
  const chance=source==='normal'?.05:source==='élite'?.20:source==='minijefe'?.50:1;
  if(loose.length<gemCapacity&&roll<chance){
    const types=Object.keys(ordinary),type=types[hash(s.seed,id+'/type')%types.length];
    // Política candidata de drop de rangos altos (máx. R8; R10 se fabrica).
    const rank=Math.min(8,1+Math.floor(c.difficultyIndex*.30)+(source==='jefe'||isRift?1:0));
    loose.push(gem({id:'gem/'+id,kind:'ordinary',type,rank}));
  }
  if(extreme&&c.playerLevel===70&&c.difficultyIndex>=3&&loose.length<gemCapacity){
    const owned=ownedLegs(income.shop),available=Object.keys(legendary).filter(x=>!owned.has(x));
    if(available.length)loose.push(gem({id:'legendary/'+id,kind:'legendary',type:available[hash(s.seed,id+'/legendary')%available.length],rank:0}));
  }
  const highestRift=extreme&&c.playerLevel===70?Math.max(s.highestRift,tier):s.highestRift;
  const pendingRifts=[...s.pendingRifts];
  if(extreme&&c.playerLevel===70&&c.difficultyIndex>=3&&pendingRifts.length<pendingLimit)pendingRifts.push({id,tier,inTime:true});
  const unlock=s.level===70&&c.playerLevel===70&&c.difficultyIndex===s.unlockedTorment+3&&(source==='jefe'||isRift);
  const next=verifyProgress(stable(s,{shop:workshop({...income.shop,items:[...income.shop.items,...items],loose}),economy:income.economy,
    highestRift,unlockedTorment:unlock?Math.min(20,s.unlockedTorment+1):s.unlockedTorment,
    kills:s.kills+(isRift?0:1),rifts:s.rifts+(isRift?1:0),overflow:s.overflow+count-items.length,pendingRifts}));
  return {state:next,items,gemCount:loose.length-income.shop.loose.length,gain:income.gain,overflow:count-items.length};
}
const workContext=(s,d)=>context(s,d,'alijo','live-workshop/'+s.seed,'workshop/'+s.serial);
const input=(s,d)=>({shop:s.shop,economy:s.economy,cube:s.cube,equipped:s.equipped,context:workContext(s,d),capacity});
export function quote(s,d,cmd){
  if(['salvage','star','enchant','reforge','fabricate'].includes(cmd.type))return economyQuote(s.economy,s.shop,cmd,workContext(s,d));
  if(['extract','assign','clear','ascend','transmute','distill'].includes(cmd.type))return cubeQuote(input(s,d),cmd);
  if(cmd.type==='add')return {cost:socketQuote(getItem(s,cmd.itemId),'materials')};
  return {};
}
export function operate(s,d,cmd){
  const id=txId(s),seed=hash(s.seed,id);
  // Ninguna operación pública permite generar ingresos, seleccionar semilla o fabricar un premio.
  const {type,itemId,slot,index,stat,gemId,gemIds,family,powerId,riftId}=cmd;
  let changes={},receipt={};
  if(type==='equip'){
    const i=getItem(s,itemId);
    changes={equipped:[...s.equipped.filter(old=>getItem(s,old).original.slot!==i.original.slot),itemId]};
  }else if(type==='unequip'){
    check(s.equipped.includes(itemId),'Pieza no equipada');
    // Mantener siempre un arma, para que la vista comparativa tenga DPS positivo.
    check(getItem(s,itemId).original.slot!=='arma','Reemplazá el arma por otra compatible');
    changes={equipped:s.equipped.filter(x=>x!==itemId)};
  }else if(['salvage','star','enchant','reforge','fabricate'].includes(type)){
    const r=economyTransact(input(s,d),{type,itemId,slot,index,stat,id,seed});
    changes={shop:r.shop,economy:r.economy};receipt={cost:r.cost,gain:r.gain};
  }else if(['extract','assign','clear','ascend','transmute','distill'].includes(type)){
    const r=cubeTransact(input(s,d),{type,itemId,slot,family,powerId,id,seed});
    changes={shop:r.shop,economy:r.economy,cube:r.cube};receipt={cost:r.cost,gain:r.gain};
  }else if(['add','insert','remove','combine','riftXp'].includes(type)){
    if(type==='remove')check(s.shop.loose.length<gemCapacity,'Bolsa de gemas llena');
    let pendingRifts=s.pendingRifts,pending;
    if(type==='riftXp'){pending=pendingRifts.find(p=>p.id===riftId);check(pending,'No hay una fisura ganada pendiente');pendingRifts=pendingRifts.filter(p=>p.id!==riftId);}
    const r=transact(s.shop,{type,itemId,index,gemId,gemIds,id,method:'materials',...(pending?{riftId:pending.id,tier:pending.tier,inTime:pending.inTime}:{})});
    changes={shop:r.state,pendingRifts};receipt={cost:r.cost};
  }else check(false,'Operación no permitida');
  const state=verifyProgress(stable(s,{...changes,serial:s.serial+1}));
  return {state,...receipt};
}
export function preview(s,d){
  const c=workContext(s,d),prepared=prepareAudit(char(s),s.economy,s.cube,{});
  const control=measureStats(auditStats(prepared),s.level,c.difficultyIndex),candidate=measureStats(evaluateAuditCandidate(prepared),s.level,c.difficultyIndex);
  return {control,candidate,budget:prepared.result.gearBudget,powers:prepared.result.powers,sets:prepared.result.sets,cubeEffects:prepared.result.cubeEffects};
}
export const slotNames=slots;
