import {readFileSync} from "node:fs";
const read=p=>JSON.parse(readFileSync(new URL("../../../scripts/world_v2/"+p,import.meta.url),"utf8").split("const DATA :=")[1].trim());
function verify(plans) {
 let checks=0,cases=0;const ok=(v,m)=>{checks++;if(!v)throw Error(m)};
 const maps={...plans[0].zones,...plans[1],...plans[2],...plans[3],...plans[4]};
 ok(Object.keys(maps).length===35,"35 plans");
 function build(id,z,seed,difficulty){
  const [w,h]=z.size,rank=(x,y)=>{let a=2166136261;for(const c of `${seed}|${id}|${x}|${y}`)a=Math.imul(a^c.charCodeAt(0),16777619)>>>0;return a},rooms=z.rooms.map(([x,y,a,b])=>[x+rank(x,y)%3-1,y+rank(y,x)%3-1,a,b]),tiles=new Uint8Array(w*h),taken=new Set(),used=new Set(),routes=[],anchors=[];
  const key=(x,y)=>y*w+x,floor=(x,y)=>x>0&&y>0&&x<w-1&&y<h-1&&tiles[key(x,y)]===1,carve=(x,y)=>{if(x>0&&y>0&&x<w-1&&y<h-1)tiles[key(x,y)]=1},reserve=(x,y,r)=>{for(let dx=-r;dx<=r;dx++)for(let dy=-r;dy<=r;dy++)if(Math.abs(dx)+Math.abs(dy)<=r&&x+dx>=0&&x+dx<w&&y+dy>=0&&y+dy<h)taken.add(key(x+dx,y+dy))},order=(a,b)=>rank(...a)-rank(...b)||a[1]-b[1]||a[0]-b[0];
  for(const [x,y,a,b] of rooms)for(let i=x-Math.floor(a/2);i<x-Math.floor(a/2)+a;i++)for(let j=y-Math.floor(b/2);j<y-Math.floor(b/2)+b;j++)carve(i,j);
  for(const [i,j] of z.links){let [x,y]=rooms[i],[a,b]=rooms[j];const route=[];while(true){route.push(key(x,y));for(let dx=-1;dx<=1;dx++)for(let dy=-1;dy<=1;dy++)carve(x+dx,y+dy);reserve(x,y,1);if(x===a&&y===b)break;if(x!==a)x+=Math.sign(a-x);else y+=Math.sign(b-y)}routes.push(route)}
  const start=key(rooms[0][0],rooms[0][1]);reserve(rooms[0][0],rooms[0][1],3);
  for(const i of Object.values(z.gateRooms)){const [x,y]=rooms[i];ok(floor(x+3,y+3),"gate "+id);anchors.push(key(x+3,y+3));reserve(x+3,y+3,3)}
  const candidates=rooms.map(([x,y,a,b])=>{let q=[];for(let j=y-Math.floor(b/2)+1;j<y-Math.floor(b/2)+b-1;j++)for(let i=x-Math.floor(a/2)+1;i<x-Math.floor(a/2)+a-1;i++)if(floor(i,j))q.push([i,j]);return q.sort(order)});
  function choose(startIndex,r){for(let n=0;n<rooms.length;n++)for(const [x,y] of candidates[(startIndex+n)%rooms.length]){let clear=true;for(let dx=-r;dx<=r;dx++)for(let dy=-r;dy<=r;dy++)if(Math.abs(dx)+Math.abs(dy)<=r&&(!floor(x+dx,y+dy)||taken.has(key(x+dx,y+dy))))clear=false;if(clear){reserve(x,y,r);anchors.push(key(x,y));return true}}return false}
  if(id[0]==="l")ok(choose(rooms.length-1,3),"guardian "+id);ok(choose(0,2),"waypoint "+id);for(let i=0;i<(z.siteIds?.length??(id[0]==="f"?12:8));i++)ok(choose(i%rooms.length,1),"site "+id);
  const centers=[];for(let ri=0;ri<rooms.length;ri++){const [x,y,a,b]=rooms[ri];for(let j=y-Math.floor(b/2)+2;j<y-Math.floor(b/2)+b-2;j+=4)for(let i=x-Math.floor(a/2)+2;i<x-Math.floor(a/2)+a-2;i+=4)if(floor(i,j)&&!taken.has(key(i,j)))centers.push([i,j,ri])}centers.sort((a,b)=>order(a.slice(0,2),b.slice(0,2)));
  const floorCount=tiles.reduce((a,b)=>a+b,0),target=Math.floor(floorCount*(z.density+difficulty*15)/1000),sectorCounts=rooms.map(()=>0);let count=0,pack=0;
  for(const [x,y,ri] of centers){if(target-count<6)break;let cells=[];for(let dx=-2;dx<=2;dx++)for(let dy=-2;dy<=2;dy++)if(floor(x+dx,y+dy)&&!taken.has(key(x+dx,y+dy))&&!used.has(key(x+dx,y+dy)))cells.push([x+dx,y+dy]);cells.sort((a,b)=>Math.abs(a[0]-x)+Math.abs(a[1]-y)-Math.abs(b[0]-x)-Math.abs(b[1]-y)||order(a,b));let n=Math.min(cells.length,6+rank(x,y)%10,target-count);if(n<6)continue;for(let j=0;j<n;j++)used.add(key(...cells[j]));count+=n;pack++;sectorCounts[ri]+=n}
  function distances(starts){const d=new Int32Array(w*h).fill(-1),q=[];for(const k of starts)if(tiles[k]&&d[k]<0){d[k]=0;q.push(k)}for(let i=0;i<q.length;i++)for(const k of [q[i]-w,q[i]+1,q[i]+w,q[i]-1])if(tiles[k]&&d[k]<0){d[k]=d[q[i]]+1;q.push(k)}return {d,count:q.length}}
  const from=distances([start]),nearest=distances(used);ok(from.count===floorCount,"connected "+id);ok(count===used.size&&count<=target,"members "+id);ok(anchors.every(k=>from.d[k]>=0),"anchors "+id);
  let far=0,narrow=0,peak=0,maxAnchor=0;for(let k=0;k<tiles.length;k++)if(tiles[k]){if(nearest.d[k]<0||nearest.d[k]>4)far++;let deg=[k-w,k+1,k+w,k-1].filter(x=>tiles[x]).length;if(deg<=2)narrow++}
  for(const route of routes){let run=0;for(const k of route){if(nearest.d[k]<0||nearest.d[k]>4){run++;peak=Math.max(peak,run)}else run=0}}
  for(const k of anchors)maxAnchor=Math.max(maxAnchor,from.d[k]);
  ok(far>=0&&far<=floorCount,"far bound");ok(peak>=0&&peak<=Math.max(...routes.map(x=>x.length)),"route bound");ok(sectorCounts.reduce((a,b)=>a+b,0)===count,"sector count");
  return {floorCount,memberCount:count,packCount:pack,emptySectors:sectorCounts.filter(x=>!x).length,uncoveredFloorCells:far,uncoveredFloorFraction:far/floorCount,maxUncoveredRouteCells:peak,maxAnchorMeters:maxAnchor*(id[0]==="f"?9:6),routeLengthMeters:routes.reduce((a,r)=>a+r.length-1,0)*(id[0]==="f"?9:6),narrowFloorCells:narrow}
 }
 const worst=[];let emptyCases=0,gapCases=0,minMembers=Infinity,maxMembers=0;
 for(const [id,z] of Object.entries(maps)){let maxGap=0,maxFar=0,empty=0;for(let seed=0;seed<30;seed++){cases++;const x=build(id,z,seed,seed%4);maxGap=Math.max(maxGap,x.maxUncoveredRouteCells);maxFar=Math.max(maxFar,x.uncoveredFloorFraction);empty+=x.emptySectors;emptyCases+=Number(x.emptySectors>0);gapCases+=Number(x.maxUncoveredRouteCells>8);minMembers=Math.min(minMembers,x.memberCount);maxMembers=Math.max(maxMembers,x.memberCount)}const before=build(id,z,17,0),after=build(id,z,17,3);ok(before.floorCount===after.floorCount&&before.routeLengthMeters===after.routeLengthMeters&&before.maxAnchorMeters===after.maxAnchorMeters,"same geometry "+id);ok(after.memberCount>=before.memberCount,"population monotonic at fixed seed "+id);worst.push({zoneId:id,maxGap,maxFar:+maxFar.toFixed(3),empty});}
 return {checks,cases,comparisons:35,emptyCases,gapCases,minMembers,maxMembers,worst:worst.sort((a,b)=>b.maxGap-a.maxGap||b.maxFar-a.maxFar).slice(0,10)}
}
console.log(JSON.stringify(verify([read("layout/forest_data.gd"),...["ii","iii","iv","v"].map(x=>read("layout/acts_ii_v/act_"+x+"_data.gd"))]),null,2));
