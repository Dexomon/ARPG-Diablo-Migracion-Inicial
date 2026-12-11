import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const m=JSON.parse(readFileSync(new URL('../../../assets/edran_v2_world_atlas_view/catalog.json',import.meta.url),'utf8'));const ids=new Set(m.nodes.map(n=>n.id));assert.equal(ids.size,40);for(let i=0;i<5;i++)assert.equal(m.nodes.filter(n=>n.act===i).length,8);for(const e of m.edges){assert(ids.has(e[0]));assert(ids.has(e[1]));assert.notEqual(e[0],e[1]);}console.log('094D catalog validated');
