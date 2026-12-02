import { difficulty, itemBudget, referencePower } from './core.mjs';
import { piece, pieceBudget } from './equipment.mjs';
import { mainAttribute } from './character.mjs';
import { compatibleAffixes, evaluateCalibrated } from './calibration.mjs';

export const lootVersion = '2.0-007D.1';
const freeze = value => { if (value && typeof value === 'object' && !Object.isFrozen(value)) {
  Object.values(value).forEach(freeze); Object.freeze(value); } return value; };
const weapon = (id, name, aps, classes) => ({ id, name, slot: 'arma', aps, classes });
export const bases = freeze([
  weapon('mandoble', 'Mandoble Furia', .9, ['guerrero']),
  weapon('martillo', 'Martillo Colosal', .75, ['guerrero']),
  weapon('hacha', 'Hacha de Guerra', 1.05, ['guerrero', 'paladín']),
  weapon('maza', 'Maza Sagrada', 1, ['paladín']),
  weapon('daga', 'Daga', 1.55, ['cazador', 'asesino']),
  weapon('garras', 'Garras del Asesino', 1.6, ['asesino']),
  weapon('nudillos', 'Guantes de Monje', 1.7, ['monje']),
  weapon('arco', 'Arco Rúnico', 1.15, ['cazador']),
  weapon('baculo', 'Báculo', .95, ['arcanista', 'nigromante']),
  weapon('guadana', 'Guadaña', .9, ['arcanista', 'nigromante']),
  weapon('varita', 'Varita Arcana', 1.35, ['arcanista', 'nigromante']),
  ...[['casco','Casco'], ['pecho','Coraza'], ['guantes','Guantes'], ['botas','Botas'],
    ['anillo','Anillo'], ['amuleto','Amuleto']].map(([slot,name]) => ({id:slot, name, slot, aps:null, classes:Object.keys(mainAttribute)})),
]);
const rarityNames = ['común','poco común','épico','legendario','mítico','primordial'];
const tables = freeze([[0,[60,30,9,1,0,0]], [1,[50,32,14,3.8,.2,0]],
  [2,[42,34,18,5.5,.5,0]], [3,[35,35,22,7,1,0]], [8,[20,30,35,12,2.9,.1]],
  [13,[10,25,40,20,4.8,.2]], [23,[5,15,45,28,6.6,.4]]]);
const sources = ['normal','élite','minijefe','jefe','contrato','alijo','fisura','fisura-extrema'];
const slotWeights = freeze({arma:20, casco:11.25, pecho:11.25, guantes:11.25, botas:11.25, anillo:12.5, amuleto:12.5});
const naturalLimits = freeze({arma:1, casco:1, pecho:3, guantes:0, botas:0, anillo:1, amuleto:1});
const socketWeights = freeze({0:[1], 1:[.7,.3], 3:[.4,.3,.2,.1]});
const counts = freeze({'común':[0,1], 'poco común':[2,2], 'épico':[3,4], legendario:[4,4], mítico:[4,5]});
const integer = (v,min,max) => { if (!Number.isSafeInteger(v) || v < min || v > max) throw new RangeError('Entero fuera de dominio'); return v; };
const key = v => { if (typeof v !== 'string' || !v.trim() || v.length > 128) throw new RangeError('Identificador inválido'); return v; };

