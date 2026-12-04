import { evaluate, mainAttribute } from '../../../js/balance-v2/character.mjs';
import fs from 'node:fs';
import assert from 'node:assert/strict';
const script=fs.readFileSync(new URL('../../scripts/stat_inspection_core/stat_catalog.gd',import.meta.url),'utf8');
const ids=script.split('\n').filter(l=>l.startsWith('\t{')).map(l=>JSON.parse(l.trim().slice(0,-1))).filter(r=>r.source.startsWith('effective.')).map(r=>r.id).sort();
for(const cls of Object.keys(mainAttribute)) assert.deepEqual(Object.keys(evaluate({cls,level:70}).effective).sort(),ids);
console.log('7 clases: claves effective idénticas al catálogo');
