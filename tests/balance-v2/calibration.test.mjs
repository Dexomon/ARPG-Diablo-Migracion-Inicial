import test from 'node:test';
import assert from 'node:assert/strict';
import { itemBudget, referencePower } from '../../js/balance-v2/core.mjs';
import { piece } from '../../js/balance-v2/equipment.mjs';
import { evaluate } from '../../js/balance-v2/character.mjs';
import { candidate, evaluateCalibrated, skillDamage, simulateRotation, syntheticSkills } from '../../js/balance-v2/calibration.mjs';
import { calibrationRows, baselineRows, summary, calibrationFixtures } from '../../tools/balance-v2/calibration-lab.mjs';

const fixture = [...calibrationFixtures()].find(f => f.character.cls === 'guerrero' && f.stage === 'Maestro' && f.profile === 'equilibrada').character;
const close = (a, b) => assert.ok(Math.abs(a - b) <= 1e-9 * Math.max(1, Math.abs(b)), `${a} != ${b}`);
const replacement = (item, ilvl) => piece({ ...item, ilvl, allocation: Object.fromEntries(item.affixes.map(a => [a.stat, a.points])) });

test('Paragon restaurado, sin alterar mitigación ni coste ni enfriamiento', () => {
  const a = evaluateCalibrated(fixture);
  const b = evaluateCalibrated({ ...fixture, paragon: { ofensiva: 100, defensiva: 100, utilidad: 100, dominio: 100 } });
  close(b.raw.additive - a.raw.additive, .15);
  close(b.raw.healthPct, .125); close(b.derived.maxHealth / a.derived.maxHealth, 1.125);
  close(b.raw.resourceGeneration, .10); close(b.raw.skillDamage, .075);
  for (const key of ['reduction', 'resourceCost', 'cooldown', 'armor', 'weapon']) assert.equal(a.raw[key], b.raw[key]);
  const sources = b.breakdown.filter(m => m.category === 'paragon');
  assert.equal(sources.length, 4);
  close(skillDamage(b, syntheticSkills.basic).damagePerUse / skillDamage(a, syntheticSkills.basic).damagePerUse,
    (1 + a.raw.additive + .15 + .075) / (1 + a.raw.additive));
});

test('base de armadura garantizada y escala de vida aplicada una sola vez', () => {
  const chest = piece({ slot: 'pecho', id: 'coraza', ilvl: 70, rarity: 'legendario', allocation: { str: 130 } });
  const bare = { cls: 'guerrero', level: 70, equipment: [chest] };
  const a = evaluateCalibrated(bare), b = evaluateCalibrated({ ...bare, equipment: [replacement(chest, 71)] });
  const healthBase = .40 * referencePower(70).health * candidate.armorHealth;
  close(a.breakdown.find(m => m.id === 'base-pieza/coraza/health').value, healthBase);
  close(b.derived.maxHealth - a.derived.maxHealth, healthBase * (itemBudget(71).health - 1));
  assert.ok(a.effective.armor > a.raw.str);
  close(a.derived.maxHealth, a.breakdown.filter(m => m.stat === 'health').reduce((t, m) => t + m.value, 0));
});

test('DPS de arma, daño por impacto y velocidad base separados', () => {
  const a = evaluateCalibrated(fixture, {}, { baseAPS: 1 });
  const b = evaluateCalibrated(fixture, {}, { baseAPS: 2 });
  close(a.derived.baseWeaponDps, b.derived.baseWeaponDps);
  close(a.raw.weapon, 2 * b.raw.weapon);
  close(b.raw.attacksPerSecond - a.raw.attacksPerSecond, 1);
  close(a.derived.baseWeaponDps, .5 * referencePower(70).dps);
  close(a.raw.weapon, a.breakdown.filter(m => m.stat === 'weapon').reduce((t,m) => t+m.value, 0));
});

test('coeficiente total multiimpacto no se multiplica dos veces', () => {
  const s = evaluateCalibrated(fixture);
  const one = skillDamage(s, { coefficient: 3.3, coefficientMode: 'total', hits: 1 });
  const four = skillDamage(s, { coefficient: 3.3, coefficientMode: 'total', hits: 4 });
  const per = skillDamage(s, { coefficient: .825, coefficientMode: 'perHit', hits: 4 });
  close(one.damagePerUse, four.damagePerUse); close(four.dps, per.dps);
  assert.throws(() => skillDamage(s, { coefficient: 1, hits: 2 }), RangeError);
  assert.throws(() => skillDamage(s, { coefficient: 1, coefficientMode: 'total', hits: 0 }), RangeError);
});

