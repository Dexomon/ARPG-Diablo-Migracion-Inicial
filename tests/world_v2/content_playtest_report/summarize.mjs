import fs from 'node:fs';
import assert from 'node:assert/strict';
function read(file) {
  const text=fs.readFileSync(file,'utf8');
  assert.doesNotMatch(text,/ERROR:|SCRIPT ERROR/);
  return text.split(/\r?\n/);
}
const [fixtures,...logs]=process.argv.slice(2);
const cases=read(fixtures).filter(s=>s.startsWith('CASE ')).map(s=>JSON.parse(s.slice(5)));
assert.equal(new Set(cases.map(r=>r.zone)).size,35);
const observed=new Map();
for(const file of logs) {
  for(const line of read(file)) {
    if(!line.startsWith('105B ')) continue;
    const [body,status]=line.slice(5).split(' matched=');
    const row=JSON.parse(body);
    assert.ok(row.zone && row.members>0 && !observed.has(row.zone) && status);
    observed.set(row.zone,row.members);
  }
}
console.log('zone,seed,difficulty,groups,logicalMembers,assemblyMembers,guardian,physicalQA');
for(const c of cases) {
  assert.equal(c.observation.active,null);
  console.log([c.zone,c.seed,c.difficulty,c.logicalGroups,c.logicalMembers,observed.get(c.zone)??'',c.guardian,'pendiente'].join(','));
}
