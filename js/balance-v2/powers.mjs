import { mainAttribute } from './character.mjs';
import { bases, verifyLoot, generateLoot, lootContext } from './loot.mjs';
import { verifySocketed } from './gems.mjs';
import { evaluateEconomicCharacter } from './economy.mjs';

export const powerVersion = '2.0-007G1.1';
export const powerBudget = 100;
export const uniqueChance = .35;
export const gemConditions = Object.freeze(['afterDodge','area','summon','alternating']);
export const powerConditions = Object.freeze([...gemConditions,'guard','singleTarget','lowResource']);
const order = ['arma','casco','pecho','guantes','botas','anillo','amuleto'];
const check = (ok,msg) => {if(!ok)throw new RangeError(msg);};
const def = (id,name,slot,cls,stat,max,condition=null,cost=30) => Object.freeze({id,name,slot,cls,stat,max,condition,cost});
// Catálogo candidato original. Los efectos son estadísticas de escenario, no eventos reales.
export const uniques = Object.freeze([
  def('umbral','Filo del Umbral','arma',null,'skillDamage',.08,'singleTarget'),
  def('vigilia','Yelmo de la Vigilia','casco',null,'healthPct',.06),
  def('bastion','Coraza del Bastión','pecho',null,'reduction',.02,'guard'),
  def('reloj','Guantes del Reloj Roto','guantes',null,'cooldown',.03),
  def('sendero','Botas del Sendero Velado','botas',null,'additive',.06,'afterDodge'),
  def('resonancia','Anillo de Resonancia','anillo',null,'resourceGeneration',.10,'lowResource'),
  def('eclipse','Amuleto del Eclipse','amuleto',null,'skillDamage',.07,'area'),
  def('juramento','Juramento de Hierro','arma','guerrero','skillDamage',.10,'area',40),
  def('muralla','Muralla de Cenizas','pecho','guerrero','healthPct',.08,'guard'),
  def('lucero','Lucero Errante','arma','cazador','skillDamage',.10,'singleTarget',40),
  def('rastro','Rastro de la Luna','botas','cazador','additive',.08,'afterDodge'),
  def('constelacion','Constelación Fracturada','arma','arcanista','skillDamage',.10,'alternating',40),
  def('oraculo','Sello del Oráculo','anillo','arcanista','resourceGeneration',.10,'lowResource'),
  def('aurora','Voto de la Aurora','arma','paladín','skillDamage',.10,'guard',40),
  def('alba','Manto del Alba','pecho','paladín','healthPct',.08,'guard'),
  def('velo','Velo del Ocaso','arma','asesino','skillDamage',.10,'afterDodge',40),
  def('silencio','Sortija del Silencio','anillo','asesino','additive',.08,'singleTarget'),
  def('cenotafio','Cenotafio de Cristal','arma','nigromante','skillDamage',.10,'summon',40),
  def('eco','Corona del Eco','casco','nigromante','resourceGeneration',.10,'summon'),
  def('loto','Loto de Obsidiana','arma','monje','skillDamage',.10,'alternating',40),
  def('serenidad','Manos de Serenidad','guantes','monje','resourceCost',.04,'lowResource'),
]);
const byId = new Map(uniques.map(x=>[x.id,x]));
function random(o){let s=2166136261;const text=JSON.stringify([powerVersion,o.id,o.origin.seed]);for(let i=0;i<text.length;i++)s=Math.imul(s^text.charCodeAt(i),16777619)>>>0;return ()=>{s=(s+0x6d2b79f5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);t^=t+Math.imul(t^(t>>>7),t|61);return ((t^(t>>>14))>>>0)/4294967296;};}
// Metadatos derivados; nunca se aceptan valores de poder procedentes de la UI.
export function uniqueFor(input){
  const o=verifyLoot(input);if(!['legendario','mítico'].includes(o.rarity))return null;
  const rng=random(o);if(rng()>=uniqueChance)return null;
  const base=bases.find(b=>b.id===o.baseId);
  const pool=uniques.filter(u=>u.slot===o.slot&&(!u.cls||(u.cls===o.origin.cls&&base.classes.includes(u.cls))));
  const u=pool[Math.floor(rng()*pool.length)];
  const roll=o.quality==='primordial'?1:o.quality==='ancestral'?.90+.10*rng():.70+.20*rng();
  return Object.freeze({version:powerVersion,itemId:o.id,id:u.id,name:u.name,slot:u.slot,cls:u.cls,stat:u.stat,condition:u.condition,cost:u.cost,roll,value:u.max*roll});
}
export function verifyUnique(original,metadata){
  const canonical=uniqueFor(original);
  check(canonical===null?metadata===null:metadata&&Object.keys(metadata).length===Object.keys(canonical).length&&Object.entries(canonical).every(([k,v])=>Object.hasOwn(metadata,k)&&Object.is(metadata[k],v)),'Poder incoherente con origen');
  return canonical;
}
export function scenario(conditions={}){
  check(conditions&&typeof conditions==='object'&&!Array.isArray(conditions)&&Object.entries(conditions).every(([k,v])=>powerConditions.includes(k)&&typeof v==='boolean'),'Condición de poder inválida');
  return Object.fromEntries(powerConditions.map(k=>[k,conditions[k]===true]));
}
export function resolvePowers(character,conditions={}){
  check(Object.hasOwn(mainAttribute,character.cls),'Clase inválida');const ctx=scenario(conditions);
  const eq=(character.equipment??[]).map(verifySocketed).sort((a,b)=>order.indexOf(a.original.slot)-order.indexOf(b.original.slot));
  check(new Set(eq.map(i=>i.original.slot)).size===eq.length,'Ranura duplicada');
  let spent=0;const effects=[],mods=[];
  for(const item of eq){const p=uniqueFor(item.original);if(!p)continue;
    let status='active';
    if(p.cls&&p.cls!==character.cls)status='class';
    else if(spent+p.cost>powerBudget)status='budget';
    else {spent+=p.cost;if(p.condition&&!ctx[p.condition])status='condition';}
    effects.push(Object.freeze({...p,status}));
    if(status==='active')mods.push(Object.freeze({id:'poder/'+p.itemId,stat:p.stat,value:p.value,category:'poder',source:p.id}));
  }
  return Object.freeze({spent,budget:powerBudget,effects:Object.freeze(effects),modifiers:Object.freeze(mods)});
}
export function evaluatePoweredCharacter(character,economy,conditions={}){
  const ctx=scenario(conditions), powers=resolvePowers(character,ctx);
  check([...(character.passives??[]),...(character.modifiers??[])].every(m=>m.category!=='poder'&&!m.id?.startsWith('poder/')),'Las contribuciones de poder se derivan del catálogo');
  const gemCtx=Object.fromEntries(gemConditions.map(k=>[k,ctx[k]]));
  const result=evaluateEconomicCharacter({...character,modifiers:[...(character.modifiers??[]),...powers.modifiers]},economy,gemCtx);
  return {...result,powers};
}
// Búsqueda explícita de un ejemplar de prueba. No es una tirada de botín ni una receta.
export function findUnique(input,seed,start,uniqueId,limit=8192){
  const c=lootContext(input),u=byId.get(uniqueId);
  check(u&&(!u.cls||u.cls===c.cls),'Único incompatible con clase');
  check(c.playerLevel===70&&c.encounterLevel===70&&c.difficultyIndex>=3,'Muestra dirigida: nivel 70 y Maestro o superior');
  check(Number.isSafeInteger(start)&&start>=0&&Number.isSafeInteger(limit)&&limit>=1&&limit<=8192&&start+limit<=2**32,'Búsqueda inválida');
  for(let i=0;i<limit;i++){const item=generateLoot(c,seed,start+i);if(item.slot!==u.slot||!bases.find(b=>b.id===item.baseId).classes.includes(c.cls))continue;const p=uniqueFor(item);if(p?.id===uniqueId)return {item,draws:i+1};}
  throw new RangeError('No se encontró el único en el límite de búsqueda; probá otra semilla');
}
