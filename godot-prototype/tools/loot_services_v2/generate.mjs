function generate(filter,cat,svc){
 const extract=(s,k)=>JSON.parse(s.match(new RegExp("const "+k+"\\s*:?=\\s*(\\[[^\\n]+\\])"))[1]);
 const rarities=extract(filter,"RARITIES"),qualities=extract(filter,"QUALITIES"),slots=extract(filter,"SLOTS");
 const weapons=JSON.parse(cat.match(/const WEAPONS = (\[[\s\S]*?\n\])/)[1]);
 const armor=JSON.parse(cat.match(/const ARMOR = (\{[^\n]+\})/)[1]);
 const bases=Object.fromEntries([...weapons.map(w=>[w[0],{slot:"arma",classes:w[2]}]),...Object.keys(armor).map(k=>[k,{slot:k}])]);
 const services={smith:{serviceId:"herrero-equipment",label:"Herrero",source:"023D"},merchant:{serviceId:"mercader-shop",label:"Mercader",source:"023D"},jeweler:{serviceId:"joyero-gems",label:"Joyero",source:"new"},stash:{serviceId:"",label:"Alijo",source:"presentation_only"},board:{serviceId:"tablon-quests",label:"Tablón",source:"new"}};
 const styles=[["común","#c3c1b7",3],["poco común","#80c7a1",4],["épico","#b49bea",5],["legendario","#e9b562",6],["mítico","#e887b0",8],["primordial","#f6a077",10]];
 const states={available:{label:"Disponible",symbol:"+"},focused:{label:"Seleccionado",symbol:">"},blocked:{label:"No disponible",symbol:"×"},busy:{label:"En uso",symbol:"…"},unknown:{label:"Sin confirmar",symbol:"?"}};
 const rows={};let checks=0;const ck=(x,m)=>{checks++;if(!x)throw Error(m)};
 ck(rarities.length===5&&qualities.length===3&&slots.length===7,"canon");
 ck(Object.keys(bases).length===17,"bases");
 for(const v of Object.values(services)){ck(!v.serviceId||svc.includes('"'+v.serviceId+'"'),"service");}
 for(const [k,color,sides] of styles){ck(rarities.includes(k)||k==="primordial","rarity");ck(/^#[0-9a-f]{6}$/.test(color),"color");ck(sides>=3&&sides<=10,"shape");rows[k]={color,sides,label:k};}
 for(const [id,b] of Object.entries(bases)){ck(slots.includes(b.slot),"slot "+id);for(const rarity of rarities)for(const quality of qualities){const style=rows[quality==="primordial"?"primordial":rarity];ck(!!style,"style");ck(style.sides>2,"shape");}}
 return {manifest:{schema:"edran-loot-services-1",rarities,qualities,slots,bases,services,styles:rows,states,limits:{pool:64,snapshot:512,low:16,standard:32,high:64}},checks};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..'),read=p=>fs.readFileSync(path.join(root,p),'utf8');
const r=generate(read('scripts/stash_core/filter_rules.gd'),read('scripts/items/catalog.gd'),read('scripts/interior_core/service_catalog.gd'));
const file=path.join(root,'assets/edran_loot_services_v2/manifest.json'),content=JSON.stringify(r.manifest,null,2)+'\n';if(process.argv.includes('--check')){if(fs.readFileSync(file,'utf8')!==content)throw Error('manifest mismatch');}else fs.writeFileSync(file,content);console.log('LOOT_SERVICE_MANIFEST',r.checks);
