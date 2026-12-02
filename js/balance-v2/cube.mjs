import { bases, generateLoot, lootContext, verifyLoot } from './loot.mjs';
import { socketedItem, workshop } from './gems.mjs';
import { materials, verifyEconomy, evaluateEconomicCharacter } from './economy.mjs';
import { uniques, uniqueFor, scenario, gemConditions } from './powers.mjs';
import { setSlots, setFor, findSetPiece, resolveGearPowers } from './sets.mjs';

export const cubeVersion = '2.0-007G3.1';
export const cubeFamilies = Object.freeze(['weapon','armor','jewelry']);
export const cubeRoll = .70;
export const cubeFamily = slot => slot==='arma'?'weapon':['casco','pecho','guantes','botas'].includes(slot)?'armor':['anillo','amuleto'].includes(slot)?'jewelry':null;
const byId=new Map(uniques.map(u=>[u.id,u]));
const check=(ok,msg)=>{if(!ok)throw new RangeError(msg);};
const id=(v,max=512)=>{check(typeof v==='string'&&v.trim()&&v.length<=max,'ID de Cubo inválido');return v;};
const distinct=values=>check(new Set(values).size===values.length,'ID de Cubo duplicado');
const freeze=v=>{if(v&&typeof v==='object'&&!Object.isFrozen(v)){Object.values(v).forEach(freeze);Object.freeze(v);}return v;};
const keys=(o,fields)=>o&&typeof o==='object'&&!Array.isArray(o)&&Object.keys(o).length===fields.length&&fields.every(k=>Object.hasOwn(o,k));
const compatible=(u,cls)=>!u.cls||u.cls===cls;
const baseCompatible=(o,cls)=>bases.find(b=>b.id===o.baseId).classes.includes(cls);
export function createCube(){
  return freeze({version:cubeVersion,extracted:[],consumed:[],assigned:Object.fromEntries(cubeFamilies.map(f=>[f,null]))});
}
// La evidencia es el original 007D, no valores de poder ni roll suministrados por la interfaz.
// Validación estructural reproducible; todavía no es prueba de autoridad de una transacción.
export function verifyCube(input,shop,economy){
  check(keys(input,['version','extracted','consumed','assigned'])&&input.version===cubeVersion&&Array.isArray(input.extracted)&&Array.isArray(input.consumed)&&keys(input.assigned,cubeFamilies),'Cubo inválido');
  const consumed=input.consumed.map(v=>id(v));distinct(consumed);
  const extracted=input.extracted.map(entry=>{
    check(keys(entry,['original','receipt']),'Prueba de extracción inválida');
    const original=verifyLoot(entry.original),p=uniqueFor(original),receipt=id(entry.receipt,100);
    check(p&&original.origin.playerLevel===70&&original.origin.encounterLevel===70&&original.origin.difficultyIndex>=3&&consumed.includes(original.id),'Extracción incoherente');
    if(economy)check(economy.receipts.includes(receipt),'Recibo de extracción ausente');
    return {original,receipt};
  });
  distinct(extracted.map(x=>uniqueFor(x.original).id));distinct(extracted.map(x=>x.original.id));distinct(extracted.map(x=>x.receipt));
  const assigned=Object.fromEntries(cubeFamilies.map(f=>{
    const powerId=input.assigned[f];
    check(powerId===null||extracted.some(e=>{const p=uniqueFor(e.original);return p.id===powerId&&cubeFamily(p.slot)===f;}),'Asignación de Cubo inválida');
    return [f,powerId];
  }));
  if(shop)check(shop.items.every(i=>!consumed.includes(i.original.id)),'Pieza consumida reaparecida');
  return freeze({version:cubeVersion,extracted,consumed,assigned});
}
export function cubeCatalog(input){
  const cube=verifyCube(input), unlocked=new Set(cube.extracted.map(e=>uniqueFor(e.original).id));
  return freeze(uniques.map(u=>({...u,family:cubeFamily(u.slot),unlocked:unlocked.has(u.id),value:u.max*cubeRoll,roll:cubeRoll})));
}
const endgame=c=>check(c.playerLevel===70&&c.encounterLevel===70&&c.difficultyIndex>=3,'Cubo: nivel 70 y Maestro o superior');
const costs=freeze({
  extract:{gold:6000,essence:5,shards:3},
  ascend:{gold:12000,metal:12,essence:8,shards:4},
  transmute:{gold:10000,metal:6,essence:8,shards:4},
  distill:{gold:2000,metal:12,essence:4},
});
export const cubeRecipes=Object.freeze(Object.keys(costs));
function prepare(input,command){
  const shop=workshop(input.shop),economy=verifyEconomy(input.economy,shop),cube=verifyCube(input.cube,shop,economy),context=lootContext(input.context);
  const equipped=input.equipped??[],capacity=input.capacity??120;
  check(Array.isArray(equipped)&&equipped.every(i=>shop.items.some(x=>x.original.id===i)),'Equipo de Cubo inválido');distinct(equipped);
  check(Number.isSafeInteger(capacity)&&capacity>=1&&capacity<=10000&&shop.items.length<=capacity,'Capacidad inválida');
  const item=shop.items.find(i=>i.original.id===command.itemId);
  let cost={},gain={},power=null,set=null;
  if(command.type!=='clear')endgame(context);
  if(['extract','ascend','transmute'].includes(command.type)){
    check(item,'Pieza inexistente');check(!equipped.includes(command.itemId),'Desequipá primero');check(item.sockets.every(g=>g===null),'Retirá las gemas primero');
    const o=item.original;
    check(o.origin.playerLevel===70&&o.origin.encounterLevel===70&&o.origin.difficultyIndex>=3&&baseCompatible(o,context.cls),'Pieza no elegible para el Cubo');
    if(command.type==='extract'){
      power=uniqueFor(o);check(power&&compatible(power,context.cls),'Único incompatible o inexistente');
      check(!cube.extracted.some(x=>uniqueFor(x.original).id===power.id),'Poder ya desbloqueado');
    }else if(command.type==='ascend')check(o.rarity==='épico','Se requiere una pieza épica');
    else {
      set=setFor(o);check(set&&compatible(set,context.cls),'Set incompatible o inexistente');
      check(setSlots.includes(command.slot)&&command.slot!==o.slot,'Elegí otra ranura del mismo set');
    }
    cost=costs[command.type];
  }else if(command.type==='distill'){
    cost=costs.distill;gain={shards:2};
  }else if(command.type==='assign'||command.type==='clear'){
    check(cubeFamilies.includes(command.family),'Familia de Cubo inválida');
    if(command.type==='assign'){
      const powerId=command.powerId;power=byId.get(powerId);
      check(power&&compatible(power,context.cls)&&cubeFamily(power.slot)===command.family&&cube.extracted.some(e=>uniqueFor(e.original).id===powerId),'Poder bloqueado o incompatible');
      check(cube.assigned[command.family]!==powerId,'Poder ya asignado');
    }else check(cube.assigned[command.family]!==null,'Familia vacía');
  }else check(false,'Receta de Cubo desconocida');
  const affordable=Object.entries(cost).every(([k,v])=>(materials.includes(k)?economy.stock[k]:shop.wallet[k])>=v);
  return {shop,economy,cube,context,item,cost,gain,power,set,affordable};
}
export function cubeQuote(input,command){
  const {cost,gain,affordable}=prepare(input,command);
  return freeze({cost:{...cost},gain:{...gain},affordable});
}
// Todas las operaciones comparten recibos con 007F; se devuelven juntas economía, taller y Cubo.
export function cubeTransact(input,command){
  id(command.id,100);
  const p=prepare(input,command);
  check(!p.economy.receipts.includes(command.id)&&!p.shop.receipts.includes(command.id),'Transacción repetida');
  check(p.affordable,'Recursos insuficientes');
  const shop=structuredClone(p.shop),economy=structuredClone(p.economy),cube=structuredClone(p.cube);
  for(const [k,v] of Object.entries(p.cost))(materials.includes(k)?economy.stock:shop.wallet)[k]-=v;
  for(const [k,v] of Object.entries(p.gain)){
    const stock=materials.includes(k)?economy.stock:shop.wallet;
    check(Number.isSafeInteger(stock[k]+v),'Saldo fuera de dominio');stock[k]+=v;
  }
  let output=null;
  if(['extract','ascend','transmute'].includes(command.type)){
    const o=p.item.original;
    if(command.type==='extract')cube.extracted.push({original:o,receipt:command.id});
    else {
      check(Number.isSafeInteger(command.seed)&&command.seed>=0&&command.seed<=0xffffffff,'Semilla inválida');
      const context=lootContext({...p.context,source:'alijo',rewardId:'cube/'+command.id});
      if(command.type==='transmute')output=findSetPiece(context,command.seed,0,p.set.setId,command.slot).item;
      else {
        for(let n=0;n<8192;n++){
          const candidate=generateLoot(context,command.seed,n);
          if(candidate.slot===o.slot&&['legendario','mítico'].includes(candidate.rarity)&&baseCompatible(candidate,context.cls)){output=candidate;break;}
        }
        check(output,'Sin resultado en 8192 tiradas');
      }
      check(output.id!==o.id&&!cube.consumed.includes(output.id)&&!shop.items.some(i=>i.original.id===output.id),'Identidad de salida repetida');
    }
    cube.consumed.push(o.id);
    shop.items=shop.items.filter(i=>i.original.id!==o.id);
    economy.history=economy.history.filter(h=>h.itemId!==o.id);
    if(output)shop.items.push(socketedItem(output));
  }else if(command.type==='assign')cube.assigned[command.family]=command.powerId;
  else if(command.type==='clear')cube.assigned[command.family]=null;
  economy.receipts.push(command.id);
  const nextShop=workshop(shop),nextEconomy=verifyEconomy(economy,nextShop);
  return freeze({shop:nextShop,economy:nextEconomy,cube:verifyCube(cube,nextShop,nextEconomy),cost:p.cost,gain:p.gain,output});
}

