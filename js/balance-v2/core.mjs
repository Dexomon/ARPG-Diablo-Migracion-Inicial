const maxLevel = 70;
const basicDifficulties = [
  { health: 1, damage: 1, xp: 1, gold: 1 },
  { health: 1.35, damage: 1.15, xp: 1.15, gold: 1.15 },
  { health: 1.70, damage: 1.30, xp: 1.30, gold: 1.30 },
  { health: 2.20, damage: 1.50, xp: 1.50, gold: 1.50 },
];

const paragonCaps = new Map([
  ['ofensiva', 0.30],
  ['defensiva', 0.25],
  ['utilidad', 0.20],
  ['dominio', 0.15],
]);

function requireInteger(name, value, min, max) {
  if (!Number.isSafeInteger(value) || value < min || value > max) {
    throw new RangeError(`${name} debe ser un entero seguro entre ${min} y ${max}`);
  }
}

export function referencePower(level) {
  requireInteger('level', level, 1, maxLevel);
  return { dps: 20 * 1.065 ** (level - 1), health: 130 * 1.05 ** (level - 1) };
}

export function difficulty(index) {
  requireInteger('index', index, 0, 23);
  if (index < basicDifficulties.length) return { ...basicDifficulties[index], maxItemLevel: maxLevel };

  const tier = index - 3;
  return {
    health: 2.2 * 1.25 ** tier,
    damage: 1.5 * 1.18 ** tier,
    xp: 1.5 + 0.2 * tier,
    gold: 1.5 + 0.15 * tier,
    maxItemLevel: maxLevel + 3 * tier,
  };
}

export function itemBudget(itemLevel) {
  requireInteger('itemLevel', itemLevel, 1, 130);
  const exponent = itemLevel - maxLevel;
  const advanced = itemLevel > maxLevel;
  return {
    offense: (advanced ? 1.075 : 1.065) ** exponent,
    health: (advanced ? 1.055 : 1.05) ** exponent,
  };
}

export function paragonBonus(category, points) {
  requireInteger('points', points, 0, Number.MAX_SAFE_INTEGER);
  if (!paragonCaps.has(category)) throw new RangeError('Categoría de Paragon desconocida');
  // Calcular por complemento cerca de la asíntota evita multiplicar contadores grandes.
  const fraction = points <= 100 ? points / (points + 100) : 1 - 100 / (points + 100);
  return paragonCaps.get(category) * fraction;
}

export function xpUnit(level) {
  requireInteger('level', level, 1, maxLevel);
  return 10 * 1.04 ** (level - 1);
}

export function minutesPerLevel(level) {
  requireInteger('level', level, 1, maxLevel - 1);
  if (level <= 9) return 7;
  if (level <= 19) return 9.9;
  if (level <= 34) return 11.4;
  if (level <= 49) return 13.8;
  if (level <= 59) return 16.2;
  return 19.8;
}

export function levelXp(level) {
  return Math.round(24 * xpUnit(level) * minutesPerLevel(level));
}

export function paragonXp(rank) {
  requireInteger('rank', rank, 0, Number.MAX_SAFE_INTEGER);
  return Math.round(240 * xpUnit(maxLevel) * (1 + rank / 100) ** 0.65);
}
