// Usage: node oracle.mjs sequences|graphs > cases.jsonl
import {classes,createAtlas} from '../../../js/passives-v2/atlas.mjs';
import {pilotAtlas} from '../../../js/passives-v2/pilot.mjs';
const mode=process.argv[2], seed=0x7b2026;
let rng=seed;
function pick(xs){rng=(Math.imul(rng,1664525)+1013904223)>>>0;return xs[Math.floor(rng/2**32*xs.length)];}
const emit=v=>console.log(JSON.stringify(v));
if(mode==='sequences'){
 const atlas=await pilotAtlas();
 const prefixes=['hierro','rastreo','canal','egida','sigilo','vinculos','cadencia'];
 // Start some sessions with an actual owned socket and eligible mastery.
 const profiles=classes.map((cls,i)=>{
   const owner={characterId:'qa-🛡-'+cls,cls,earned:Array.from({length:20},(_,j)=>'nivel/'+(j+1)),jewels:['joya-A','joya-B']};
   const empty=atlas.empty(cls,owner), p=prefixes[i];
   let ready=empty;
   for(const n of [11,8,10]) for(const k of atlas.quote(ready,p+'-'+n,owner).path)ready=atlas.allocate(ready,k,owner);
   return {owner,empty,ready,p};
 });
 for(let seq=0;seq<2100;seq++){
   const {owner,empty,ready,p}=profiles[seq%7],initial=seq%2?ready:empty;
   let state=initial;
   const steps=[];
   for(let j=0;j<12;j++){
     const op=j<9?['allocate','refund','reset','syncPoints','plan','mastery','socket','serialize','deserialize'][(j+seq)%9]:
       pick(['allocate','refund','syncPoints','plan','mastery','socket','deserialize']);
     let a=owner;
     const k=pick([p+'-1',p+'-2',p+'-10','unknown',null,3]);
     let args=[];
     if(op==='allocate'||op==='refund')args=[k];
     if(op==='syncPoints')a={...owner,earned:pick([[...owner.earned,'endgame/1'],['nivel/1','nivel/1'],['endgame/21'],owner.earned])};
     if(op==='plan')args=[pick([[p+'-1'],[k,k],[],2,['raiz-'+owner.cls]])];
     if(op==='mastery')args=[p+'-11',pick(['precisión','continuidad','?',null])];
     if(op==='socket')args=[p+'-10',pick(['joya-A','joya-B','inventada',null])];
     if(op==='deserialize'){
       const patch=pick([{}, {earned:['paragon/1']},{allocated:[k,k]},{revision:1.5},{hash:'otro'},{cls:classes[(seq+1)%7]},{jewels:[[p+'-10',false]]}]);
       args=[JSON.stringify({...state,...patch})];
     }
     if(pick([0,0,0,1])===1)a={...a,characterId:'otro'};
     let result,ok=true;
     try{
       result=op==='deserialize'?atlas.deserialize(args[0],a,state.revision):atlas[op](state,...args,a);
     }catch(e){if(!(e instanceof RangeError))throw e;ok=false;result=op==='serialize'?'':{};}
     if(ok&&op!=='serialize')state=result;
     steps.push({op:op==='syncPoints'?'sync_points':op,args,a,revision:state.revision,result,ok});
   }
   emit({initial,steps});
 }
}else if(mode==='graphs'){
 for(const total of [120,500,1687,2400]){
   const n=total-7,key=i=>'n'+i,nodes=[],edges=[];
   for(let i=0;i<n;i++){
     nodes.push({id:key(i),kind:i%31===10?'clave':'menor',cost:i%31===10?2:1,region:1+i%28,label:'Ensayo '+i,discipline:'Sintética'});
     for(const offset of [1,7,17])if(i>=offset)edges.push([key(i-offset),key(i)]);
   }
   const queries=[];
   for(const [i,cls] of classes.entries()){
     const at=Math.floor(i*n/7);
     nodes.push({id:cls,root:cls,region:1+i,cost:0,kind:'raíz',label:cls,discipline:'Sintética'});
     edges.push([cls,key(at)]);
     const a={cls,characterId:'qa',earned:['nivel/1','nivel/2']};
     queries.push({a,near:key(at),target:key((at+Math.floor(n/2))%n)});
   }
   const def={id:'sintético-'+total,nodes,edges},atlas=await createAtlas(def);
   for(const q of queries)q.expected=atlas.quote(atlas.empty(q.a.cls,q.a),q.target,q.a);
   emit({def,queries});
 }
}else throw Error('Elegir sequences o graphs');
