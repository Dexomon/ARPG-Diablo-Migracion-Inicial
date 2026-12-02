import { mainAttribute } from '../js/balance-v2/character.mjs';
import { lootContext, generateLoot } from '../js/balance-v2/loot.mjs';
import { socketedItem, workshop, transact, gem } from '../js/balance-v2/gems.mjs';
import { simulateRotation } from '../js/balance-v2/calibration.mjs';
import { enemy, defense } from '../js/balance-v2/encounters.mjs';
import { createEconomy, forget, economyTransact, economyQuote, materialize, historyFor } from '../js/balance-v2/economy.mjs';
import { powerConditions, findUnique } from '../js/balance-v2/powers.mjs';
import { findSetPiece } from '../js/balance-v2/sets.mjs';
import { createCube, verifyCube, cubeQuote, cubeTransact, evaluateCubeCharacter } from '../js/balance-v2/cube.mjs';
export const classes = Object.freeze(Object.keys(mainAttribute));
export const slots = Object.freeze(['arma','casco','pecho','guantes','botas','anillo','amuleto']);
export const difficulties = Object.freeze(['Normal','Difícil','Experto','Maestro',...Array.from({length:20},(_,i)=>'Tormento '+(i+1))]);
export const capacity = 120;
const check = (ok,msg) => {if(!ok)throw new RangeError(msg);};
const integer = (n,min,max) => Number.isSafeInteger(n)&&n>=min&&n<=max;
const flags = powerConditions;
const seal = s => Object.freeze({...s,config:Object.freeze(s.config),equipped:Object.freeze(s.equipped),conditions:Object.freeze(s.conditions),cube:verifyCube(s.cube,s.shop,s.economy)});
export function createLab(){
  return seal({config:{cls:'guerrero',level:70,difficultyIndex:13,seed:20261201,source:'normal'},conditions:{},equipped:[],ordinal:0,serial:0,
    cube:createCube(),economy:createEconomy({metal:120,essence:80,shards:40}),shop:workshop({items:[],loose:[],wallet:{gold:1000000,dust:250,weapon:30,armor:30,jewelry:30,universal:30}})});
}
const character = (s,equipment) => ({cls:s.config.cls,level:s.config.level,equipment});
const equippedItems = s => s.equipped.map(id=>s.shop.items.find(i=>i.original.id===id));
function evaluated(s,equipment=equippedItems(s)){return evaluateCubeCharacter(character(s,equipment),s.economy,s.cube,s.conditions);}
export function configure(s,config){
  const c={...s.config,...config};
  check(classes.includes(c.cls)&&integer(c.level,1,70)&&integer(c.difficultyIndex,0,23)&&integer(c.seed,0,0xffffffff),'Configuración inválida');
  check(c.difficultyIndex<4||c.level===70,'Los Tormentos requieren nivel 70');
  context(c);const next={...s,config:c,equipped:[]};
  for(const item of equippedItems(s)){
    const ids=[...next.equipped,item.original.id];
    try{evaluated({...next,equipped:ids});next.equipped=ids;}catch(e){if(!(e instanceof RangeError))throw e;}
  }
  return seal(next);
}
function context(c){return lootContext({encounterId:'visual-lab',rewardId:'session',source:c.source,encounterLevel:c.level,playerLevel:c.level,cls:c.cls,difficultyIndex:c.difficultyIndex,unlockedTorment:c.level===70?20:0,highestRift:c.level===70?100:0});}
export function generate(s,count){
  check(integer(count,1,30)&&s.shop.items.length+count<=capacity,'Límite de 120 piezas (máximo 30 por lote)');
  const c=context(s.config),items=Array.from({length:count},(_,i)=>socketedItem(generateLoot(c,s.config.seed,s.ordinal+i)));
  return seal({...s,ordinal:s.ordinal+count,shop:workshop({...s.shop,items:[...s.shop.items,...items]})});
}
export function itemById(s,id){const item=s.shop.items.find(i=>i.original.id===id);check(item,'Pieza inexistente');return item;}
function replacement(s,id){const item=itemById(s,id);if(s.equipped.includes(id))return equippedItems(s);return [...equippedItems(s).filter(i=>i.original.slot!==item.original.slot),item];}
export function equip(s,id){const items=replacement(s,id);evaluated(s,items);return seal({...s,equipped:items.map(i=>i.original.id)});}
export function unequip(s,id){itemById(s,id);return seal({...s,equipped:s.equipped.filter(x=>x!==id)});}
export function fillEmpty(s){let next=s;for(const item of s.shop.items){if(equippedItems(next).some(i=>i.original.slot===item.original.slot))continue;try{next=equip(next,item.original.id);}catch(e){if(!(e instanceof RangeError))throw e;}}return next;}
export function discard(s,id){const item=itemById(s,id);check(!s.equipped.includes(id),'Desequipá primero');check(item.sockets.every(g=>g===null),'Retirá las gemas primero');return seal({...s,economy:forget(s.economy,id),shop:workshop({...s.shop,items:s.shop.items.filter(i=>i.original.id!==id)})});}
export function setConditions(s,conditions){check(Object.entries(conditions).every(([k,v])=>flags.includes(k)&&typeof v==='boolean'),'Condición inválida');return seal({...s,conditions:{...s.conditions,...conditions}});}
export function grantGem(s,kind,type,rank,count=1){check(integer(count,1,3)&&s.shop.loose.length+count<=200,'Límite de gemas sueltas');const loose=Array.from({length:count},(_,i)=>gem({id:'lab-gem/'+(s.serial+i),kind,type,rank}));return seal({...s,serial:s.serial+count,shop:workshop({...s.shop,loose:[...s.shop.loose,...loose]})});}
export function craft(s,command){
  const id='lab-tx/'+s.serial;
  const r=transact(s.shop,{...command,id,...(command.type==='riftXp'?{riftId:'lab-rift/'+s.serial}:{})});
  const next=seal({...s,serial:s.serial+1,shop:r.state});evaluated(next);return {state:next,cost:r.cost};
}
function metrics(s,equipment){
  const result=evaluated(s,equipment),e=result.stats.effective,dps=simulateRotation(result.stats).dps;
  const target=enemy(s.config.level,s.config.difficultyIndex,'normal');
  const defend=type=>defense({level:s.config.level,[type]:target.damage,armor:e.armor,resistance:e.resistance,reduction:e.reduction,block:e.block,dodge:e.dodge,health:e.health});
  const physical=defend('physical'),elemental=defend('elemental');
  const ttk=type=>dps>0?enemy(s.config.level,s.config.difficultyIndex,type).health/dps:null;
  return {dps,health:e.health,physicalEhp:physical.effectiveHealth,elementalEhp:elemental.effectiveHealth,physicalHit:physical.normalLoss,elementalHit:elemental.normalLoss,normal:ttk('normal'),elite:ttk('élite'),boss:ttk('jefe'),effective:e,breakdown:result.stats.breakdown,legendaryCount:result.legendaryCount,powers:result.powers,sets:result.sets,gearBudget:result.gearBudget,cubeEffects:result.cubeEffects};
}
export const stats = s=>metrics(s,equippedItems(s));
export const compare = (s,id)=>({before:stats(s),after:metrics(s,replacement(s,id))});

