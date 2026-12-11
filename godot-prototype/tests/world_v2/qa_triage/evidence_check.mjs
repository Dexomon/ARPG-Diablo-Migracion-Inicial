import {readFileSync} from 'node:fs';
const e=JSON.parse(readFileSync(new URL('./evidence.json',import.meta.url),'utf8'));
if(e.summaries.length!==5||e.summaries.some(s=>{const [a,b]=s.split(': ')[1].split('/');return a!==b}))throw Error('invalid captured evidence');
for(const s of e.sources)if(s.same!==(s.aSha===s.bSha))throw Error(s.path);
console.log({runId:e.runId,jobId:e.jobId,summaries:e.summaries,identical:e.sources.filter(s=>s.same).length,unavailable:e.sources.filter(s=>!s.aSha).length,different:e.sources.filter(s=>s.aSha&&!s.same).length});
