import test from 'node:test';
import assert from 'node:assert/strict';
import { evaluate, innateAttributes, compareEquipment } from '../../js/balance-v2/character.mjs';
import { piece, pieceBudget } from '../../js/balance-v2/equipment.mjs';
import { attack, mitigationConstant } from '../../js/balance-v2/encounters.mjs';
import { fixtures } from '../../tools/balance-v2/fixtures.mjs';
import { equippedScenarios } from '../../tools/balance-v2/equipped-lab.mjs';

const bare = { cls: 'guerrero', level: 1, equipment: [] };
function mod(stat, value, id = stat) {
  return { id, stat, value, category: 'pasiva', source: 'prueba' };
}
function close(a, b) { assert.ok(Math.abs(a - b) <= 1e-10 * Math.max(1, Math.abs(b)), `${a} ≠ ${b}`); }
function weapon(ilvl, rarity = 'común', allocation = {}) {
  return piece({ slot: 'arma', ilvl, rarity, id: 'espada', allocation });
}

test('siete clases, cuatro atributos y conversión explicable en orden', () => {
  const expected = { guerrero: 'str', paladín: 'str', arcanista: 'int', nigromante: 'int',
    cazador: 'dex', asesino: 'dex', monje: 'dex' };
  for (const [cls, main] of Object.entries(expected)) {
    const { raw, breakdown } = evaluate({ cls, level: 70, modifiers: [mod(main, 20)] });
    for (const stat of ['str', 'dex', 'int', 'vit']) assert.equal(raw[stat], stat === main ? 173 : 79);
    close(raw.additive, 0.4325);
    close(raw.armor, raw.str);
    close(raw.resistance, raw.int * 0.5);
    close(raw.dodge, raw.dex / (raw.dex + 4 * mitigationConstant(70)));
    close(raw.health, 90 + 4 * 69 + 79 * 4);
    for (const stat of ['health', 'armor', main, 'additive']) {
      close(breakdown.filter(m => m.stat === stat).reduce((sum, m) => sum + m.value, 0), raw[stat]);
    }
  }
  close(evaluate(bare).raw.health, 130);
});

test('límites conservan el bruto y distinguen ataques de impactos', () => {
  const limits = { critChance: 0.60, critExtra: 2, attacksPerSecond: 3, reduction: 0.25,
    block: 0.30, dodge: 0.25, cooldown: 0.40, resourceCost: 0.35 };
  const character = { ...bare, equipment: [weapon(70)], modifiers: Object.keys(limits).map(stat => mod(stat, 10)),
    passives: [mod('armor', 10000), mod('resistance', 10000)], skill: { hitsPerAttack: 4 } };
  const { raw, effective, derived } = evaluate(character);
  for (const [stat, limit] of Object.entries(limits)) {
    assert.ok(raw[stat] > limit);
    assert.equal(effective[stat], limit);
  }
  assert.equal(effective.physicalMitigation, 0.60);
  assert.equal(effective.elementalMitigation, 0.50);
  assert.ok(raw.physicalMitigation > 0.60 && raw.elementalMitigation > 0.50);
  assert.equal(derived.hitsPerSecond, 12);
  close(derived.dps, derived.expected * 12);
  assert.throws(() => attack({ weapon: 1, hitsPerAttack: 1.5 }), RangeError);
});

test('presupuesto independiente de daño base, escalas aplicadas una sola vez', () => {
  const common = weapon(70, 'común', { vit: 10, str: 20, critChance: 70 });
  const advanced = weapon(71, 'legendario', { vit: 10, str: 20, critChance: 70 });
  close(common.weapon, 0.2 * 1542.2434417501136);
  close(advanced.weapon, common.weapon * 1.075);
  close(weapon(70, 'mítico').weapon, common.weapon);
  close(advanced.affixes[0].value, 5 * 1.055);
  assert.deepEqual(advanced.affixes.slice(1), common.affixes.slice(1));
  close(pieceBudget('pecho', 'poco común'), 108);
  close(pieceBudget('anillo', 'épico'), 72);
  assert.throws(() => weapon(70, 'primordial'), RangeError);
  assert.throws(() => weapon(70, 'común', { str: 101 }), RangeError);
  assert.throws(() => evaluate({ ...bare, equipment: [{ ...common, weapon: 1 }] }), RangeError);
});

