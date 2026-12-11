function plan(layout,manifest,quality="standard"){
 const caps={low:8,standard:16,high:24},biomes=["forest","ash","frost","citadel","abyss"];
 const zone=layout.zoneId,w=layout.width,h=layout.height,tile=layout.tileSize,seed=layout.seed;
 if(layout.version!=="edran-world-v2-layout-1"||!(/^[fchlrms][0-4]$/).test(zone)||!Number.isInteger(w)||!Number.isInteger(h)||w<3||h<3||w>256||h>256||!Number.isInteger(seed)||seed<0||seed>4294967295||!Number.isFinite(tile)||tile<4||tile>16||!caps[quality]||!layout.origin||!["x","y","z"].every(k=>Number.isFinite(layout.origin[k])))return {};
 if(!Array.isArray(layout.tiles)||layout.tiles.length!==h||layout.tiles.some(r=>!Array.isArray(r)||r.length!==w||r.some(v=>v!==0&&v!==1)))return {};
 if(!["sectors","routes","gates","sites","packs"].every(k=>Array.isArray(layout[k]))||!layout.entrance||!layout.waypoint||!layout.guardian||layout.sectors.length===0||layout.sectors.length>64||layout.routes.length>128||layout.gates.length>64||layout.sites.length>512||layout.packs.length>4096)return {};
 const biome=biomes[Number(zone[1])],style=manifest.acts[Number(zone[1])];
 const floor=(x,y)=>x>=0&&y>=0&&x<w&&y<h&&layout.tiles[y][x]===0;
 const point=p=>p&&Number.isInteger(p.x)&&Number.isInteger(p.y)&&floor(p.x,p.y);
 const reserved=new Set(),occupied=new Set(),key=(x,y)=>y*w+x;
 const reserve=(p,r)=>{if(!point(p))return false;for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++){const x=p.x+dx,y=p.y+dy;if(x>=0&&y>=0&&x<w&&y<h)reserved.add(key(x,y));}return true;};
 if(!reserve(layout.entrance,3)||!reserve(layout.waypoint,2))return {};
 for(const g of layout.gates)if(!reserve(g,3))return {};
 for(const s of layout.sites)if(!reserve(s,1))return {};
 if(Object.keys(layout.guardian).length&&!reserve(layout.guardian,3))return {};
 let routes=0,members=0;
 for(const route of layout.routes){if(!Array.isArray(route.points)||!route.points.length||route.points.length>2048)return {};for(let i=0;i<route.points.length;i++){const p=route.points[i];if(++routes>16384||!reserve(p,1)||i&&Math.abs(p.x-route.points[i-1].x)+Math.abs(p.y-route.points[i-1].y)!==1)return {};}}
 for(const pack of layout.packs){if(!Array.isArray(pack.members)||pack.members.length>15||pack.members.length<6)return {};for(const p of pack.members)if(++members>16384||!reserve(p,0))return {};}
 const sectors=[...layout.sectors];const seen=new Set();
 for(const r of sectors){if(typeof r.id!=="string"||!r.id.startsWith("sector-v2/"+zone+"/")||!(/^[a-zA-Z0-9_/-]+$/).test(r.id)||seen.has(r.id)||!point(r)||!Number.isInteger(r.w)||!Number.isInteger(r.h)||r.w<1||r.h<1||r.w>w||r.h>h)return {};seen.add(r.id);}
 sectors.sort((a,b)=>a.id<b.id?-1:a.id>b.id?1:0);
 const hash=s=>{let n=2166136261;for(let i=0;i<s.length;i++)n=Math.imul(n^s.charCodeAt(i),16777619)>>>0;return n;};
 const palette=zone[1]==="0"?{f:["vegetation","root_arch","rock","landmark","fence"],c:["ruin","rock","root_arch","landmark"],h:["building","fence","vegetation","rock"],r:["willow","rock","ruin","landmark"],m:["mine_beam","rock","ruin","fence"],s:["ruin","landmark","rock","fence"],l:["ruin","landmark","rock","root_arch"]}[zone[0]]:{f:["vegetation","rock","landmark","ruin"],c:["ruin","rock","landmark","fence"],h:["building","fence","vegetation","rock"],r:["vegetation","rock","ruin","landmark"],m:["rock","ruin","building","fence"],s:["ruin","landmark","rock","fence"],l:["landmark","ruin","rock","vegetation"]}[zone[0]];
 let total=0,tri0=0,tri1=0;const out=[];
 for(const r of sectors){
  const candidates=[];const x0=r.x-Math.floor(r.w/2),y0=r.y-Math.floor(r.h/2);
  for(let y=Math.max(0,y0);y<Math.min(h,y0+r.h);y++)for(let x=Math.max(0,x0);x<Math.min(w,x0+r.w);x++)if(floor(x,y)&&!reserved.has(key(x,y))&&!occupied.has(key(x,y)))candidates.push({x,y,rank:hash(seed+"|"+zone+"|"+r.id+"|"+x+"|"+y)});
  candidates.sort((a,b)=>a.rank-b.rank||a.y-b.y||a.x-b.x);
  const placements=[];
  for(const p of candidates){
   if(placements.length>=caps[quality]||total>=512||tri0>=60000)break;
   if(occupied.has(key(p.x,p.y)))continue;
   for(let j=0;j<palette.length;j++){
    const kind=palette[(p.rank+j)%palette.length],id="art-v2/"+biome+"/"+kind,entry=manifest.entries[id];if(!entry||entry.walkableDecoration)continue;
    const turns=(p.rank>>>8)%4;let [sx,sz]=entry.footprint;if(turns%2)[sx,sz]=[sz,sx];sx+=2*entry.clearance;sz+=2*entry.clearance;
    const ax=Math.floor(p.x+.5-(sx*.5+.001)/tile),bx=Math.floor(p.x+.5+(sx*.5+.001)/tile),ay=Math.floor(p.y+.5-(sz*.5+.001)/tile),by=Math.floor(p.y+.5+(sz*.5+.001)/tile);
    const touched=[];let ok=true;for(let y=ay;y<=by;y++)for(let x=ax;x<=bx;x++){if(!floor(x,y)||reserved.has(key(x,y))||occupied.has(key(x,y)))ok=false;else touched.push(key(x,y));}
    if(!ok||tri0+entry.lods[0].triangles>60000)continue;
    for(const k of touched)occupied.add(k);
    placements.push({id:"decor-v2/"+zone+"/"+r.id.split("/").pop()+"/"+p.x+"-"+p.y,kitId:id,tileX:p.x,tileY:p.y,quarterTurns:turns,position:{x:layout.origin.x+(p.x+.5)*tile,y:layout.origin.y,z:layout.origin.z+(p.y+.5)*tile},cells:touched});
    total++;tri0+=entry.lods[0].triangles;tri1+=entry.lods[1].triangles;break;
   }
  }
  out.push({sectorId:r.id,placements});
 }
 return {schema:"edran-world-placement-1",zoneId:zone,seed,quality,biome,style:{sky:style.sky,ambient:style.ambient,sunEnergy:style.sunEnergy,fogDensity:style.fogDensity,ambientReference:style.ambientReference},sectors:out,summary:{instances:total,triangleEstimateLod0:tri0,triangleEstimateLod1:tri1,reservedCells:reserved.size,occupiedCells:occupied.size,sectorCap:caps[quality],zoneCap:512,triangleCap:60000}};
}
function synthetic(zone,seed=0){
 const w=24,h=24, tile=zone[1]==="0"?9:6;
 const tiles=Array.from({length:h},(_,y)=>Array.from({length:w},(_,x)=>x===0||y===0||x===w-1||y===h-1||x===12&&y>4&&y<17?1:0));
 const points=Array.from({length:18},(_,i)=>({x:3+i,y:3}));
 return {version:"edran-world-v2-layout-1",zoneId:zone,seed,width:w,height:h,tileSize:tile,origin:{x:-72,y:0,z:-72},style:"synthetic-fixture",tiles,entrance:{x:3,y:3},gates:[{x:20,y:3}],waypoint:{x:4,y:19},sites:[{x:18,y:18}],guardian:{},sectors:[{id:"sector-v2/"+zone+"/0",x:6,y:12,w:10,h:16},{id:"sector-v2/"+zone+"/1",x:18,y:12,w:10,h:16}],routes:[{points}],packs:[{members:[{x:6,y:7},{x:7,y:7},{x:8,y:7},{x:9,y:7},{x:6,y:8},{x:7,y:8}]}]};
}
function verify(layout,manifest,quality){
 let checks=0;const ck=(v,m)=>{checks++;if(!v)throw Error(m)};
 const p=plan(layout,manifest,quality);ck(p.schema==="edran-world-placement-1","plan");ck(JSON.stringify(p)===JSON.stringify(plan(layout,manifest,quality)),"determinism");
 const w=layout.width,h=layout.height,key=(x,y)=>y*w+x;const blocked=new Set();const reserve=(q,r)=>{for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++){const x=q.x+dx,y=q.y+dy;if(x>=0&&y>=0&&x<w&&y<h)blocked.add(key(x,y));}};
 reserve(layout.entrance,3);reserve(layout.waypoint,2);for(const q of layout.gates)reserve(q,3);for(const q of layout.sites)reserve(q,1);if(Object.keys(layout.guardian).length)reserve(layout.guardian,3);for(const r of layout.routes)for(const q of r.points)reserve(q,1);for(const pack of layout.packs)for(const q of pack.members)reserve(q,0);
 const used=new Set(),ids=new Set();let n=0,t0=0,t1=0;
 for(const s of p.sectors){ck(layout.sectors.some(x=>x.id===s.sectorId),"sector");ck(s.placements.length<=p.summary.sectorCap,"sector cap");for(const e of s.placements){const row=manifest.entries[e.kitId];ck(!!row&&!row.walkableDecoration&&row.biome===p.biome,"allowlist");ck(!ids.has(e.id),"id");ids.add(e.id);ck(e.position.x===layout.origin.x+(e.tileX+.5)*layout.tileSize&&e.position.z===layout.origin.z+(e.tileY+.5)*layout.tileSize&&e.position.y===layout.origin.y,"origin");let [sx,sz]=row.footprint;if(e.quarterTurns%2)[sx,sz]=[sz,sx];sx+=2*row.clearance;sz+=2*row.clearance;const expected=[];for(let y=Math.floor(e.tileY+.5-(sz*.5+.001)/layout.tileSize);y<=Math.floor(e.tileY+.5+(sz*.5+.001)/layout.tileSize);y++)for(let x=Math.floor(e.tileX+.5-(sx*.5+.001)/layout.tileSize);x<=Math.floor(e.tileX+.5+(sx*.5+.001)/layout.tileSize);x++)expected.push(key(x,y));ck(JSON.stringify(expected)===JSON.stringify(e.cells),"footprint");for(const cell of e.cells){const x=cell%w,y=Math.floor(cell/w);ck(x>=0&&x<w&&y>=0&&y<h&&layout.tiles[y][x]===0,"floor");ck(!blocked.has(cell),"reservation");ck(!used.has(cell),"overlap");used.add(cell);}n++;t0+=row.lods[0].triangles;t1+=row.lods[1].triangles;}}
 ck(n===p.summary.instances&&n<=512,"count");ck(t0===p.summary.triangleEstimateLod0&&t0<=60000&&t1===p.summary.triangleEstimateLod1,"budget");ck(used.size===p.summary.occupiedCells&&blocked.size===p.summary.reservedCells,"cells");
 return {checks,summary:p.summary};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const dir=path.dirname(fileURLToPath(import.meta.url));