test('rotación consume recursos y respeta enfriamientos, sin multiplicador oculto', () => {
  const s = evaluateCalibrated(fixture);
  const r = simulateRotation(s, { seconds: 120, uptime: .90 });
  close(r.total, r.basicUses * skillDamage(s, syntheticSkills.basic).damagePerUse + r.mainUses * skillDamage(s, syntheticSkills.main).damagePerUse);
  assert.ok(r.basicUses * 20 >= r.mainUses * 30);
  assert.ok(r.resource >= 0 && r.resource <= 100);
  assert.ok(r.mainUses > 0);
  const alone = simulateRotation(s, { mode: 'main' });
  assert.equal(alone.mainUses, 3); assert.ok(alone.idle > 0);
  const multi = simulateRotation(s, { mode: 'multi' });
  assert.ok(multi.mainUses <= 80);
  assert.deepEqual(r, simulateRotation(s, { seconds: 120, uptime: .90 }));
});

test('catálogo por ranura y datos inválidos', () => {
  const invalid = piece({ id: 'bota', slot: 'botas', ilvl: 70, rarity: 'legendario', allocation: { cooldown: 10 } });
  assert.throws(() => evaluateCalibrated({ ...fixture, equipment: [invalid] }), RangeError);
  for (const value of [NaN, Infinity, -1]) assert.throws(() => evaluateCalibrated(fixture, { weaponAnchor: value }), RangeError);
  assert.throws(() => evaluateCalibrated(fixture, { typo: 1 }), RangeError);
  assert.throws(() => evaluateCalibrated({ ...fixture, paragon: { ofensiva: -1 } }), RangeError);
  assert.throws(() => evaluateCalibrated({ ...fixture, modifiers: [{ id: 'huge', stat: 'healthPct', value: Number.MAX_VALUE, source: 'test', category: 'pasiva' }] }), RangeError);
});

test('pureza, mejora aislada e independencia de la referencia histórica', () => {
  const copy = structuredClone(fixture), old = evaluate(fixture);
  const s = evaluateCalibrated(fixture);
  const equipment = fixture.equipment.map(i => i.slot === 'arma' ? replacement(i, 71) : i);
  const better = evaluateCalibrated({ ...fixture, equipment });
  assert.ok(skillDamage(better, syntheticSkills.basic).dps > skillDamage(s, syntheticSkills.basic).dps);
  assert.ok(better.derived.maxHealth >= s.derived.maxHealth);
  assert.deepEqual(evaluateCalibrated(fixture), s);
  assert.deepEqual(fixture, copy); assert.deepEqual(evaluate(fixture), old);
  const before = [...baselineRows()].find(r => r.cls === 'guerrero' && r.profile === 'ofensiva' && r.stage === 'Maestro');
  assert.equal(Number(before.dps.toFixed(2)), 752.19);
});

test('matriz completa, bandas y supervivencia por golpe conectado', () => {
  const rows = [...calibrationRows()];
  assert.equal(rows.length, 11340);
  assert.equal([...baselineRows()].length, 168);
  assert.equal([...calibrationFixtures()].length, 189);
  assert.ok(rows.every(row => Object.values(row).every(v => typeof v !== 'number' || Number.isFinite(v))));
  const selected = summary(rows).find(g => g.anchor === .5 && g.defense === 'candidate');
  assert.equal(selected.total, 63); assert.equal(selected.both, 63);
  const previous = rows.find(r => r.cls === 'guerrero' && r.stage === 'TXX' && r.profile === 'equilibrada' && r.variant === 'previous' && r.anchor === .5 && r.defense === 'candidate');
  const max = rows.find(r => r.cls === previous.cls && r.stage === previous.stage && r.profile === previous.profile && r.variant === 'max' && r.anchor === previous.anchor && r.defense === previous.defense);
  assert.ok(previous.normal > max.normal && previous.health < max.health);
  assert.ok(max.survives && max.connected < max.health && max.elementalConnected < max.health);
  assert.deepEqual(rows, [...calibrationRows()]);
});
