import {classes} from '../js/passives-v2/atlas.mjs';
import {pilotAtlas} from '../js/passives-v2/pilot.mjs';
import {classCatalog,describeEffect} from '../js/passives-v2/catalog.mjs';
import {limits} from '../js/passives-v2/progression.mjs';
import {grant,indexAtlas,matches,pathEdges,status,statuses,stressAtlas} from './model.mjs';
import {AtlasMap,layout} from './map.mjs';

const el=id=>document.getElementById(id);
const cap=s=>s[0].toUpperCase()+s.slice(1);
const option=(value,label)=>new Option(label,value);
function options(id,items,all){
  el(id).replaceChildren(...(all?[option('',all)]:[]),...items.map(([v,label])=>option(v,label)));
}
function strings(id,items,all){options(id,items.map(v=>[v,cap(v)]),all);}
strings('cls',classes);
strings('source',Object.keys(limits));
strings('state',['asignado','disponible','bloqueado','planificado'],'Todos');
strings('owner',[...classes,'compartida'],'Todos');
const catalogues=new Map(),sessions=new Map();
const map=new AtlasMap(el('map'),el('mini'),select);
let atlas,index,session,selected,states,matching,plannedRoutes,sequence=0;
let resultIds=[];
const msg=text=>el('message').textContent=text;
function select(id,center){
  if(!id)return;
  selected=id;el('results').value=id;
  if(center)map.center(id);
  detail();
}
async function load(){
  const generation=++sequence,mode=el('mode').value,cls=el('cls').value;
  const key=mode+'/'+cls;
  if(!catalogues.has(mode))catalogues.set(mode,mode==='classes'?classCatalog():
    (mode==='pilot'?pilotAtlas():stressAtlas()).then(atlas=>({atlas,metadata:{},regions:[]})));
  const next=await catalogues.get(mode);
  if(generation!==sequence)return;
  atlas=next.atlas;index=indexAtlas(atlas,next.metadata,next.regions);resultIds=[];
  if(!sessions.has(key)){
    const a={cls,characterId:'atlas-lab/'+cls,earned:['nivel/1','nivel/2','nivel/3'],
      jewels:['Ámbar de ensayo','Ónice de ensayo']};
    sessions.set(key,{a,s:atlas.empty(cls,a)});
  }
  session=sessions.get(key);selected=atlas.roots[cls];
  map.data=layout(atlas,index);
  options('region',atlas.regions.map(r=>[r.id,index.nodes.get(r.nodeIds[0]).discipline]),'Todas');
  strings('kind',[...new Set(atlas.nodes.map(n=>n.kind))],'Todos');
  for(const id of ['q','owner','state','json'])el(id).value='';
  el('mapname').textContent=mode==='classes'?'Disciplinas de clase · propuestas PAS-03A':mode==='pilot'?'Mapa de disciplinas':'Ensayo de estrés · sintético';
  el('count').textContent=(atlas.nodes.length-classes.length).toLocaleString('es-AR')+' nodos · 7 raíces';
  el('identity').textContent=session.a.characterId;
  map.center(selected);refresh();msg('');
}
function refresh(){
  const {s,a}=session;
  states=statuses(atlas,index,s,a);
  plannedRoutes=new Set();
  for(const target of s.plan){
    try{for(const edge of pathEdges(atlas.quote(s,target,a).path,index,states.active))plannedRoutes.add(edge);}
    catch(error){if(!(error instanceof RangeError))throw error;}
  }
  const balance=atlas.balance(s,a);
  el('free').textContent=balance.remaining;el('spent').textContent=balance.spent;
  filters();
}
function filters(){
  const f=Object.fromEntries(['q','owner','region','kind','state'].map(id=>[id,el(id).value]));
  const nodes=atlas.nodes.filter(n=>matches(n,f,index,states));
  matching=new Set(nodes.map(n=>n.id));
  el('found').textContent='· '+nodes.length;
  if(el('results').options.length!==nodes.length || nodes.some((n,i)=>n.id!==resultIds[i])){
    options('results',nodes.map(n=>[n.id,n.label+' · '+n.discipline]));
    resultIds=nodes.map(n=>n.id);
  }
  el('results').value=selected;detail();
}
function detail(){
  const {s,a}=session,n=index.nodes.get(selected);
  let quote,reason='';
  if(!n.root)try{quote=atlas.quote(s,n.id,a);}catch(error){reason=error.message;}
  el('title').textContent=cap(n.label);
  el('info').textContent=[n.discipline,cap(n.kind),status(n.id,states),s.plan.includes(n.id)?'objetivo':''].filter(Boolean).join(' · ');
  const meta=index.metadata[n.id],effect=meta?.effect;
  el('effect').hidden=!meta;
  el('effect').textContent=effect?describeEffect(effect):meta?'Raíz gratuita; no concede estadísticas.':'';
  const compatibility=effect?.type==='choice'?effect.options[0].effect.compatibility:effect?.compatibility;
  el('compatibility').hidden=!effect;
  el('compatibility').textContent=effect?'Propuesta sin cifras · '+(compatibility.length===classes.length?'Todas las clases':compatibility.includes(s.cls)?'Compatible: '+compatibility.join(', '):'Sin efecto para '+s.cls+'; se puede adquirir como ruta.'):'';
  el('requirements').textContent='Coste del nodo: '+n.cost+' pt.'+(n.requirements.length?' Requiere '+n.requirements.map(id=>index.nodes.get(id).label).join(' y ')+'.':'');
  el('cost').textContent=quote?.cost??(n.root?'0':'—');
  el('route').textContent=quote?.path.length?quote.path.map(id=>index.nodes.get(id).label).join(' → ')+(quote.affordable?'':' · Saldo insuficiente'):reason;
  el('buy').disabled=!states.available.has(n.id);
  el('refund').disabled=!s.allocated.includes(n.id);
  el('plan').disabled=!!n.root;el('plan').textContent=s.plan.includes(n.id)?'Quitar objetivo':'Marcar objetivo';
  const mastery=n.kind==='maestría',socket=n.kind==='engarce';
  el('choiceRow').hidden=!mastery&&!socket;
  if(mastery||socket){
    const current=(mastery?s.masteries:s.jewels).find(([key])=>key===n.id)?.[1]??'';
    options('choice',mastery&&effect?.type==='choice'?effect.options.map(o=>[o.id,o.label]):
      (mastery?n.options:a.jewels).map(v=>[v,v]),'Sin selección');
    el('choice').value=current;
    el('apply').disabled=!s.allocated.includes(n.id);
  }
  map.layer={selected,statuses:states,matches:matching,plannedRoutes,routes:pathEdges(quote?.path??[],index,states.active)};
  map.request();
}
function action(fn,message){
  return ()=>{
    try{session.s=fn(session.s,session.a);refresh();msg(message);}
    catch(error){msg(error.message);}
  };
}
el('buy').onclick=action((s,a)=>atlas.allocate(s,selected,a),'Nodo asignado.');
el('refund').onclick=action((s,a)=>atlas.refund(s,selected,a),'Puntos reembolsados.');
el('plan').onclick=action((s,a)=>atlas.plan(s,s.plan.includes(selected)?s.plan.filter(id=>id!==selected):[...s.plan,selected],a),'Objetivos actualizados.');
el('apply').onclick=action((s,a)=>index.nodes.get(selected).kind==='maestría'?
  atlas.mastery(s,selected,el('choice').value||null,a):atlas.socket(s,selected,el('choice').value||null,a),'Elección actualizada.');
el('reset').onclick=action((s,a)=>atlas.reset(s,a),'Asignaciones reiniciadas.');
el('grant').onclick=action((s,a)=>{
  const next=grant(a,el('source').value), state=atlas.syncPoints(s,next);
  session.a=next;return state;
},'Recibo otorgado.');
el('export').onclick=()=>{el('json').value=atlas.serialize(session.s,session.a);msg('Configuración exportada.');};
el('import').onclick=action((s,a)=>atlas.deserialize(el('json').value,a),'Configuración importada.');
el('home').onclick=()=>select(atlas.roots[session.s.cls],true);
el('fit').onclick=()=>map.fit();
el('plus').onclick=()=>map.zoom(1.25);el('minus').onclick=()=>map.zoom(.8);
el('results').onchange=()=>select(el('results').value,true);
for(const id of ['q','region','kind','owner','state'])el(id).oninput=filters;
for(const id of ['cls','mode'])el(id).onchange=()=>load().catch(e=>msg(e.message));
await load();