export const improved = (s,id)=>materialize(itemById(s,id),historyFor(s.economy,id));
export const quoteEconomy = (s,cmd)=>economyQuote(s.economy,s.shop,cmd,context(s.config));
export function trade(s,cmd){
  const id='lab-econ/'+s.serial, r=economyTransact({shop:s.shop,economy:s.economy,equipped:s.equipped,context:context(s.config),capacity}, {...cmd,id,claimId:id,seed:(s.config.seed^Math.imul(s.serial+1,0x9e3779b9))>>>0});
  const next=seal({...s,shop:r.shop,economy:r.economy,serial:s.serial+1});evaluated(next);return {...r,state:next};
}

export function sampleUnique(s,uniqueId){
  check(s.shop.items.length<capacity,'Inventario lleno');
  const {item,draws}=findUnique(context(s.config),s.config.seed,s.ordinal,uniqueId);
  return seal({...s,ordinal:s.ordinal+draws,shop:workshop({...s.shop,items:[...s.shop.items,socketedItem(item)]})});
}

export function sampleSet(s,setId,slot){
  check(s.shop.items.length<capacity,'Inventario lleno');
  const {item,draws}=findSetPiece(context(s.config),s.config.seed,s.ordinal,setId,slot);
  return seal({...s,ordinal:s.ordinal+draws,shop:workshop({...s.shop,items:[...s.shop.items,socketedItem(item)]})});
}

const cubeInput=s=>({shop:s.shop,economy:s.economy,cube:s.cube,equipped:s.equipped,context:context(s.config),capacity});
export const quoteCube=(s,cmd)=>cubeQuote(cubeInput(s),cmd);
export function useCube(s,cmd){
  const r=cubeTransact(cubeInput(s),{...cmd,id:'lab-cube/'+s.serial,seed:(s.config.seed^Math.imul(s.serial+1,0x85ebca6b))>>>0});
  const next=seal({...s,shop:r.shop,economy:r.economy,cube:r.cube,serial:s.serial+1});
  evaluated(next);
  return {...r,state:next};
}
