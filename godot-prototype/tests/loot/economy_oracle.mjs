// JSONL fixtures generated from the immutable JS modules; never load gameplay.
import assert from 'node:assert/strict';
import * as e from '../../../js/balance-v2/economy.mjs';
import * as g from '../../../js/balance-v2/gems.mjs';
import {generateLoot} from '../../../js/balance-v2/loot.mjs';
import {compatibleAffixes} from '../../../js/balance-v2/calibration.mjs';
import {mainAttribute} from '../../../js/balance-v2/character.mjs';
const slots=Object.keys(compatibleAffixes);
const functions={create_economy:e.createEconomy,materialize:e.materialize,verify_economy:e.verifyEconomy,forget:e.forget,
  history_for:e.historyFor,salvage_quote:e.salvageQuote,income_quote:e.incomeQuote,economy_quote:e.economyQuote,economy_transact:e.economyTransact};
const wire=(k,v)=>v?.rulesVersion==='2.0-007D.1'&&v.affixes?{...v,allocation:Object.fromEntries(v.affixes.map(a=>[a.stat,a.points]))}:v;
const emit=(row)=>console.log(JSON.stringify(row,wire));
function run(op,...args){
  let expected, invalid=false;
  try {expected=functions[op](...args);}catch(err){if(!(err instanceof RangeError))throw err;invalid=true;}
  emit({op,args,expected,invalid});
  return expected;
}
const ctx={cls:'guerrero',playerLevel:70,encounterLevel:70,difficultyIndex:23,unlockedTorment:20,
  highestRift:100,encounterId:'e🔥'.repeat(41),rewardId:'r💎'.repeat(32),source:'fisura'};
const wallet={gold:1000000}, stock={metal:100,essence:100,shards:100};
const shop=g.workshop({items:[],loose:[],wallet}), economy=e.createEconomy(stock);
const input={shop,economy,context:ctx};
for(const cls of Object.keys(mainAttribute))for(let d=0;d<24;d++){
  const context={...ctx,cls,difficultyIndex:d,source:['normal','élite','minijefe','jefe','contrato','alijo','fisura','fisura-extrema'][d%8]};
  run('income_quote',context);
  const a=run('economy_transact',{...input,context},{id:'forja💍',type:'fabricate',slot:slots[d%7],seed:0xffffffff-d});
  const b=run('economy_transact',a,{id:'sal',type:'salvage',itemId:a.shop.items[0].original.id});
  assert.ok(b.shop.wallet.gold<wallet.gold&&Object.keys(stock).every(k=>b.economy.stock[k]<=stock[k]));
}
run('create_economy',{metal:null});
run('create_economy',{metal:.5});
let idx=0;
function fixture(slot,quality){
  for(let j=0;j<200000;j++){
    const o=generateLoot(ctx,73,idx++);
    if(o.slot===slot&&o.affixes.length>=2&&o.smart&&(!quality||o.quality===quality))return g.socketedItem(o);
  }throw Error('Muestra ausente');
}
for(const [slot,quality] of [['arma','ancestral'],['pecho','primordial'],['amuleto','ordinaria']]){
  let item=structuredClone(fixture(slot,quality));
  if(!item.sockets.length){item.added++;item.sockets.push(null);}
  item.sockets[0]=g.gem({kind:'ordinary',id:'gema💎',rank:7,type:'rubi'});
  const id=item.original.id;
  let req={...input,shop:{...shop,items:[item]}};
  let seq=0;
  function tx(cmd){return run('economy_transact',req,{id:String(++seq),itemId:id,...cmd});}
  tx({type:'salvage'});
  for(let n=0;n<5;n++) req={...req,...tx({type:'star'})};
  tx({type:'star'});
  const replacement=compatibleAffixes[slot].find(s=>!item.original.affixes.some(a=>a.stat===s));
  req={...req,...tx({type:'enchant',index:0,stat:replacement})};
  tx({type:'enchant',index:1,stat:item.original.affixes[0].stat});
  req={...req,...tx({type:'reforge',seed:4294967295})};
  const history=run('history_for',req.economy,id);
  const m=run('materialize',item,history);
  const result=e.evaluateEconomicCharacter({equipment:[item],level:70,cls:ctx.cls},req.economy);
  emit({op:'contribution_patch',args:[item,history],expected:{originalId:id,replaceAffixIds:item.original.affixes.map(a=>a.id),
    affixes:m.piece.affixes,starContributions:result.stats.breakdown.filter(s=>s.category==='estrella')}});
  emit({op:'composed',args:[item,history],expected:{raw:result.stats.raw,effective:result.stats.effective}});
  run('forget',req.economy,id);
  run('verify_economy',req.economy,req.shop);
  run('verify_economy',{...req.economy,history:[{itemId:'ghost',ops:[]}]},req.shop);
  run('materialize',item,[{type:'reforge',seed:1.5}]);
  run('materialize',item,Array(101).fill({type:'star'}));
  run('materialize',item,[{type:'enchant',index:0,stat:'invalid'}]);
  run('economy_quote',req.economy,req.shop,{type:'enchant',itemId:id});
  run('salvage_quote',item);
  run('economy_transact',{...req,capacity:1},{type:'fabricate',id:'full',slot,seed:7});
  run('economy_transact',{...req,shop:{...req.shop,items:[g.socketedItem(item.original)]},equipped:[id]},{type:'salvage',itemId:id,id:'equipped'});
}
const income={id:'gain',claimId:'clear',type:'income'};
const earned=run('economy_transact',input,income);
run('economy_transact',{...input,...earned},income);
run('economy_transact',{...input,...earned},{...income,id:'next'});
run('economy_transact',{...input,economy:e.createEconomy()},{id:'poor',type:'fabricate',slot:'arma',seed:1});
run('economy_transact',{...input,shop:{...shop,wallet:{gold:Number.MAX_SAFE_INTEGER}}},income);
