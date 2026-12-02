import { difficulty, referencePower, xpUnit } from './core.mjs';

function amount(name, value, max = Number.MAX_VALUE) {
  if (!Number.isFinite(value) || value < 0 || value > max) {
    throw new RangeError(`${name} fuera de dominio`);
  }
  return value;
}

export function attack({ weapon, flat = 0, coefficient = 1, mainStat = 0, additive = 0,
  special = 1, critChance = 0, critExtra = 0, hitsPerSecond, attacksPerSecond = hitsPerSecond ?? 1, hitsPerAttack = 1 }) {
  amount('critChance', critChance, 0.6);
  amount('critExtra', critExtra, 2);
  amount('attacksPerSecond', attacksPerSecond, 3);
  if (hitsPerSecond !== undefined && hitsPerSecond !== attacksPerSecond) throw new RangeError('Cadencia ambigua');
  if (!Number.isSafeInteger(hitsPerAttack) || hitsPerAttack < 1) throw new RangeError('Impactos por ataque inválidos');
  const base = amount('weapon', weapon) + amount('flat', flat);
  const bonus = amount('additive', additive) + 0.0025 * amount('mainStat', mainStat);
  const raw = amount('raw', base * amount('coefficient', coefficient) * (1 + bonus) * amount('special', special));
  const critical = amount('critical', raw * (1 + critExtra));
  const expected = amount('expected', raw * (1 + critChance * critExtra));
  return { raw, critical, expected, dps: amount('dps', expected * attacksPerSecond * hitsPerAttack) };
}

export function mitigationConstant(level) {
  if (!Number.isInteger(level) || level < 1 || level > 70) throw new RangeError('Nivel inválido');
  return 100 * 1.04 ** (level - 1);
}

export function mitigation(level, rating, type) {
  const k = mitigationConstant(level);
  amount('rating', rating);
  if (type !== 'physical' && type !== 'elemental') throw new RangeError('Tipo de daño desconocido');
  return Math.min(type === 'physical' ? 0.6 : 0.5, rating / (rating + k));
}

export function defense({ level, physical = 0, elemental = 0, armor = 0, resistance = 0,
  reduction = 0, block = 0, dodge = 0, shield = 0, health }) {
  amount('reduction', reduction, 0.25);
  amount('block', block, 0.30);
  amount('dodge', dodge, 0.25);
  amount('shield', shield);
  amount('health', health);
  const incoming = amount('incoming', amount('physical', physical) + amount('elemental', elemental));
  if (incoming === 0) throw new RangeError('Se requiere un impacto positivo para definir su mezcla');
  const afterArmor = physical * (1 - mitigation(level, armor, 'physical'))
    + elemental * (1 - mitigation(level, resistance, 'elemental'));
  const hit = afterArmor * (1 - reduction);
  const blockedHit = hit * 0.7;
  const normalLoss = Math.max(0, hit - shield);
  const blockedLoss = Math.max(0, blockedHit - shield);
  const expectedLoss = (1 - dodge) * ((1 - block) * normalLoss + block * blockedLoss);
  const fraction = (afterArmor / incoming) * (1 - reduction) * (1 - dodge) * (1 - 0.3 * block);
  return { hit, blockedHit, normalLoss, blockedLoss, expectedLoss,
    effectiveHealth: amount('effectiveHealth', (health + shield) / fraction) };
}

const archetypes = new Map([
  ['frágil', [0.8, 0.03, 0.6]], ['normal', [2.2, 0.06, 1]],
  ['resistente', [5, 0.10, 2]], ['élite', [12, 0.12, 4]],
  ['minijefe', [30, 0.15, 10]], ['jefe', [60, 0.18, 20]],
  ['jefe de acto', [100, 0.20, 40]],
]);
export const archetypeNames = Object.freeze([...archetypes.keys()]);

export function enemy(level, difficultyIndex, archetype) {
  if (!archetypes.has(archetype)) throw new RangeError('Arquetipo desconocido');
  const [lifeFactor, damageFactor, units] = archetypes.get(archetype);
  const ref = referencePower(level);
  const rules = difficulty(difficultyIndex);
  return Object.freeze({ level, difficultyIndex, archetype, health: ref.dps * lifeFactor * rules.health,
    damage: ref.health * damageFactor * rules.damage, xpBase: xpUnit(level) * units * rules.xp });
}

export function encounterXp(encounter, playerLevel, bonusFactor = 1) {
  if (!Number.isSafeInteger(playerLevel) || playerLevel < 1) throw new RangeError('Nivel de jugador inválido');
  xpUnit(encounter.level);
  const gap = Math.max(0, Math.min(70, playerLevel) - encounter.level - 3);
  return amount('xp', amount('xpBase', encounter.xpBase) * Math.max(0, 1 - gap / 12)
    * amount('bonusFactor', bonusFactor));
}
