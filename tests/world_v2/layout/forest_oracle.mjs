import {readFileSync} from 'node:fs';
const generate = function generate(d,id,seed,level,diff){
 const z=d.zones[id];if(!z||!Number.isInteger(seed)||seed<0||seed>4294967295||!Number.isInteger(level)||level<1||level>14||!Number.isInteger(diff)||diff<0||diff>3)return {};
 const [w,h]=z.size,tiles=Array.from({length:h},()=>Array(w).fill(1)),road=new Set(),taken=new Set();
 const key=(x,y)=>y*w+x;
 const hash=s=>{let h=2166136261;for(const c of s)h=Math.imul(h^c.charCodeAt(0),16777619)>>>0;return h};
 const rank=(x,y)=>hash(seed+"|"+id+"|"+x+"|"+y);
 const floor=(x,y)=>x>0&&y>0&&x<w-1&&y<h-1&&tiles[y][x]===0;
 const carve=(x,y)=>{if(x>0&&y>0&&x<w-1&&y<h-1)tiles[y][x]=0};
 const reserve=(x,y,r)=>{for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++)if(Math.abs(dx)+Math.abs(dy)<=r&&x+dx>=0&&x+dx<w&&y+dy>=0&&y+dy<h)taken.add(key(x+dx,y+dy))};
 const order=(a,b)=>rank(a.x,a.y)-rank(b.x,b.y)||a.y-b.y||a.x-b.x;
 const rooms=z.rooms.map(([x,y,rw,rh],i)=>({id:"sector-v2/"+id+"/"+i,name:z.names[i],x:x+rank(x,y)%3-1,y:y+rank(y,x)%3-1,w:rw,h:rh}));
 for(const room of rooms)for(let y=room.y-Math.floor(room.h/2);y<room.y-Math.floor(room.h/2)+room.h;y++)for(let x=room.x-Math.floor(room.w/2);x<room.x-Math.floor(room.w/2)+room.w;x++)carve(x,y);
 const routes=[];for(const [i,j] of z.links){let {x,y}=rooms[i];const b=rooms[j],points=[];while(true){points.push({x,y});road.add(key(x,y));for(let dy=-1;dy<=1;dy++)for(let dx=-1;dx<=1;dx++)carve(x+dx,y+dy);if(x===b.x&&y===b.y)break;if(x!==b.x)x+=Math.sign(b.x-x);else y+=Math.sign(b.y-y)}
 routes.push({id:"route-v2/"+id+"/"+i+"-"+j,from:rooms[i].id,to:rooms[j].id,points})}
 for(const k of road)reserve(k%w,Math.floor(k/w),1);
 const entrance={x:rooms[0].x,y:rooms[0].y};reserve(entrance.x,entrance.y,3);
 const gates=[];for(const dest of Object.keys(z.gateRooms).sort()){const rr=rooms[z.gateRooms[dest]],p={x:rr.x+3,y:rr.y+3};if(!floor(p.x,p.y)||gates.some(g=>g.x===p.x&&g.y===p.y))throw Error("gate collision "+id);gates.push({...p,toZone:dest,gateId:"gate-v2/"+id+">"+dest,returnGateId:"gate-v2/"+dest+">"+id});reserve(p.x,p.y,3)}
 const candidates=rooms.map(rr=>{const a=[];for(let y=rr.y-Math.floor(rr.h/2)+1;y<rr.y-Math.floor(rr.h/2)+rr.h-1;y++)for(let x=rr.x-Math.floor(rr.w/2)+1;x<rr.x-Math.floor(rr.w/2)+rr.w-1;x++)if(floor(x,y))a.push({x,y});return a.sort(order)});
 const choose=(start,radius)=>{for(let n=0;n<rooms.length;n++){for(const p of candidates[(start+n)%rooms.length]){if(taken.has(key(p.x,p.y)))continue;let clear=true;for(let dy=-radius;dy<=radius;dy++)for(let dx=-radius;dx<=radius;dx++)if(Math.abs(dx)+Math.abs(dy)<=radius&&(!floor(p.x+dx,p.y+dy)||taken.has(key(p.x+dx,p.y+dy))))clear=false;if(clear){reserve(p.x,p.y,radius);return p}}}return null};
 const guardian=id==="l0"?choose(rooms.length-1,3):null;if(id==="l0"&&!guardian)throw Error("guardian");
 const waypoint=choose(0,2);if(!waypoint)throw Error("waypoint");
 const sites=z.siteIds.map((siteId,i)=>{const p=choose(i%rooms.length,1);if(!p)throw Error("site "+id);return {siteId,...p}});
 const floorCount=tiles.reduce((n,row)=>n+row.filter(x=>x===0).length,0),target=Math.floor(floorCount*(z.density+diff*15)/1000);
 const packs=[],used=new Set(),seen=new Set();let count=0;const centers=[];
 for(let n=0;n<rooms.length;n++){const rr=rooms[n];for(let y=rr.y-Math.floor(rr.h/2)+2;y<rr.y-Math.floor(rr.h/2)+rr.h-2;y+=4)for(let x=rr.x-Math.floor(rr.w/2)+2;x<rr.x-Math.floor(rr.w/2)+rr.w-2;x+=4)if(floor(x,y)&&!taken.has(key(x,y)))centers.push({x,y,sector:rr.id})}
 centers.sort(order);for(const p of centers){if(target-count<6)break;const pool=[];for(let dy=-2;dy<=2;dy++)for(let dx=-2;dx<=2;dx++){const x=p.x+dx,y=p.y+dy,k=key(x,y);if(floor(x,y)&&!taken.has(k)&&!used.has(k))pool.push({x,y})}pool.sort((a,b)=>Math.abs(a.x-p.x)+Math.abs(a.y-p.y)-Math.abs(b.x-p.x)-Math.abs(b.y-p.y)||order(a,b));const n=Math.min(pool.length,6+rank(p.x,p.y)%10,target-count);if(n<6)continue;const packId="pack-v2/"+id+"/"+packs.length,members=[],local=new Set();for(let i=0;i<n;i++){const s=pool[i],profile=["normal","frágil","resistente"][(i+packs.length)%3];const eligible=z.roster.filter(v=>v.archetypes.includes(profile));const offset=(seed+packs.length*3+i)%eligible.length;let v=eligible[offset];for(let j=0;j<eligible.length;j++){const candidate=eligible[(offset+j)%eligible.length];if(!local.has(candidate.family)){v=candidate;break}}local.add(v.family);used.add(key(s.x,s.y));seen.add(v.family);members.push({...s,id:packId+"/"+i,creatureId:v.id,familyKey:v.family,role:v.role,archetype:profile,level})}packs.push({id:packId,sectorId:p.sector,members});count+=n;}
 const tileSize=id==="f0"?9:6;return {version:d.version,zoneId:id,seed,level,difficultyIndex:diff,width:w,height:h,tileSize,origin:{x:-w*tileSize/2,y:0,z:-h*tileSize/2},style:z.style,tiles,entrance,gates,waypoint:{id:"waypoint/"+id,...waypoint},sites,sectors:rooms,routes,guardian:guardian?{...guardian,creatureId:"forest-rey-esqueleto"}:{},packs,metrics:{floorCount,target,memberCount:count,familyCount:seen.size,densityPer1000:Math.floor(count*1000/floorCount)}}
};
const verify = function verify(d){
 let checks=0;const ck=(v,m)=>{checks++;if(!v)throw Error(m)};const metrics={};for(const [id,z] of Object.entries(d.zones)){let min=Infinity,max=0,ratio=Infinity,minFloor=Infinity,maxFloor=0;const coverage=new Set();
 for(let seed=0;seed<100;seed++){const m=generate(d,id,seed,1+seed%14,seed%4);const {width:w,height:h,tiles:t}=m;const k=(x,y)=>y*w+x;const f=(x,y)=>x>=0&&y>=0&&x<w&&y<h&&t[y][x]===0;
 ck(JSON.stringify(m)===JSON.stringify(generate(d,id,seed,1+seed%14,seed%4)),"determinism "+id);
 const reached=new Set([k(m.entrance.x,m.entrance.y)]),q=[m.entrance];for(let i=0;i<q.length;i++)for(const [dx,dy] of [[1,0],[-1,0],[0,1],[0,-1]]){const x=q[i].x+dx,y=q[i].y+dy;if(f(x,y)&&!reached.has(k(x,y))){reached.add(k(x,y));q.push({x,y})}}ck(reached.size===m.metrics.floorCount,"connectivity "+id);
 const blocked=new Set();const reserve=(p,r)=>{for(let y=-r;y<=r;y++)for(let x=-r;x<=r;x++)if(Math.abs(x)+Math.abs(y)<=r&&p.x+x>=0&&p.x+x<w&&p.y+y>=0&&p.y+y<h)blocked.add(k(p.x+x,p.y+y))};reserve(m.entrance,3);const positions=new Set([k(m.entrance.x,m.entrance.y)]);
 for(const p of [...m.gates,m.waypoint,...m.sites,...(m.guardian.creatureId?[m.guardian]:[])]){ck(f(p.x,p.y)&&!positions.has(k(p.x,p.y)),"point "+id);positions.add(k(p.x,p.y));reserve(p,p.toZone?3:p.creatureId?3:p.siteId?1:2)}
 ck(m.gates.length===Object.keys(z.gateRooms).length,"gates");for(const g of m.gates)ck(g.gateId==="gate-v2/"+id+">"+g.toZone&&g.returnGateId==="gate-v2/"+g.toZone+">"+id,"reciprocal");
 for(const route of m.routes)for(let i=0;i<route.points.length;i++){const p=route.points[i];ck(f(p.x,p.y)&&(!i||Math.abs(p.x-route.points[i-1].x)+Math.abs(p.y-route.points[i-1].y)===1),"route");reserve(p,1)}
 let count=0;for(const pack of m.packs){ck(pack.members.length>=6&&pack.members.length<=15,"size");ck(new Set(pack.members.map(p=>p.familyKey)).size>=3,"mixed");for(const p of pack.members){const v=z.roster.find(v=>v.id===p.creatureId);ck(f(p.x,p.y)&&!blocked.has(k(p.x,p.y))&&!positions.has(k(p.x,p.y)),"safe "+id);ck(v&&v.archetypes.includes(p.archetype)&&p.level===m.level,"profile");positions.add(k(p.x,p.y));coverage.add(p.familyKey);count++}}ck(count===m.metrics.memberCount&&count<=m.metrics.target&&count>0,"density");min=Math.min(min,count);max=Math.max(max,count);ratio=Math.min(ratio,count/m.metrics.target);minFloor=Math.min(minFloor,m.metrics.floorCount);maxFloor=Math.max(maxFloor,m.metrics.floorCount)}
 ck(coverage.size===z.roster.length,"coverage "+id);metrics[id]={min,max,minFloor,maxFloor,minTargetRatio:ratio,families:coverage.size}}
 return {checks,cases:700,metrics}
};
const data=JSON.parse(readFileSync(new URL('../../../scripts/world_v2/layout/forest_data.gd',import.meta.url),'utf8').split('const DATA := ')[1]);
console.log(JSON.stringify(verify(data),null,2));
export {generate,verify};
