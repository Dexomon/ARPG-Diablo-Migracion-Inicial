import { pathToFileURL } from 'node:url';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { bases, generateLoot, lootContext } from '../../js/balance-v2/loot.mjs';
import { findUnique, uniqueFor, powerConditions } from '../../js/balance-v2/powers.mjs';
import { findSetPiece, sets, setFor, setSlots, evaluateSetCharacter } from '../../js/balance-v2/sets.mjs';
import { socketedItem, workshop } from '../../js/balance-v2/gems.mjs';
import { createEconomy, salvageQuote, economyTransact } from '../../js/balance-v2/economy.mjs';
import { createCube, cubeTransact, evaluateCubeCharacter } from '../../js/balance-v2/cube.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { defense, enemy } from '../../js/balance-v2/encounters.mjs';

export const classes=Object.keys(mainAttribute);
export const all=Object.fromEntries(powerConditions.map(k=>[k,true]));
export const ctx=(cls,index=23,rewardId='fixture')=>lootContext({encounterId:'cube-lab',rewardId,source:'normal',encounterLevel:70,playerLevel:70,cls,difficultyIndex:index,unlockedTorment:20,highestRift:100});
const seed=20261203;
export const unique=(cls,index,powerId,rewardId)=>socketedItem(findUnique(ctx(cls,index,rewardId),seed,0,powerId).item);
export const setPiece=(cls,index,setId,slot,rewardId)=>socketedItem(findSetPiece(ctx(cls,index,rewardId),seed,0,setId,slot).item);
export function ordinary(cls,index,slot,rewardId,rarity=null){
  for(let n=0;n<8192;n++){
    const o=generateLoot(ctx(cls,index,rewardId),seed,n);
    if(o.slot===slot&&(!rarity||o.rarity===rarity)&&bases.find(b=>b.id===o.baseId).classes.includes(cls)&&!uniqueFor(o)&&!setFor(o))return socketedItem(o);
  }
  throw Error('Muestra incompleta');
}
export function start(cls,index,items=[]){
  return {shop:workshop({items,loose:[],wallet:{gold:1000000}}),economy:createEconomy({metal:300,essence:300,shards:100}),cube:createCube(),context:ctx(cls,index),equipped:[],capacity:120};
}
const weapons={guerrero:'juramento',cazador:'lucero',arcanista:'constelacion','paladín':'aurora',asesino:'velo',nigromante:'cenotafio',monje:'loto'};
const families=['weapon','armor','jewelry'];
function unlock(cls,index){
  const ids=[weapons[cls],'vigilia','eclipse'];
  const items=ids.map((id,i)=>unique(cls,index,id,'extract/'+i));
  let s=start(cls,index,items);
  for(let i=0;i<3;i++){
    s={...s,...cubeTransact(s,{type:'extract',id:'extract/'+i,itemId:items[i].original.id})};
    s={...s,...cubeTransact(s,{type:'assign',id:'assign/'+i,family:families[i],powerId:ids[i]})};
  }
  return s;
}
function metrics(r,index){
  const e=r.stats.effective,dps=simulateRotation(r.stats).dps,foe=enemy(70,index,'normal');
  const ehp=type=>defense({level:70,[type]:foe.damage,armor:e.armor,resistance:e.resistance,reduction:e.reduction,block:e.block,dodge:e.dodge,health:e.health}).effectiveHealth;
  return {dps,health:e.health,physicalEhp:ehp('physical'),elementalEhp:ehp('elemental'),ttk:foe.health/dps};
}
export function builds(){
  const rows=[];
  for(const index of [13,23])for(const cls of classes){
    const s=unlock(cls,index),own=sets.find(s=>s.cls===cls);
    const weapon=ordinary(cls,index,'arma','ordinary/arma'),worn=unique(cls,index,weapons[cls],'worn');
    const plain=setSlots.map(slot=>ordinary(cls,index,slot,'ordinary/'+slot));
    const full=setSlots.map(slot=>setPiece(cls,index,own.id,slot,'set/'+slot));
    const layouts=[
      ['solo Cubo',[weapon,...plain]],
      ['6 set + Cubo',[weapon,...full]],
      ['2 set + único + Cubo',[worn,...full.slice(0,2),...plain.slice(2)]],
      ['6 set + único + Cubo',[worn,...full]],
      ['4 set + único universal + Cubo',[unique(cls,index,'umbral','universal-worn'),...full.slice(0,4),...plain.slice(4)]],
    ];
    for(const [shape,equipment] of layouts){
      const character={cls,level:70,equipment},base=evaluateSetCharacter(character,s.economy,all),off=evaluateCubeCharacter(character,s.economy,s.cube),on=evaluateCubeCharacter(character,s.economy,s.cube,all);
      rows.push({shape,cls,index,budget:on.gearBudget,offBudget:off.gearBudget,status:on.cubeEffects.map(p=>p.status),base:metrics(base,index),off:metrics(off,index),on:metrics(on,index)});
    }
  }
  return rows;
}
export function summary(rows=builds()){
  return [...new Set(rows.map(r=>r.shape))].map(shape=>{
    const group=rows.filter(r=>r.shape===shape),gains=group.map(r=>r.on.dps/r.base.dps-1);
    return {shape,count:group.length,minSpent:Math.min(...group.map(r=>r.budget.spent)),maxSpent:Math.max(...group.map(r=>r.budget.spent)),
      active:group.reduce((n,r)=>n+r.status.filter(s=>s==='active').length,0),
      duplicate:group.reduce((n,r)=>n+r.status.filter(s=>s==='duplicate').length,0),
      blocked:group.reduce((n,r)=>n+r.status.filter(s=>s==='budget').length,0),
      meanDpsGain:gains.reduce((a,b)=>a+b,0)/gains.length,maxDpsGain:Math.max(...gains),
      maxPhysicalGain:Math.max(...group.map(r=>r.on.physicalEhp/r.base.physicalEhp-1)),maxElementalGain:Math.max(...group.map(r=>r.on.elementalEhp/r.base.elementalEhp-1))};
  });
}
export function recipeReport(){
  const rows=[];
  function cycle(cls,index,item,type,id,slot){
    const s=start(cls,index,[item]),r=cubeTransact(s,{type,itemId:item.original.id,id,seed,slot});
    const salvage=economyTransact({...s,...r},{type:'salvage',id:'salvage/'+id,itemId:r.output.id});
    const delta=Object.fromEntries(['gold','metal','essence','shards'].map(k=>[k,(salvage.economy.stock[k]??salvage.shop.wallet[k])-(s.economy.stock[k]??s.shop.wallet[k])]));
    return {cls,index,type,input:item.original.rarity,inputSlot:item.original.slot,output:r.output.rarity,targetSlot:slot,outputSlot:r.output.slot,inputSet:setFor(item.original)?.setId??null,setId:setFor(r.output)?.setId??null,delta,salvage:salvageQuote(socketedItem(r.output))};
  }
  for(const index of [3,4,8,13,18,23])for(const cls of classes){
    const slot=['arma',...setSlots][classes.indexOf(cls)];
    rows.push(cycle(cls,index,ordinary(cls,index,slot,'epic/'+slot,'épico'),'ascend','ascend/'+index+'/'+cls,slot));
  }
  for(const s of sets)for(const [i,slot] of setSlots.entries()){
    const cls=s.cls??'guerrero',target=setSlots[(i+1)%setSlots.length],item=setPiece(cls,23,s.id,slot,'convert/'+s.id+'/'+slot);
    rows.push(cycle(cls,23,item,'transmute','convert/'+s.id+'/'+slot,target));
  }
  return rows;
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  const mode=process.argv[2]??'summary';
  if(!['summary','builds','recipes'].includes(mode))throw new RangeError('Usar summary, builds o recipes');
  process.stdout.write(JSON.stringify(mode==='summary'?summary():mode==='builds'?builds():recipeReport(),null,2)+'\n');
}
