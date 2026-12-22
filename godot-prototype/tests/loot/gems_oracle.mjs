// Stream independent cases. Expected values are computed before the #35 wire adaptation.
import * as g from '../../../js/balance-v2/gems.mjs';
import {generateLoot} from '../../../js/balance-v2/loot.mjs';
const version=g.gemVersion;
const ordinary=(id,type='rubi',rank=1)=>({id,type,rank,kind:'ordinary'});
const legend=(id,type='coloso',rank=0,xp=0)=>({id,type,rank,xp,kind:'legendary'});
const oracles={gem:g.gem,gem_effect:g.gemEffect,workshop:g.workshop,transact:g.transact,
  socket_quote:g.socketQuote,socketed_item:g.socketedItem,verify_socketed:g.verifySocketed,
  gem_healing:(health,rate,procs,coef)=>g.gemHealing({stats:{derived:{maxHealth:health}},healPerProc:rate},procs,coef),
  contributions:(equipment,cls,level,conditions)=>{
    const r=g.evaluateGemCharacter({cls,level,equipment},conditions);
    const contributions=r.stats.breakdown.filter(m=>m.category==='gema');
    const types=new Map(equipment.flatMap(i=>i.sockets.filter(Boolean).map(gem=>['gema/'+gem.id,gem.type])));
    const conditional=m=>!!g.legendary[types.get(m.id)]?.condition;
    return {effects:r.effects,contributions,permanent:contributions.filter(m=>!conditional(m)),
      conditional:contributions.filter(conditional),legendaryCount:r.legendaryCount,healPerProc:r.healPerProc};
  }};
function wire(k,v){
  if(v?.rulesVersion==='2.0-007D.1'&&Array.isArray(v.affixes))
    return {...v,allocation:Object.fromEntries(v.affixes.map(a=>[a.stat,a.points]))};
  return v;
}
function emit(op,...args){
  let expected,invalid=false;
  try{expected=oracles[op](...args);}catch(e){if(!(e instanceof RangeError))throw e; invalid=true;}
  console.log(JSON.stringify({op,args,expected,invalid},wire));
  return expected;
}
for(const type of Object.keys(g.ordinary))for(const slot of ['arma','pecho','anillo'])
  for(let rank=1;rank<=10;rank++)emit('gem_effect',ordinary(type,type,rank),slot,{});
const flags={area:true,summon:true,afterDodge:true,alternating:true};
for(const type of Object.keys(g.legendary))for(const rank of [0,1,50,99,100])
  for(const ctx of [{},flags])emit('gem_effect',legend(type,type,rank),'casco',ctx);
const pieces={};
for(let i=0;Object.keys(pieces).length<7;i++){
  const o=generateLoot({encounterId:'e🔥',rewardId:'r',cls:'guerrero',encounterLevel:70,playerLevel:70,
    difficultyIndex:13,unlockedTorment:10,source:'jefe'},777,i);
  if(o.smart&&o.naturalSockets===0&&!pieces[o.slot])pieces[o.slot]=g.socketedItem(o);
}
const w=(items=[],loose=[],wallet={gold:999999,dust:100,universal:10,weapon:10,armor:10,jewelry:10})=>({items,loose,wallet});
const filled=(piece,...sockets)=>({...piece,added:sockets.length,sockets});
for(const piece of Object.values(pieces)){
  emit('socketed_item',piece.original);
  for(let added=0;added<=piece.original.maxSockets;added++){
    const item=filled(piece,...Array(added).fill(null));
    for(const cat of ['universal','weapon','armor','jewelry'])emit('socket_quote',item,'catalyst',cat);
    emit('socket_quote',item,'materials');
  }
}
const p=pieces.pecho, r=ordinary('r');
let s=w([p],[r,ordinary('a'),ordinary('b'),legend('l')]);
for(const cmd of [
  {type:'add',id:'add',itemId:p.original.id},
  {type:'insert',id:'ins',itemId:p.original.id,index:0,gemId:'r'},
  {type:'remove',id:'rem',itemId:p.original.id,index:0},
  {type:'combine',id:'comb',gemIds:['a','b','r']},
  {type:'insert',id:'leg',itemId:p.original.id,index:0,gemId:'l'},
  {type:'riftXp',id:'xp',riftId:'f',gemId:'l',tier:100,inTime:true}]){
  s=emit('transact',s,cmd).state;
  emit('transact',s,cmd);
}
const xp={type:'riftXp',id:'other',gemId:'l',riftId:'f',tier:100,inTime:true};
emit('transact',s,xp);
for(const gem of [legend('l','coloso',99,g.rankCost(99)-1),legend('l','coloso',100)])
  emit('transact',w([],[gem]),xp);
