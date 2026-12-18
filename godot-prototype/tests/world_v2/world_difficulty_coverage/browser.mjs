import fs from 'node:fs';
import assert from 'node:assert/strict';
const source = fs.readFileSync(new URL('../../../../js/main.js',import.meta.url),'utf8');
const tiers = source.match(/const ROM=\[(.*?)\]/)[1].split(',').length;
const [,base,expanded] = source.match(/DIFS.length=(\d+);for\(let t=1;t<=(\d+);t\+\+\)DIFS.push/).map(Number);
assert.equal(base+tiers,24);
assert.equal(base+expanded,104);
console.log({initial:base+tiers,expanded:base+expanded,outsideGodot:expanded-tiers});
