// Read literals only: never execute the legacy reward callbacks or global JS.
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
const read = p => readFileSync(new URL(p, import.meta.url), "utf8");
const js = read("../../../js/main.js");
const cat = read("../../scripts/exploration_core/exploration_catalog.gd");
const recipes = read("../../scripts/exploration_core/recipes.gd");
const fishLine = js.match(/^const FISH=.*$/m)[0];
const fish = [...fishLine.matchAll(/\['([^']+)',([\d.]+),'#[a-f0-9]+'/g)].map(m=>[m[1],Number(m[2])]);
const godotFish = [...cat.matchAll(/\{"id":"([^"]+)","weight":([\d.]+)\}/g)].map(m=>[m[1],Number(m[2])]);
assert.equal(fish.length,6);
assert.deepEqual(godotFish,fish);
assert.equal(fish.reduce((a,f)=>a+f[1],0),100);
const foodLine = js.match(/^const FOOD=.*$/m)[0];
const food = [...foodLine.matchAll(/\['([^']+)','([^']+)','([^']+)',(\d+),\[(.*?)\],(\d+),/g)].map(m=>[
  m[1],m[2],m[3],Number(m[4]),Number(m[6]),
  [...m[5].matchAll(/\{id:'([^']+)',v:(\d+),t:'([^']+)'\}/g)].map(e=>({id:e[1],v:Number(e[2]),t:e[3]}))
]);
const godotFood = [...recipes.matchAll(/\["([^"]+)","([^"]+)","([^"]+)",(\d+),(\d+),(\[.*?\])\]/g)].map(m=>[
  m[1],m[2],m[3],Number(m[4]),Number(m[5]),JSON.parse(m[6])
]);
assert.equal(food.length,5);
assert.deepEqual(godotFood,food);
assert.match(js,/if\(S\.level<20\).*?C\.mnt=!C\.mnt/);
assert.match(cat,/"minLevel":20/);
assert.match(js,/isl\.length<6/);
assert.match(js,/t<800&&isl/);
assert.match(cat,/"maxIslands":6,"maxPlacementAttempts":800/);
assert.match(js,/MW=5200;MH=3800/);
assert.match(js,/MW=2800;MH=2000/);
assert.match(cat,/"seaSizeLegacy":\[5200,3800\],"islandSizeLegacy":\[2800,2000\]/);
const names = [...js.match(/^const ISN=.*$/m)[0].matchAll(/'([^']+)'/g)].map(m=>JSON.parse('"'+m[1]+'"'));
assert.deepEqual(JSON.parse(cat.match(/"islandNames":(\[.*?\])/)[1]),names);
assert.match(js,/},1300\)\},1200\+Math\.random\(\)\*2200/);
assert.match(cat,/"waitMinMs":1200,"waitMaxMs":3400,"biteMs":1300/);
assert.match(js,/Math\.hypot\(w\.x-C\.x,w\.y-C\.y\)<40/);
assert.match(cat,/"activationRadiusLegacy":40/);
console.log("source oracle OK: 6 fish weights, 5 recipes incl. effects, 10 island names, bounds, timing, mount level and waypoint radius");
