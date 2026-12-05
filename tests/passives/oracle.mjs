import {classes,createAtlas} from '../../../js/passives-v2/atlas.mjs';
import {pilotAtlas,pilotDefinition} from '../../../js/passives-v2/pilot.mjs';
import {limits} from '../../../js/passives-v2/progression.mjs';
const atlas=await pilotAtlas(), earned=Object.entries(limits).flatMap(([k,n])=>Array.from({length:n},(_,i)=>k+'/'+(i+1)));
const a={characterId:'p🔥',cls:'guerrero',earned,jewels:['joya1','joya2']};
const write=(op,args,expected)=>console.log(JSON.stringify({op,args,expected}));
function run(op,...args){
 let expected;
 try{expected=atlas[op](...args);}catch(e){if(!(e instanceof RangeError))throw e;expected=op==='serialize'?'':{};}
 write(({syncPoints:'sync_points'})[op]??op,args,expected);return expected;
}
write('snapshot',[],{nodes:atlas.nodes,edges:atlas.edges,regions:atlas.regions,roots:atlas.roots});
for(const cls of classes){
 const auth={...a,cls}, empty=run('empty',cls,auth);
 for(const node of atlas.nodes.filter(n=>!n.root))run('quote',empty,node.id,auth);
}
let state=run('empty',a.cls,a);
function buy(goal){for(const k of run('quote',state,goal,a).path)state=run('allocate',state,k,a);}
run('allocate',state,'hierro-2',a);run('allocate',state,'raiz-guerrero',a);
buy('hierro-11');run('mastery',state,'hierro-11','precisión',a);buy('hierro-8');
state=run('mastery',state,'hierro-11','precisión',a);run('refund',state,'hierro-8',a);
buy('resguardo-11');buy('resguardo-7');buy('resguardo-8');state=run('mastery',state,'resguardo-11','continuidad',a);
buy('hierro-10');buy('resguardo-10');state=run('socket',state,'hierro-10','joya1',a);
run('socket',state,'resguardo-10','joya1',a);run('socket',state,'resguardo-10','fantasma',a);
for(const k of ['hierro-12','resguardo-12','vitalidad-12','egida-11'])buy(k);
run('quote',state,'egida-12',a);run('allocate',state,'egida-12',a);
run('allocate',state,'hierro-1',a);run('refund',state,'hierro-1',a);
state=run('plan',state,['resguardo-14'],a);run('balance',state,a);
const raw=run('serialize',state,a);run('deserialize',raw,a,state.revision);
for(const diff of [{hash:'?'},{revision:2**53},{allocated:['hola']},{plan:['raiz-monje']},{version:1},{earned:[3]}])
 run('deserialize',JSON.stringify({...state,...diff}),a);
for(const diff of [{characterId:'otro'},{cls:'monje'},{earned:[]},{jewels:[]}])run('deserialize',raw,{...a,...diff});
run('deserialize',raw,a,1);run('reset',state,a);
for(const ids of [['endgame/21'],['nivel/71'],['campaña/31'],['nivel/1','nivel/1'],['paragon/1'],[1]])run('empty','guerrero',{...a,earned:ids});
const low={...a,earned:[]}, initial=run('empty','guerrero',low);
run('balance',initial,low);run('quote',initial,'hierro-1',low);run('allocate',initial,'hierro-1',low);
run('syncPoints',initial,a);
const def=pilotDefinition();def.nodes.find(n=>n.id==='hierro-2').cost=10;def.edges.push(['hierro-1','hierro-4']);
const other=await createAtlas(def);
write('weighted',[def,a],other.quote(other.empty(a.cls,a),'hierro-3',a));
run('allocate',initial,'hierro-1',a); // no points until syncPoints
const funded=run('syncPoints',initial,a);
const one=run('allocate',funded,'hierro-1',a);
run('refund',one,'hierro-1',a);run('plan',one,['?'],a);run('plan',one,['hierro-2','hierro-2'],a);
for(const revision of [0.5,-1,2**53])run('deserialize',JSON.stringify({...state,revision}),a);
const nearLimit={...state,revision:Number.MAX_SAFE_INTEGER};
run('deserialize',JSON.stringify(nearLimit),a,Number.MAX_SAFE_INTEGER);
run('reset',nearLimit,a);
for(const v of ['\u00a0','\ufeff','\u2002'])run('empty','guerrero',{...a,characterId:v});
run('serialize',atlas.empty('guerrero',{...a,characterId:'a\b\f\t"\\/🛡'}),{...a,characterId:'a\b\f\t"\\/🛡'});
const script=[
 ['syncPoints'],['allocate','hierro-1'],['allocate','hierro-2'],['refund','hierro-1'],
 ['plan',['hierro-11']],['refund','hierro-2'],['allocate','?'],['refund','hierro-1'],['reset']
];
let previous=atlas.empty('guerrero',low);
const steps=script.map(([op,...args])=>{
 let next;
 try{next=atlas[op](previous,...args,a);previous=next;}catch(e){if(!(e instanceof RangeError))throw e;next={};}
 return {op:op==='syncPoints'?'sync_points':op,args,expected:next};
});
write('sequence',[low,a,steps],atlas.serialize(previous,a));
