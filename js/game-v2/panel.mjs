// UI dentro del menú del juego; sin controles para generar botín o dinero de prueba.
import { improved, getItem, slotNames, capacity, gemCapacity, claimLimit } from './progression.mjs';
import { difficultyLimit } from './controller.mjs';
import { compatibleAffixes } from '../balance-v2/calibration.mjs';
import { uniqueFor } from '../balance-v2/powers.mjs';
import { setFor, setSlots } from '../balance-v2/sets.mjs';
import { cubeCatalog, cubeFamilies } from '../balance-v2/cube.mjs';

const n=x=>Math.round(x).toLocaleString('es-AR');
const secs=x=>x.toFixed(2)+' s';
const costText=o=>Object.entries(o??{}).map(([k,v])=>n(v)+' '+({gold:'oro',metal:'metal',essence:'esencia',shards:'fragmentos',dust:'polvo'}[k]??k)).join(' · ');
const name=i=>uniqueFor(i.original)?.name??setFor(i.original)?.name??i.original.name;
const gemName=g=>g.type+' · R'+g.rank+(g.kind==='legendary'?' legendaria':'');
function node(tag,text,cls){const el=document.createElement(tag);if(text!==undefined)el.textContent=text;if(cls)el.className=cls;return el;}
function append(parent,tag,text,cls){const el=node(tag,text,cls);parent.append(el);return el;}
function select(parent,label,options,value,onChange){
  const l=append(parent,'label',label),el=append(l,'select');
  el.setAttribute('aria-label',label);
  for(const [v,t] of options){const opt=append(el,'option',t);opt.value=v;}
  if(options.length)el.value=options.some(([v])=>v===value)?value:options[0][0];
  if(onChange)el.addEventListener('change',()=>onChange(el.value));
  return el;
}
function details(root,title,open=false){const d=append(root,'details');d.open=open;append(d,'summary',title);return d;}
function button(parent,label,action,disabled=false){const b=append(parent,'button',label,'s');b.type='button';b.disabled=disabled;b.addEventListener('click',action);return b;}

