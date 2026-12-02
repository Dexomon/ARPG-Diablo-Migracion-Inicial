import { classes, slots, difficulties, capacity, createLab, configure, generate, itemById, equip, unequip, fillEmpty, discard, setConditions, grantGem, craft, stats, compare, improved, quoteEconomy, trade, sampleUnique, sampleSet, quoteCube, useCube } from './model.mjs';
import { ordinary, legendary, socketQuote, gemEffect, rankCost } from '../js/balance-v2/gems.mjs';
import { compatibleAffixes } from '../js/balance-v2/calibration.mjs';
import { uniques, uniqueFor, gemConditions } from '../js/balance-v2/powers.mjs';
import { sets, setSlots, setFor } from '../js/balance-v2/sets.mjs';
import { cubeCatalog, cubeFamilies, cubeRecipes } from '../js/balance-v2/cube.mjs';
const $=id=>document.getElementById(id), fmt=n=>n===null?'—':n.toLocaleString('es-AR',{maximumFractionDigits:2}), cap=s=>s[0].toUpperCase()+s.slice(1);
const labels={str:'Fuerza',dex:'Destreza',int:'Inteligencia',vit:'Vitalidad',additive:'Daño aditivo',skillDamage:'Daño de habilidad',critChance:'Prob. crítica',critExtra:'Daño crítico adicional',attacksPerSecond:'Ataques/s',armor:'Armadura',resistance:'Resistencia',health:'Vida',healthPct:'Vida porcentual',resourceGeneration:'Generación de recurso',resourceCost:'Reducción de coste',cooldown:'Reducción de enfriamiento',reduction:'Reducción general',block:'Bloqueo',dodge:'Esquiva',physicalMitigation:'Mitigación física',elementalMitigation:'Mitigación elemental',healPerProc:'Vida por activación',weapon:'Daño por impacto',flat:'Daño plano',dodgeRating:'Índice de esquiva'};
const fractional=new Set(['additive','skillDamage','critChance','critExtra','healthPct','resourceGeneration','resourceCost','cooldown','reduction','block','dodge','physicalMitigation','elementalMitigation','healPerProc']);
const value=(k,v)=>fmt(fractional.has(k)?v*100:v)+(fractional.has(k)?'%':'');
const names={rubi:'Rubí',zafiro:'Zafiro',esmeralda:'Esmeralda',topacio:'Topacio',amatista:'Amatista',diamante:'Diamante',coloso:'Corazón del Coloso',depredador:'Eco del Depredador',abismo:'Lágrima del Abismo',invocador:'Sello del Invocador',corona:'Corona de Cenizas',pulso:'Pulso Eterno'};
const colors={'común':'#b5afb6','poco común':'#79b7fb','épico':'#c09bea','legendario':'#efb467','mítico':'#fa929e','primordial':'#80d9df'};
const money={gold:'oro',dust:'polvo',metal:'metal',essence:'esencia',shards:'fragmentos',weapon:'forja',armor:'protección',jewelry:'arcano',universal:'universal'};
const conditionNames={afterDodge:'después de esquiva',area:'área',summon:'invocación',alternating:'alternancia',guard:'guardia',singleTarget:'objetivo único',lowResource:'recurso bajo'};
const powerStates={active:'Activo',class:'Otra clase',budget:'Sin presupuesto',condition:'Condición inactiva',pieces:'Faltan piezas',duplicate:'Duplicado en equipo',level:'Requiere nivel 70'};
const powerText=p=> (labels[p.stat]??p.stat)+' +'+value(p.stat,p.value)+' · '+(p.condition?conditionNames[p.condition]:'Siempre')+' · '+p.cost+' puntos';
const familyNames={weapon:'Arma',armor:'Armadura',jewelry:'Joyería'};
const cubeEffectText=p=>p.name+' · '+powerStates[p.status]+' · '+powerText(p);
const setText=b=>b.pieces+' piezas · '+powerText(b);
const itemName=o=>{const u=uniqueFor(o),s=setFor(o);return u?.name??(s?o.name+' · '+s.name:o.name);};
function setProgress(container,groups){
  for(const g of groups){
    const card=el('div',undefined,'set-progress');
    card.append(el('strong',g.name+' · '+g.pieces+'/6 compatibles'+(g.compatible?'':' · Otra clase ('+g.equipped+' equipadas)')));
    for(const b of g.bonuses)card.append(el('p',setText(b)+' · '+powerStates[b.status],'note'));
    container.append(card);
  }
}
const gemName=g=>names[g.type]+' · R'+g.rank+(g.kind==='legendary'&&g.rank<100?' ('+g.xp+'/'+rankCost(g.rank)+' XP)':'');
const el=(tag,text,cls)=>{const e=document.createElement(tag);if(text!==undefined)e.textContent=text;if(cls)e.className=cls;return e;};
function options(node,entries,placeholder){const selected=node.value;node.replaceChildren();if(placeholder!==undefined)node.add(new Option(placeholder,''));for(const [v,t] of entries)node.add(new Option(t,v));if([...node.options].some(o=>o.value===selected))node.value=selected;}
let state=createLab(), selected=null;
function notice(msg,error=false){$('notice').textContent=msg;$('notice').classList.toggle('error',error);}
function action(fn,msg){try{fn();render();notice(msg);}catch(e){notice(e.message,true);}}
function selectedItem(){return selected?itemById(state,selected):null;}
function transact(command){state=craft(state,command).state;}
function init(){state=createLab();state=fillEmpty(generate(state,24));for(const type of Object.keys(ordinary))state=grantGem(state,'ordinary',type,5,3);for(const type of Object.keys(legendary))state=grantGem(state,'legendary',type,0);selected=state.equipped[0]??state.shop.items[0].original.id;syncConfig();}
function syncConfig(){const c=state.config;$('cls').value=c.cls;$('level').value=c.level;$('difficulty').value=c.difficultyIndex;$('seed').value=c.seed;$('source').value=c.source;for(const input of document.querySelectorAll('[data-condition]'))input.checked=!!state.conditions[input.dataset.condition];}
function tile(item,slot){const b=el('button',undefined,'tile');b.type='button';if(!item){b.append(el('strong',cap(slot)),el('small','Vacío'));b.disabled=true;return b;}const o=item.original;b.style.setProperty('--rarity',colors[o.quality==='primordial'?'primordial':o.rarity]);b.setAttribute('aria-pressed',String(selected===o.id));const unique=uniqueFor(o), set=setFor(o);if(set)b.style.setProperty('--rarity','#9ac59e');b.append(el('strong',unique?.name??(set?o.name+' · '+set.name:o.name)),el('small',cap(o.displayRarity)+(o.quality==='ancestral'?' · Ancestral':'')+(unique?' · Único':set?' · Set':'')),el('small','iLvl '+o.ilvl+' · '+item.sockets.filter(Boolean).length+'/'+item.sockets.length+' gemas'),el('small',state.equipped.includes(o.id)?'Equipado · '+cap(o.slot):cap(o.slot)));b.addEventListener('click',()=>{selected=o.id;render();if(innerWidth<=650)$('item-title').scrollIntoView({block:'start'});});return b;}
function table(rows,headers){const t=el('table',undefined,'table'), head=t.createTHead().insertRow();for(const h of headers){const th=el('th',h);th.scope='col';head.append(th);}const body=t.createTBody();for(const row of rows){const tr=body.insertRow();for(const cell of row){const td=tr.insertCell();if(typeof cell==='object'){td.textContent=cell.text;td.className=cell.cls??'';}else td.textContent=cell;}}return t;}
function renderStats(){const m=stats(state);$('stats').replaceChildren();for(const [label,v] of [['DPS sostenido',m.dps],['Vida máxima',m.health],['Vida efectiva física',m.physicalEhp],['Vida efectiva elemental',m.elementalEhp],['Normal · s',m.normal],['Élite · s',m.elite],['Jefe · s',m.boss],['Legendarias activas',m.legendaryCount]]){const d=el('div',undefined,'metric');d.append(el('small',label),el('strong',fmt(v)));$('stats').append(d);}
  const power=$('power-status');power.replaceChildren(el('p',m.gearBudget.spent+'/'+m.gearBudget.budget+' puntos compartidos · '+m.gearBudget.uniqueSpent+' únicos + '+m.gearBudget.setSpent+' sets + '+m.gearBudget.cubeSpent+' Cubo','note'));for(const p of m.powers.effects)power.append(el('p',p.name+' · '+powerStates[p.status]+' · '+powerText(p),'note'));
  const progress=$('set-status');progress.replaceChildren();if(!m.sets.length)progress.append(el('p','Sin piezas de set equipadas.','note'));setProgress(progress,m.sets);
  const cube=$('cube-status');cube.replaceChildren(...m.cubeEffects.map(p=>el('p',cubeEffectText(p),'note')));if(!m.cubeEffects.length)cube.append(el('p','Sin poderes del Cubo asignados.','note'));
  const detail=$('detail-stats');detail.replaceChildren(table(Object.entries(m.effective).map(([k,v])=>[labels[k]??k,value(k,v)]),['Estadística','Efectiva']),el('h3','Aportes por fuente'),table(m.breakdown.map(x=>[x.category+' · '+(labels[x.stat]??x.stat),value(x.stat,x.value)]),['Fuente','Valor']));
}
function renderItems(){const list=state.shop.items.filter(i=>{const o=i.original,r=$('filter-rarity').value;return (!$('filter-slot').value||o.slot===$('filter-slot').value)&&(!r||(r==='único'?!!uniqueFor(o):r==='set'?!!setFor(o):['ancestral','primordial'].includes(r)?o.quality===r:o.rarity===r));}).sort((a,b)=>b.original.ilvl-a.original.ilvl);$('count').textContent=state.shop.items.length+'/'+capacity+' piezas';$('items').replaceChildren(...list.map(i=>tile(i)));if(!list.length)$('items').append(el('p','Sin piezas en este filtro.','empty'));$('equipment').replaceChildren(...slots.map(slot=>tile(state.shop.items.find(i=>i.original.slot===slot&&state.equipped.includes(i.original.id)),slot)));}
function renderInspector(){const item=selectedItem(), info=$('selected'), sockets=$('sockets'), comparison=$('comparison');info.replaceChildren();sockets.replaceChildren();comparison.replaceChildren();$('equip').disabled=true;$('unequip').disabled=true;$('discard').disabled=true;$('add-socket').disabled=true;$('quote').textContent='';if(!item){info.append(el('p','Seleccioná un objeto.','empty'));return;}
  const o=item.original, m=improved(state,o.id), unique=uniqueFor(o), set=setFor(o), name=el('h3',(unique?.name??(set?o.name+' · '+set.name:o.name))+(m.stars?' · '+'★'.repeat(m.stars):''));name.style.color=set?'#9ac59e':colors[o.quality==='primordial'?'primordial':o.rarity];info.append(name,el('p',cap(o.displayRarity)+' · '+cap(o.quality)+' · iLvl '+o.ilvl,'quality'),el('p','Requiere nivel '+o.requiredLevel+' · '+cap(o.slot)+' · '+(o.smart?'Botín inteligente':'Catálogo general')),el('p','Origen: '+difficulties[o.origin.difficultyIndex]+' · '+o.origin.source+' · semilla '+o.origin.seed+' · ordinal '+o.origin.ordinal,'note'));
  if(unique)info.append(el('p','Único · '+(unique.cls?cap(unique.cls):'Universal')+' · '+powerText(unique)+' · Tirada '+fmt(unique.roll*100)+'% · Base: '+o.name,'quality'));
  if(set){
    const definition=sets.find(s=>s.id===set.setId);
    info.append(el('p','Set · '+(set.cls?cap(set.cls):'Universal')+(set.cls&&set.cls!==state.config.cls?' · Otra clase (sin bonificaciones)':''),'set-label'));
    for(const b of definition.bonuses)info.append(el('p',setText(b),'note'));
  }
  if(o.slot==='arma')info.append(el('p',fmt(o.baseWeaponDps)+' DPS base · '+fmt(o.baseAPS)+' ataques/s'));
  info.append(el('p','Presupuesto: '+fmt(m.piece.spent)+' / '+fmt(m.piece.budget),'note'));const aff=el('ul',undefined,'affixes');for(const [i,a] of m.piece.affixes.entries())aff.append(el('li','+'+value(a.stat,a.value)+' '+(labels[a.stat]??a.stat)+' · tirada '+fmt(m.rolls[i].roll*100)+'%'+(m.locked===i?' · Encantado':'')));info.append(aff);
  const worn=state.equipped.includes(o.id);$('unequip').disabled=!worn;$('discard').disabled=worn||item.sockets.some(Boolean);
  try{const {before,after}=compare(state,o.id);$('equip').disabled=worn;comparison.append(table([['DPS',before.dps,after.dps],['Vida',before.health,after.health],['EHP física',before.physicalEhp,after.physicalEhp],['EHP elemental',before.elementalEhp,after.elementalEhp],['Normal (s)',before.normal,after.normal]].map(([k,a,b])=>[k,fmt(a),fmt(b),a===null||b===null?'—':{text:(b-a>0?'+':'')+fmt(b-a),cls:b===a?'':(k==='Normal (s)'?b<a:b>a)?'positive':'negative'}]),['Métrica','Actual','Propuesta','Δ']));comparison.append(el('p','Poderes: '+before.gearBudget.spent+' → '+after.gearBudget.spent+' / '+after.gearBudget.budget+' puntos compartidos','note'));for(const p of after.powers.effects)comparison.append(el('p',p.name+' · '+powerStates[p.status],'note'));if(before.sets.length||after.sets.length){comparison.append(el('h3','Sets propuestos'));for(const g of before.sets)if(!after.sets.some(a=>a.id===g.id))comparison.append(el('p',g.name+' · 0/6 · Perdido','note'));setProgress(comparison,after.sets);}if(after.cubeEffects.length){comparison.append(el('h3','Cubo propuesto'));for(const p of after.cubeEffects)comparison.append(el('p',cubeEffectText(p),'note'));}}catch(e){comparison.append(el('p','No equipable: '+e.message,'note'));}
  sockets.append(el('p',item.sockets.length+'/'+o.maxSockets+' · '+o.naturalSockets+' naturales + '+item.added+' añadidos','note'));item.sockets.forEach((g,index)=>{const row=el('div',undefined,'socket'),text=el('span',g?gemName(g):'Engarce vacío '+(index+1));if(g){const eff=gemEffect(g,o.slot,Object.fromEntries(gemConditions.map(k=>[k,!!state.conditions[k]])));text.append(el('small',' · '+(eff.active?value(eff.stat,eff.value)+' '+labels[eff.stat]:'Inactiva')));}const b=el('button',g?'Retirar':'Insertar');b.disabled=!g&&!$('loose').value;b.addEventListener('click',()=>action(()=>transact(g?{type:'remove',itemId:o.id,index}:{type:'insert',itemId:o.id,index,gemId:$('loose').value}),g?'Gema retirada.':'Gema insertada.'));row.append(text,b);sockets.append(row);});
  try{const method=$('method').value,catalyst=method==='specific'?(o.slot==='arma'?'weapon':['casco','pecho'].includes(o.slot)?'armor':'jewelry'):'universal';const q=socketQuote(item,method==='materials'?'materials':'catalyst',catalyst);$('quote').textContent=Object.entries(q).map(([k,v])=>fmt(v)+' '+money[k]).join(' + ');$('add-socket').disabled=Object.entries(q).some(([k,v])=>state.shop.wallet[k]<v);}catch(e){$('quote').textContent=e.message;}
}
function renderGems(){options($('loose'),state.shop.loose.map(g=>[g.id,gemName(g)]),'Elegí una gema');const g=state.shop.loose.find(g=>g.id===$('loose').value);$('gem-info').textContent=g?gemName(g):state.shop.loose.length+' gemas disponibles';$('combine').disabled=!g||g.kind!=='ordinary'||g.rank===10||state.shop.loose.filter(x=>x.kind===g.kind&&x.type===g.type&&x.rank===g.rank).length<3;const all=[...state.shop.loose,...state.shop.items.flatMap(i=>i.sockets.filter(Boolean))];options($('rift-gem'),all.filter(g=>g.kind==='legendary'&&g.rank<100).map(g=>[g.id,gemName(g)]),'Elegí una legendaria');$('rift').disabled=!$('rift-gem').value;$('wallet').replaceChildren(...Object.entries(state.shop.wallet).map(([k,v])=>el('span',fmt(v)+' '+money[k])));}
function renderEconomy(){
  const item=selectedItem(), m=item?improved(state,item.original.id):null, itemId=item?.original.id;
  $('materials').replaceChildren(...Object.entries({gold:state.shop.wallet.gold,...state.economy.stock}).map(([k,v])=>el('span',fmt(v)+' '+money[k])));
  $('forge-item').textContent=item?itemName(item.original)+' · '+m.stars+'/5 estrellas':'Seleccioná una pieza';
  options($('enchant-index'),m?m.rolls.flatMap((r,i)=>m.locked===null||m.locked===i?[[i,labels[r.stat]??r.stat]]:[]):[],'Elegí afijo');
  const available=m?compatibleAffixes[item.original.slot].filter(k=>!m.rolls.some(r=>r.stat===k)):[];
  options($('enchant-stat'),available.map(k=>[k,labels[k]??k]),'Elegí reemplazo');
  for(const type of ['income','fabricate','salvage','star','reforge','enchant']){
    const button=$(type), out=$(type+'-quote');button.disabled=true;out.textContent='';
    if(!['income','fabricate'].includes(type)&&!item)continue;
    try{const q=quoteEconomy(state,{type,itemId,slot:$('fabricate-slot').value});const changes=q.cost??q.gain;
      out.textContent=(q.cost?'Coste: ':'Recibís: ')+Object.entries(changes).filter(([,v])=>v).map(([k,v])=>fmt(v)+' '+money[k]).join(' + ');
      button.disabled=!!q.cost&&Object.entries(q.cost).some(([k,v])=>(state.economy.stock[k]??state.shop.wallet[k])<v);
      if(type==='salvage')button.disabled=state.equipped.includes(itemId)||item.sockets.some(Boolean);
      if(type==='star')button.disabled ||= m.stars>=5;
      if(type==='reforge')button.disabled ||= !m.rolls.length;
      if(type==='enchant')button.disabled ||= !$('enchant-index').value||!$('enchant-stat').value;
      if(type==='fabricate')button.disabled ||= state.shop.items.length>=capacity;
    }catch(e){out.textContent=e.message;}
  }
}
function renderUnique(){
  options($('unique-choice'),uniques.filter(u=>!u.cls||u.cls===state.config.cls).map(u=>[u.id,u.name+' · '+cap(u.slot)]));
  const u=uniques.find(u=>u.id===$('unique-choice').value);
  $('unique-info').textContent=u?powerText({...u,value:u.max})+' (máximo)':'';
  $('unique-sample').disabled=state.config.level!==70||state.config.difficultyIndex<3||state.shop.items.length>=capacity;
}
function renderSetCatalog(){
  options($('set-choice'),sets.filter(s=>!s.cls||s.cls===state.config.cls).map(s=>[s.id,s.name+' · '+(s.cls?cap(s.cls):'Universal')]));
  const definition=sets.find(s=>s.id===$('set-choice').value);
  $('set-info').replaceChildren(...(definition?.bonuses??[]).map(b=>el('p',setText(b),'note')));
  $('set-sample').disabled=state.config.level!==70||state.config.difficultyIndex<3||state.shop.items.length>=capacity;
}
function cubeCommand(type,family){
  return {type,itemId:selected,slot:$('cube-transmute-slot').value,...(family?{family,powerId:$('cube-'+family+'-choice').value}:{})};
}
function showCubeQuote(type,family){
  const key='cube-'+(family?family+'-':'')+type,button=$(key),out=$(key+'-quote');
  try{
    const q=quoteCube(state,cubeCommand(type,family));
    const format=o=>Object.entries(o).map(([k,v])=>fmt(v)+' '+money[k]).join(' + ');
    out.textContent=(Object.keys(q.cost).length?'Coste: '+format(q.cost):'Sin coste')+(Object.keys(q.gain).length?' · Recibís: '+format(q.gain):'')+(q.affordable?'':' · Recursos insuficientes');
    button.disabled=!q.affordable;
  }catch(e){button.disabled=true;out.textContent=e.message;}
}
function renderCube(){
  const catalog=cubeCatalog(state.cube),item=selectedItem();
  $('cube-count').textContent=catalog.filter(p=>p.unlocked).length+'/'+catalog.length+' poderes desbloqueados';
  $('cube-item').textContent=item?itemName(item.original):'Seleccioná una pieza';
  $('cube-catalog').replaceChildren(table(catalog.map(p=>[p.name+' · '+familyNames[p.family],p.cls?cap(p.cls):'Universal',p.unlocked?'Desbloqueado':'Bloqueado',powerText(p)]),['Poder','Clase','Estado','Efecto extraído']));
  for(const family of cubeFamilies){
    const chosen=state.cube.assigned[family],node=$('cube-'+family+'-choice');
    options(node,catalog.filter(p=>p.family===family&&p.unlocked&&(!p.cls||p.cls===state.config.cls||p.id===chosen)).map(p=>[p.id,p.name+(p.cls&&p.cls!==state.config.cls?' · Otra clase':'')]),'Elegí poder desbloqueado');
    $('cube-'+family+'-current').textContent=chosen?'Asignado: '+catalog.find(p=>p.id===chosen).name:'Sin asignar';
    for(const type of ['assign','clear'])showCubeQuote(type,family);
  }
  for(const type of cubeRecipes)showCubeQuote(type);
}
function applyCube(type,family){
  if(['extract','ascend','transmute'].includes(type)&&!confirm('¿Consumir la pieza seleccionada? Perderás sus mejoras; la operación no se puede deshacer en esta sesión.'))return;
  action(()=>{
    const r=useCube(state,cubeCommand(type,family));state=r.state;
    if(['extract','ascend','transmute'].includes(type))selected=r.output?.id??null;
  },({extract:'Poder extraído.',ascend:'Pieza ascendida.',transmute:'Pieza de set transmutada.',distill:'Materiales destilados.',assign:'Poder del Cubo asignado.',clear:'Poder del Cubo retirado.'})[type]);
}
function render(){renderStats();renderItems();renderGems();renderInspector();renderEconomy();renderUnique();renderSetCatalog();renderCube();}
options($('cls'),classes.map(c=>[c,cap(c)]));options($('difficulty'),difficulties.map((d,i)=>[i,d]));options($('filter-slot'),slots.map(s=>[s,cap(s)]),'Todas');options($('gem-type'),Object.keys(names).map(t=>[t,names[t]]));
$('scenario').addEventListener('submit',e=>{e.preventDefault();action(()=>{const old=state.equipped.length;state=configure(state,{cls:$('cls').value,level:$('level').valueAsNumber,difficultyIndex:Number($('difficulty').value),seed:$('seed').valueAsNumber,source:$('source').value});syncConfig();if(old>state.equipped.length)notice('Se desequiparon piezas incompatibles.');},'Escenario aplicado. Las piezas existentes conservan su origen.');});
$('difficulty').addEventListener('change',()=>{if(Number($('difficulty').value)>=4)$('level').value=70;});$('level').addEventListener('change',()=>{if($('level').valueAsNumber<70&&Number($('difficulty').value)>=4)$('difficulty').value=3;});
$('generate').onclick=()=>action(()=>{state=generate(state,10);selected=state.shop.items.at(-1).original.id;},'10 objetos generados con el escenario aplicado.');$('fill').onclick=()=>action(()=>{state=fillEmpty(state);},'Se equiparon las primeras piezas compatibles en ranuras vacías.');$('reset').onclick=()=>{if(confirm('¿Reiniciar la sesión de prueba? Se perderá el inventario del laboratorio.'))action(init,'Sesión reiniciada.');};
for(const id of ['filter-slot','filter-rarity'])$(id).onchange=renderItems;$('method').onchange=renderInspector;$('loose').onchange=()=>{renderGems();renderInspector();};$('rift-gem').onchange=()=>{$('rift').disabled=!$('rift-gem').value;};
$('equip').onclick=()=>action(()=>{state=equip(state,selected);},'Pieza equipada.');$('unequip').onclick=()=>action(()=>{state=unequip(state,selected);},'Pieza desequipada.');$('discard').onclick=()=>{if(confirm('¿Descartar la pieza de prueba?'))action(()=>{state=discard(state,selected);selected=null;},'Pieza descartada.');};
$('add-socket').onclick=()=>action(()=>{const o=selectedItem().original,method=$('method').value;transact({type:'add',itemId:o.id,method:method==='materials'?'materials':'catalyst',catalyst:method==='specific'?(o.slot==='arma'?'weapon':['casco','pecho'].includes(o.slot)?'armor':'jewelry'):'universal'});},'Engarce añadido.');
function grant(count){const type=$('gem-type').value;state=grantGem(state,Object.hasOwn(ordinary,type)?'ordinary':'legendary',type,$('rank').valueAsNumber,count);}
$('gem-type').onchange=()=>{const regular=Object.hasOwn(ordinary,$('gem-type').value);$('rank').min=regular?1:0;$('rank').max=regular?10:100;$('rank').value=regular?5:0;$('grant3').disabled=!regular;};$('grant').onclick=()=>action(()=>grant(1),'Gema de prueba añadida.');$('grant3').onclick=()=>action(()=>grant(3),'Tres gemas de prueba añadidas.');
$('combine').onclick=()=>action(()=>{const g=state.shop.loose.find(g=>g.id===$('loose').value);const gemIds=state.shop.loose.filter(x=>x.kind===g.kind&&x.type===g.type&&x.rank===g.rank).slice(0,3).map(x=>x.id);transact({type:'combine',gemIds});},'Gema combinada.');$('rift').onclick=()=>action(()=>transact({type:'riftXp',tier:$('tier').valueAsNumber,inTime:$('timed').checked,gemId:$('rift-gem').value}),'XP de prueba aplicada.');
for(const input of document.querySelectorAll('[data-condition]'))input.onchange=()=>action(()=>{state=setConditions(state,{[input.dataset.condition]:input.checked});},'Condición de laboratorio aplicada.');
options($('fabricate-slot'),slots.map(s=>[s,cap(s)]));
for(const id of ['fabricate-slot','enchant-index','enchant-stat'])$(id).onchange=renderEconomy;
for(const type of ['income','fabricate','salvage','star','reforge','enchant'])$(type).onclick=()=>{
  if(['salvage','reforge'].includes(type)&&!confirm(type==='salvage'?'¿Desmantelar la pieza seleccionada?':'¿Reforjar los afijos no encantados?'))return;
  action(()=>{state=trade(state,{type,itemId:selected,slot:$('fabricate-slot').value,index:Number($('enchant-index').value),stat:$('enchant-stat').value}).state;if(type==='salvage')selected=null;if(type==='fabricate')selected=state.shop.items.at(-1).original.id;},'Operación de forja aplicada: '+type+'.');
};
$('unique-choice').onchange=renderUnique;
$('unique-sample').onclick=()=>action(()=>{state=sampleUnique(state,$('unique-choice').value);selected=state.shop.items.at(-1).original.id;},'Muestra única generada.');
options($('set-slot'),setSlots.map(s=>[s,cap(s)]));
$('set-choice').onchange=renderSetCatalog;
$('set-sample').onclick=()=>action(()=>{state=sampleSet(state,$('set-choice').value,$('set-slot').value);selected=state.shop.items.at(-1).original.id;},'Muestra de set generada.');
options($('cube-transmute-slot'),setSlots.map(s=>[s,cap(s)]));
$('cube-transmute-slot').onchange=()=>showCubeQuote('transmute');
for(const type of cubeRecipes) $('cube-'+type).onclick=()=>applyCube(type);
for(const family of cubeFamilies){
  $('cube-'+family+'-choice').onchange=()=>showCubeQuote('assign',family);
  for(const type of ['assign','clear'])$('cube-'+family+'-'+type).onclick=()=>applyCube(type,family);
}
init();render();notice('Laboratorio listo. 24 piezas de prueba; equipo inicial compatible, sin optimización.');
