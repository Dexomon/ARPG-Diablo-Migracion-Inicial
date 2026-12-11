import {readFileSync} from 'node:fs';
const d=JSON.parse(readFileSync(new URL('../../../../scripts/world_v2/layout/acts_ii_v/act_iii_data.gd',import.meta.url),'utf8').split('const DATA := ')[1]);
let checks=0;const ck=x=>{checks++;if(!x)throw Error('check '+checks)};
for(const [id,z] of Object.entries(d))for(let seed=0;seed<100;seed++){
 const [w,h]=z.size;const hash=(x,y)=>{let a=2166136261;for(const c of `${seed}|${id}|${x}|${y}`)a=Math.imul(a^c.charCodeAt(0),16777619)>>>0;return a};
 const rooms=z.rooms.map(([x,y,a,b])=>[x+hash(x,y)%3-1,y+hash(y,x)%3-1,a,b]);const tiles=new Uint8Array(w*h);
 const carve=(x,y)=>{if(x>0&&y>0&&x<w-1&&y<h-1)tiles[y*w+x]=1};
 for(const [x,y,a,b] of rooms)for(let i=x-Math.floor(a/2);i<x-Math.floor(a/2)+a;i++)for(let j=y-Math.floor(b/2);j<y-Math.floor(b/2)+b;j++)carve(i,j);
 for(const [i,j] of z.links){let [x,y]=rooms[i],[a,b]=rooms[j];while(true){for(let dx=-1;dx<=1;dx++)for(let dy=-1;dy<=1;dy++)carve(x+dx,y+dy);if(x===a&&y===b)break;if(x!==a)x+=Math.sign(a-x);else y+=Math.sign(b-y)}}
 const seen=new Set([rooms[0][1]*w+rooms[0][0]]),q=[...seen];for(let i=0;i<q.length;i++)for(const k of [q[i]-1,q[i]+1,q[i]-w,q[i]+w])if(tiles[k]&&!seen.has(k)){seen.add(k);q.push(k)}
 ck(q.length===tiles.reduce((a,b)=>a+b,0));ck(z.links.length>=rooms.length);ck(new Set(Object.values(z.gateRooms)).size===Object.keys(z.gateRooms).length);
 for(const i of Object.values(z.gateRooms)){const [x,y]=rooms[i];ck(tiles[(y+3)*w+x+3]===1)}
}
console.log(JSON.stringify({checks,cases:700}));
