// Genera datos de referencia, no una segunda implementación de Balance.
import { writeFileSync } from 'node:fs';
import { levelXp, paragonXp } from '../../js/balance-v2/core.mjs';
import { evaluateCalibrated } from '../../js/balance-v2/calibration.mjs';
import { mainAttribute } from '../../js/balance-v2/character.mjs';

const columns = ['str', 'dex', 'int', 'vit', 'health', 'armor', 'resistance',
  'physicalMitigation', 'elementalMitigation', 'dodge', 'critChance', 'critExtra',
  'attacksPerSecond', 'additive'];
const groups = [];
const byClass = {};
for (const cls of Object.keys(mainAttribute)) {
  const rows = Array.from({ length: 70 }, (_, i) => {
    const { effective } = evaluateCalibrated({ cls, level: i + 1 });
    return columns.map(k => effective[k]);
  });
  const group = groups.findIndex(g => JSON.stringify(g) === JSON.stringify(rows));
  byClass[cls] = group === -1 ? groups.push(rows) - 1 : group;
}
const source = [
  'extends RefCounted',
  '# Generado desde 007A/007C2. No editar manualmente. Sólo perfiles sin fuentes externas.',
  'const LEVEL_XP = ' + JSON.stringify(Array.from({ length: 69 }, (_, i) => levelXp(i + 1))),
  'const PARAGON_XP = ' + JSON.stringify(Array.from({ length: 65 }, (_, i) => paragonXp(i))),
  'const COLUMNS = ' + JSON.stringify(columns),
  'const GROUP_BY_CLASS = ' + JSON.stringify(byClass),
  'const PROFILES = [',
  ...groups.map(group => '\t[\n' + group.map(row => '\t\t' + JSON.stringify(row)).join(',\n') + '\n\t],'),
  ']',
  '',
].join('\n');
writeFileSync(new URL('../scripts/progression/reference_data.gd', import.meta.url), source);
