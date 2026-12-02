import { itemBudget, referencePower } from './core.mjs';

const rarityFactor = Object.freeze({ común: 1, 'poco común': 1.08, épico: 1.20, legendario: 1.30, mítico: 1.40 });
const slotPoints = Object.freeze({ arma: 100, casco: 70, pecho: 100, guantes: 70, botas: 60, anillo: 60, amuleto: 80 });
export const slots = Object.freeze(Object.keys(slotPoints));

// Unidades entregadas por punto gastado. Una compra puede consumir puntos fraccionarios.
const yields = Object.freeze({ str: 0.5, dex: 0.5, int: 0.5, vit: 0.5, health: 2,
  armor: 2, resistance: 1, additive: 0.002, critChance: 0.001, critExtra: 0.004,
  attacksPerSecond: 0.002, reduction: 0.0005, block: 0.001, cooldown: 0.001, resourceCost: 0.001 });

export function pieceBudget(slot, rarity) {
  if (!Object.hasOwn(slotPoints, slot) || !Object.hasOwn(rarityFactor, rarity)) throw new RangeError('Ranura o rareza inválida');
  return slotPoints[slot] * rarityFactor[rarity];
}

export function piece({ slot, ilvl, rarity, id, allocation }) {
  if (typeof id !== 'string' || !id.trim()) throw new RangeError('Identificador de pieza vacío');
  const budget = pieceBudget(slot, rarity);
  const scale = itemBudget(ilvl);
  let spent = 0;
  const affixes = Object.entries(allocation).map(([stat, points]) => {
    if (!Object.hasOwn(yields, stat) || !Number.isFinite(points) || points < 0) throw new RangeError('Compra de afijo inválida');
    spent += points;
    const defensive = ['vit', 'health', 'armor', 'resistance'].includes(stat);
    const value = points * yields[stat] * (defensive ? scale.health : 1);
    return { id: id + '/' + stat, stat, points, value, category: 'afijo', source: id };
  });
  if (spent > budget + 1e-10) throw new RangeError('Presupuesto excedido');
  const weapon = slot === 'arma' ? 0.20 * referencePower(70).dps * scale.offense : 0;
  return { slot, ilvl, rarity, id, budget, spent, affixes, weapon };
}

// Validar también piezas recibidas como JSON: procedencia, compras y valores derivados.
export function verifyPiece(item) {
  if (!Array.isArray(item.affixes)) throw new RangeError('Lista de afijos inválida');
  const allocation = Object.fromEntries(item.affixes.map(a => [a.stat, a.points]));
  const canonical = piece({ ...item, allocation });
  if (item.affixes.length !== canonical.affixes.length ||
      ['budget', 'spent', 'weapon'].some(k => item[k] !== canonical[k])) throw new RangeError('Pieza incoherente');
  for (const [i, affix] of canonical.affixes.entries()) {
    if (Object.keys(affix).some(k => affix[k] !== item.affixes[i][k])) throw new RangeError('Afijo incoherente');
  }
  return canonical;
}
