// Run from the source repository and pass the resulting JSONL to gem_drops.gd.
import {createProgress, syncLevel, beginSession, snapshotEncounter, receiveReward} from '../../../js/game-v2/progression.mjs';
import {legendary, gem} from '../../../js/balance-v2/gems.mjs';

for (const seed of [0, 42, 0xffffffff]) {
  const profile = beginSession(syncLevel(createProgress('guerrero', seed), 'guerrero', 70));
  for (const source of ['normal','élite','minijefe','jefe','fisura','fisura-extrema']) {
    const extreme = source === 'fisura-extrema';
    const options = extreme ? {tier:1, inTime:true} : {};
    for (let n = 1; n <= 24; n++) {
      const existing = extreme ? Object.keys(legendary).slice(0, n % 7) : [];
      const loose = existing.map(type => gem({id:type, kind:'legendary', type, rank:0}));
      const s = {...profile, shop:{...profile.shop, loose}};
      const snapshot = snapshotEncounter(s, extreme ? 3 : n % 4, source.startsWith('fisura') ? 'rift' : 'mob', n);
      const result = receiveReward(s, snapshot, source, options);
      const expected = result.state.shop.loose.slice(loose.length);
      console.log(JSON.stringify({seed, context:{...snapshot.context, source}, loose, expected}));
    }
  }
}
