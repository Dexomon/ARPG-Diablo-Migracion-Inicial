function buildTable(catalog,mapperSource,audioSource,specSource){
 const source=JSON.parse(catalog),match=mapperSource.match(/const FAMILIES=(\{[\s\S]*?\n\})/),families=JSON.parse(match[1]);let checks=0;
 const ck=(ok,m)=>{checks++;if(!ok)throw Error(m)};
 const audioKinds=JSON.parse(audioSource.match(/const KINDS := (\{[\s\S]*?\n\})/)[1]);
 const types=JSON.parse(specSource.match(/const TYPES=(\[[^\n]+\])/)[1]),mx=JSON.parse(specSource.match(/const MAPPED_MX=(\[[^\n]+\])/)[1]),ef=JSON.parse(specSource.match(/const MAPPED_EF=(\[[^\n]+\])/)[1]);
 const elements=JSON.parse(specSource.match(/const ELEMENTS=(\[[^\n]+\])/)[1]);
 const neutral={melee:"melee",projectile:"projectile",area:"impact",dash:"dodge",beam:"arcane",guard:"block",heal:"heal",summon:"arcane",status:"arcane",element:"arcane"};
 const clips={melee:"attack",projectile:"attack",area:"attack",dash:"dodge",beam:"attack",guard:"idle",heal:"idle",summon:"attack",status:"idle",element:""};
 const entries={},priority={};let skills=0,runes=0,ops=0,early=0;
 for(const [cls,group] of Object.entries(source)){
  priority[cls]={skills:0,runes:0};ck(group.skills.length===20,cls);
  for(const item of group.skills){
   const s=item.skill,p=s.legacyParams;skills++;ck(s.cls===cls&&s.id===cls+"/"+(skills-1)%20,"skill id");
   const primary=p.mx||s.type;ck(p.mx?mx.includes(primary):types.includes(primary),"primary");
   const fx=Array.isArray(p.fx)?p.fx:p.fx?[p.fx]:[];ck(fx.every(x=>ef.includes(x)),"fx");
   ck(item.runes.length===5,"rune count");
   for(const r of [null,...item.runes]){
    const index=r?r.index:-1;if(r){runes++;ck(r.skillId===s.id&&index>=0&&index<5,"rune identity");ck(!r.behavior||ef.includes(r.behavior)||r.behavior==="echo","behavior");ck(!r.element||elements.includes(r.element),"element");}
    const element=r?.element||(typeof p.el==="string"?p.el:"")||"physical";
    const level=Math.max(s.unlockLevel,r?.unlockLevel??0);const selected=level<=20;if(selected){early++;priority[cls][r?"runes":"skills"]++;}
    const list=[[primary,"cast"],...fx.map(x=>[x,"cast_extra"]),...(r?.behavior?[[r.behavior,"rune"]]:[]),...(r?.element?[["element","rune"]]:[])];
    const operations=list.map(([kind,trigger],i)=>{
      let family=Object.keys(families).find(k=>families[k].includes(kind));ck(!!family,"family "+kind);if(i===0&&!p.mx&&p.ch&&!["guard","heal"].includes(family))family=family==="beam"?"beam":"area";
      const cue=element!=="physical"&&["projectile","area","beam","element","summon","status"].includes(family)?element:neutral[family];
      ck(!!audioKinds[cue],"cue");ck(clips[family]!==undefined,"clip");ops++;
      return {kind,trigger,family,cue,clip:clips[family]};
    });
    const key=s.id+"|"+index;ck(!entries[key],"duplicate");
    entries[key]={skillId:s.id,runeIndex:index,classId:cls,unlockLevel:level,early:selected,element,operations};
   }
  }
 }
 ck(skills===140&&runes===700&&Object.keys(entries).length===840,"counts");
 return {table:{schema:"edran-skill-presentation-2",source:"SkillCatalog/ExecutionSpec/skill_visual_map; presentation only",stats:{skills,runes,variants:840,operations:ops,early,priority},entries},checks};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const read=p=>fs.readFileSync(path.join(root,p),'utf8');
const r=buildTable(read('scripts/skill_core/catalog.json'),read('scripts/combat_feedback_view/skill_visual_map.gd'),read('scripts/audio_feedback/combat_audio.gd'),read('scripts/skill_execution_core/execution_spec.gd'));
if(JSON.stringify(r.table)!==JSON.stringify(JSON.parse(read('assets/edran_skill_fx_v2/table.json'))))throw Error('table differs');
console.log('SKILL_ORACLE',r.checks,r.table.stats);
