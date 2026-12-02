import { referencePower, itemBudget, paragonBonus } from './core.mjs';
import { evaluate } from './character.mjs';
import { verifyPiece } from './equipment.mjs';
import { attack, mitigationConstant } from './encounters.mjs';

// Candidatos del laboratorio; el evaluador 007C se conserva como control histórico.
export const candidate = Object.freeze({ weaponAnchor: 0.50, innateGrowth: 0.30,
  armorHealth: 0.50, armorRating: 0.25, resistanceRating: 0.20 });
const armorWeights = Object.freeze({ casco: 0.20, pecho: 0.40, guantes: 0.15, botas: 0.25 });
const attrs = 'str dex int vit';
const allowed = Object.freeze(Object.fromEntries(Object.entries({
  arma: `${attrs} additive critExtra attacksPerSecond`,
  casco: `${attrs} armor resistance critChance`,
  pecho: `${attrs} armor resistance health reduction`,
  guantes: `${attrs} armor attacksPerSecond critChance critExtra`,
  botas: `${attrs} armor resistance health`,
  anillo: `${attrs} critChance critExtra additive cooldown resourceCost`,
  amuleto: `${attrs} resistance critChance critExtra additive cooldown resourceCost reduction`,
}).map(([slot, list]) => [slot, Object.freeze(list.split(' '))])));
export const compatibleAffixes = allowed;
const extraStats = ['healthPct', 'resourceGeneration', 'skillDamage'];
const paragonStats = { ofensiva: 'additive', defensiva: 'healthPct', utilidad: 'resourceGeneration', dominio: 'skillDamage' };
function number(value, min = 0, max = Number.MAX_VALUE) {
  if (!Number.isFinite(value) || value < min || value > max) throw new RangeError('Valor fuera de dominio');
  return value;
}
function contribution(id, stat, value, category, source) {
  return { id, stat, value: number(value), category, source };
}

export function evaluateCalibrated(character, parameters = {}, { baseAPS = 1 } = {}) {
  const config = { ...candidate, ...parameters };
  if (Object.keys(config).some(k => !Object.hasOwn(candidate, k))) throw new RangeError('Parámetro desconocido');
  number(config.weaponAnchor, 0.01, 1);
  for (const k of Object.keys(candidate).filter(k => k !== 'weaponAnchor')) number(config[k], 0, 1);
  number(baseAPS, 0.5, 3);
  const { level, equipment = [], passives = [], modifiers = [], paragon = {} } = character;
  const ref = referencePower(level);
  const items = equipment.map(verifyPiece);
  for (const item of items) for (const affix of item.affixes) {
    if (!allowed[item.slot]?.includes(affix.stat)) throw new RangeError('Afijo incompatible con ranura');
  }
  const mods = [...passives, ...modifiers];
  const base = [];
  const extras = [];
  for (const m of mods) {
    if (extraStats.includes(m.stat)) extras.push(m);
    else base.push(m);
  }
  for (const [branch, points] of Object.entries(paragon)) {
    const value = paragonBonus(branch, points);
    const stat = paragonStats[branch];
    const m = contribution(`paragon/${branch}/${stat}`, stat, value, 'paragon', branch);
    (extraStats.includes(stat) ? extras : base).push(m);
  }
  base.push(contribution('calibration/innate/health', 'health',
    config.innateGrowth * (ref.health - 130), 'base-innata', 'calibration'));
  const ref70 = referencePower(70);
  const k70 = mitigationConstant(70);
  for (const item of items) {
    if (!Object.hasOwn(armorWeights, item.slot)) continue;
    const w = armorWeights[item.slot];
    const q = itemBudget(item.ilvl).health;
    const values = { health: w * ref70.health * config.armorHealth * q,
      armor: w * k70 * config.armorRating * Math.min(q, 3),
      resistance: w * k70 * config.resistanceRating * Math.min(q, 3) };
    for (const [stat, value] of Object.entries(values)) base.push(contribution(
      `base-pieza/${item.id}/${stat}`, stat, value, 'base-pieza', item.id));
  }
  // Reutilizar validación, atributos, mitigación y límites de 007C; no usar su Paragon histórico.
  const result = evaluate({ ...character, equipment: items, passives: [], modifiers: base, paragon: {}, skill: {} });
  const { raw, effective, breakdown } = result;
  const ids = new Set(breakdown.map(m => m.id));
  for (const stat of extraStats) raw[stat] = 0;
  for (const m of extras) {
    if (![m.id, m.category, m.source].every(s => typeof s === 'string' && s.trim()) || ids.has(m.id)) throw new RangeError('Fuente duplicada o inválida');
    ids.add(m.id);
    raw[m.stat] = number(raw[m.stat] + number(m.value));
    breakdown.push({ ...m });
  }
  for (const stat of extraStats) effective[stat] = raw[stat];
  // La base histórica de arma era daño por impacto a 1 APS. Sustituir sólo esa fuente.
  const weapon = items.find(item => item.slot === 'arma');
  const baseWeaponDps = weapon ? ref70.dps * config.weaponAnchor * itemBudget(weapon.ilvl).offense : 0;
  if (weapon) {
    const source = breakdown.find(m => m.id === `arma/${weapon.id}/weapon`);
    raw.weapon = number(raw.weapon - source.value + baseWeaponDps / baseAPS);
    source.value = baseWeaponDps / baseAPS;
    effective.weapon = raw.weapon;
  }
  const cadence = breakdown.find(m => m.id === `base/${character.cls}/attacksPerSecond`);
  raw.attacksPerSecond = number(raw.attacksPerSecond - cadence.value + baseAPS);
  cadence.value = baseAPS;
  effective.attacksPerSecond = Math.min(3, raw.attacksPerSecond);
  effective.health = number(raw.health * (1 + raw.healthPct));
  return { raw, effective, breakdown, derived: { maxHealth: effective.health, baseWeaponDps } };
}