export function resolveCubePowers(character,input,conditions={}){
  const ctx=scenario(conditions),cube=verifyCube(input),gear=resolveGearPowers(character,ctx),catalog=cubeCatalog(cube);
  const equipped=(character.equipment??[]).map(i=>i.original);
  check(equipped.every(o=>!cube.consumed.includes(o.id)),'Pieza consumida equipada');
  const worn=new Set(equipped.map(o=>uniqueFor(o)?.id).filter(Boolean));
  let spent=gear.spent;
  const effects=[],modifiers=[...gear.modifiers];
  for(const family of cubeFamilies){
    const p=catalog.find(u=>u.id===cube.assigned[family]);
    if(!p)continue;
    let status='active';
    if(character.level!==70)status='level';
    else if(!compatible(p,character.cls))status='class';
    else if(worn.has(p.id))status='duplicate';
    else if(spent+p.cost>gear.budget)status='budget';
    else {spent+=p.cost;if(p.condition&&!ctx[p.condition])status='condition';}
    effects.push(freeze({...p,status}));
    if(status==='active')modifiers.push(freeze({id:'cubo/'+p.id,stat:p.stat,value:p.value,category:'cubo',source:p.id}));
  }
  return freeze({gear,effects,modifiers,spent,budget:gear.budget,cubeSpent:spent-gear.spent});
}
export function evaluateCubeCharacter(character,economy,cube,conditions={}){
  const ctx=scenario(conditions);
  check([...(character.passives??[]),...(character.modifiers??[])].every(m=>!['poder','set','cubo'].includes(m.category)&&!['poder/','set/','cubo/'].some(prefix=>m.id?.startsWith(prefix))),'Poder, set y Cubo se derivan del catálogo');
  verifyCube(cube,undefined,economy);
  const resolved=resolveCubePowers(character,cube,ctx),gear=resolved.gear;
  const gemCtx=Object.fromEntries(gemConditions.map(k=>[k,ctx[k]]));
  const result=evaluateEconomicCharacter({...character,modifiers:[...(character.modifiers??[]),...resolved.modifiers]},economy,gemCtx);
  return {...result,powers:gear.powers,sets:gear.sets,cubeEffects:resolved.effects,gearBudget:freeze({spent:resolved.spent,budget:resolved.budget,setSpent:gear.setSpent,uniqueSpent:gear.powers.spent,cubeSpent:resolved.cubeSpent})};
}
