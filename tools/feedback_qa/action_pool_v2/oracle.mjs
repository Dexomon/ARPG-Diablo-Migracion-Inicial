// Reference model, not a GDScript/runtime test.
import assert from 'node:assert/strict';
let checks=0,serial=0,clock=0;const slots=Array(8).fill(null);
const ck=(v)=>{assert.ok(v);checks++};
function take(kind){const p=kind==='text'?2:1;if(kind==='text'&&slots.filter(s=>s?.kind==='text').length>=5)return null;let i=slots.indexOf(null);if(i<0){i=slots.reduce((a,s,j)=>s.p<slots[a].p||s.p===slots[a].p&&s.start<slots[a].start?j:a,0);if(slots[i].p>=p)return null;}return slots[i]={i,lease:++serial,kind,p,start:clock,end:clock+(kind==='text'?840:220)}}
function release(s){if(slots[s.i]?.lease!==s.lease)return false;slots[s.i]=null;return true}
const old=take('ring');slots.fill(null);const fresh=take('ring');ck(!release(old));ck(slots[fresh.i]===fresh);
for(let frame=0;frame<1000;frame++){clock+=16;for(let i=0;i<8;i++)if(slots[i]?.end<=clock)slots[i]=null;for(let hit=0;hit<48;hit++){take('ring');take('text');ck(slots.filter(Boolean).length<=8);ck(slots.filter(s=>s?.kind==='text').length<=5);ck(new Set(slots.filter(Boolean).map(s=>s.lease)).size===slots.filter(Boolean).length)}}
console.log('reference checks',checks);
