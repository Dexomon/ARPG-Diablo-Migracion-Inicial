import { difficulty } from './core.mjs';
import { piece, slots } from './equipment.mjs';
import { lootContext, generateLoot, bases } from './loot.mjs';
import { workshop, socketedItem, verifySocketed, evaluateGemCharacter } from './gems.mjs';
import { compatibleAffixes, evaluateCalibrated } from './calibration.mjs';

export const economyVersion = '2.0-007F.1';
export const materials = Object.freeze(['metal','essence','shards']);
const rarities = ['común','poco común','épico','legendario','mítico'];
const fail = msg => {throw new RangeError(msg);};
const check = (ok,msg) => {if(!ok)fail(msg);};
const integer = (v,min=0,max=Number.MAX_SAFE_INTEGER) => {check(Number.isSafeInteger(v)&&v>=min&&v<=max,'Entero inválido');return v;};
const id = v => {check(typeof v==='string'&&v.trim()&&v.length<=128,'ID inválido');return v;};
const freeze = v => {if(v&&typeof v==='object'&&!Object.isFrozen(v)){Object.values(v).forEach(freeze);Object.freeze(v);}return v;};
const scale = i => 1+.03*Math.max(0,i-70);
const empty = {metal:0,essence:0,shards:0};
export function createEconomy(stock=empty){return freeze({version:economyVersion,stock:stockOf(stock),history:[],receipts:[],claims:[]});}
function stockOf(stock){check(stock&&Object.keys(stock).every(k=>materials.includes(k)),'Material desconocido');return Object.fromEntries(materials.map(k=>[k,integer(stock[k]??0)]));}
function rng(seed){let s=integer(seed,0,0xffffffff);return ()=>{s=(s+0x6d2b79f5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);t^=t+Math.imul(t^(t>>>7),t|61);return ((t^(t>>>14))>>>0)/4294967296;};}
// Reproducir modificaciones sin modificar ni sustituir el objeto 007D.
export function materialize(input,history=[]){
  const o=verifySocketed(input).original;let stars=0,locked=null;
  let rolls=o.rolls.map((r,i)=>({...r,points:o.affixes[i].points}));
  check(Array.isArray(history)&&history.length<=100,'Historial inválido o completo');
  for(const op of history){
    if(op.type==='star'){check(stars<5,'Máximo cinco estrellas');stars++;}
    else if(op.type==='enchant'){
      const n=integer(op.index,0,rolls.length-1);check(locked===null||locked===n,'Sólo un afijo encantable por pieza');
      check(compatibleAffixes[o.slot].includes(op.stat)&&!rolls.some(r=>r.stat===op.stat),'Afijo incompatible o repetido');
      rolls[n]={...rolls[n],stat:op.stat};locked=n;
    }else if(op.type==='reforge'){
      check(rolls.length>0,'Pieza sin afijos');const random=rng(op.seed);
      const used=new Set(locked===null?[]:[rolls[locked].stat]);
      rolls=rolls.map((r,i)=>{if(i===locked)return r;const options=compatibleAffixes[o.slot].filter(stat=>!used.has(stat));const stat=options[Math.floor(random()*options.length)];used.add(stat);const roll=o.quality==='primordial'?1:o.quality==='ancestral'?.75+.24*random():.35+.55*random();return {...r,stat,roll,points:r.maxPoints*(.5+.5*roll)};});
    }else fail('Mejora desconocida');
  }
  return freeze({stars,locked,rolls,piece:piece({...o,allocation:Object.fromEntries(rolls.map(r=>[r.stat,r.points]))})});
}
export function historyFor(e,itemId){return e.history.find(h=>h.itemId===itemId)?.ops??[];}
export function verifyEconomy(input,shop){
  check(input?.version===economyVersion&&Array.isArray(input.history)&&Array.isArray(input.receipts)&&Array.isArray(input.claims),'Economía inválida');
  const unique=xs=>{xs.forEach(id);check(new Set(xs).size===xs.length,'ID económico duplicado');return [...xs];};
  const seen=new Set();const history=input.history.map(h=>{check(Array.isArray(h.ops)&&!seen.has(h.itemId),'Historial inválido o duplicado');seen.add(h.itemId);const item=shop.items.find(i=>i.original.id===h.itemId);check(item,'Historial huérfano');materialize(item,h.ops);return {itemId:h.itemId,ops:structuredClone(h.ops)};});
  return freeze({version:economyVersion,stock:stockOf(input.stock),history,receipts:unique(input.receipts),claims:unique(input.claims)});
}
export function forget(e,itemId){return freeze({...e,history:e.history.filter(h=>h.itemId!==itemId)});}
export function salvageQuote(input){const o=verifySocketed(input).original,k=rarities.indexOf(o.rarity),q=o.quality==='primordial'?2:o.quality==='ancestral'?1:0;return freeze({gold:Math.floor(10+o.ilvl*(k+1)),metal:1+Math.floor(k/2),essence:k>=2?1+q:0,shards:k>=3?1:0});}
const activity = Object.freeze({normal:1,'élite':3,minijefe:6,jefe:12,contrato:15,alijo:10,fisura:24,'fisura-extrema':30});
export function incomeQuote(input){const c=lootContext(input),units=activity[c.source],g=difficulty(c.difficultyIndex).gold;return freeze({gold:Math.round((15+3*c.encounterLevel)*g*units),metal:Math.ceil(units/3),essence:Math.floor(units/6),shards:Math.floor(units/12),dust:Math.floor(units/8)});}
export function economyQuote(e,shop,command,context){
  if(command.type==='income')return {gain:incomeQuote(context)};
  if(command.type==='fabricate'){const c=lootContext(context);check(slots.includes(command.slot),'Ranura inválida');return {cost:{gold:Math.round((500+60*c.encounterLevel)*scale(difficulty(c.difficultyIndex).maxItemLevel)),metal:8,essence:4,shards:2}};}
  const item=shop.items.find(i=>i.original.id===command.itemId);check(item,'Pieza inexistente');
  if(command.type==='salvage')return {gain:salvageQuote(item)};
  const m=materialize(item,historyFor(e,item.original.id)),i=item.original.ilvl;
  const base=Math.round((500+40*i)*scale(i));
  if(command.type==='star')return {cost:{gold:base*(m.stars+1),metal:3*(m.stars+1),essence:m.stars+1}};
  if(command.type==='enchant')return {cost:{gold:base*(2+historyFor(e,item.original.id).filter(x=>x.type==='enchant').length),essence:3,shards:1}};
  if(command.type==='reforge')return {cost:{gold:base*4,metal:6,essence:6,shards:2}};
  fail('Operación desconocida');
}
export function economyTransact({shop,economy,equipped=[],context,capacity=120},command){
  const s=structuredClone(workshop(shop)), e=structuredClone(verifyEconomy(economy,s));id(command.id);check(!e.receipts.includes(command.id),'Transacción económica repetida');
  const quote=economyQuote(e,s,command,context);
  function balance(changes,sign){for(const [k,v] of Object.entries(changes)){const wallet=materials.includes(k)?e.stock:s.wallet;wallet[k]=integer(wallet[k]+sign*v);}}
  const item=s.items.find(i=>i.original.id===command.itemId);
  switch(command.type){
    case 'income':id(command.claimId);check(!e.claims.includes(command.claimId),'Actividad ya cobrada');e.claims.push(command.claimId);break;
    case 'salvage':check(!equipped.includes(command.itemId),'Desequipá primero');check(item.sockets.every(g=>g===null),'Retirá las gemas primero');s.items=s.items.filter(i=>i.original.id!==command.itemId);e.history=e.history.filter(h=>h.itemId!==command.itemId);break;
    case 'fabricate':{
      check(s.items.length<integer(capacity,1,10000),'Inventario lleno');const c=lootContext({...context,rewardId:'craft/'+command.id,source:'alijo'});let chosen;
      for(let n=0;n<512;n++){const o=generateLoot(c,command.seed,n);if(o.slot===command.slot&&bases.find(b=>b.id===o.baseId).classes.includes(c.cls)){chosen=o;break;}}
      check(chosen,'Sin base compatible en el lote de fabricación');s.items.push(socketedItem(chosen));break;
    }
    case 'star':case 'enchant':case 'reforge':{
      const op=command.type==='star'?{type:'star'}:command.type==='enchant'?{type:'enchant',index:command.index,stat:command.stat}:{type:'reforge',seed:command.seed};
      const ops=[...historyFor(e,item.original.id),op];materialize(item,ops);e.history=e.history.filter(h=>h.itemId!==item.original.id);e.history.push({itemId:item.original.id,ops});break;
    }
    default:fail('Operación desconocida');
  }
  if(quote.cost)balance(quote.cost,-1);if(quote.gain)balance(quote.gain,1);
  e.receipts.push(command.id);const next=workshop(s);return freeze({shop:next,economy:verifyEconomy(e,next),...quote});
}
export function evaluateEconomicCharacter(character,economy,conditions={}){
  // Validación de clase, nivel, límites de gemas y contribuciones por la API de 007E.
  const original=evaluateGemCharacter(character,conditions);
  const equipment=character.equipment??[],mods=equipment.map(i=>materialize(i,historyFor(economy,i.original.id)));
  if(!mods.some((m,i)=>historyFor(economy,equipment[i].original.id).length))return original;
  const bonuses=mods.flatMap((m,i)=>{if(!m.stars)return [];const o=equipment[i].original,stat=o.slot==='arma'?'skillDamage':['anillo','amuleto'].includes(o.slot)?'additive':'healthPct';return [{id:'estrella/'+o.id,stat,value:m.stars*(stat==='healthPct'?.01:.005),category:'estrella',source:o.id}];});
  const gemIds=new Set(equipment.flatMap(i=>i.sockets.filter(Boolean).map(g=>'gema/'+g.id)));
  const gemMods=original.stats.breakdown.filter(m=>gemIds.has(m.id));
  const stats=evaluateCalibrated({...character,equipment:mods.map(m=>m.piece),modifiers:[...(character.modifiers??[]),...gemMods,...bonuses]}, {}, {baseAPS:equipment.find(i=>i.original.slot==='arma')?.original.baseAPS??1});
  return {...original,stats};
}
