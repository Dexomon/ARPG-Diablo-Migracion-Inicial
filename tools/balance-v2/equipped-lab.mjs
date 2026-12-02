import { pathToFileURL } from 'node:url';
import { compareEquipment, evaluate } from '../../js/balance-v2/character.mjs';
import { piece } from '../../js/balance-v2/equipment.mjs';
import { defense, enemy } from '../../js/balance-v2/encounters.mjs';
import { fixtures } from './fixtures.mjs';
import { classify, report } from './lab.mjs';

export function* equippedScenarios() {
  for (const { character, stage, profile, index } of fixtures()) {
    const { effective, derived } = evaluate(character);
    const weapon = character.equipment.find(item => item.slot === 'arma');
    // Comparar dos armas adyacentes dentro del dominio, con idéntica compra de afijos.
    const allocation = Object.fromEntries(weapon.affixes.map(a => [a.stat, a.points]));
    const low = Math.min(weapon.ilvl, 129);
    const others = character.equipment.filter(item => item.slot !== 'arma');
    const lower = piece({ ...weapon, ilvl: low, allocation });
    const higher = piece({ ...weapon, ilvl: low + 1, allocation });
    const gain = compareEquipment({ ...character, equipment: [...others, lower] }, higher);
    const contexts = [['progresión', index]];
    if (index < 23) contexts.push(['extremo', 23]);
    for (const [context, difficulty] of contexts) {
      for (const archetype of ['normal', 'élite', 'jefe', 'jefe de acto']) {
        const target = enemy(character.level, difficulty, archetype);
        const seconds = target.health / derived.dps;
        const received = defense({ level: character.level, physical: target.damage,
          armor: effective.armor, reduction: effective.reduction, health: effective.health,
          block: effective.block, dodge: effective.dodge });
        yield { cls: character.cls, stage, profile, context, level: character.level, difficulty,
          archetype, ilvl: weapon.ilvl, dps: derived.dps, health: effective.health,
          effectiveHealth: received.effectiveHealth, physicalMitigation: effective.physicalMitigation,
          elementalMitigation: effective.elementalMitigation, expectedLoss: received.expectedLoss,
          seconds, band: classify(archetype, seconds), upgradeFrom: low, upgradeTo: low + 1,
          gainDps: gain.gainDps, gainHealth: gain.gainHealth };
      }
    }
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (process.argv[2] === 'fixtures') process.stdout.write(JSON.stringify([...fixtures()], null, 2) + '\n');
  else process.stdout.write(report(equippedScenarios()));
}
