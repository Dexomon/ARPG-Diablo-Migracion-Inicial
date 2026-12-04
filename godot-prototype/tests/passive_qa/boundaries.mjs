// Independent bounded probes for optional/null, malformed operations and JSON interoperability.
import {pilotAtlas} from '../../../js/passives-v2/pilot.mjs';
const atlas=await pilotAtlas(),a={cls:'guerrero',characterId:'p',earned:[]},s=atlas.empty(a.cls,a);
const raw=atlas.serialize(s,a);
const probes=[
 ['unbacked-valid-receipt','deserialize',[JSON.stringify({...s,earned:['campaña/1']}),a]],
 ['wrong-revision','deserialize',[raw,a,1]],
 ['cross-class','deserialize',[raw,{...a,cls:'monje'}]],
 ['null-jewels','empty',[a.cls,{...a,jewels:null}]],
 ['null-revision','deserialize',[raw,a,null]],
 ['non-string-removal','mastery',[s,42,null,a]],
 ['trailing-comma','deserialize',[raw.slice(0,-1)+',}',a]],
 ['duplicate-json-key','deserialize',[raw.replace('"version":3','"version":2,"version":3'),a]],
];
for(const [label,op,args] of probes){
 let js=true;
 try{atlas[op](...args);}catch{js=false;}
 console.log(JSON.stringify({label,op,args,js}));
}