test('fuentes externas y Paragon se cuentan una vez, con IDs únicos', () => {
  const passive = mod('str', 5);
  const c = { ...bare, passives: [passive], paragon: { ofensiva: 100, defensiva: 100, utilidad: 100, dominio: 100 } };
  const { raw, breakdown } = evaluate(c);
  close(raw.additive, 20 * 0.0025 + 0.15); close(raw.reduction, 0.125);
  close(raw.resourceCost, 0.1); close(raw.cooldown, 0.075);
  assert.equal(breakdown.filter(m => m.category === 'paragon').length, 4);
  assert.throws(() => evaluate({ ...c, modifiers: [passive] }), RangeError);
  assert.throws(() => evaluate({ ...bare, equipment: [weapon(1), weapon(2)] }), RangeError);
});

test('pureza, fixtures independientes y mejora aislada', () => {
  const all = [...fixtures()];
  assert.equal(new Set(all.map(f => [f.character.cls, f.stage, f.profile].join('/'))).size, 168);
  for (const { character } of all) {
    const copy = structuredClone(character);
    const original = evaluate(character);
    const other = evaluate(character);
    other.breakdown[0].value = 999;
    assert.deepEqual(evaluate(character), original);
    const old = character.equipment[0];
    const allocation = Object.fromEntries(old.affixes.map(a => [a.stat, a.points]));
    const low = Math.min(129, old.ilvl);
    const lower = piece({ ...old, ilvl: low, allocation });
    const higher = piece({ ...old, ilvl: low + 1, allocation });
    const gain = compareEquipment({ ...character, equipment: [lower, ...character.equipment.slice(1)] }, higher);
    assert.ok(gain.gainDps > 0 && gain.gainHealth >= 0);
    assert.deepEqual(character, copy);
  }
  assert.deepEqual([...fixtures()], all);
});

test('dominios y resultados no finitos se rechazan', () => {
  for (const invalid of [NaN, Infinity, -1, '5']) {
    assert.throws(() => evaluate({ ...bare, modifiers: [mod('health', invalid)] }), RangeError);
  }
  for (const input of [{ cls: 'constructor' }, { level: 71 }, { innate: {} }, { paragon: { ofensiva: -1 } },
    { modifiers: [mod('vit', Number.MAX_VALUE)] }, { modifiers: [mod('inexistente', 1)] }]) {
    assert.throws(() => evaluate({ ...bare, ...input }), RangeError);
  }
  assert.throws(() => innateAttributes('otro', 1), RangeError);
});

test('informe determinista con progresión, estrés y bandas de 007B', () => {
  const rows = [...equippedScenarios()];
  assert.equal(rows.length, 1260);
  assert.deepEqual(rows, [...equippedScenarios()]);
  assert.equal(rows.filter(r => r.context === 'progresión').length, 672);
  const row = rows.find(r => r.cls === 'guerrero' && r.stage === 'Maestro' && r.profile === 'ofensiva'
    && r.context === 'progresión' && r.archetype === 'normal');
  close(row.seconds, 1542.2434417501136 * 2.2 * 2.2 / row.dps);
  assert.equal(row.band, 'lento');
  for (const r of rows) assert.ok(Object.values(r).every(v => typeof v !== 'number' || Number.isFinite(v)));
});

test('evaluación sin lecturas de estado del juego, navegador ni azar', () => {
  const character = [...fixtures()][17].character;
  const expected = evaluate(character);
  const keys = ['S', 'document', 'localStorage', 'THREE'];
  const saved = keys.map(key => Object.getOwnPropertyDescriptor(globalThis, key));
  const random = Math.random;
  const forbidden = () => { throw new Error('Dependencia ambiental'); };
  try {
    for (const key of keys) Object.defineProperty(globalThis, key, { configurable: true, get: forbidden });
    Math.random = forbidden;
    assert.deepEqual(evaluate(character), expected);
  } finally {
    Math.random = random;
    for (const [index, key] of keys.entries()) {
      if (saved[index]) Object.defineProperty(globalThis, key, saved[index]);
      else delete globalThis[key];
    }
  }
});
