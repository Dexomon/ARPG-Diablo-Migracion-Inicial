// Original Edran. Node.js estándar. --check compara archivos versionados byte a byte.
import fs from 'node:fs';import path from 'node:path';import {fileURLToPath} from 'node:url';
const families={
  "wolf": [
    "wolf",
    "76695e",
    "b9a48a",
    "e7b95f"
  ],
  "wolfdark": [
    "wolf",
    "35333f",
    "777080",
    "b680c5"
  ],
  "frostwolf": [
    "wolf",
    "99b6c8",
    "e3edf0",
    "62cdeb"
  ],
  "archer": [
    "archer",
    "594a38",
    "899176",
    "c3a56d"
  ],
  "archerS": [
    "bone",
    "aaa79b",
    "574d3e",
    "82c3ba"
  ],
  "cultist": [
    "robe",
    "442c50",
    "78637e",
    "d0a858"
  ],
  "mage": [
    "robe",
    "34446e",
    "7893b4",
    "8cd8e7"
  ],
  "treant": [
    "tree",
    "534331",
    "657a46",
    "b5ce6f"
  ],
  "ogre": [
    "giant",
    "816b53",
    "484f47",
    "cf9b55"
  ],
  "ghoul": [
    "ghoul",
    "617c64",
    "393f39",
    "afd18d"
  ],
  "knight": [
    "knight",
    "414956",
    "7e8992",
    "be9650"
  ],
  "bat": [
    "bat",
    "534357",
    "78647b",
    "dda96c"
  ],
  "scorp": [
    "scorp",
    "704730",
    "b78a53",
    "e5bf70"
  ],
  "ghost": [
    "ghost",
    "87b0b8",
    "bfd4d4",
    "e3f4e9"
  ],
  "wraith": [
    "wraith",
    "383b62",
    "74729c",
    "bba3e7"
  ],
  "imp": [
    "imp",
    "8a4d43",
    "5a3842",
    "e1a36c"
  ],
  "lavaImp": [
    "imp",
    "49383c",
    "9c543b",
    "ffb34d"
  ],
  "slime": [
    "slime",
    "4b8270",
    "83b78d",
    "d6e9b0"
  ]
};
function make(key,cfg,low){
 const [type,c1,c2,c3]=cfg,S=low?5:8,nodes=[],meshes=[],materials=[],accessors=[],bufferViews=[],bytes=[],geo=[],motion=[];
 const add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),mul=(a,s)=>a.map(x=>x*s),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],norm=a=>mul(a,1/(Math.hypot(...a)||1));
 function mat(name,h,metal=0,em=0,double=false){let c=[0,2,4].map(i=>{let x=parseInt(h.slice(i,i+2),16)/255;return x<=.04045?x/12.92:((x+.055)/1.055)**2.4});let m={name,pbrMetallicRoughness:{baseColorFactor:[...c,1],metallicFactor:metal,roughnessFactor:.83}};if(em)m.emissiveFactor=mul(c,em);if(double)m.doubleSided=true;materials.push(m);return materials.length-1}
 const skin=mat("body",c1),trim=mat("relief",c2,type==="knight"?.6:0),eyeM=mat("accent",c3,0,.35),dark=mat("shadow","25242c"),bone=mat("ivory","d5c7a6"),mem=mat("membrane",c2,0,0,true);
 function node(name,p,parent=-1){nodes.push({name,translation:p});geo.push(new Map());let n=nodes.length-1;if(parent>=0)(nodes[parent].children??=[]).push(n);return n}
 const root=node(key,[0,0,0]),body=node("body",[0,0,0],root);
 function mesh(n,m,p,ix){if(!geo[n].has(m))geo[n].set(m,{p:[],i:[]});let g=geo[n].get(m),o=g.p.length/3;g.p.push(...p.flat());g.i.push(...ix.map(i=>i+o))}
 function tube(n,m,a,b,rings,s=S){let z=norm(sub(b,a)),u=norm(cross(Math.abs(z[1])>.9?[1,0,0]:[0,1,0],z)),v=cross(z,u),p=[],i=[];for(let [t,x,y] of rings){let c=add(a,mul(sub(b,a),t));for(let j=0;j<s;j++){let r=j*2*Math.PI/s;p.push(add(c,add(mul(u,x*Math.cos(r)),mul(v,y*Math.sin(r)))))}}
 for(let k=0;k<rings.length-1;k++)for(let j=0;j<s;j++){let h=(j+1)%s,A=k*s+j,B=k*s+h,C=(k+1)*s+h,D=(k+1)*s+j;i.push(A,B,C,A,C,D)}let q=p.length;p.push(a,b);for(let j=0;j<s;j++){let h=(j+1)%s;i.push(q,h,j,q+1,(rings.length-1)*s+j,(rings.length-1)*s+h)}mesh(n,m,p,i)}
 function ball(n,m,[x,y,z],[rx,ry,rz],s=S){tube(n,m,[x,y-ry,z],[x,y+ry,z],(low?[[.2,.8],[.5,1],[.8,.8]]:[[.08,.54],[.26,.88],[.5,1],[.74,.88],[.92,.54]]).map(([t,q])=>[t,rz*q,rx*q]),s)}
 function stick(n,m,a,b,r,t=r*.5){tube(n,m,a,b,[[0,r,r],[1,t,t]],low?4:6)}
 function spike(n,m,a,b,r){tube(n,m,a,b,[[0,r,r],[.65,r*.4,r*.4],[.97,.006,.006]],low?4:5)}
 function fan(n,m,p){let i=[];for(let j=1;j<p.length-1;j++)i.push(0,j,j+1);mesh(n,m,p,i)}
 function eye(n,p,r=.04){ball(n,eyeM,p,[r,r*.65,r*.65],5)}
 function joint(name,p,phase=1,axis="x",amp=.45,attack=.65){let n=node(name,p,body);motion.push({n,phase,axis,amp,attack});return n}
 function face(y,r){let n=node("head",[0,y,.04],body);ball(n,skin,[0,0,0],[r,r*1.1,r*.85]);for(let s of [-1,1])eye(n,[s*r*.42,r*.12,r*.74],r*.18);return n}
 if(type==="wolf"){
 let q=key==="wolfdark"?1.17:1;ball(body,skin,[0,.66*q,-.06],[.28*q,.29*q,.62*q]);ball(body,trim,[0,.74*q,.36*q],[.31*q,.33*q,.34*q]);ball(body,skin,[0,.55*q,-.43*q],[.24*q,.23*q,.29*q]);
 let h=joint("head",[0,.89*q,.56*q],1,"x",.12,.38);ball(h,skin,[0,.04,.09],[.24*q,.23*q,.28*q]);tube(h,trim,[0,-.06,.14],[0,-.08,.49*q],[[0,.15*q,.16*q],[.83,.085*q,.11*q]],S);ball(h,dark,[0,-.055,.48*q],[.09,.06,.06]);
 for(let s of [-1,1]){spike(h,trim,[s*.14*q,.17,.04],[s*.19*q,.40*q,-.03],.095);eye(h,[s*.18*q,.09,.27*q],.044);if(!low)spike(h,bone,[s*.12,-.13,.29],[s*.12,-.20,.36],.026);
 for(let f of [-1,1]){let n=joint(`leg_${s}_${f}`,[s*.19*q,.58*q,f*.39*q],s*f,"x",.52,.24);stick(n,skin,[0,0,0],[s*.035,-.26*q,-.06*f],.12*q,.075*q);stick(n,trim,[s*.035,-.26*q,-.06*f],[s*.045,-.52*q,.04],.073*q,.053*q);ball(n,skin,[s*.045,-.52*q,.1],[.095*q,.062*q,.14*q])}}
 let t=joint("tail",[0,.68*q,-.59*q],1,"y",.42,.27);stick(t,trim,[0,0,0],[0,.03,-.32*q],.115,.065);spike(t,skin,[0,.03,-.31*q],[0,-.1,-.58*q],.08);
 for(let j=0;j<(low?2:5);j++){let z=.23-j*.16;spike(body,key==="frostwolf"?eyeM:trim,[0,.89*q,z],[0,1.06*q+(key==="wolfdark"?.10:0),z-.14],.09)}
 }else if(type==="scorp"){
 ball(body,skin,[0,.42,-.1],[.36,.21,.56]);for(let j=0;j<4;j++)ball(body,trim,[0,.55,-.4+j*.2],[.32,.11,.13]);let h=node("head",[0,.45,.43],body);ball(h,skin,[0,0,0],[.26,.17,.24]);
 for(let s of [-1,1]){eye(h,[s*.11,.07,.2]);let n=joint("claw_"+s,[s*.27,.46,.40],s,"y",.16,.62);stick(n,trim,[0,0,0],[s*.34,-.03,.35],.12,.075);ball(n,skin,[s*.37,-.03,.4],[.17,.13,.18]);for(let k of [-1,1])spike(n,trim,[s*.37+k*.085,-.03,.49],[s*.37+k*.12,-.03,.74],.10);for(let j=0;j<4;j++){let l=joint(`leg_${s}_${j}`,[s*.28,.42,.33-j*.23],(j%2?-1:1)*s,"y",.22,.2);stick(l,skin,[0,0,0],[s*.33,.1,-.09],.066,.04);stick(l,trim,[s*.33,.1,-.09],[s*.56,-.36,-.19],.046,.019)}}
 let t=joint("tail",[0,.51,-.51],1,"x",.14,.78),p=[[0,0,0],[0,.22,-.19],[0,.56,-.22],[0,.81,-.02],[0,.81,.25]];for(let j=0;j<4;j++){stick(t,j%2?skin:trim,p[j],p[j+1],.125-j*.019,.11-j*.019);if(!low)ball(t,trim,p[j+1],[.10-j*.014,.10-j*.014,.10-j*.014])}spike(t,bone,p[4],[0,.59,.47],.063)
 }else if(type==="bat"){
 ball(body,skin,[0,.87,0],[.19,.32,.22]);let h=face(1.14,.16);for(let s of [-1,1]){spike(h,trim,[s*.105,.12,0],[s*.16,.36,-.025],.09);let n=joint("wing_"+s,[s*.14,.96,0],s,"z",.85,1.1);let p=[[0,0,0],[s*.35,.20,.04],[s*.93,.25,-.02],[s*1.19,-.04,-.07],[s*.76,-.18,.06],[s*.63,-.48,-.07],[s*.36,-.27,.03],[s*.22,-.42,-.02]];fan(n,mem,p);for(let i of [1,2,3,5,7])stick(n,skin,[0,0,0],p[i],.045,.014);if(!low){stick(n,trim,p[1],p[3],.04,.016);spike(n,bone,p[1],add(p[1],[s*.035,.10,.02]),.033)}stick(body,skin,[s*.08,.61,0],[s*.11,.42,.03],.04,.025)}
 }else if(type==="slime"){
 tube(body,skin,[0,.035,0],[0,1,0],[[.02,.46,.51],[.22,.58,.62],[.55,.51,.57],[.81,.29,.32],[.95,.11,.13]],low?7:11);ball(body,trim,[.09,.39,.33],[.36,.32,.18]);for(let s of [-1,1])eye(body,[s*.17,.55,.49],.07);for(let j=0;j<(low?2:7);j++){let a=j*2.4;ball(body,trim,[.4*Math.cos(a),.27+.10*(j%3),.38*Math.sin(a)],[.09,.10,.08],5)}
 }else if(type==="ghost"||type==="wraith"){
 let w=type==="wraith";tube(body,skin,[0,.23,0],[0,1.37,0],[[.02,.10,.13],[.23,.25,.33],[.5,.21,.32],[.78,.16,.24],[.95,.19,.28]],S);ball(body,trim,[0,1.10,0],[.29,.38,.23]);let h=face(1.55,.18);ball(h,dark,[0,-.025,.13],[.14,.15,.07]);for(let s of [-1,1])eye(h,[s*.063,.015,.19],.035);if(w)tube(h,trim,[0,0,-.05],[0,.42,-.07],[[0,.25,.25],[.65,.13,.14],[.98,.012,.01]],S);for(let s of [-1,1]){let n=joint("sleeve_"+s,[s*.25,1.12,0],s,"x",.32,.9);stick(n,trim,[0,0,0],[s*.30,-.18,.1],.15,.105);spike(n,skin,[s*.29,-.18,.1],[s*.43,-.49,.31],.13);if(w)spike(n,bone,[s*.36,-.32,.23],[s*.50,-.35,.47],.052);if(!low)for(let j=0;j<2;j++)spike(body,trim,[s*(.12+j*.12),.58,-.08],[s*(.12+j*.14),.08,-.21-j*.10],.12)}
 }else {
 let tree=type==="tree",giant=tree||type==="giant",robe=type==="robe",skel=type==="bone",knight=type==="knight",ghoul=type==="ghoul",imp=type==="imp";
 let H=tree?2.25:giant?2.05:imp?1.28:ghoul?1.52:1.72,W=giant?.43:imp?.22:skel?.22:knight?.34:.28,Y=H*.61;
 if(robe){tube(body,skin,[0,.12,0],[0,H*.91,0],[[0,.30,.42],[.32,.24,.34],[.6,.19,.23],[.9,.24,.32]],S);tube(body,trim,[0,H*.47,0],[0,H*.53,0],[[0,.23,.27],[1,.23,.27]],S);spike(body,trim,[0,H*.66,.2],[0,.15,.27],.11)}
 else if(skel){stick(body,bone,[0,H*.38,0],[0,H*.77,0],.065,.065);for(let j=0;j<4;j++){let y=H*(.5+j*.05);for(let s of [-1,1]){stick(body,bone,[0,y,-.04],[s*.18,y+.02,0],.043,.035);stick(body,bone,[s*.18,y+.02,0],[s*.14,y-.02,.15],.036,.026)}}ball(body,bone,[0,H*.39,0],[.19,.10,.13])}
 else{ball(body,skin,[0,Y,0],[W,H*.21,W*.60]);ball(body,trim,[0,H*.40,0],[W*.77,H*.10,W*.60]);if(knight){tube(body,trim,[0,H*.44,0],[0,H*.78,0],[[0,.15,W*.73],[.3,.20,W*.88],[.84,.17,W],[1,.12,W*.70]],S);spike(body,eyeM,[0,H*.76,.22],[0,H*.46,.25],.065)}}
 let h=face(H*.87,H*.108);
 if(skel){ball(h,bone,[0,-.025,.05],[.16,.14,.15]);for(let s of [-1,1])ball(h,dark,[s*.061,.015,.17],[.044,.038,.025]);ball(h,bone,[0,-.10,.09],[.085,.04,.08])}
 if(robe){tube(h,trim,[0,-.10,-.035],[0,.30,-.055],[[0,.23,.24],[.55,.21,.22],[.92,.07,.075]],S);ball(h,dark,[0,0,.13],[.145,.15,.065]);for(let s of [-1,1])eye(h,[s*.066,.02,.19],.035)}
 if(knight){tube(h,trim,[0,-.13,0],[0,.20,0],[[0,.18,.18],[.65,.17,.18],[.98,.065,.07]],S);tube(h,dark,[0,.02,.04],[0,.07,.04],[[0,.14,.17],[1,.14,.17]],S);for(let s of [-1,1])eye(h,[s*.06,.045,.177],.024)}
 if(tree||imp)for(let s of [-1,1]){spike(h,tree?trim:bone,[s*.11,.10,0],[s*.19,.37,-.08],tree?.09:.055);if(tree&&!low){stick(h,trim,[s*.12,.19,0],[s*.38,.38,.02],.055,.024);ball(h,trim,[s*.40,.40,.02],[.14,.12,.10])}}
 if(giant&&!tree){ball(h,trim,[0,-.085,.09],[.19,.12,.17]);for(let s of [-1,1])spike(h,bone,[s*.10,-.105,.18],[s*.15,.03,.24],.049)}
 for(let s of [-1,1]){
 let l=joint("leg_"+s,[s*W*.47,H*.38,0],s,"x",.47,.12);stick(l,skel?bone:skin,[0,0,0],[s*.018,-H*.18,.035],W*.28,skel?.045:W*.23);stick(l,skel?bone:trim,[s*.018,-H*.18,.035],[s*.022,-H*.34,0],skel?.045:W*.23,W*.18);ball(l,trim,[s*.022,-H*.34,.09],[W*.28,H*.043,.14]);
 let n=joint("arm_"+s,[s*W*.91,H*.72,0],-s,"x",ghoul?.7:.43,s===1?1.05:.5);stick(n,skel?bone:skin,[0,0,0],[s*W*.46,-H*.14,.035],W*(giant?.40:.30),W*.23);stick(n,skel?bone:trim,[s*W*.46,-H*.14,.035],[s*W*.55,-H*.27,.115],W*.24,W*.17);let c=[s*W*.55,-H*.27,.115];ball(n,skin,c,[W*.23,H*.047,W*.21]);if(knight||giant)ball(n,trim,[s*.05,-.035,0],[W*.40,W*.32,W*.35]);if(tree){spike(n,skin,[s*W*.38,-.14,0],[s*(W*.38+.22),.09,-.12],.11);if(!low)stick(n,trim,[s*.18,-.1,0],[s*.29,.18,.02],.065,.02)}
 if(ghoul||imp)for(let j of [-1,0,1])spike(n,bone,[s*W*.55+j*.035,-H*.27,.15],[s*W*.55+j*.044,-H*.31,.29],.025);
 if(s===1&&(type==="archer"||skel)){let p=[[0,-.38,0],[.13,-.22,.02],[.18,0,.02],[.13,.22,.02],[0,.38,0]].map(x=>add(c,x));for(let j=0;j<4;j++)stick(n,trim,p[j],p[j+1],.033,.029);stick(n,bone,p[0],p[4],.009,.009)}
 if(s===1&&robe){stick(n,trim,add(c,[0,-.45,0]),add(c,[0,.57,0]),.041,.03);ball(n,eyeM,add(c,[0,.62,0]),[.09,.13,.09]);if(!low)for(let j of [-1,1])spike(n,trim,add(c,[0,.48,0]),add(c,[j*.12,.65,0]),.036)}
 if(s===1&&knight){stick(n,dark,add(c,[0,-.09,0]),add(c,[0,.13,0]),.047,.04);stick(n,eyeM,add(c,[-.13,.13,0]),add(c,[.13,.13,0]),.034,.034);tube(n,trim,add(c,[0,.13,0]),add(c,[0,.72,0]),[[0,.018,.09],[.77,.018,.075],[.98,.005,.008]],4)}
 }
 if(tree)for(let s of [-1,1])for(let j=0;j<(low?2:4);j++){let p=[s*(.15+j*.05),Y+.10+j*.11,-.18];stick(body,trim,p,[s*(.34+j*.05),p[1]+.26,-.23],.055,.017)}
 if(imp){let t=joint("tail",[0,H*.45,-.17],1,"y",.5,.35);stick(t,skin,[0,0,0],[0,-.17,-.28],.055,.033);stick(t,trim,[0,-.17,-.28],[0,.05,-.52],.034,.023);spike(t,eyeM,[0,.05,-.52],[0,.18,-.69],.05);for(let s of [-1,1]){let n=joint("winglet_"+s,[s*.15,H*.65,-.13],s,"z",.24,.4);fan(n,mem,[[0,0,0],[s*.35,.28,-.13],[s*.49,.04,-.19],[s*.25,-.15,-.05]]);stick(n,skin,[0,0,0],[s*.35,.28,-.13],.035,.015)}}
 if(!low&&!robe&&!skel&&!imp)for(let j=0;j<3;j++)ball(body,trim,[0,Y-.10+j*.105,W*.54],[W*.35,.045,.035],5)
 }
 function acc(a,type,ct,minmax=false,target=0){let size=type==="SCALAR"?1:type==="VEC3"?3:4;while(bytes.length%4)bytes.push(0);let off=bytes.length,raw=new Uint8Array(a.length*(ct===5123?2:4)),dv=new DataView(raw.buffer);a.forEach((x,i)=>ct===5123?dv.setUint16(i*2,x,true):dv.setFloat32(i*4,x,true));for(let x of raw)bytes.push(x);let v={buffer:0,byteOffset:off,byteLength:raw.length};if(target)v.target=target;bufferViews.push(v);let z={bufferView:bufferViews.length-1,componentType:ct,count:a.length/size,type};if(minmax){z.min=Array(size).fill(Infinity);z.max=Array(size).fill(-Infinity);for(let i=0;i<a.length;i++){let k=i%size;z.min[k]=Math.min(z.min[k],Math.fround(a[i]));z.max[k]=Math.max(z.max[k],Math.fround(a[i]))}}accessors.push(z);return accessors.length-1}
 let bounds={min:[Infinity,Infinity,Infinity],max:[-Infinity,-Infinity,-Infinity]},world=[],triangles=0,primitives=0;function visit(n,p){world[n]=add(p,nodes[n].translation);for(let c of nodes[n].children??[])visit(c,world[n])}visit(0,[0,0,0]);
 for(let n=0;n<nodes.length;n++){let ps=[];for(let [m,g] of geo[n]){let normals=Array(g.p.length).fill(0);for(let i=0;i<g.i.length;i+=3){let [a,b,c]=g.i.slice(i,i+3).map(x=>x*3),v=cross(sub(g.p.slice(b,b+3),g.p.slice(a,a+3)),sub(g.p.slice(c,c+3),g.p.slice(a,a+3)));if(Math.hypot(...v)<1e-9)throw Error(key+" degenerate");for(let j of [a,b,c])for(let k=0;k<3;k++)normals[j+k]+=v[k]}
 for(let i=0;i<g.p.length;i+=3){normals.splice(i,3,...norm(normals.slice(i,i+3)));for(let k=0;k<3;k++){let x=g.p[i+k]+world[n][k];bounds.min[k]=Math.min(bounds.min[k],x);bounds.max[k]=Math.max(bounds.max[k],x)}}ps.push({attributes:{POSITION:acc(g.p,"VEC3",5126,true,34962),NORMAL:acc(normals,"VEC3",5126,false,34962)},indices:acc(g.i,"SCALAR",5123,false,34963),material:m,mode:4});triangles+=g.i.length/3;primitives++}if(ps.length){nodes[n].mesh=meshes.length;meshes.push({name:nodes[n].name,primitives:ps})}}
 const quat=(axis,a)=>{let q=[0,0,0,Math.cos(a/2)];q["xyz".indexOf(axis)]=Math.sin(a/2);return q};
 function clip(name,d){let a={name,channels:[],samplers:[]},t=acc([0,d*.5,d],"SCALAR",5126,true);function track(n,path,v){if(v.flat().every((x,i)=>Math.abs(x-v[0][i%v[0].length])<1e-7))return;let o=acc(v.flat(),path==="rotation"?"VEC4":"VEC3",5126);a.channels.push({sampler:a.samplers.length,target:{node:n,path}});a.samplers.push({input:t,output:o,interpolation:"LINEAR"})}
 let lift=type==="bat"?.09:["ghost","wraith"].includes(type)?.06:.025;
 if(name==="defeat"){track(body,"rotation",[quat("x",0),quat("x",-.65),quat("x",-1.18)]);track(body,"translation",[[0,0,0],[0,.03,0],[0,-bounds.max[1]*.11,0]])}
 else if(type==="slime"){track(body,"scale",[[1,1,1],name==="attack"?[.8,1.27,1.2]:name==="walk"?[1.20,.78,.9]:[1.04,.93,1.04],[1,1,1]]);track(body,"translation",[[0,0,0],[0,lift,0],[0,0,0]])}
 else{track(body,"translation",[[0,0,0],[0,lift*(name==="walk"?2:1),name==="attack"?.06:0],[0,0,0]]);for(let m of motion){let angle=name==="idle"?m.amp*.13:name==="walk"?m.amp:m.attack,p=name==="walk"?m.phase:1,start=name==="walk"?-angle*p:0;track(m.n,"rotation",[quat(m.axis,start),quat(m.axis,angle*p),quat(m.axis,start)])}}
 return a}
 let animations=[clip("idle",1.8),clip("walk",.72),clip("attack",.75),clip("defeat",.9)];
 let alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",encoded="";for(let i=0;i<bytes.length;i+=3){let x=(bytes[i]<<16)|((bytes[i+1]??0)<<8)|(bytes[i+2]??0);encoded+=alphabet[(x>>18)&63]+alphabet[(x>>12)&63]+(i+1<bytes.length?alphabet[(x>>6)&63]:"=")+(i+2<bytes.length?alphabet[x&63]:"=")}
 let gltf={asset:{version:"2.0",generator:"Edran original rigid creature atelier 021D"},scene:0,scenes:[{nodes:[0]}],nodes,meshes,materials,accessors,bufferViews,buffers:[{byteLength:bytes.length,uri:"data:application/octet-stream;base64,"+encoded}],animations};
 return {gltf,stats:{triangles,primitives,nodes:nodes.length,bounds,clips:animations.map(a=>a.name),rig:"rigid_hierarchy",forward:"+Z",lod:low?1:0}}
}
function verify(a){
 const {gltf:g,stats:s}=a;let checks=0;function ok(b,m){checks++;if(!b)throw Error(m)}
 let abc="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",b64=g.buffers[0].uri.split(",")[1],raw=[];for(let i=0;i<b64.length;i+=4){let z=(abc.indexOf(b64[i])<<18)|(abc.indexOf(b64[i+1])<<12)|((abc.indexOf(b64[i+2])&63)<<6)|(abc.indexOf(b64[i+3])&63);raw.push((z>>16)&255);if(b64[i+2]!=="=")raw.push((z>>8)&255);if(b64[i+3]!=="=")raw.push(z&255)}
 let dv=new DataView(Uint8Array.from(raw).buffer);ok(raw.length===g.buffers[0].byteLength,"buffer bytes");ok(g.asset.version==="2.0","version");
 function val(i){let a=g.accessors[i],v=g.bufferViews[a.bufferView],d=a.type==="SCALAR"?1:a.type==="VEC3"?3:4,z=a.componentType===5123?2:4;ok(v.byteOffset%4===0&&v.byteOffset+v.byteLength<=raw.length&&v.byteLength===a.count*d*z,"buffer view");let o=[];for(let j=0;j<a.count*d;j++){let x=z===2?dv.getUint16(v.byteOffset+j*z,true):dv.getFloat32(v.byteOffset+j*z,true);ok(Number.isFinite(x),"finite");o.push(x)}return o}
 let tris=0;for(let m of g.meshes)for(let p of m.primitives){let pos=val(p.attributes.POSITION),ns=val(p.attributes.NORMAL),ix=val(p.indices);ok(pos.length===ns.length&&ix.length%3===0,"mesh lengths");ok(ix.every(i=>Number.isInteger(i)&&i>=0&&i<pos.length/3),"indices");for(let i=0;i<ns.length;i+=3)ok(Math.abs(Math.hypot(...ns.slice(i,i+3))-1)<.002,"normal");tris+=ix.length/3}
 ok(tris===s.triangles&&tris<=4500,"triangle cap");ok(s.primitives<=55&&s.nodes<=24,"draw/node cap");ok(s.bounds.min.every(Number.isFinite)&&s.bounds.max.every(Number.isFinite)&&s.bounds.max[1]>s.bounds.min[1],"bounds");
 let seen=new Set();function walk(n){ok(n>=0&&n<g.nodes.length&&!seen.has(n),"acyclic");seen.add(n);for(let c of g.nodes[n].children??[])walk(c)}walk(0);ok(seen.size===g.nodes.length,"connected");
 ok(g.animations.map(a=>a.name).join(",")==="idle,walk,attack,defeat","clips");for(let a of g.animations){ok(a.channels.length>0,"channels");let targets=new Set();for(let c of a.channels){let key=c.target.node+":"+c.target.path;ok(!targets.has(key)&&seen.has(c.target.node),"target");targets.add(key);let sam=a.samplers[c.sampler],t=val(sam.input),v=val(sam.output),d=c.target.path==="rotation"?4:3;ok(t[0]===0&&t[1]>0&&t[2]>t[1]&&v.length===t.length*d,"samples");ok(v.some((x,i)=>Math.abs(x-v[i%d])>.0001),"animated");if(d===4)for(let i=0;i<v.length;i+=4)ok(Math.abs(Math.hypot(...v.slice(i,i+4))-1)<.001,"quaternion")}}
 return checks
}
const folder=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../assets/edran_creatures_v2');let checks=0;for(const [key,cfg] of Object.entries(families)){let tris=[];for(const low of [false,true]){const a=make(key,cfg,low),n=verify(a),f=path.join(folder,key+(low?'-lod1':'')+'.gltf'),data=JSON.stringify(a.gltf)+'\n';checks+=n+1;if(process.argv.includes('--check')){if(fs.readFileSync(f,'utf8')!==data)throw Error('diff '+f)}else{fs.mkdirSync(folder,{recursive:true});fs.writeFileSync(f,data)}tris.push(a.stats.triangles)}if(tris[1]>=tris[0])throw Error('LOD '+key);checks++}console.log('CREATURE_GLTF',checks,'checks; 36 glTF');
