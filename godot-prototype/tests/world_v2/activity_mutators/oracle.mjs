import {readFileSync} from "node:fs";
const parseData=s=>JSON.parse(s.slice(s.indexOf("const DATA :=")+"const DATA :=".length).trim());
const load=p=>parseData(readFileSync(new URL(p,import.meta.url),"utf8"));
function run(data,plans) {
 let checks=0,cases=0,selectedIds=new Set();
 const ok=(v,m)=>{checks++;if(!v)throw Error(m)};
 const metrics=["inspectedSites","routeOrder","reported","returned","canonicalGuardianWon","elapsedMs"];
 const types=["contract","rift","extreme_rift"];
 const integer=(v,a,b)=>Number.isSafeInteger(v)&&v>=a&&v<=b;
 const unique=(v,n,domain)=>Array.isArray(v)&&v.length<=n&&new Set(v).size===v.length&&v.every(x=>typeof x==="string"&&x.length>0&&x.length<=80&&(!domain||domain.includes(x)));
 const valueOk=(metric,v)=>metric==="inspectedSites"?integer(v,0,2):metric==="elapsedMs"?integer(v,0,Number.MAX_SAFE_INTEGER):metrics.includes(metric)&&typeof v==="boolean";
 function preview(c){
  if(Object.keys(c).sort().join("|")!==["act","seed","level","difficultyIndex","allowedTypes","accessibleZones","planId","supportedMetrics"].sort().join("|")||!integer(c.act,1,4)||!integer(c.seed,0,4294967295)||!integer(c.level,1,70)||!integer(c.difficultyIndex,0,23)||(c.level<70&&c.difficultyIndex>3)||typeof c.planId!=="string"||!/^[A-Za-z0-9:/_-]{1,80}$/.test(c.planId)||!unique(c.allowedTypes,3,types)||!unique(c.accessibleZones,35)||!unique(c.supportedMetrics,6,metrics))return null;
  const p=plans.find(p=>p.id===c.planId&&p.act===c.act&&p.minLevel<=c.level&&c.allowedTypes.includes(p.activityType)&&p.route.every(z=>c.accessibleZones.includes(z)));
  if(!p||(p.activityType==="extreme_rift"&&c.difficultyIndex<3))return null;
  const candidates=data.filter(r=>r.activityType===p.activityType&&r.minDifficulty<=c.difficultyIndex&&c.supportedMetrics.includes(r.metric)).map(r=>({...r}));
  const rank=(c.seed*1664525+1013904223+c.act*97+c.difficultyIndex*31)>>>0;
  return {candidates,selected:candidates.length?{...candidates[rank%candidates.length]}:null};
 }
 function simulate(c,o){
  const r=preview(c)?.selected;
  if(!r||Object.keys(o).sort().join("|")!=="canonicalCompleted|metric|value"||o.metric!==r.metric||typeof o.canonicalCompleted!=="boolean"||!valueOk(r.metric,o.value))return null;
  const met=r.op==="gte"?o.value>=r.target:r.op==="lte"?o.value<=r.target:o.value===r.target;
  return !o.canonicalCompleted?"pending":met?"met":"not_met";
 }
 ok(data.length===15&&new Set(data.map(r=>r.id)).size===15,"unique rules");
 ok(plans.length===12,"12 source plans");
 for(const t of types)ok(data.filter(r=>r.activityType===t).length===5,"coverage");
 for(const r of data){ok(types.includes(r.activityType)&&metrics.includes(r.metric)&&integer(r.minDifficulty,0,23)&&valueOk(r.metric,r.target),"domain");ok(r.metric!=="elapsedMs"||r.activityType==="extreme_rift"&&r.op==="lte"&&r.target<900000,"timer");ok(r.metric!=="canonicalGuardianWon"||r.activityType!=="contract","guardian");}
 for(const p of plans)for(let d=0;d<24;d++)for(const seed of [...Array.from({length:30},(_,i)=>i),4294967295]){
  cases++;
  const c={act:p.act,seed,level:70,difficultyIndex:d,allowedTypes:[p.activityType],accessibleZones:[...new Set(p.route)],planId:p.id,supportedMetrics:[...metrics]};
  const v=preview(c);
  if(p.activityType==="extreme_rift"&&d<3){ok(v===null,"extreme gate");continue}
  ok(v!==null&&v.candidates.length>0,"eligible");
  ok(JSON.stringify(v)===JSON.stringify(preview(c)),"determinism");
  ok(v.candidates.every(r=>r.minDifficulty<=d&&r.activityType===p.activityType),"compatibility");
  const r=v.selected;selectedIds.add(r.id);
  ok(simulate(c,{metric:r.metric,value:r.target,canonicalCompleted:true})==="met","threshold");
  const fail=r.op==="gte"?r.target-1:r.op==="lte"?r.target+1:false;
  ok(simulate(c,{metric:r.metric,value:fail,canonicalCompleted:true})==="not_met","negative threshold");
  ok(simulate(c,{metric:r.metric,value:r.target,canonicalCompleted:false})==="pending","pending");
  ok(simulate(c,{metric:r.metric,value:"invalid",canonicalCompleted:true})===null,"bad value");
  ok(preview({...c,supportedMetrics:[]}).selected===null,"unsupported observation");
  ok(preview({...c,allowedTypes:[]})===null,"access type");
  ok(preview({...c,accessibleZones:[]})===null,"access zones");
  ok(preview({...c,seed:-1})===null,"invalid seed");
  ok(preview({...c,accessibleZones:[...c.accessibleZones,c.accessibleZones[0]]})===null,"duplicate");
  ok(preview({...c,level:p.minLevel-1})===null,"min level");
  ok(simulate(c,{metric:r.metric,value:r.target,canonicalCompleted:true,extra:true})===null,"extra field");
  v.selected.title="mutated";ok(preview(c).selected.title!=="mutated","copy isolation");
 }
 ok(selectedIds.size===15,"every rule selected");
 return {checks,cases,selected: selectedIds.size};
}
console.log(JSON.stringify(run(load("../../../scripts/world_v2/activity_mutators/mutator_data.gd"),load("../../../scripts/world_v2/expedition_content/expedition_data.gd"))));
