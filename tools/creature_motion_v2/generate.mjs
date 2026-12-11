function generate(reg){
 const spec={wolf:["quadruped",1.1,.46,.55],wolfdark:["quadruped",1.26,.63,.81],frostwolf:["quadruped",.82,.35,.43],archer:["archer",.95,.26,.5],archerS:["archer",1.16,.38,.65],cultist:["ritual",.76,.35,.61],mage:["ritual",.62,.26,.83],treant:["heavy",.52,.31,.67],ogre:["heavy",.7,.48,.94],ghoul:["lurch",1.3,.62,.86],knight:["guarded",.86,.28,.62],bat:["winged",1.8,.8,.68],scorp:["scorpion",1.35,.38,.92],ghost:["float",.74,.17,.36],wraith:["float",1.14,.3,.72],imp:["imp",1.5,.6,.64],lavaImp:["imp",1.23,.46,.89],slime:["slime",.82,.36,.7],goblin:["lurch",1.3,.56,.75],skeleton:["guarded",1.05,.43,.66],spider:["spider",1.44,.38,.72],golem:["heavy",.55,.27,.83],"rey-esqueleto":["king",.71,.35,.72],"matriarca-arana":["spider",.9,.53,.92],"coloso-magma":["colossus",.42,.26,1],"senor-vacio":["void",.72,.22,.8],"dragon-ancestral":["dragon",.6,.48,.95]};
 const wave=[0,1,0,-1,0],pulse=[0,-.35,1,.42,0],hold=[0,.75,1,.72,0],fall=[0,.2,.6,1,1],step=[0,1,0,1,0];
 const t=(node,mode,axis,amp,shape)=>({node,mode,axis,keys:shape.map((v,i)=>[i/4,+(amp*v).toFixed(4)])});
 const r=(n,a,v,s=wave)=>t(n,"rotation",a,v,s),p=(n,v,s=wave)=>t(n,"position","y",v,s),sq=(n,v,s=wave)=>t(n,"squash","y",v,s);
 const profiles={};let checks=0;const ck=(ok,m)=>{checks++;if(!ok)throw Error(m)};
 for(const [key,m] of Object.entries(reg.models)){
  if(key==="frost_guardian")continue;
  const family=Object.values(reg.entries).find(e=>e.modelKey===key)?.family??(key==="golem-frost"?"golem":"");ck(!!spec[family],"family "+key);
  const [style,speed,gait,power]=spec[family],modern=key.startsWith("edran-v2-"),body=modern?"body":"torso",x=modern?"x":"z",y="y",z=modern?"z":"x";
  let idle=[],walk=[],attack=[],anticipate=[],defeat=[r(body,z,.9,fall)];
  if(style==="quadruped"){
   idle=[r("head",x,.09),r("tail",y,.26)];walk=[p(body,.06,step),r("head",x,.13),r("tail",y,.3),...["leg_-1_-1","leg_-1_1","leg_1_-1","leg_1_1"].map((n,i)=>r(n,x,gait*(i===0||i===3?1:-1)))];attack=[r(body,x,power,pulse),r("head",x,-power*.75,pulse),r("tail",x,.3,hold),r("leg_-1_1",x,.5,hold),r("leg_1_1",x,.5,hold)];anticipate=[r("head",x,-.27,hold),r("leg_-1_1",x,.35,hold),r("leg_1_1",x,.35,hold)];
  }else if(style==="winged"){
   idle=[r("wing_-1",z,.32),r("wing_1",z,-.32),p(body,.08)];walk=[r("wing_-1",z,gait),r("wing_1",z,-gait),p(body,.14),r("head",x,.15)];attack=[r(body,x,power*.7,pulse),r("wing_-1",z,-.72,hold),r("wing_1",z,.72,hold),p(body,-.16,hold)];anticipate=[r("wing_-1",z,.8,hold),r("wing_1",z,-.8,hold)];defeat.push(p(body,-.35,fall));
  }else if(style==="scorpion"||style==="spider"){
   const sc=style==="scorpion",legs=Array.from({length:8},(_,i)=>sc?"leg_"+(i<4?"-1":"1")+"_"+i%4:"leg"+(i<4?"R":"L")+(i%4+1)),a=sc?"claw_-1":"fangR",b=sc?"claw_1":"fangL",tail=sc?"tail":"abdomen";
   idle=[r(tail,x,.18),r(a,y,.13),r(b,y,-.13)];walk=[...legs.map((n,i)=>r(n,y,gait*(i%2?1:-1)*(i<4?1:-1))),r(tail,x,.22)];attack=[r(tail,x,-power*.7,pulse),r(a,y,.54,hold),r(b,y,-.54,hold),r("head",x,.25,hold)];anticipate=[r(tail,x,.65,hold),r(a,y,-.4,hold),r(b,y,.4,hold)];if(!sc){attack.push(r("legR1",z,.5,pulse),r("legL1",z,-.5,pulse));anticipate.push(r("legR1",z,.55,hold),r("legL1",z,-.55,hold));}
  }else if(style==="float"||style==="void"){
   const arms=style==="void"?["armR","armL"]:["sleeve_-1","sleeve_1"];idle=[r(body,z,.09),r(arms[0],x,.2),r(arms[1],x,-.2)];walk=[r(body,x,gait),r(arms[0],z,.35),r(arms[1],z,-.35)];attack=[r(body,y,power*.4,pulse),r(arms[0],z,power,hold),r(arms[1],z,-power,hold)];anticipate=[r(arms[0],z,.75,hold),r(arms[1],z,-.75,hold)];if(modern){idle.push(p(body,.12));walk.push(p(body,.18));defeat.push(sq(body,-.3,fall));}else{idle.push(r("halo",y,.25));attack.push(r("halo",z,.6,hold));anticipate.push(r("head",x,-.25,hold));}
  }else if(style==="slime"){
   idle=[sq(body,.15)];walk=[sq(body,gait,[0,-.5,1,-.5,0]),p(body,.12,step)];attack=[sq(body,-power*.5,hold),p(body,.18,pulse)];anticipate=[sq(body,-.28,hold)];defeat=[sq(body,-.58,fall)];
  }else if(style==="dragon"){
   idle=[r("neck",x,.08),r("wingR",x,.16),r("wingL",x,-.16),r("tail1",y,.15),r("tail2",y,-.2)];walk=[r("legR",x,gait),r("legL",x,-gait),r("armR",x,-gait*.7),r("armL",x,gait*.7),r("tail1",y,.3),r("wingR",x,.24),r("wingL",x,-.24)];attack=[r("neck",x,-.45,pulse),r("jaw",x,.8,hold),r("head",y,power*.38,pulse),r("wingR",x,.6,hold),r("wingL",x,-.6,hold)];anticipate=[r("neck",x,.4,hold),r("jaw",x,.45,hold)];defeat.push(r("neck",x,.3,fall));
  }else{
   const a=modern?"arm_-1":"armR",b=modern?"arm_1":"armL",l=modern?"leg_-1":"legR",q=modern?"leg_1":"legL";
   idle=[r("head",y,.09),r(body,z,.055),r(a,x,.075),r(b,x,-.075)];walk=[r(l,x,gait),r(q,x,-gait),r(a,x,-gait*.65),r(b,x,gait*.65),r(body,z,gait*.12)];if(modern)walk.push(p(body,.045,step));else walk.push(r("shinR",x,gait*.6),r("shinL",x,-gait*.6));
   if(style==="archer"){attack=[r(a,z,-power,hold),r(b,x,-power*.9,hold),r(body,y,.3,pulse),r("head",y,-.18,hold)];anticipate=[r(a,z,-.55,hold),r(b,x,-.45,hold)];}
   else if(style==="ritual"){attack=[r(a,z,-power,hold),r(b,z,power,hold),r(body,y,.25,pulse),r("head",x,-.28,hold)];anticipate=[r(a,x,-.65,hold),r(b,x,-.65,hold)];}
   else if(["heavy","king","colossus"].includes(style)){attack=[r(a,x,-power*1.25,pulse),r(b,x,-power*.8,pulse),r(body,x,power*.36,pulse)];anticipate=[r(a,x,-.78,hold),r(b,x,-.5,hold),r(body,x,-.2,hold)];if(!modern)attack.push(r("forearmR",x,power*.5,pulse));if(style==="king")attack.push(r("head",y,.2,hold));}
   else{attack=[r(a,x,-power,pulse),r(b,z,power*.6,pulse),r(body,y,power*.4,pulse),r("head",x,.25,hold)];anticipate=[r(a,x,-.52,hold),r(body,z,.18,hold)];}
   if(style==="imp"){idle.push(r("tail",y,.28));walk.push(r("winglet_-1",z,.5),r("winglet_1",z,-.5));attack.push(r("tail",x,power*.7,pulse),r("winglet_-1",z,.65,hold),r("winglet_1",z,-.65,hold));}
  }
  const cl=(duration,loop,tracks)=>({duration,loop,tracks}),clips={idle:cl(2.4/speed,true,idle),walk:cl(.9/speed,true,walk),attack:cl(.75/Math.sqrt(speed),false,attack),anticipate:cl(.85/Math.sqrt(speed),false,anticipate),defeat:cl(.9/Math.sqrt(speed),false,defeat)};
  for(const c of Object.values(clips)){ck(c.duration>=.3&&c.duration<=6,"duration");ck(c.tracks.length>0&&c.tracks.length<=20,"tracks");for(const t of c.tracks){ck(t.keys.length===5&&t.keys[0][0]===0&&t.keys.at(-1)[0]===1,"keys");ck(t.keys.every(([u,v],i)=>Number.isFinite(v)&&Math.abs(v)<=1.5&&(!i||u>t.keys[i-1][0])),"values");ck(!c.loop||t.keys[0][1]===t.keys.at(-1)[1],"loop");}}
  profiles[key]={family,style,sourceFrontX:m.sourceFrontX,scale:m.scale,requiredNodes:[...new Set(Object.values(clips).flatMap(c=>c.tracks.map(t=>t.node)))].sort(),lods:m.lods.map(l=>({resourcePath:l.resourcePath,triangles:l.triangles,primitives:l.primitives,blobSha:l.blobSha})),clips};
 }
 const normal=[...new Set(Object.values(reg.entries).filter(e=>!e.boss).map(e=>e.family))].sort(),bossIds=Object.keys(reg.entries).filter(k=>reg.entries[k].boss);
 ck(normal.length===22&&normal.every(f=>Object.values(profiles).some(p=>p.family===f)),"22 families");ck(bossIds.length===5&&bossIds.every(id=>profiles[reg.entries[id].modelKey]),"5 bosses");ck(Object.keys(profiles).length===Object.keys(reg.models).length-1,"models");
 return {data:{schema:"edran-creature-motion-1",profiles,normalFamilies:normal,bossIds,fallbackModels:["frost_guardian"]},checks};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..');
const r=generate(JSON.parse(fs.readFileSync(path.join(root,'assets/edran_creatures_v2/registry.json'),'utf8')));const file=path.join(root,'assets/edran_creature_motion_v2/manifest.json'),content=JSON.stringify(r.data)+'\n';if(process.argv.includes('--check')){if(fs.readFileSync(file,'utf8')!==content)throw Error('manifest differs');}else fs.writeFileSync(file,content);console.log('MOTION',r.checks);
