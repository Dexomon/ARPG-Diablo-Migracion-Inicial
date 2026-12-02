import { mainAttribute } from './character.mjs';
import { bases, verifyLoot, generateLoot, lootContext } from './loot.mjs';
import { verifySocketed } from './gems.mjs';
import { evaluateEconomicCharacter } from './economy.mjs';
import { uniqueFor, resolvePowers, scenario, powerBudget, gemConditions } from './powers.mjs';

export const setVersion = '2.0-007G2.1';
export const setChance = .40;
export const setSlots = Object.freeze(['casco','pecho','guantes','botas','anillo','amuleto']);
const check = (ok,msg) => {if(!ok)throw new RangeError(msg);};
const bonus = (pieces,cost,stat,value,condition=null) => Object.freeze({pieces,cost,stat,value,condition});
const def = (id,name,cls,two,four,six) => Object.freeze({id,name,cls,slots:setSlots,bonuses:Object.freeze([
  bonus(2,15,...two),bonus(4,20,...four),bonus(6,25,...six),
])});
// Sets candidatos originales. Las bonificaciones son acumulativas y no escalan con calidad/estrellas.
export const sets = Object.freeze([
  def('fragua','Hermandad de la Fragua','guerrero',['healthPct',.04],['skillDamage',.07,'area'],['skillDamage',.10,'guard']),
  def('horizonte','Vigías del Horizonte','cazador',['additive',.03],['skillDamage',.07,'singleTarget'],['skillDamage',.10,'afterDodge']),
  def('prisma','Círculo del Prisma','arcanista',['resourceGeneration',.06],['skillDamage',.07,'alternating'],['skillDamage',.10,'area']),
  def('lucentia','Custodios de Lucentia','paladín',['healthPct',.04],['reduction',.024,'guard'],['skillDamage',.10,'guard']),
  def('penumbra','Pacto de la Penumbra','asesino',['critChance',.015],['skillDamage',.07,'afterDodge'],['skillDamage',.10,'singleTarget']),
  def('osario','Custodios del Osario','nigromante',['resourceGeneration',.06],['skillDamage',.07,'summon'],['skillDamage',.10,'summon']),
  def('equilibrio','Senda del Equilibrio','monje',['resourceCost',.025],['skillDamage',.07,'alternating'],['skillDamage',.10,'lowResource']),
  def('viajero','Legado del Viajero',null,['healthPct',.04],['reduction',.022,'afterDodge'],['skillDamage',.08,'afterDodge']),
  def('astros','Observatorio de los Astros',null,['cooldown',.02],['skillDamage',.06,'area'],['skillDamage',.08,'alternating']),
  def('juramento-gris','Juramento Gris',null,['additive',.03],['healthPct',.06,'guard'],['skillDamage',.08,'singleTarget']),
]);
const byId = new Map(sets.map(s=>[s.id,s]));
function random(o){
  let s=2166136261;
  const text=JSON.stringify([setVersion,o.id,o.origin.seed]);
  for(let i=0;i<text.length;i++)s=Math.imul(s^text.charCodeAt(i),16777619)>>>0;
  return ()=>{s=(s+0x6d2b79f5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);t^=t+Math.imul(t^(t>>>7),t|61);return ((t^(t>>>14))>>>0)/4294967296;};
}
// Identidades 007G1 intactas: un objeto no puede pertenecer a ambos catálogos.
export function setFor(input){
  const o=verifyLoot(input);
  if(!setSlots.includes(o.slot)||!['legendario','mítico'].includes(o.rarity)||
      o.origin.playerLevel!==70||o.origin.encounterLevel!==70||o.origin.difficultyIndex<3||uniqueFor(o))return null;
  const rng=random(o);
  if(rng()>=setChance)return null;
  const base=bases.find(b=>b.id===o.baseId);
  const pool=sets.filter(s=>!s.cls||(s.cls===o.origin.cls&&base.classes.includes(s.cls)));
  const own=pool.find(s=>s.cls===o.origin.cls), universal=pool.filter(s=>!s.cls);
  const choice=rng();
  const s=own&&choice<.55?own:universal[Math.floor((own?(choice-.55)/.45:choice)*universal.length)];
  return Object.freeze({version:setVersion,itemId:o.id,setId:s.id,name:s.name,slot:o.slot,cls:s.cls});
}
export function verifySet(original,metadata){
  const canonical=setFor(original);
  check(canonical===null?metadata===null:metadata&&Object.keys(metadata).length===Object.keys(canonical).length&&Object.entries(canonical).every(([k,v])=>Object.hasOwn(metadata,k)&&Object.is(metadata[k],v)),'Set incoherente con origen');
  return canonical;
}