// Instantánea de elegibilidad al emitir el premio; el motor futuro debe ser su autoridad.
export function lootContext({ encounterId, rewardId, source, encounterLevel, difficultyIndex, cls, playerLevel, unlockedTorment = 0, highestRift = 0 }) {
  key(encounterId); key(rewardId); integer(encounterLevel,1,70); integer(playerLevel,1,70);
  difficulty(difficultyIndex); integer(unlockedTorment,0,20); integer(highestRift,0,100);
  if (!sources.includes(source) || !Object.hasOwn(mainAttribute,cls)) throw new RangeError('Fuente o clase inválida');
  if (difficultyIndex >= 4 && (encounterLevel !== 70 || playerLevel !== 70 || unlockedTorment < difficultyIndex - 3)) throw new RangeError('Tormento no elegible');
  return freeze({ encounterId, rewardId, source, encounterLevel, difficultyIndex, cls, playerLevel, unlockedTorment, highestRift });
}
export function rarityProbabilities(input) {
  const c = lootContext(input), d = c.difficultyIndex, t = d-3;
  const a = tables.filter(row => row[0] <= d).at(-1), b = tables.find(row => row[0] >= d);
  const f = a[0] === b[0] ? 0 : (d-a[0])/(b[0]-a[0]);
  const weights = a[1].map((w,i) => w+(b[1][i]-w)*f);
  const level = Math.min(c.playerLevel,c.encounterLevel);
  if (level < 20) weights[3]=0;
  if (level < 45) weights[4]=0;
  if (level !== 70 || t < 5 || c.unlockedTorment < 5 || c.highestRift < 25) weights[5]=0;
  const sum=weights.reduce((s,w)=>s+w,0);
  return Object.fromEntries(rarityNames.map((name,i)=>[name,weights[i]/sum]));
}
export function ancestralProbability(input) {
  const c=lootContext(input), t=c.difficultyIndex-3;
  return t>=1 && c.playerLevel===70 && c.encounterLevel===70 ? .10+.005*Math.max(0,t-5) : 0;
}
export function itemLevelCap(input) {
  const c=lootContext(input);
  return c.difficultyIndex>=4 ? difficulty(c.difficultyIndex).maxItemLevel : c.encounterLevel;
}
// FNV-1a para separar premios + Mulberry32. No criptográfico; algoritmo versionado.
function random(c, seed, ordinal) {
  let state=2166136261;
  const text=JSON.stringify([seed,c.encounterId,c.rewardId,ordinal]);
  for(let i=0;i<text.length;i++) state=Math.imul(state^text.charCodeAt(i),16777619)>>>0;
  return () => { state=(state+0x6d2b79f5)>>>0; let t=state;
    t=Math.imul(t^(t>>>15),t|1); t^=t+Math.imul(t^(t>>>7),t|61);
    return ((t^(t>>>14))>>>0)/4294967296; };
}
function weighted(entries,rng) {
  let x=rng()*entries.reduce((s,e)=>s+e[1],0);
  for(const [v,w] of entries) { if(w>0 && x<w) return v; x-=w; }
  return entries.filter(e=>e[1]>0).at(-1)[0];
}
const pick=(items,rng)=>items[Math.floor(rng()*items.length)];
export function generateLoot(input,seed,ordinal=0) {
  const c=lootContext(input); integer(seed,0,0xffffffff); integer(ordinal,0,0xffffffff);
  const rng=random(c,seed,ordinal), probabilities=rarityProbabilities(c);
  const display=weighted(Object.entries(probabilities),rng);
  const rarity=display==='primordial' ? weighted(['legendario','mítico'].map(r=>[r,probabilities[r]]),rng) : display;
  const quality=display==='primordial' ? 'primordial' : ['legendario','mítico'].includes(rarity) && rng()<ancestralProbability(c) ? 'ancestral' : 'ordinaria';
  const smart=rng()<.8, slot=weighted(Object.entries(slotWeights),rng);
  const pool=bases.filter(b=>b.slot===slot && (!smart || b.classes.includes(c.cls)));
  const base=pick(pool,rng);
  const cap=itemLevelCap(c), ilvl=Math.max(1,cap-weighted([[4,10],[3,20],[2,30],[1,25],[0,15]],rng));
  const requiredLevel=Math.max(Math.min(ilvl,70),rarity==='mítico'?45:rarity==='legendario'?20:1,quality==='ordinaria'?1:70);
  const [min,max]=counts[rarity], count=min+Math.floor(rng()*(max-min+1));
  const budget=pieceBudget(slot,rarity), allocation={}, rolls=[];
  const main=mainAttribute[c.cls], attributes=['str','dex','int'];
  let options=compatibleAffixes[slot].filter(s=>!smart || !attributes.includes(s) || s===main);
  for(let i=0;i<count;i++) {
    const stat=weighted(options.map(s=>[s,smart && s===main?3:1]),rng);
    options=options.filter(s=>s!==stat);
    const roll=quality==='primordial'?1:quality==='ancestral'?.75+.24*rng():.35+.55*rng();
    const points=budget/count*(.5+.5*roll);
    allocation[stat]=points; rolls.push({stat,roll,maxPoints:budget/count});
  }
  const id=JSON.stringify(['loot',c.encounterId,c.rewardId,ordinal]);
  const item=piece({id,slot,ilvl,rarity,allocation});
  const natural=weighted(socketWeights[naturalLimits[slot]].map((w,i)=>[i,w]),rng);
  return freeze({...item, schemaVersion:2, rulesVersion:lootVersion, baseId:base.id, name:base.name,
    displayRarity:quality==='primordial'?'Primordial Divino':rarity, quality, requiredLevel, smart,
    baseAPS:base.aps, baseWeaponDps:slot==='arma'?.5*referencePower(70).dps*itemBudget(ilvl).offense:0,
    rolls, naturalSockets:natural, sockets:Array(natural).fill(null), maxSockets:naturalLimits[slot]>0?3:0,
    origin:{...c,originalItemLevel:ilvl,seed,ordinal,rulesVersion:lootVersion}});
}
// Validación de una pieza recién generada, no de una pieza artesanal modificada.
function equal(a,b) {
  if(Object.is(a,b)) return true;
  if(!a||!b||typeof a!=='object'||typeof b!=='object'||Array.isArray(a)!==Array.isArray(b)) return false;
  if(Array.isArray(a) && a.length!==b.length) return false;
  const keys=Object.keys(a); return keys.length===Object.keys(b).length && keys.every(k=>Object.hasOwn(b,k)&&equal(a[k],b[k]));
}
export function verifyLoot(item) {
  if(!item || !item.origin || item.rulesVersion!==lootVersion) throw new RangeError('Objeto o versión inválida');
  const canonical=generateLoot(item.origin,item.origin.seed,item.origin.ordinal);
  if(!equal(item,canonical)) throw new RangeError('Objeto no coincide con su generación');
  return canonical;
}
export function evaluateLootCharacter(character, parameters={}) {
  const equipment=(character.equipment??[]).map(verifyLoot);
  for(const item of equipment) {
    const base=bases.find(b=>b.id===item.baseId);
    if(character.level<item.requiredLevel || !base.classes.includes(character.cls)) throw new RangeError('Equipo incompatible');
  }
  const baseAPS=equipment.find(i=>i.slot==='arma')?.baseAPS??1;
  return evaluateCalibrated({...character,equipment},parameters,{baseAPS});
}