const root=path.resolve(dir,'../../..');
const manifest=JSON.parse(fs.readFileSync(path.join(root,'assets/edran_world_v2/manifest.json'),'utf8'));
let checks=0,cases=0;
for(const zone of ['f0','c0','h0','r0','m0','s0','l0']){const m=JSON.parse(fs.readFileSync(path.join(dir,'fixtures',zone+'.json'),'utf8'));for(const q of ['low','standard','high']){const r=verify(m,manifest,q);checks+=r.checks;cases++;}}
for(let a=1;a<5;a++)for(const c of 'fchlrms')for(const q of ['low','standard','high']){const r=verify(synthetic(c+a,31),manifest,q);checks+=r.checks;cases++;}
const x=synthetic('f1');for(const mutate of [m=>m.version='unknown',m=>m.tiles[0].pop(),m=>m.entrance.x=-1,m=>m.routes[0].points[1].x+=2,m=>m.sectors.push(m.sectors[0]),m=>m.packs[0].members.pop(),m=>m.origin.x=NaN]){const bad=JSON.parse(JSON.stringify(x));mutate(bad);if(Object.keys(plan(bad,manifest)).length)throw Error('invalid accepted');checks++;}
console.log('PLACEMENT_ORACLE',checks,'checks',cases,'cases');