export function renderPanel(root,controller,{canOperate,engineDifficulty,selected,onSelect,notice,onCommand,onClose,onExit,error}){
  root.replaceChildren();
  append(root,'h2','Loot 2.0 · Prueba integrada');
  append(root,'p','Partida experimental separada. Ganás botín 2.0 al combatir; las cifras de equipo son de vista previa, el combate y sus monedas clásicas todavía no se sustituyen.','m');
  append(root,'p',error??notice??'Botín y materiales ganados en combate. Operaciones sólo en el Refugio.','m').setAttribute('role','status');
  if(error){button(root,'Volver al juego clásico',onExit);button(root,'Cerrar',onClose);return;}
  const s=controller.state(),wallet=s.shop.wallet;
  append(root,'p',s.cls+' · Nivel '+s.level+' · '+n(wallet.gold)+' oro 2.0 · '+costText(s.economy.stock)+' · '+n(wallet.dust)+' polvo');
  append(root,'p',s.kills+' bajas · '+s.rifts+' fisuras · '+s.shop.items.length+'/'+capacity+' piezas · '+s.shop.loose.length+'/'+gemCapacity+' gemas · '+s.economy.claims.length+'/'+claimLimit+' recompensas. '+(s.overflow?'Sin espacio para '+s.overflow+' piezas.':''),'m');
  const d=controller.currentDifficulty();
  append(root,'p','Tormento desbloqueado: '+s.unlockedTorment+' · Mejor extrema: '+s.highestRift+' · Taller: '+(d<4?['Normal','Difícil','Experto','Maestro'][d]:'Tormento '+(d-3)),'m');
  if(engineDifficulty>difficultyLimit(s))append(root,'p','La dificultad seleccionada no está desbloqueada para Loot 2.0. Bajala o vencé un jefe en el Tormento máximo desbloqueado.','m');
  if(!canOperate)append(root,'p','Volvé al Refugio para equipar, fabricar o usar el taller.','m');
  const view=controller.preview(),stats=details(root,'Equipo y Balance 2.0 (vista previa)',true);
  append(stats,'p','DPS mixto: '+n(view.control.dps)+' → '+n(view.candidate.dps)+' (candidato 007H); vida: '+n(view.control.health)+'; EHP físico/elemental: '+n(view.control.physicalEhp)+' / '+n(view.control.elementalEhp));
  append(stats,'p','TTK candidato: normal '+secs(view.candidate.ttk.normal)+' · élite '+secs(view.candidate.ttk.elite)+' · jefe '+secs(view.candidate.ttk.boss),'m');
  const budget=view.budget;
  append(stats,'p','Reserva '+budget.spent+'/'+budget.budget+' · Únicos '+budget.uniqueSpent+' · Sets '+budget.setSpent+' · Cubo '+budget.cubeSpent+' (condiciones no activadas).','m');
  for(const slot of slotNames){const item=s.equipped.map(id=>getItem(s,id)).find(i=>i.original.slot===slot);append(stats,'div',slot+': '+(item?name(item)+' · iLvl '+item.original.ilvl:'—'),'m');}
  for(const p of view.powers.effects??[])append(stats,'div',p.name+': '+p.status,'m');
  for(const q of view.sets??[])append(stats,'div',q.name+' · '+q.equipped+'/6 · '+q.bonuses.map(b=>b.pieces+': '+b.status).join(' / '),'m');
  for(const p of view.cubeEffects??[])append(stats,'div','Cubo: '+(p.name??p.id)+' · '+p.status,'m');
  const inventory=details(root,'Mochila 2.0 y herrero',true);
  const selectedItem=s.shop.items.find(i=>i.original.id===selected)??s.shop.items[0];
  const pick=select(inventory,'Pieza',s.shop.items.map(i=>[i.original.id,(s.equipped.includes(i.original.id)?'✓ ':'')+name(i)+' · '+i.original.slot+' · '+i.original.displayRarity+' · iLvl '+i.original.ilvl]),selectedItem?.original.id,onSelect);
  const action=(parent,label,cmd,disabled=false)=>{
    try{const q=controller.quote(cmd),c=costText(q.cost),g=costText(q.gain);
      return button(parent,label+(c?' · '+c:'')+(g?' → '+g:''),()=>onCommand(cmd),disabled||!canOperate||q.affordable===false||Object.entries(q.cost??{}).some(([k,v])=>(s.economy.stock[k]??wallet[k]??0)<v));
    }catch(e){const b=button(parent,label,()=>{},true);b.title=e.message;return b;}
  };
  if(selectedItem){
    const i=selectedItem,o=i.original,m=improved(s,o.id),itemId=o.id,equipped=s.equipped.includes(itemId),u=uniqueFor(o),set=setFor(o);
    append(inventory,'p',name(i)+' · '+o.quality+' · Requiere nivel '+o.requiredLevel+' · '+m.stars+'/5 estrellas · '+i.sockets.length+'/'+o.maxSockets+' engarces');
    for(const a of m.piece.affixes)append(inventory,'div',a.stat+': '+(Number(a.value.toFixed(3))),'m');
    if(u)append(inventory,'p','Único: '+u.stat+' · '+u.cost+' puntos · '+(u.condition??'incondicional'),'m');
    if(set)append(inventory,'p','Set: '+set.name,'m');
    action(inventory,equipped?'Desequipar':'Equipar',{type:equipped?'unequip':'equip',itemId},equipped&&o.slot==='arma');
    action(inventory,'Desmantelar',{type:'salvage',itemId},equipped||i.sockets.some(Boolean));
    action(inventory,'Mejorar estrella',{type:'star',itemId},m.stars>=5);
    action(inventory,'Reforjar',{type:'reforge',itemId},m.rolls.length===0);
    if(m.rolls.length){
      const af=select(inventory,'Afijo a encantar',m.rolls.map((a,j)=>[String(j),a.stat]).filter(([j])=>m.locked===null||+j===m.locked));
      const targets=compatibleAffixes[o.slot].filter(k=>!m.rolls.some(r=>r.stat===k));const st=select(inventory,'Afijo destino',targets.map(k=>[k,k]));
      const price=controller.quote({type:'enchant',itemId}).cost;
      button(inventory,'Encantar · '+costText(price),()=>onCommand({type:'enchant',itemId,index:+af.value,stat:st.value}),!canOperate||!targets.length);
    }
    const gems=details(inventory,'Engarces y gemas de la pieza');
    action(gems,'Añadir engarce (materiales)',{type:'add',itemId},i.sockets.length>=o.maxSockets);
    const available=select(gems,'Gema suelta',s.shop.loose.map(g=>[g.id,gemName(g)]));
    i.sockets.forEach((g,index)=>{
      append(gems,'div','Engarce '+(index+1)+': '+(g?gemName(g):'Vacío'),'m');
      button(gems,g?'Retirar gema':'Insertar gema',()=>onCommand(g?{type:'remove',itemId,index}:{type:'insert',itemId,index,gemId:available.value}),!canOperate||!g&&!s.shop.loose.length);
    });
    const recipes=details(inventory,'Recetas de Cubo de la pieza');
    action(recipes,'Extraer poder',{type:'extract',itemId},!u||equipped);
    action(recipes,'Ascender épico',{type:'ascend',itemId},o.rarity!=='épico'||equipped);
    if(set){
      const sl=select(recipes,'Otra ranura del set',setSlots.filter(k=>k!==o.slot).map(k=>[k,k]));
      button(recipes,'Transmutar pieza',()=>onCommand({type:'transmute',itemId,slot:sl.value}),!canOperate||equipped||s.level!==70||d<3);
    }
  }
  const craft=details(root,'Fabricación dirigida');
  const sl=select(craft,'Ranura de fabricación',slotNames.map(k=>[k,k]));
  const price=controller.quote({type:'fabricate',slot:sl.value}).cost;
  button(craft,'Fabricar pieza · '+costText(price),()=>onCommand({type:'fabricate',slot:sl.value}),!canOperate||s.shop.items.length>=capacity);
  const jewel=details(root,'Joyero y fisuras');
  const groups=new Map();
  for(const g of s.shop.loose)if(g.kind==='ordinary'&&g.rank<10){const k=g.type+'/'+g.rank;if(!groups.has(k))groups.set(k,[]);groups.get(k).push(g);}
  const trios=[...groups].filter(([,v])=>v.length>=3);
  if(trios.length){const g=select(jewel,'Tres gemas iguales',trios.map(([k,x])=>[k,gemName(x[0])+' · '+x.length+' disponibles']));button(jewel,'Combinar',()=>onCommand({type:'combine',gemIds:groups.get(g.value).slice(0,3).map(x=>x.id)}),!canOperate);}
  if(s.pendingRifts.length){
    const all=[...s.shop.loose,...s.shop.items.flatMap(i=>i.sockets.filter(Boolean))].filter(g=>g.kind==='legendary'&&g.rank<100);
    const p=select(jewel,'Fisura ganada',s.pendingRifts.map(r=>[r.id,'Tier '+r.tier+' · '+r.id]));
    const g=select(jewel,'Gema legendaria',all.map(g=>[g.id,gemName(g)]));
    button(jewel,'Aplicar XP ganada',()=>onCommand({type:'riftXp',riftId:p.value,gemId:g.value}),!canOperate||!all.length);
  }else append(jewel,'p','No hay fisuras extremas de Loot 2.0 pendientes de XP.','m');
  const cube=details(root,'Catálogo y asignación del Cubo');
  const catalog=cubeCatalog(s.cube).filter(p=>!p.cls||p.cls===s.cls);
  for(const family of cubeFamilies){
    const unlocked=catalog.filter(p=>p.family===family&&p.unlocked),assigned=s.cube.assigned[family];
    append(cube,'p',family+': '+(catalog.find(p=>p.id===assigned)?.name??'Vacío')+' · '+unlocked.length+' desbloqueados','m');
    if(unlocked.length){const p=select(cube,'Poder '+family,unlocked.map(p=>[p.id,p.name]),assigned);button(cube,'Asignar',()=>onCommand({type:'assign',family,powerId:p.value}),!canOperate||s.level!==70||d<3);}
    action(cube,'Liberar familia',{type:'clear',family},!assigned);
  }
  action(cube,'Destilar materiales',{type:'distill'});
  append(cube,'p',catalog.map(p=>(p.unlocked?'✓ ':'🔒 ')+p.name).join(' · '),'m');
  button(root,'Volver al juego clásico',onExit);
  button(root,'Cerrar',onClose);
}
