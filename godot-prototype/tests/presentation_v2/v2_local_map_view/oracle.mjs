import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const fs=JSON.parse(readFileSync(new URL('../../../assets/edran_v2_local_map_view/fixtures.json',import.meta.url),'utf8'));
for(const f of fs)for(const [w,h] of [[220,220],[400,360],[640,480]]){const s=Math.min((w-12)/f.width,(h-12)/f.height),x=(w-f.width*s)/2,y=(h-f.height*s)/2;assert(s>0);assert(x>=5.99);assert(y>=5.99);assert(x+2.5*s<w&&y+3.5*s<h);assert(!f.discovered.some(c=>c[0]===f.hiddenSite[0]&&c[1]===f.hiddenSite[1]));}console.log('093D reference checks',fs.length*3*5);
