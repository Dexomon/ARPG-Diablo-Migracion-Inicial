import assert from 'node:assert/strict';
import test from 'node:test';
import { createHash } from 'node:crypto';
import { attack, defense, mitigation, enemy, encounterXp } from '../../js/balance-v2/encounters.mjs';
import { comparison, scenarios, report } from '../../tools/balance-v2/lab.mjs';

function close(x, y) { assert.ok(Math.abs(x - y) < 1e-9 * Math.max(1, Math.abs(y)), `${x} ≠ ${y}`); }

test('impacto, crítico, esperanza y DPS con categoría aditiva común', () => {
  const hit = attack({ weapon: 40, flat: 10, mainStat: 100, additive: 0.25, coefficient: 2,
    special: 2, critChance: 0.6, critExtra: 2, hitsPerSecond: 3 });
  close(hit.raw, 300); close(hit.critical, 900); close(hit.expected, 660); close(hit.dps, 1980);
  assert.equal(attack({ weapon: 50, hitsPerSecond: 0 }).dps, 0);
});

test('cada componente usa su índice, tope y nivel', () => {
  close(mitigation(70, 100 * 1.04 ** 69, 'physical'), 0.5);
  close(mitigation(1, 900, 'physical'), 0.6);
  close(mitigation(1, 900, 'elemental'), 0.5);
  const mixed = defense({ level: 1, physical: 100, elemental: 200, armor: 100, resistance: 0, health: 100 });
  close(mixed.hit, 250);
});

test('escudo entre ambos resultados de bloqueo, esquiva y EHP de reserva única', () => {
  const d = defense({ level: 1, physical: 100, health: 120, shield: 60, reduction: 0.25, dodge: 0.25, block: 0.30 });
  close(d.hit, 75); close(d.blockedHit, 52.5); close(d.normalLoss, 15); close(d.blockedLoss, 0);
  close(d.expectedLoss, 0.75 * 0.7 * 15); close(d.effectiveHealth, 180 / (0.75 * 0.75 * 0.91));
});

test('límites ordinarios, datos no finitos, desbordamiento y dominios', () => {
  for (const field of ['critChance', 'critExtra', 'hitsPerSecond']) {
    assert.throws(() => attack({ weapon: 1, [field]: {critChance: 0.61, critExtra: 2.01, hitsPerSecond: 3.01}[field] }), RangeError);
  }
  for (const [key, value] of Object.entries({ reduction: 0.26, block: 0.31, dodge: 0.26, shield: -1, armor: NaN, resistance: Infinity })) {
    assert.throws(() => defense({ level: 1, physical: 1, health: 1, [key]: value }), RangeError);
  }
  assert.throws(() => attack({ weapon: Number.MAX_VALUE, coefficient: 2 }), RangeError);
  assert.throws(() => mitigation(0, 1, 'physical'), RangeError);
  assert.throws(() => mitigation(1, 1, 'otra'), RangeError);
  assert.throws(() => enemy(1, 0, 'constructor'), RangeError);
  assert.throws(() => enemy(1, 24, 'normal'), RangeError);
  assert.throws(() => encounterXp(enemy(1, 0, 'normal'), 1.5), RangeError);
  assert.throws(() => encounterXp(enemy(1, 0, 'normal'), 1, -1), RangeError);
});

test('siete arquetipos con referencias independientes y contexto congelado', () => {
  const names = ['frágil','normal','resistente','élite','minijefe','jefe','jefe de acto'];
  for (const [i, name] of names.entries()) {
    const e = enemy(1, 3, name);
    close(e.health, [16,44,100,240,600,1200,2000][i] * 2.2);
    close(e.damage, [3.9,7.8,13,15.6,19.5,23.4,26][i] * 1.5);
    close(e.xpBase, [6,10,20,40,100,200,400][i] * 1.5);
    assert.ok(Object.isFrozen(e));
    assert.deepEqual(enemy(1, 3, name, { paragon: 9999 }), e);
  }
});

test('XP fraccional, gracia de tres niveles, penalización y tope de nivel', () => {
  const e = enemy(20, 1, 'frágil');
  const base = 10 * 1.04 ** 19 * 0.6 * 1.15;
  for (const level of [1, 20, 23]) close(encounterXp(e, level), base);
  close(encounterXp(e, 24, 2), base * 11 / 12 * 2);
  close(encounterXp(e, 29), base / 2);
  assert.equal(encounterXp(e, 35), 0);
  assert.equal(encounterXp(e, 70), 0);
  const end = enemy(65, 23, 'jefe');
  close(encounterXp(end, 1000), end.xpBase * 10 / 12);
});

test('matriz completa y coherencia de tiempos, premio y defensa', () => {
  const rows = [...scenarios()];
  assert.equal(rows.length, 7 * 7 * 4 * (4 * 2 + 20 * 4));
  const row = rows.find(r => r.level === 1 && r.index === 3 && r.archetype === 'normal' && r.profile === 'máximo' && r.build === 2);
  close(row.dps, 40); close(row.seconds, 2.42); close(row.minutesToAdvance, 1680 / 15 * 2.42 / 60);
  close(row.expectedLoss, 7.8 * 1.5 * 0.5 * 0.75 * 0.91);
  assert.equal(row.band, 'en banda');
  for (const row of rows) {
    assert.ok(Object.values(row).every(v => typeof v !== 'number' || Number.isFinite(v)));
    close(row.seconds * row.dps, enemy(row.level, row.index, row.archetype).health);
  }
  const v1 = [...comparison()];
  close(v1[4].v1Health, 1.8 ** 4 * 1.15); close(v1[23].v1Xp, 251);
});

test('ambos informes se reproducen byte a byte', () => {
  for (const rows of [scenarios, comparison]) {
    const digest = () => createHash('sha256').update(report(rows())).digest('hex');
    assert.equal(digest(), digest());
  }
});
