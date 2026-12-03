// Mismo recorrido público para comparar revisiones. Tiempos de quote(), en ms.
import {performance} from 'node:perf_hooks';
import {classes,createAtlas} from '../../js/passives-v2/atlas.mjs';
const nodes=[], edges=[], size=1680;
const key=i=>'n'+i;
for(let i=0;i<size;i++){
  const kind=i%240<3 || i%19===0?'clave':'menor';
  nodes.push({id:key(i),region:1+Math.floor(i/60),label:key(i),discipline:'Ensayo',kind,cost:kind==='clave'?2:1});
  for(const jump of [1,17])edges.push([key(i),key((i+jump)%size)]);
  if(i<1451)edges.push([key(i),key((i+43)%size)]);
}
for(const [i,cls] of classes.entries()){
  nodes.push({id:cls,root:cls,region:1+i*4,label:cls,discipline:'Ensayo',kind:'raíz',cost:0});
  edges.push([cls,key(i*240)]);
}
const atlas=await createAtlas({id:'benchmark',nodes,edges});
const durations=[];
let checksum=0;
for(let round=0;round<3;round++){
  for(const [i,cls] of classes.entries()){
    const a={characterId:'bench-'+cls,cls,earned:Array.from({length:70},(_,j)=>'nivel/'+(j+1))};
    let s=atlas.empty(cls,a);
    for(let used=0;used<=3;used++){
      if(used)s=atlas.allocate(s,key(i*240+used-1),a);
      // Con cero cupos, la raíz sólo comunica con la primera clave ya adquirida.
      let target=(i*240+600+used*92)%size;
      while(nodes[target].kind==='clave')target=(target+1)%size;
      const begin=performance.now();
      const route=atlas.quote(s,key(target),a);
      if(round){durations.push(performance.now()-begin);checksum+=route.cost;}
    }
  }
}
durations.sort((a,b)=>a-b);
console.log(JSON.stringify({node:process.version,nodes:nodes.length,edges:edges.length,samples:durations.length,checksum,
  medianMs:(durations[27]+durations[28])/2,p95Ms:durations[Math.ceil(.95*durations.length)-1]}));
