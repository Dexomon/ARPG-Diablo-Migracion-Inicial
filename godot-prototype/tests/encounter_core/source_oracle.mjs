// Sólo lectura de las fuentes históricas; no ejecuta main.js ni sus globales.
// Regenera/coteja fixture del roster observado. No es oráculo de balance.
import {readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {CREATURE_MODELS} from '../../../js/models-v2/creatures.mjs';

const root = new URL('../../../', import.meta.url);
const js = readFileSync(new URL('js/main.js', root), 'utf8');
function requireMatch(re) {
  const match = js.match(re);
  if (!match) throw Error('No se encontró fuente histórica: '+re);
  return match;
}
function strings(text) {
  // Las claves observadas son literales simples sin escape.
  return [...text.matchAll(/'([^'\\]*)'/g)].map(m => m[1]);
}
const base = requireMatch(/(\[\['goblin','wolf','spider','archer'\].*?\]\])\.forEach\(\(r,i\)=>BIO\[i\]\.ros=r\)/)[1];
const fields = [...base.matchAll(/\[([^\[\]]+)\]/g)].map(m => strings(m[1]));
if (fields.length !== 5) throw Error('BIO inicial inesperado');
for(let i=0;i<5;i++){
  const re = new RegExp('BIO\\['+i+'\\]\\.ros=\\[\\.\\.\\.BIO\\['+i+'\\]\\.ros,([^\\]]+)\\]');
  fields[i].push(...strings(requireMatch(re)[1]));
}
const [,c,h] = requireMatch(/ZR=\{c:\[([^\]]+)\],h:\[([^\]]+)\]\}/);
const cave = [...strings(c),...strings(requireMatch(/ZR\.c=\[\.\.\.ZR\.c,([^\]]+)\]/)[1])];
const house = [...strings(h),...strings(requireMatch(/ZR\.h=\[\.\.\.ZR\.h,([^\]]+)\]/)[1])];
const bosses = strings(requireMatch(/const BOSSES=\[([^\]]+)\]/)[1]);
if (fields.some(x=>x.length!==7)||cave.length!==6||house.length!==6||bosses.length!==5)
  throw Error('Tamaños legacy inesperados');
const data = {fields,cave,house,bosses,sourceModelIds:Object.keys(CREATURE_MODELS)};
const dest = fileURLToPath(new URL('legacy_rosters.json',import.meta.url));
const json = JSON.stringify(data,null,2)+'\n';
if(process.argv.includes('--write')) writeFileSync(dest,json);
else if(readFileSync(dest,'utf8')!==json) throw Error('Fixture difiere de fuentes');
console.log('ORACLE_ROSTERS: 5 actos, '+fields.flat().length+' entradas BIO, '+cave.length+' ZR.c, '+house.length+' ZR.h, '+bosses.length+' jefes, '+data.sourceModelIds.length+' modelos fuente.');
