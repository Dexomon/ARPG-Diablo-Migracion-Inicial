import { paragonBonus } from './core.mjs';
import { attack, mitigation, mitigationConstant } from './encounters.mjs';
import { verifyPiece } from './equipment.mjs';

export const mainAttribute = Object.freeze({ guerrero: 'str', cazador: 'dex', arcanista: 'int',
  paladín: 'str', asesino: 'dex', nigromante: 'int', monje: 'dex' });
const attributes = ['str', 'dex', 'int', 'vit'];
const limits = { critChance: 0.6, critExtra: 2, attacksPerSecond: 3, reduction: 0.25,
  block: 0.30, dodge: 0.25, cooldown: 0.40, resourceCost: 0.35 };
const paragonStat = { ofensiva: 'additive', defensiva: 'reduction', utilidad: 'resourceCost', dominio: 'cooldown' };

export function innateAttributes(cls, level) {
  mitigationConstant(level);
  if (!Object.hasOwn(mainAttribute, cls)) throw new RangeError('Clase desconocida');
  return Object.fromEntries(attributes.map(stat => [stat, stat === mainAttribute[cls] ? 15 + 2 * (level - 1) : 9 + level]));
}

export function evaluate({ cls, level, innate = innateAttributes(cls, level), equipment = [],
  passives = [], modifiers = [], paragon = {}, skill = {} }) {
  const k = mitigationConstant(level);
  if (!Object.hasOwn(mainAttribute, cls)) throw new RangeError('Clase desconocida');
  if (Object.keys(innate).length !== attributes.length) throw new RangeError('Atributos innatos incompletos');
  const raw = Object.fromEntries([...attributes, ...Object.keys(limits), 'health', 'weapon', 'flat',
    'additive', 'armor', 'resistance', 'dodgeRating'].map(stat => [stat, 0]));
  const breakdown = [];
  const ids = new Set();
  function add({ id, stat, value, category, source }) {
    if (![id, category, source].every(s => typeof s === 'string' && s.trim()) || ids.has(id) ||
        !Object.hasOwn(raw, stat) || !Number.isFinite(value) || value < 0) throw new RangeError('Modificador inválido o duplicado');
    ids.add(id);
    raw[stat] += value;
    if (!Number.isFinite(raw[stat])) throw new RangeError('Total fuera de rango');
    breakdown.push({ id, stat, value, category, source });
  }
  function contribute(category, source, stat, value) {
    add({ id: category + '/' + source + '/' + stat, stat, value, category, source });
  }
  for (const stat of attributes) contribute('innato', cls, stat, innate[stat]);
  for (const [stat, value] of Object.entries({ health: 90 + 4 * (level - 1), critChance: 0.05,
    critExtra: 0.50, attacksPerSecond: 1 })) contribute('base', cls, stat, value);

  const occupied = new Set();
  const itemIds = new Set();
  for (const input of equipment) {
    const item = verifyPiece(input);
    if (occupied.has(item.slot) || itemIds.has(item.id)) throw new RangeError('Pieza o ranura repetida');
    occupied.add(item.slot);
    itemIds.add(item.id);
    if (item.slot === 'arma') contribute('arma', item.id, 'weapon', item.weapon);
    for (const affix of item.affixes) add(affix);
  }
  for (const mod of [...passives, ...modifiers]) add(mod);
  for (const [category, points] of Object.entries(paragon)) {
    contribute('paragon', category, paragonStat[category], paragonBonus(category, points));
  }
  contribute('atributo', 'str', 'armor', raw.str);
  contribute('atributo', 'dex', 'dodgeRating', raw.dex);
  contribute('atributo', 'int', 'resistance', raw.int / 2);
  contribute('atributo', 'vit', 'health', 4 * raw.vit);
  contribute('atributo', mainAttribute[cls], 'additive', 0.0025 * raw[mainAttribute[cls]]);
  contribute('índice', 'dodgeRating', 'dodge', raw.dodgeRating / (raw.dodgeRating + 4 * k));

  raw.physicalMitigation = raw.armor / (raw.armor + k);
  raw.elementalMitigation = raw.resistance / (raw.resistance + k);
  const effective = { ...raw, physicalMitigation: mitigation(level, raw.armor, 'physical'),
    elementalMitigation: mitigation(level, raw.resistance, 'elemental') };
  for (const [stat, limit] of Object.entries(limits)) effective[stat] = Math.min(raw[stat], limit);
  const { coefficient = 1, hitsPerAttack = 1 } = skill;
  const offense = attack({ weapon: effective.weapon, flat: effective.flat, additive: effective.additive,
    coefficient, hitsPerAttack, attacksPerSecond: effective.attacksPerSecond,
    critChance: effective.critChance, critExtra: effective.critExtra });
  const hitsPerSecond = effective.attacksPerSecond * hitsPerAttack;
  return { raw, effective, derived: { ...offense, hitsPerSecond, maxHealth: effective.health }, breakdown };
}

export function compareEquipment(character, replacement) {
  const other = character.equipment.filter(item => item.slot !== replacement.slot);
  const before = evaluate(character);
  const after = evaluate({ ...character, equipment: [...other, replacement] });
  return { before, after, gainDps: after.derived.dps - before.derived.dps,
    gainHealth: after.derived.maxHealth - before.derived.maxHealth };
}
