// Offline only. The installed game never imports the browser engine.
import assert from 'node:assert/strict';
import { readFileSync, writeFileSync } from 'node:fs';
import { generateLoot, evaluateLootCharacter, bases, verifyLoot } from '../../../js/balance-v2/loot.mjs';
import { slots } from '../../../js/balance-v2/equipment.mjs';
import { mainAttribute } from '../../../js/balance-v2/character.mjs';
import { attack, defense, enemy } from '../../../js/balance-v2/encounters.mjs';

const file = name => new URL(name, import.meta.url);
const catalog = JSON.parse(readFileSync(file('../../scripts/skill_core/catalog.json')));
const seed = 125;
assert.equal(slots.length, 7);

function loadout(cls, level) {
  const context = {cls, encounterId: 'c125/'+cls+'/'+level, rewardId:'equipo', source:'normal',
    playerLevel:level, encounterLevel:level, difficultyIndex:0};
  const chosen = new Map();
  let spare;
  for (let ordinal=0; ordinal<256 && (chosen.size<7 || !spare); ordinal++) {
    const item = verifyLoot(generateLoot(context,seed,ordinal));
    const base = bases.find(b=>b.id===item.baseId);
    if (!base.classes.includes(cls) || item.requiredLevel>level) continue;
    if (!chosen.has(item.slot)) chosen.set(item.slot,item);
    else if (item.slot==='arma' && !spare) spare=item;
  }
  assert.ok(spare && slots.every(s=>chosen.has(s)));
  return [slots.map(s=>chosen.get(s)), spare];
}

function measure(cls, level, equipment, skill, rune, target) {
  const {effective:s} = evaluateLootCharacter({cls,level,equipment});
  const {weapon,flat,additive,critChance,critExtra,attacksPerSecond} = s;
  const args = {weapon,flat,additive,critChance,critExtra,attacksPerSecond};
  const basic = attack(args);
  const physical = defense({...s, level, physical:target.damage});
  const elemental = defense({...s, level, elemental:target.damage});
  // Independent expectations for Godot-only cast terms and the first contact.
  const mods = rune.modifiers;
  const coefficient = skill.legacyParams.m*(mods.m??1);
  const hit = attack({...args,coefficient,special:1+s.skillDamage});
  const cost = Math.round(skill.cost*(mods.cost??1)*(1-s.resourceCost));
  const cooldown = skill.cooldownSeconds*(mods.cd??1)*(1-s.cooldown);
  const metrics = {
    ...s, dps:basic.dps, ttk:target.health/basic.dps,
    physicalEhp:physical.effectiveHealth, elementalEhp:elemental.effectiveHealth,
    physicalLoss:physical.expectedLoss, elementalLoss:elemental.expectedLoss,
    coefficient, normalHit:Math.max(1,Math.round(hit.raw)), criticalHit:Math.max(1,Math.round(hit.critical)),
    cost, cooldownSeconds:cooldown, resourceLeft:100-cost, recovery1s:Math.min(100,100-cost+12*(1+s.resourceGeneration))
  };
  assert.ok(Object.values(metrics).every(v=>Number.isFinite(v) && v>=0));
  return metrics;
}

function sample(cls,level) {
  const group = catalog[cls==='paladín'?'paladin':cls];
  const slot = ['asesino','monje'].includes(cls)?2:0;
  const {skill,runes} = group.skills[slot];
  const index = (skill.type==='aoe'?[0,3,4]:[0,1,2])[[10,35,70].indexOf(level)];
  const rune = runes[index];
  assert.ok(skill.unlockLevel<=level && rune.unlockLevel<=level && rune.skillId===skill.id);
  const [gear,spare] = loadout(cls,level);
  const target = enemy(level,0,'élite');
  const before = measure(cls,level,gear,skill,rune,target);
  const after = measure(cls,level,gear.map(x=>x.slot==='arma'?spare:x),skill,rune,target);
  const delta = Object.fromEntries(Object.keys(before).map(k=>[k,after[k]-before[k]]));
  assert.equal(delta.health,after.health-before.health);
  const ordinals = Object.fromEntries(gear.map(x=>[x.slot,x.origin.ordinal]));
  return {cls,level,main:mainAttribute[cls],resource:group.resource.name,skillId:skill.id,
    skill:skill.name,runeIndex:index,rune:rune.name,ordinals,spareOrdinal:spare.origin.ordinal,
    weapon:gear.find(x=>x.slot==='arma').baseId,spare:spare.baseId,before,after,delta};
}

function run() {
  return [10,35,70].flatMap(level=>Object.keys(mainAttribute).map(cls=>sample(cls,level)));
}
const rows = run();
assert.deepEqual(run(),rows);
assert.equal(rows.length,21);
const output = file('c125_expected.json.txt');
const bytes = rows.map(row=>JSON.stringify(row)).join('\n')+'\n';
if (process.argv.includes('--write')) writeFileSync(output,bytes);
assert.equal(readFileSync(output,'utf8'),bytes);
console.table(rows.map(r=>({cls:r.cls,level:r.level,weapon:r.weapon,rune:r.rune,
  dps:r.before.dps.toFixed(2),ttk:r.before.ttk.toFixed(2),delta:r.delta.dps.toFixed(2)})));
