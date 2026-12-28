// Source-only audit of the same item pairs and of their independent 007E wrappers.
// Godot owns the transfer protocol. This does not simulate its stash or its UI.
import assert from 'node:assert/strict';
import {generateLoot,bases} from '../../../js/balance-v2/loot.mjs';
import {mainAttribute} from '../../../js/balance-v2/character.mjs';
import {workshop, socketedItem, transact, gem} from '../../../js/balance-v2/gems.mjs';

const classes = Object.keys(mainAttribute);
const ids = new Set();
let moves=0;
for (let n=0;n<12;n++) {
  const cls=classes[n%classes.length];
  const who='c126-'+n;
  const context={encounterId:who,rewardId:'gear',source:'alijo',cls,encounterLevel:1,playerLevel:1,difficultyIndex:0};
  const seen=new Map();
  let pair;
  for (let i=0;i<128;i++) {
    const item=generateLoot(context,126,i);
    if (!bases.find(b=>b.id===item.baseId).classes.includes(cls) || item.requiredLevel>1) continue;
    if (!['común','poco común'].includes(item.rarity) || !item.maxSockets) continue;
    if (seen.has(item.baseId)) { pair=[seen.get(item.baseId),item]; break; }
    seen.set(item.baseId,item);
  }
  assert.equal(pair.length,2);
  pair.forEach(i=>ids.add(i.id));
  const stone=gem({id:who+'/ruby',type:'rubi',rank:1,kind:'ordinary'});
  let shop=workshop({items:pair.map(socketedItem),loose:[stone],wallet:{gold:100000,dust:100}});
  const itemId=pair[0].id;
  const untouched=structuredClone(shop.items[1]);
  if (!pair[0].naturalSockets) {
    shop=transact(shop,{id:who+'/add',type:'add',itemId,method:'materials'}).state;
  }
  for (let i=0;i<6;i++) {
    const cmd={id:who+'/op/'+i,type:i%2?'remove':'insert',index:0,itemId};
    if (!i || i%2===0) cmd.gemId=stone.id;
    const prior=structuredClone(shop);
    const next=transact(shop,cmd).state;
    assert.deepEqual(shop,prior);
    assert.deepEqual(next.items[1],untouched);
    assert.deepEqual(next.items[0].original,pair[0]);
    assert.equal(next.loose.length,i%2);
    assert.equal(next.items[0].sockets[0]?.id??null,i%2?null:stone.id);
    assert.throws(()=>transact(next,cmd),RangeError);
    shop=workshop(JSON.parse(JSON.stringify(next)));
    assert.deepEqual(shop,next);
    moves++;
  }
}
assert.equal(ids.size,24);
assert.equal(moves,72);
console.log('C126 JS: 12 pairs, 24 IDs, 72 insert/remove, 72 rejected repeats, 72 JSON round trips');
