import test from 'node:test';
import assert from 'node:assert/strict';
import {
  referencePower, difficulty, itemBudget, paragonBonus,
  xpUnit, minutesPerLevel, levelXp, paragonXp,
} from '../../js/balance-v2/core.mjs';

function close(actual, expected) {
  assert.ok(Math.abs(actual - expected) <= Math.max(1, Math.abs(expected)) * 1e-12,
    `Esperado ${expected}, obtenido ${actual}`);
}

test('referencias de poder y unidad de XP crecen del nivel 1 al 70', () => {
  assert.deepEqual(referencePower(1), { dps: 20, health: 130 });
  assert.equal(xpUnit(1), 10);
  close(referencePower(70).dps, 1542.2434417501136);
  close(referencePower(70).health, 3767.0812567779045);
  close(xpUnit(70), 149.72709952154403);
  for (let level = 2; level <= 70; level++) {
    const previous = referencePower(level - 1);
    close(referencePower(level).dps / previous.dps, 1.065);
    close(referencePower(level).health / previous.health, 1.05);
    close(xpUnit(level) / xpUnit(level - 1), 1.04);
  }
});

test('cuatro dificultades básicas y veinte Tormentos, campo por campo', () => {
  const basic = [[1, 1], [1.35, 1.15], [1.70, 1.30], [2.20, 1.50]];
  basic.forEach(([health, damage], i) => {
    assert.deepEqual(difficulty(i), { health, damage, xp: damage, gold: damage, maxItemLevel: 70 });
  });
  let health = 2.2, damage = 1.5;
  for (let tier = 1; tier <= 20; tier++) {
    health *= 1.25;
    damage *= 1.18;
    const values = difficulty(tier + 3);
    close(values.health, health);
    close(values.damage, damage);
    close(values.xp, (15 + 2 * tier) / 10);
    close(values.gold, (150 + 15 * tier) / 100);
    assert.equal(values.maxItemLevel, 70 + 3 * tier);
  }
  difficulty(0).health = 500;
  assert.equal(difficulty(0).health, 1);
});

test('presupuestos de objetos con escala unitaria común en iLvl 70', () => {
  close(itemBudget(1).offense, 0.012968121282658408);
  close(itemBudget(1).health, 0.03450947594137983);
  assert.deepEqual(itemBudget(70), { offense: 1, health: 1 });
  assert.deepEqual(itemBudget(71), { offense: 1.075, health: 1.055 });
  close(itemBudget(130).offense, 76.64924036085361);
  close(itemBudget(130).health, 24.83977044509484);
  for (let i = 2; i <= 130; i++) {
    close(itemBudget(i).offense / itemBudget(i - 1).offense, i <= 70 ? 1.065 : 1.075);
    close(itemBudget(i).health / itemBudget(i - 1).health, i <= 70 ? 1.05 : 1.055);
  }
});

test('Paragon parte de cero, alcanza medio máximo en 100 y decrece su ganancia marginal', () => {
  for (const [category, cap] of Object.entries({
    ofensiva: 0.30, defensiva: 0.25, utilidad: 0.20, dominio: 0.15,
  })) {
    assert.equal(paragonBonus(category, 0), 0);
    assert.equal(paragonBonus(category, 100), cap / 2);
    let previousGain = Infinity;
    for (let n = 1; n <= 1000; n++) {
      const gain = paragonBonus(category, n) - paragonBonus(category, n - 1);
      assert.ok(gain > 0 && gain < previousGain);
      close(gain, 100 * cap / ((n + 99) * (n + 100)));
      previousGain = gain;
    }
    const last = paragonBonus(category, Number.MAX_SAFE_INTEGER);
    assert.ok(last < cap && last >= paragonBonus(category, Number.MAX_SAFE_INTEGER - 1));
    close(last, cap);
  }
});

test('variar rango y puntos conserva referencia enemiga e iLvl para todo Tormento', () => {
  for (let index = 4; index <= 23; index++) {
    const base = referencePower(70);
    const rules = difficulty(index);
    for (const rank of [0, 100, 3000, Number.MAX_SAFE_INTEGER]) {
      paragonXp(rank);
      paragonBonus('ofensiva', rank);
      assert.deepEqual(referencePower(70), base);
      assert.deepEqual(difficulty(index), rules);
      assert.equal(rules.maxItemLevel, 70 + 3 * (index - 3));
    }
  }
});

test('69 ascensos con sus bandas, redondeo y duración a tasa de referencia', () => {
  const counts = [9, 10, 15, 15, 10, 10];
  const minutes = [7, 9.9, 11.4, 13.8, 16.2, 19.8];
  let level = 1, scheduled = 0, elapsed = 0, previousXp = 0;
  for (const [band, count] of counts.entries()) {
    for (let i = 0; i < count; i++, level++) {
      assert.equal(minutesPerLevel(level), minutes[band]);
      const rate = 24 * xpUnit(level);
      const required = levelXp(level);
      assert.equal(required, Math.round(rate * minutes[band]));
      assert.ok(Number.isSafeInteger(required) && required > previousXp);
      elapsed += required / rate;
      scheduled += minutes[band];
      previousXp = required;
    }
  }
  assert.equal(level, 70);
  assert.equal(levelXp(1), 1680);
  assert.equal(levelXp(69), 68414);
  close(scheduled, 900);
  close(elapsed, 899.9952827765864);
});

test('XP de Paragon redondeada, creciente y entera segura hasta el límite admitido', () => {
  for (const [p, xp] of [[0, 35935], [1, 36168], [100, 56387], [1000000, 14306714],
    [Number.MAX_SAFE_INTEGER, 42266375198714]]) {
    assert.equal(paragonXp(p), xp);
    assert.ok(Number.isSafeInteger(paragonXp(p)));
  }
  for (let p = 1; p <= 1000; p++) assert.ok(paragonXp(p) > paragonXp(p - 1));
  assert.ok(paragonXp(Number.MAX_SAFE_INTEGER) >= paragonXp(Number.MAX_SAFE_INTEGER - 1));
});

test('todas las entradas numéricas exigen enteros seguros en su dominio', () => {
  const domains = [
    [referencePower, 1, 70], [difficulty, 0, 23], [itemBudget, 1, 130],
    [xpUnit, 1, 70], [minutesPerLevel, 1, 69], [levelXp, 1, 69],
    [p => paragonBonus('dominio', p), 0, Number.MAX_SAFE_INTEGER],
    [paragonXp, 0, Number.MAX_SAFE_INTEGER],
  ];
  for (const [fn, min, max] of domains) {
    for (const invalid of [-1, min - 1, max + 1, NaN, Infinity, -Infinity, 1.5, '1', null, undefined]) {
      assert.throws(() => fn(invalid), RangeError);
    }
  }
  for (const invalid of ['otra', 'constructor', null, 0]) {
    assert.throws(() => paragonBonus(invalid, 0), RangeError);
  }
});
