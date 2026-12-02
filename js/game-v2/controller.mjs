// Adaptador testeable entre callbacks del motor y la cuenta persistente de Loot 2.0.
import { createProgress, verifyProgress, beginSession, syncLevel, snapshotEncounter, receiveReward, operate, quote, preview } from './progression.mjs';

const check=(ok,message)=>{if(!ok)throw new RangeError(message);};
// El motor nombra el Paladín sin tilde. Los demás IDs coinciden.
export const classId=cls=>cls==='paladin'?'paladín':cls;
export const saveKey=enabled=>enabled?'arpg-fase5-loot2-exp-v1':'arpg-fase5';
export function difficultyLimit(s){return s.level===70?3+s.unlockedTorment:3;}

// El puerto de almacenamiento confirma la escritura síncrona antes de exponer el estado nuevo.
// Tras un fallo se bloquea la cuenta hasta recargar; no se reintenta una recompensa a ciegas.
export function createController(port,seed){
  let state,blocked=false,ordinal=0;
  const enemies=new WeakMap(),rifts=new WeakMap();
  const live=()=>{check(!blocked,'Guardado de Loot 2.0 bloqueado: recargá sin borrar tu partida');return state;};
  const persist=next=>{
    try{port.persist(next);state=next;return next;}
    catch(e){blocked=true;throw e;}
  };
  const current=()=>{const p=port.player();return {cls:classId(p.cls),level:p.level,difficultyIndex:p.difficultyIndex};};
  const sync=()=>{
    const s=live(),p=current(),next=syncLevel(s,p.cls,p.level);
    return next===s?s:persist(next);
  };
  const currentDifficulty=()=>Math.min(difficultyLimit(live()),current().difficultyIndex);
  const initialize=()=>{
    const p=current(),stored=port.read();
    const base=stored===undefined?createProgress(p.cls,seed):verifyProgress(stored);
    const next=beginSession(syncLevel(base,p.cls,p.level));return persist(next);
  };
  function snapshot(kind){
    if(!port.safe())return null;
    const s=sync(),d=current().difficultyIndex;
    if(!Number.isInteger(d)||d<0||d>difficultyLimit(s))return null;
    return snapshotEncounter(s,d,kind,++ordinal);
  }
  function registerEnemy(enemy){
    if(!enemy||enemies.has(enemy)||enemy.dead||!port.safe())return false;
    const tag=snapshot('mob');
    if(tag)enemies.set(enemy,{tag,claimed:false});
    return !!tag;
  }
  function killEnemy(enemy,source){
    const entry=enemies.get(enemy);
    if(!entry||entry.claimed||!enemy.dead||!port.safe()||enemy.own||enemy.mi)return null;
    const s=sync(),reward=receiveReward(s,entry.tag,source);
    persist(reward.state);entry.claimed=true;return reward;
  }
  function registerRift(q,tier){
    if(!q||rifts.has(q)||!Number.isInteger(tier)||tier<0||tier>100||!port.safe())return false;
    const tag=snapshot('rift');
    if(tag)rifts.set(q,{tag,tier,guardian:false,closed:false});
    return !!tag;
  }
  function guardian(q,enemy){
    const r=rifts.get(q);
    if(r&&!r.closed&&enemy?.boss&&enemy.dead&&q.fin&&port.safe())r.guardian=true;
  }
  function finishRift(q,win){
    const r=rifts.get(q);
    if(!r||r.closed)return null;
    r.closed=true;
    if(!win||!r.guardian||!port.safe()||r.tier>0&&!(q.t>0))return null;
    const reward=receiveReward(sync(),r.tag,r.tier?'fisura-extrema':'fisura',r.tier?{tier:r.tier,inTime:true}:{});
    persist(reward.state);return reward;
  }
  function command(cmd){
    check(port.canOperate()&&port.safe(),'Usá el taller en el Refugio, fuera de combate');
    const result=operate(sync(),currentDifficulty(),cmd);persist(result.state);return result;
  }
  return Object.freeze({initialize,state:live,sync,currentDifficulty,registerEnemy,killEnemy,registerRift,guardian,finishRift,command,
    quote:cmd=>quote(live(),currentDifficulty(),cmd),preview:()=>preview(live(),currentDifficulty()),blocked:()=>blocked});
}