// Prioridad estable: únicos 007G1 por ranura; luego niveles de set 2/4/6 y orden de catálogo.
// Una condición falsa reserva puntos; un nivel superior no puede saltar un nivel sin presupuesto.
export function resolveGearPowers(character,conditions={}){
  check(Object.hasOwn(mainAttribute,character.cls),'Clase inválida');
  const ctx=scenario(conditions), powers=resolvePowers(character,ctx);
  const equipment=(character.equipment??[]).map(verifySocketed);
  check(Number.isSafeInteger(character.level)&&character.level>=1&&character.level<=70,'Nivel inválido');
  check(new Set(equipment.map(i=>i.original.id)).size===equipment.length,'Pieza duplicada');
  for(const {original:o} of equipment)check(character.level>=o.requiredLevel&&bases.find(b=>b.id===o.baseId).classes.includes(character.cls),'Equipo incompatible');
  const counts=new Map();
  for(const item of equipment){
    const p=setFor(item.original);if(!p)continue;
    if(!counts.has(p.setId))counts.set(p.setId,new Set());
    counts.get(p.setId).add(p.slot);
  }
  const groups=sets.filter(s=>counts.has(s.id)).map(s=>{
    const compatible=!s.cls||s.cls===character.cls;
    return {id:s.id,name:s.name,cls:s.cls,equipped:counts.get(s.id).size,
      pieces:compatible?counts.get(s.id).size:0,compatible,bonuses:[]};
  });
  let spent=powers.spent;
  const modifiers=[...powers.modifiers];
  for(const threshold of [2,4,6]){
    for(const g of groups){
      const b=byId.get(g.id).bonuses.find(b=>b.pieces===threshold);
      let status='active';
      if(!g.compatible)status='class';
      else if(g.pieces<threshold)status='pieces';
      else if(g.bonuses.some(p=>p.status==='budget')||spent+b.cost>powerBudget)status='budget';
      else {spent+=b.cost;if(b.condition&&!ctx[b.condition])status='condition';}
      g.bonuses.push(Object.freeze({...b,status}));
      if(status==='active')modifiers.push(Object.freeze({id:'set/'+g.id+'/'+threshold,stat:b.stat,value:b.value,category:'set',source:g.id}));
    }
  }
  const resolved=Object.freeze(groups.map(g=>Object.freeze({...g,bonuses:Object.freeze(g.bonuses)})));
  return Object.freeze({powers,sets:resolved,spent,budget:powerBudget,setSpent:spent-powers.spent,modifiers:Object.freeze(modifiers)});
}

export function evaluateSetCharacter(character,economy,conditions={}){
  const ctx=scenario(conditions);
  check([...(character.passives??[]),...(character.modifiers??[])].every(m=>!['poder','set'].includes(m.category)&&!m.id?.startsWith('poder/')&&!m.id?.startsWith('set/')),'Las contribuciones de poder y set se derivan del catálogo');
  const gear=resolveGearPowers(character,ctx);
  const gemCtx=Object.fromEntries(gemConditions.map(k=>[k,ctx[k]]));
  const result=evaluateEconomicCharacter({...character,modifiers:[...(character.modifiers??[]),...gear.modifiers]},economy,gemCtx);
  return {...result,powers:gear.powers,sets:gear.sets,gearBudget:Object.freeze({spent:gear.spent,budget:gear.budget,setSpent:gear.setSpent,uniqueSpent:gear.powers.spent})};
}

// Búsqueda de ejemplares de prueba: consume ordinales, no constituye una receta ni un drop natural.
export function findSetPiece(input,seed,start,setId,slot,limit=8192){
  const c=lootContext(input),s=byId.get(setId);
  check(s&&(!s.cls||s.cls===c.cls)&&setSlots.includes(slot),'Set o ranura incompatible');
  check(c.playerLevel===70&&c.encounterLevel===70&&c.difficultyIndex>=3,'Muestra dirigida: nivel 70 y Maestro o superior');
  check(Number.isSafeInteger(start)&&start>=0&&Number.isSafeInteger(limit)&&limit>=1&&limit<=8192&&start+limit<=2**32,'Búsqueda inválida');
  for(let i=0;i<limit;i++){
    const item=generateLoot(c,seed,start+i);
    if(item.slot===slot&&setFor(item)?.setId===setId)return {item,draws:i+1};
  }
  throw new RangeError('No se encontró la pieza del set en el límite de búsqueda; probá otra semilla');
}