export function skillDamage(stats, skill) {
  const { coefficient, coefficientMode, hits = 1 } = skill;
  number(coefficient);
  if (!Number.isSafeInteger(hits) || hits < 1 || hits > 100) throw new RangeError('Impactos inválidos');
  if (!['total', 'perHit'].includes(coefficientMode)) throw new RangeError('Modo de coeficiente obligatorio');
  const s = stats.effective;
  const impact = attack({ weapon: s.weapon, flat: s.flat, additive: s.additive + s.skillDamage,
    coefficient: coefficientMode === 'total' ? coefficient / hits : coefficient, hitsPerAttack: hits,
    attacksPerSecond: s.attacksPerSecond, critChance: s.critChance, critExtra: s.critExtra });
  return { ...impact, damagePerUse: number(impact.expected * hits) };
}

export const syntheticSkills = Object.freeze({ basic: Object.freeze({ coefficient: 1.3, coefficientMode: 'total', hits: 1, gain: 20, cost: 0, cooldown: 0 }),
  main: Object.freeze({ coefficient: 3.3, coefficientMode: 'total', hits: 1, gain: 0, cost: 30, cooldown: 0 }),
  multi: Object.freeze({ coefficient: 3.3, coefficientMode: 'total', hits: 4, gain: 0, cost: 30, cooldown: 1.5 }) });

// Reloj discreto de acciones: una acción por intervalo de ataque, prioridad de consumidor si es viable.
// La fracción uptime representa tiempo sobre objetivo, no multiplica cada impacto.
export function simulateRotation(stats, { mode = 'mixed', seconds = 120, uptime = 0.90 } = {}) {
  number(seconds, 1, 3600); number(uptime, 0.01, 1);
  if (!['basic', 'main', 'mixed', 'multi'].includes(mode)) throw new RangeError('Rotación desconocida');
  const s = stats.effective;
  const step = 1 / s.attacksPerSecond / uptime;
  const generator = syntheticSkills.basic;
  const consumer = mode === 'multi' ? syntheticSkills.multi : syntheticSkills.main;
  const basicDamage = skillDamage(stats, generator).damagePerUse;
  const mainDamage = skillDamage(stats, consumer).damagePerUse;
  const cost = consumer.cost * (1 - s.resourceCost);
  const gain = number(generator.gain * (1 + s.resourceGeneration));
  let resource = mode === 'main' ? 100 : 0, ready = 0, total = 0, basicUses = 0, mainUses = 0, idle = 0;
  const actions = Math.floor(seconds / step + 1e-10);
  for (let i = 0; i < actions; i++) {
    const t = i * step;
    if (mode !== 'basic' && resource >= cost && t + 1e-10 >= ready) {
      resource -= cost; total += mainDamage; mainUses++;
      ready = t + consumer.cooldown * (1 - s.cooldown);
    } else if (mode === 'main') idle++; // Control de consumidor aislado, reserva inicial de 100 sin regeneración.
    else { resource = Math.min(100, resource + gain); total += basicDamage; basicUses++; }
  }
  return { dps: number(total / seconds), total: number(total), seconds, basicUses, mainUses, idle, resource };
}