for(const tier of [0,1.5,101])emit('transact',w([],[legend('l')]),{...xp,tier});
for(const funds of [{gold:0},{gold:999999,universal:0},{gold:1.5}])
  emit('transact',w([p],[],funds),{type:'add',id:'q',itemId:p.original.id});
for(const index of [-1,0.5,1])emit('transact',w([filled(p,null)],[r]),{type:'insert',id:'q',index,itemId:p.original.id,gemId:'r'});
for(const gems of [[r,r],[legend('l','coloso',1,1.5)],[ordinary('a','rubi',1.5)]])emit('workshop',w([],gems));
emit('workshop',w([filled(p,r)],[r]));
emit('workshop',w([p,p]));
emit('workshop',{...w(),receipts:['a','a']});
emit('verify_socketed',filled(p,legend('1'),legend('2')));
emit('verify_socketed',{...p,original:{...p.original,ilvl:1}});
emit('verify_socketed',{...p,added:.5});
const gear=[filled(p,ordinary('a','amatista',10),legend('l','abismo',100),ordinary('b','zafiro',10)),
  filled(pieces.anillo,legend('2','coloso')),filled(pieces.amuleto,legend('3','pulso'))];
for(const ctx of [{},flags])emit('contributions',gear,'guerrero',70,ctx);
emit('contributions',[...gear,filled(pieces.casco,legend('4','corona'))],'guerrero',70,{});
emit('contributions',[gear[0],filled(pieces.casco,legend('4','abismo'))],'guerrero',70,{});
emit('contributions',gear,'guerrero',69,{});
for(const rate of [0,2,1000])emit('gem_healing',1500,.001,rate,.5);
emit('gem_healing',1500,.001,10,2);
for(const type of Object.keys(g.ordinary))for(const slot of ['arma','pecho','anillo']){
  for(let rank=1;rank<=10;rank++)emit('contributions',[filled(pieces[slot],ordinary(type,type,rank))],'guerrero',70,{});
}
for(const type of Object.keys(g.legendary))for(const ctx of [{},flags])
  emit('contributions',[filled(p,legend(type,type,60))],'guerrero',70,ctx);
for(const slot of ['arma','casco','amuleto'])for(const method of ['materials','catalyst']){
  const catalyst={arma:'weapon',casco:'armor',amuleto:'jewelry'}[slot];
  const wrap=filled(pieces[slot],null,null);
  emit('transact',w([wrap]),{type:'add',id:'third',itemId:wrap.original.id,method,catalyst});
}
const young=generateLoot({encounterId:'young',rewardId:'r',cls:'guerrero',encounterLevel:69,playerLevel:70,
  difficultyIndex:3,source:'jefe'},42);
emit('verify_socketed',{version,original:young,added:1,sockets:[...young.sockets,legend('l')]});
for(const gemIds of [['a','a','b'],['a','b','missing']])
  emit('transact',w([],[ordinary('a'),ordinary('b'),ordinary('c')]),{type:'combine',id:'c',gemIds});
emit('transact',w([],['a','b','c'].map(id=>ordinary(id,'rubi',10))),{type:'combine',id:'c',gemIds:['a','b','c']});
emit('transact',w([],['a','b','c','combine/c'].map(id=>ordinary(id))),{type:'combine',id:'c',gemIds:['a','b','c']});
emit('transact',w([],[legend('l')]),{...xp,tier:50,inTime:false});
emit('verify_socketed',{...p,original:{...p.original,origin:{...p.original.origin,seed:111}}});
emit('workshop',{...w(),wallet:{gold:null}});
