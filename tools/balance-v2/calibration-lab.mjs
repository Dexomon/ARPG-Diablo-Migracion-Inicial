import { pathToFileURL } from 'node:url';
import { difficulty } from '../../js/balance-v2/core.mjs';
import { defense, enemy } from '../../js/balance-v2/encounters.mjs';
import { evaluate } from '../../js/balance-v2/character.mjs';
import { piece } from '../../js/balance-v2/equipment.mjs';
import { candidate, evaluateCalibrated, simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { fixtures } from './fixtures.mjs';

export const anchors = Object.freeze([.20, .25, .30, .35, .40, .50]);
export const defenses = Object.freeze({
  original: Object.freeze({ innateGrowth: 0, armorHealth: 0, armorRating: 0, resistanceRating: 0 }),
  moderate: Object.freeze({ innateGrowth: .15, armorHealth: .25, armorRating: .15, resistanceRating: .10 }),
  candidate: Object.freeze({ innateGrowth: .30, armorHealth: .50, armorRating: .25, resistanceRating: .20 }),
});
function withLevels(character, ilvl, mixed = false) {
  return { ...character, equipment: character.equipment.map((item, j) => piece({ ...item,
    ilvl: Math.max(1, ilvl - (mixed ? [0, 1, 2, 3, 4, 2, 1][j] : 0)),
    allocation: Object.fromEntries(item.affixes.map(a => [a.stat, a.points])) })) };
}
export function* calibrationFixtures() {
  for (const f of fixtures()) {
    yield f;
    if (f.stage === 'Maestro') yield { ...f, stage: 'TI', index: 4, character: withLevels(f.character, 73) };
  }
}
function* variants(f) {
  const ilvl = f.character.equipment[0].ilvl;
  yield ['max', f.character];
  if (ilvl > 1) yield ['minus4', withLevels(f.character, ilvl - 4)];
  if (f.index >= 4) yield ['previous', withLevels(f.character, difficulty(f.index - 1).maxItemLevel)];
  if (f.character.equipment.length > 1) yield ['mixed', withLevels(f.character, ilvl, true)];
}
function incoming(s, target) {
  const params = { level: target.level, armor: s.armor, resistance: s.resistance, reduction: s.reduction,
    block: s.block, dodge: s.dodge, health: s.health };
  const physical = defense({ ...params, physical: target.damage });
  const elemental = defense({ ...params, elemental: target.damage });
  return { connected: physical.normalLoss, blocked: physical.blockedLoss, expected: physical.expectedLoss,
    ehp: physical.effectiveHealth, elementalConnected: elemental.normalLoss,
    ratio: physical.normalLoss / s.health, elementalRatio: elemental.normalLoss / s.health,
    survives: physical.normalLoss < s.health && elemental.normalLoss < s.health };
}
function encounterRows(f, character, variant, anchor, defenseName) {
  const st = evaluateCalibrated(character, { ...defenses[defenseName], weaponAnchor: anchor });
  const rot = simulateRotation(st, { mode: character.level === 1 ? 'basic' : 'mixed', uptime: character.level === 1 ? 1 : .90 });
  const target = enemy(character.level, f.index, 'normal');
  const elite = enemy(character.level, f.index, 'élite');
  const boss = enemy(character.level, f.index, 'jefe');
  const damage = incoming(st.effective, target);
  const normal = target.health / rot.dps, eliteTime = elite.health / rot.dps, bossTime = boss.health / rot.dps;
  return { cls: character.cls, stage: f.stage, profile: f.profile, variant, anchor, defense: defenseName,
    ilvl: character.equipment[0].ilvl, dps: rot.dps, health: st.derived.maxHealth, normal, elite: eliteTime, boss: bossTime,
    ...damage, inBands: normal >= 1 && normal <= 3 && eliteTime >= 8 && eliteTime <= 20 && bossTime >= 45 && bossTime <= 120,
    basicUses: rot.basicUses, mainUses: rot.mainUses };
}
export function* calibrationRows() {
  for (const f of calibrationFixtures()) for (const [variant, character] of variants(f))
    for (const anchor of anchors) for (const defenseName of Object.keys(defenses))
      yield encounterRows(f, character, variant, anchor, defenseName);
}
export function* baselineRows() {
  for (const f of fixtures()) {
    const { derived, effective } = evaluate(f.character);
    const target = enemy(f.character.level, f.index, 'normal');
    yield { cls: f.character.cls, stage: f.stage, profile: f.profile, dps: derived.dps, health: derived.maxHealth,
      seconds: target.health / derived.dps, ...incoming(effective, target) };
  }
}
export function summary(rows = calibrationRows()) {
  const groups = new Map();
  for (const row of rows) {
    // Adecuado = equilibrado, techo de su etapa; transición y estrés se informan por separado.
    if (row.profile !== 'equilibrada' || row.variant !== 'max') continue;
    const key = `${row.anchor}/${row.defense}`;
    if (!groups.has(key)) groups.set(key, { anchor: row.anchor, defense: row.defense, total: 0, bands: 0, survival: 0, both: 0 });
    const g = groups.get(key); g.total++; g.bands += Number(row.inBands); g.survival += Number(row.survives); g.both += Number(row.inBands && row.survives);
  }
  return [...groups.values()];
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const command = process.argv[2] ?? 'summary';
  const rows = command === 'summary' ? summary() : command === 'baseline' ? [...baselineRows()] : command === 'rows' ? [...calibrationRows()] : null;
  if (!rows) throw new RangeError('Usar summary, baseline o rows');
  process.stdout.write(JSON.stringify(rows, null, 2) + '\n');
}
