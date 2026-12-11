import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
export function classify({status,signal,error,stdout="",stderr=""}) {
 if(error||signal||status!==0)return "failed";
 if(/(?:^|\n)\s*(?:SCRIPT ERROR:|ERROR:|Parse Error:)/i.test(stdout+"\n"+stderr))return "diagnostic";
 return "passed";
}
export function plan(manifest,own) {
 const rows=manifest.candidates.flatMap(r=>r.tests.filter(p=>p.endsWith("/oracle.mjs")||p.endsWith("/smoke.gd")||/tools\/feedback_qa\/(?:world_detail_qa\/benchmark|ui_accessibility_regression\/run|model_import_audit\/run)\.gd$/.test(p)).map(p=>({block:r.id,path:p,phase:p.endsWith(".mjs")?"reference":"headless"})));
 rows.push({block:"076D",path:"tests/presentation_v2/integration_manifest/oracle.mjs",phase:"reference"},{block:"041D",path:"tools/feedback_qa/presentation_suite_v2/run.gd",phase:"headless"},{block:"077D",path:"tests/presentation_v2/playtest_qa_round2/oracle.mjs",phase:"reference"},{block:"077D",path:own,phase:"headless"});
 return rows;
}
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const repoRoot=path.dirname(root);
const args=process.argv.slice(2), engine=args.includes('--engine');
const getArg=k=>{let i=args.indexOf(k);return i<0?null:args[i+1]};
const exe=getArg('--godot')||'godot';
const reportPath=getArg('--report');
const manifest=JSON.parse(fs.readFileSync(path.join(root,'assets/edran_integration_manifest_v2/manifest.json'),'utf8'));
const cases=plan(manifest,'tests/presentation_v2/playtest_qa_round2/smoke.gd');
const result={schema:'edran-round2-run-1',manifestSourceHead:manifest.sourceHead,checkoutHead:null,mode:engine?'reference+headless':'reference-only',runtimeCertified:false,gpuExecuted:false,results:[],import:{status:'not_run'},engineVersion:null};
const run=(command,argv,opts={})=>{
 const r=spawnSync(command,argv,{cwd:repoRoot,encoding:'utf8',timeout:240000,maxBuffer:8*1024*1024,...opts});
 return {status:classify(r),exitCode:r.status,signal:r.signal,error:r.error?.message||null,stdout:r.stdout||'',stderr:r.stderr||''};
};
const git=run('git',['rev-parse','HEAD']);
if(git.status==='passed')result.checkoutHead=git.stdout.trim();
for(const c of cases.filter(c=>c.phase==='reference')){
 const p=path.join(root,c.path);
 result.results.push({...c,...run(process.execPath,[p])});
}
if(engine){
 let dir=fs.mkdtempSync(path.join(os.tmpdir(),'edran-d-qa-'));
 const env={...process.env,HOME:dir,USERPROFILE:dir,APPDATA:dir,LOCALAPPDATA:dir,XDG_DATA_HOME:path.join(dir,'data'),XDG_CONFIG_HOME:path.join(dir,'config'),XDG_CACHE_HOME:path.join(dir,'cache')};
 try{
  const version=run(exe,['--version'],{env});
  result.engineVersion=version.status==='passed'?version.stdout.trim():null;
  if(version.status==='passed')result.import=run(exe,['--headless','--path',root,'--editor','--import','--quit'],{env});
  else result.import={status:'not_run',reason:'engine_unavailable',probe:version};
  for(const c of cases.filter(c=>c.phase==='headless')){
   result.results.push(result.import.status==='passed'?{...c,...run(exe,['--headless','--path',root,'--script',c.path],{env})}:{...c,status:'not_run',reason:'import_not_passed'});
  }
  // Preserve actual QA JSON/CSV outside the disposable home only when explicitly requested.
  if(reportPath){
   const files=[];
   function collect(dir0){for(const e of fs.readdirSync(dir0,{withFileTypes:true})){const p=path.join(dir0,e.name);if(e.isDirectory())collect(p);else if(p.includes('feedback_qa')&&/\.(json|csv)$/i.test(p)&&fs.statSync(p).size<=8*1024*1024)files.push({name:path.relative(dir,p),content:fs.readFileSync(p,'utf8')})}}
   collect(dir);
   result.exportedReports=files;
  }
 }finally{fs.rmSync(dir,{recursive:true,force:true})}
}else for(const c of cases.filter(c=>c.phase==='headless'))result.results.push({...c,status:'not_run',reason:'engine_not_requested'});
result.counts=result.results.reduce((o,r)=>(o[r.status]=(o[r.status]||0)+1,o),{});
const json=JSON.stringify(result,null,2);
if(reportPath)fs.writeFileSync(path.resolve(reportPath),json+'\n',{flag:'wx'});
console.log(json);
process.exitCode=result.results.some(r=>r.status==='failed'||r.status==='diagnostic'||(engine&&r.status==='not_run'))?1:0;
