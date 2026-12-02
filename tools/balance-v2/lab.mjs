import { pathToFileURL } from 'node:url';
import { difficulty, itemBudget, levelXp, paragonXp, referencePower } from '../../js/balance-v2/core.mjs';
import { archetypeNames, mitigationConstant, attack, defense, encounterXp, enemy } from '../../js/balance-v2/encounters.mjs';

const bands = new Map([['normal', [1, 3]], ['élite', [8, 20]], ['jefe', [45, 120]], ['jefe de acto', [45, 120]]]);

export function classify(name, seconds) {
  if (!bands.has(name)) return 'sin banda';
  const [low, high] = bands.get(name);
  if (seconds < low - 1e-10) return 'rápido';
  if (seconds > high + 1e-10) return 'lento';
  return 'en banda';
}

export function* scenarios() {
  for (const level of [1, 10, 20, 35, 50, 60, 70]) {
    const ref = referencePower(level);
    const threshold = level === 70 ? paragonXp(0) : levelXp(level);
    for (let index = 0; index < 24; index++) {
      const cap = difficulty(index).maxItemLevel;
      const profiles = [['máximo', cap], ['menos cuatro', cap - 4]];
      if (index >= 4) profiles.push(['anterior', difficulty(index - 1).maxItemLevel], ['referencia', 70]);
      for (const archetype of archetypeNames) {
        const target = enemy(level, index, archetype);
        const xp = encounterXp(target, level);
        for (const [profile, ilvl] of profiles) {
          const budget = itemBudget(ilvl);
          const survival = defense({ level, physical: target.damage, armor: mitigationConstant(level),
            health: ref.health * budget.health, block: 0.3, dodge: 0.25 });
          for (const build of [0.75, 1, 1.25, 2]) {
            const { dps } = attack({ weapon: ref.dps * budget.offense, coefficient: build });
            const seconds = target.health / dps;
            yield { level, index, archetype, profile, ilvl, build, offense: budget.offense,
              healthBudget: budget.health, dps, enemyHealth: target.health, seconds,
              band: classify(archetype, seconds), incoming: target.damage, hit: survival.hit,
              expectedLoss: survival.expectedLoss, effectiveHealth: survival.effectiveHealth, xp,
              minutesToAdvance: threshold * seconds / (60 * xp) };
          }
        }
      }
    }
  }
}

// Factores aislados de main.js en 9224c8f, documentados en TECHNICAL_AUDIT.md.
export function* comparison() {
  for (let index = 0; index < 24; index++) {
    const t = Math.max(0, index - 3);
    let extraXp = [0, 20, 60, 120][index];
    if (t > 0) extraXp = t <= 10 ? 300 * (4000 / 300) ** ((t - 1) / 9)
      : 4000 * (25000 / 4000) ** ((t - 10) / 10);
    const v2 = difficulty(index);
    yield { index, v1Health: 1.8 ** index * (1 + 0.15 * t), v2Health: v2.health,
      v1Damage: 1.35 ** index, v2Damage: v2.damage, v1Xp: 1 + extraXp / 100, v2Xp: v2.xp,
      v1ItemFlat: 1.5 ** t, v2OffenseBudget: itemBudget(v2.maxItemLevel).offense };
  }
}

export function report(rows) {
  const lines = [];
  for (const row of rows) {
    if (!lines.length) lines.push(Object.keys(row).join('\t'));
    lines.push(Object.values(row).map(value => typeof value === 'number'
      ? Number(value.toPrecision(10)) : value).join('\t'));
  }
  return lines.join('\n') + '\n';
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const mode = process.argv[2] ?? 'encuentros';
  if (!['encuentros', 'comparacion'].includes(mode)) throw new Error('Uso: lab.mjs [encuentros|comparacion]');
  process.stdout.write(report(mode === 'comparacion' ? comparison() : scenarios()));
}
