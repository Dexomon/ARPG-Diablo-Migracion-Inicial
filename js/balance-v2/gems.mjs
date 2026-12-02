import { verifyLoot, evaluateLootCharacter } from './loot.mjs';

export const gemVersion = '2.0-007E.1';
const freeze = v => { if(v && typeof v==='object' && !Object.isFrozen(v)){Object.values(v).forEach(freeze);Object.freeze(v);}return v; };
const fail = message => { throw new RangeError(message); };
const int = (v,min=0,max=Number.MAX_SAFE_INTEGER) => Number.isSafeInteger(v)&&v>=min&&v<=max ? v : fail('Entero inválido');
const id = v => typeof v==='string'&&v.trim()&&v.length<=512 ? v : fail('ID inválido');
const list = v => Array.isArray(v) ? v : fail('Lista inválida');
const unique = values => { if(new Set(values).size!==values.length)fail('ID duplicado'); };
const family = slot => slot==='arma'?'weapon':['casco','pecho'].includes(slot)?'armor':['anillo','amuleto'].includes(slot)?'jewelry':fail('Ranura sin engarces');
export const ordinary = freeze({
  rubi: {weapon:['additive',.045],armor:['skillDamage',.025],jewelry:['additive',.03]},
  zafiro:{weapon:['resourceGeneration',.04],armor:['healthPct',.03],jewelry:['resourceGeneration',.03]},
  esmeralda:{weapon:['critExtra',.05],armor:['critChance',.006],jewelry:['critChance',.01]},
  topacio:{weapon:['resourceCost',.025],armor:['cooldown',.015],jewelry:['cooldown',.02]},
  amatista:{weapon:['healPerProc',.0015],armor:['healPerProc',.001],jewelry:['healPerProc',.0012]},
  diamante:{weapon:['reduction',.006],armor:['reduction',.008],jewelry:['block',.006]},
});
// Efectos candidatos evaluables en un escenario explícito, no eventos del motor.
export const legendary = freeze({
  coloso:{stat:'healthPct',base:.05,extra:.10,condition:null},
  depredador:{stat:'additive',base:.04,extra:.12,condition:'afterDodge'},
  abismo:{stat:'skillDamage',base:.04,extra:.12,condition:'area'},
  invocador:{stat:'skillDamage',base:.04,extra:.12,condition:'summon'},
  corona:{stat:'skillDamage',base:.04,extra:.12,condition:'alternating'},
  pulso:{stat:'resourceGeneration',base:.05,extra:.15,condition:null},
});
const flags=['afterDodge','area','summon','alternating'];
function scenario(input={}){
  if(!input||typeof input!=='object'||Array.isArray(input)||Object.entries(input).some(([k,v])=>!flags.includes(k)||typeof v!=='boolean'))fail('Escenario inválido');
  return Object.fromEntries(flags.map(k=>[k,input[k]===true]));
}
export function rankCost(rank){return 20+2*int(rank,0,99);}
export function gem(input){
  const {id:gemId,type,kind,rank,xp=0}=input;id(gemId);
  if(kind==='ordinary'&&Object.hasOwn(ordinary,type)){int(rank,1,10);if(xp!==0)fail('XP ordinaria inválida');}
  else if(kind==='legendary'&&Object.hasOwn(legendary,type)){int(rank,0,100);int(xp,0,rank===100?0:rankCost(rank)-1);}
  else fail('Gema desconocida');
  return freeze({id:gemId,type,kind,rank,xp});
}
export function gemEffect(input,slot,conditions={}){
  const g=gem(input), f=family(slot), ctx=scenario(conditions);
  if(g.kind==='ordinary'){const [stat,max]=ordinary[g.type][f];return {stat,value:max*g.rank/10,active:true};}
  const {stat,base,extra,condition}=legendary[g.type], active=condition===null||ctx[condition];
  return {stat,value:active?base+extra*g.rank/(g.rank+30):0,active};
}
// La pieza de origen no se modifica: engarces añadidos y contenido viven fuera de ella.
export function socketedItem(original){const o=verifyLoot(original);return freeze({version:gemVersion,original:o,added:0,sockets:[...o.sockets]});}
export function verifySocketed(input){
  if(!input||input.version!==gemVersion)fail('Versión de engarces inválida');
  const original=verifyLoot(input.original), added=int(input.added,0,original.maxSockets-original.naturalSockets);
  const sockets=list(input.sockets).map(g=>g===null?null:gem(g));
  if(sockets.length!==original.naturalSockets+added)fail('Cantidad de engarces inválida');
  const gems=sockets.filter(Boolean);unique(gems.map(g=>g.id));
  const leg=gems.filter(g=>g.kind==='legendary');
  if(leg.length>1||(leg.length&&original.origin.encounterLevel!==70))fail('Legendaria no elegible');
  return freeze({version:gemVersion,original,added,sockets});
}
export function socketQuote(input,method='catalyst',catalyst='universal'){
  const item=verifySocketed(input), n=item.sockets.length;
  if(n>=item.original.maxSockets)fail('Máximo de engarces');
  const gold=Math.round(2000*(1+.05*Math.max(0,item.original.ilvl-70))*2**n);
  if(method==='materials')return freeze({gold:gold*2,dust:5*2**n});
  if(method!=='catalyst'||!['universal',family(item.original.slot)].includes(catalyst))fail('Catalizador incompatible');
  return freeze({gold,[catalyst]:n===2?2:1});
}
const currencies=['gold','dust','weapon','armor','jewelry','universal'];
export function workshop(input){
  const items=list(input.items).map(verifySocketed), loose=list(input.loose).map(gem);
  const wallet=input.wallet;
  if(!wallet||Object.keys(wallet).some(k=>!currencies.includes(k)))fail('Moneda inválida');
  const funds=Object.fromEntries(currencies.map(k=>[k,int(wallet[k]??0)]));
  const receipts=list(input.receipts??[]).map(id), rifts=list(input.rifts??[]).map(id);
  unique(receipts);unique(rifts);unique(items.map(i=>i.original.id));
  unique([...loose,...items.flatMap(i=>i.sockets.filter(Boolean))].map(g=>g.id));
  return freeze({items,loose,wallet:funds,receipts,rifts});
}
// Transición pura: una autoridad futura debe persistir el resultado atómicamente.
export function transact(input,cmd){
  const s=structuredClone(workshop(input));id(cmd.id);
  if(s.receipts.includes(cmd.id))fail('Transacción ya aplicada');
  const item=()=>s.items.find(i=>i.original.id===cmd.itemId)??fail('Pieza inexistente');
  const looseIndex=gId=>{const n=s.loose.findIndex(g=>g.id===gId);if(n<0)fail('Gema no disponible');return n;};
  const debit=cost=>{for(const [k,v] of Object.entries(cost))if(s.wallet[k]<v)fail('Recursos insuficientes');for(const [k,v] of Object.entries(cost))s.wallet[k]-=v;};
  let cost={};
  switch(cmd.type){
    case 'add':{const i=item();cost=socketQuote(i,cmd.method,cmd.catalyst);debit(cost);i.added++;i.sockets.push(null);break;}
    case 'insert':{const i=item(), n=int(cmd.index,0,i.sockets.length-1), j=looseIndex(cmd.gemId);if(i.sockets[n]!==null)fail('Engarce ocupado');i.sockets[n]=s.loose.splice(j,1)[0];break;}
    case 'remove':{const i=item(), n=int(cmd.index,0,i.sockets.length-1);if(!i.sockets[n])fail('Engarce vacío');s.loose.push(i.sockets[n]);i.sockets[n]=null;break;}
    case 'combine':{const ids=list(cmd.gemIds);if(ids.length!==3)fail('Se requieren tres gemas');unique(ids);const g=ids.map(x=>s.loose[looseIndex(x)]);
      if(g.some(x=>x.kind!=='ordinary'||x.type!==g[0].type||x.rank!==g[0].rank)||g[0].rank===10)fail('Combinación inválida');
      cost={gold:100*g[0].rank};debit(cost);s.loose=s.loose.filter(x=>!ids.includes(x.id));s.loose.push(gem({...g[0],id:'combine/'+cmd.id,rank:g[0].rank+1}));break;}
    case 'riftXp':{id(cmd.riftId);if(s.rifts.includes(cmd.riftId))fail('Fisura ya reclamada');int(cmd.tier,1,100);if(typeof cmd.inTime!=='boolean')fail('Tiempo inválido');
      let g=s.loose.find(x=>x.id===cmd.gemId)??s.items.flatMap(i=>i.sockets).find(x=>x?.id===cmd.gemId);
      if(!g||g.kind!=='legendary'||g.rank===100)fail('Gema legendaria no elegible');
      g.xp+=Math.floor((10+cmd.tier)*(cmd.inTime?1.25:1));while(g.rank<100&&g.xp>=rankCost(g.rank)){g.xp-=rankCost(g.rank);g.rank++;}if(g.rank===100)g.xp=0;
      s.rifts.push(cmd.riftId);break;}
    default:fail('Operación desconocida');
  }
  s.receipts.push(cmd.id);return {state:workshop(s),cost:freeze(cost)};
}
export function evaluateGemCharacter(character,conditions={},parameters={}){
  const ctx=scenario(conditions), equipment=list(character.equipment??[]).map(verifySocketed);
  const gems=equipment.flatMap(i=>i.sockets.filter(Boolean));unique(gems.map(g=>g.id));
  const leg=gems.filter(g=>g.kind==='legendary');unique(leg.map(g=>g.type));
  if(leg.length>3||(leg.length&&character.level!==70))fail('Límite de legendarias');
  const contributions=[],effects=[];let healing=0;
  for(const item of equipment)for(const g of item.sockets.filter(Boolean)){
    const effect=gemEffect(g,item.original.slot,ctx);effects.push({gemId:g.id,...effect});
    if(effect.stat==='healPerProc')healing+=effect.value;
    else if(effect.active)contributions.push({id:'gema/'+g.id,stat:effect.stat,value:effect.value,category:'gema',source:item.original.id});
  }
  const stats=evaluateLootCharacter({...character,equipment:equipment.map(i=>i.original),modifiers:[...(character.modifiers??[]),...contributions]},parameters);
  return {stats,effects,healPerProc:healing,legendaryCount:leg.length};
}
// Curación teórica por segundo, no altera vida: coeficiente [0,1] y límite 3% de vida/s.
export function gemHealing(result,procsPerSecond,coefficient=1){
  if(!Number.isFinite(procsPerSecond)||procsPerSecond<0||!Number.isFinite(coefficient)||coefficient<0||coefficient>1)fail('Activación inválida');
  return result.stats.derived.maxHealth*Math.min(.03,result.healPerProc*procsPerSecond*coefficient);
}
