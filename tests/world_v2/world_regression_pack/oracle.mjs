import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const catalog = JSON.parse(readFileSync(new URL('../../../scripts/world_v2/world_data.gd',import.meta.url),'utf8').split('const DATA := ')[1]);
const samples = new Set();
const totals = {layouts:0, members:0, groups:0, squares:0, gates:0, returns:0};
for (const file of process.argv.slice(2)) {
  const text = readFileSync(file,'utf8');
  assert.doesNotMatch(text,/ERROR:|SCRIPT ERROR|WARNING:/);
  const summary = text.match(/^103B layouts=(\d+) returns=(\d+) range=(\d+)\.\.(\d+)$/m);
  assert.ok(summary,'incomplete run');
  const [,expected,roundtrips,first,last] = summary.map(Number);
  const lines = text.split(/\r?\n/).filter(s=>s.startsWith('REGRESSION '));
  assert.equal(lines.length,last-first+1);
  assert.equal(expected,35*lines.length);
  assert.equal(roundtrips,5*lines.length);
  totals.returns+=roundtrips;
  for(const [i,line] of lines.entries()){
    const rows=JSON.parse(line.slice('REGRESSION '.length));
    assert.equal(rows.length,35);
    const lookup=new Map(rows.map(row=>[row.zone,row]));
    assert.equal(lookup.size,35);
    for(const {zone,seed,gates,groups,members,floor,squareWarnings,difficulty} of rows){
      const id=zone+'/'+seed;
      assert.ok(catalog.regions[zone] && !samples.has(id),id);
      samples.add(id);
      assert.equal(seed,first+i);
      assert.equal(difficulty,seed%4);
      assert.ok(groups>0 && members>=6*groups && members<=15*groups && members<floor && squareWarnings>=0,id);
      const neighbours=catalog.edges.filter(e=>e.includes(zone)).map(e=>e.find(v=>v!==zone));
      assert.deepEqual(Object.keys(gates).sort(),neighbours.sort());
      for(const to of neighbours){
        assert.equal(gates[to],'gate-v2/'+zone+'>'+to);
        if(lookup.has(to)) assert.equal(lookup.get(to).gates[zone],'gate-v2/'+to+'>'+zone);
        totals.gates++;
      }
      totals.layouts++;
      totals.groups+=groups;
      totals.members+=members;
      totals.squares+=squareWarnings;
    }
  }
}
for(const zone of Object.keys(catalog.regions)) for(let seed=0;seed<100;seed++) assert.ok(samples.has(zone+'/'+seed));
assert.equal(samples.size,3500);
console.log(JSON.stringify(totals));
