// Catálogo PAS-03A. Describe intenciones, no evalúa ni concede poder.
import {classes,createAtlas} from './atlas.mjs';
import {disciplines} from './disciplines.mjs';

const stats={
  impacto:'Impacto',alcance_arma:'Alcance de arma',precision:'Precisión',estabilidad:'Estabilidad',
  coste_ataque:'Coste de ataque',cadencia_ataque:'Cadencia de ataque',bloqueo:'Bloqueo',
  armadura:'Armadura',aguante:'Aguante',reduccion_frontal:'Mitigación frontal',
  recuperacion_guardia:'Recuperación de guardia',coste_guardia:'Coste de guardia',
  dano_arma:'Daño de arma',prob_crit:'Probabilidad crítica',crit_potencia:'Potencia crítica',
  recuperacion_vida:'Recuperación de vida',defensa_cercana:'Defensa cercana',control:'Control de enemigos',
  movilidad:'Movilidad',alcance_esquiva:'Distancia de esquiva',coste_esquiva:'Coste de esquiva',
  recarga_esquiva:'Recarga de esquiva',penetracion:'Penetración física',vida:'Vida máxima',
  regeneracion_vida:'Regeneración de vida',reserva_recurso:'Reserva de recurso',
  recuperacion_recurso:'Recuperación de recurso',dano_proyectil:'Daño de proyectil',
  alcance_proyectil:'Alcance de proyectil',dano_marcado:'Daño contra objetivo marcado',
  duracion_marca:'Duración de marca',coste_habilidad:'Coste de habilidad',defensa_lejana:'Defensa lejana',
  radio_zona:'Radio de zona',duracion_zona:'Duración de zona',recarga_habilidad:'Recarga de habilidad',
  dano_zona:'Daño de zona',duracion_estado:'Duración de estado',dano_magico:'Daño mágico',
  cadencia_magica:'Cadencia de lanzamiento',dano_elemental:'Daño elemental',
  penetracion_elemental:'Penetración elemental',dano_persistente:'Daño persistente',
  defensa_elemental:'Defensa elemental',barrera:'Capacidad de barrera',duracion_barrera:'Duración de barrera',
  curacion:'Curación producida',recibida_curacion:'Curación recibida',
  vida_invocacion:'Vida de invocación',defensa_invocacion:'Defensa de invocación',
  dano_invocacion:'Daño de invocación',alcance_orden:'Alcance de orden',
  recarga_orden:'Recarga de orden',precision_invocacion:'Precisión de invocación',
  cadencia_invocacion:'Cadencia de invocación',dano_remate:'Daño de remate',duracion_combo:'Ventana de combo'
};
const contexts={
  arma_pesada:'al usar un arma pesada',escudo:'al usar escudo',contraataque:'durante una respuesta a un ataque directo',
  avance:'al avanzar hacia un enemigo válido',arma_dos_manos:'al usar arma de dos manos',
  combate_sostenido:'en combate sostenido',larga_distancia:'contra objetivos alejados',
  objetivo_marcado:'contra un objetivo marcado por el cazador',retirada:'al alejarse de un enemigo válido',
  trampa:'en trampas del cazador',proyectil_control:'en proyectiles de control',marcha:'en movimiento',
  canalizacion:'durante canalización arcana',hechizo_directo:'en hechizos lanzados directamente',
  fuego:'en efectos de fuego',frio:'en efectos de frío',rayo:'en efectos de rayo',
  barrera:'en barreras del arcanista',juramento:'durante el juramento del paladín',
  curacion:'en acciones de curación',zona_sagrada:'en zonas del paladín',
  guardia_sostenida:'durante la guardia activa',flanco:'al atacar desde el flanco',
  esquiva:'durante una evasión válida',arma_ligera:'al usar arma ligera',veneno:'en efectos de veneno',
  sigilo:'durante la ventana de sigilo',combate_rapido:'en combate de cadencia rápida',
  invocacion:'en invocaciones propias del nigromante',orden_invocacion:'al ordenar invocaciones propias',
  maldicion:'en maldiciones del nigromante',recurso:'en el recurso propio de la clase',
  zona:'en zonas creadas directamente',combo:'durante la secuencia del monje'
};
const events={
  golpe_directo:'golpe directo confirmado',bloqueo_directo:'bloqueo confirmado',
  dano_recibido:'impacto directo recibido',esquiva_completada:'esquiva completada',
  critico_directo:'crítico directo confirmado',recurso_gastado:'gasto real de recurso',
  marca_aplicada:'marca aplicada por acción del jugador',trampa_activada:'trampa propia activada sobre objetivo válido',
  habilidad_lanzada:'habilidad lanzada con éxito',curacion_recibida:'curación directa recibida',
  zona_creada:'zona creada por acción directa',orden_invocacion:'orden explícita a una invocación propia',
  combo_completado:'combo intencional completado'
};
// Límites experimentales por tipo de evento, no números de balance.
const windows={
  golpe_directo:[2500,8000],bloqueo_directo:[3000,7000],dano_recibido:[3000,9000],
  esquiva_completada:[2000,6500],critico_directo:[2500,9000],recurso_gastado:[3000,10000],
  marca_aplicada:[4000,12000],trampa_activada:[3500,10000],habilidad_lanzada:[2500,8000],
  curacion_recibida:[3000,10000],zona_creada:[4000,12000],orden_invocacion:[3500,10000],
  combo_completado:[3000,9000]
};
const exclusive={
  objetivo_marcado:'cazador',trampa:'cazador',canalizacion:'arcanista',barrera:'arcanista',
  juramento:'paladin',zona_sagrada:'paladin',sigilo:'asesino',invocacion:'nigromante',
  orden_invocacion:'nigromante',maldicion:'nigromante',combo:'monje'
};
const lower=new Set(['coste_ataque','coste_guardia','coste_esquiva','coste_habilidad','recarga_esquiva','recarga_habilidad','recarga_orden']);
const expected={'menor':36,'notable':12,'especialización':6,'engarce':3,'maestría':2,'clave':1};
const check=(ok,message)=>{if(!ok)throw new RangeError(message);};
function freeze(value){
  if(value&&typeof value==='object'&&!Object.isFrozen(value)){for(const child of Object.values(value))freeze(child);Object.freeze(value);}
  return value;
}
export const vocabulary=freeze({stats,contexts,events});
function mod(stat,grade,benefit=true){
  return {stat,grade,direction:(lower.has(stat)?-1:1)*(benefit?1:-1)};
}
const modifier=(context,compatibility,mods)=>({type:'modifier',context,compatibility,mods});
const compat=(owner,restricted)=>restricted?[owner]:[...classes];
const describeMod=m=>(m.direction===1?'Aumentar ':'Reducir ')+stats[m.stat].toLowerCase();
export function describeEffect(effect){
  if(effect.type==='socket')return 'Engarce experimental. Requiere una joya propia compatible; potencia pendiente de PAS-04.';
  if(effect.type==='choice')return 'Elegí una de estas alternativas tras adquirir los dos notables: '+effect.options.map(o=>o.label+' ('+describeEffect(o.effect)+')').join(' / ');
  const terms=effect.mods.map(describeMod).join('; ');
  const context=contexts[effect.context];
  if(effect.type==='window'){
    const w=effect.window;
    return terms+' '+context+' tras '+events[w.event]+'. Ventana candidata: '+w.durationMs/1000+' s; recarga: '+w.cooldownMs/1000+' s; no acumula ni activa otros efectos.';
  }
  if(effect.type==='tradeoff')return describeMod(effect.mods[0])+' '+context+'; penalización permanente mientras esté asignada: '+describeMod(effect.mods[1]).toLowerCase()+'.';
  return terms+' '+context+'.';
}
export function classCatalogDefinition(){
  const nodes=[], edges=[], metadata={}, regions=[];
  const edge=(a,b)=>edges.push([a,b]);
  for(const region of disciplines){
    const {id,owner,name}=region;
    const ids=(branch,slot)=>'disc-'+id+'-'+branch+'-'+slot;
    regions.push({id:region.region,owner,name,disciplineId:'disc-'+id});
    const root='raiz-'+owner;
    nodes.push({id:root,region:region.region,root:owner,kind:'raíz',cost:0,label:owner,discipline:name});
    metadata[root]={branch:'Origen',effect:null};
    const add=(branch,slot,kind,label,effect,extra={})=>{
      const key=ids(branch.id,slot);
      nodes.push({id:key,region:region.region,kind,cost:kind==='clave'?2:1,label,discipline:name,...extra});
      metadata[key]={branch:branch.name,effect};
    };
    region.branches.forEach((branch,i)=>{
      const {id:b,name:title,context,stats:s,event}=branch;
      const compatibility=compat(owner,branch.restricted);
      s.forEach((stat,j)=>add(branch,j+1,'menor',title+' · '+stats[stat],modifier(context,compatibility,[mod(stat,'minor')])));
      add(branch,7,'notable',branch.notables[0],modifier(context,compatibility,[mod(s[0],'notable'),mod(s[2],'minor')]));
      add(branch,8,'notable',branch.notables[1],modifier(context,compatibility,[mod(s[3],'notable'),mod(s[4],'minor')]));
      add(branch,9,'especialización',branch.special,{
        type:'window',context,compatibility,mods:[mod(s[5],'specialization')],
        window:{event,durationMs:windows[event][0],cooldownMs:windows[event][1],maxStacks:1,source:'direct-player-or-owned-command',canTrigger:false}
      });
      if(i<3){
        add(branch,10,'engarce',title+' · engarce',{type:'socket',compatibility:[...classes],socketGroup:'pasiva',maxJewels:1});
      }else if(i<5){
        const options=[0,5].map((j,k)=>({id:k?'continuidad':'intencion',label:stats[s[j]],
          effect:modifier(context,compatibility,[mod(s[j],'mastery')])}));
        add(branch,10,'maestría',title+' · maestría',{type:'choice',options},
          {options:options.map(o=>o.id),requirements:[ids(b,7),ids(b,8)]});
      }else{
        const [label,keyContext,benefit,drawback]=region.key;
        add(branch,10,'clave',label,{type:'tradeoff',context:keyContext,
          compatibility:compat(owner,!!region.keyRestricted),penaltyContext:'allocated',mods:[mod(benefit,'keystone'),mod(drawback,'keystone',false)]});
      }
      const path=[1,2,3,7,4,5,8,6,9,10];
      for(let j=1;j<path.length;j++)edge(ids(b,path[j-1]),ids(b,path[j]));
      // El notable tiene una segunda entrada y las posiciones finales son hojas:
      // no obligamos a comprar engarces, claves ni maestrías para viajar.
      edge(ids(b,3),ids(b,4));
      const next=region.branches[(i+1)%region.branches.length].id;
      edge(ids(b,1),ids(next,1));
      edge(ids(b,6),ids(next,4));
      if(i===0||i===5)edge(root,ids(b,1));
    });
  }
  // Dos conexiones por frontera; rutas alternativas aunque no compres claves.
  disciplines.forEach((region,i)=>{
    const next=disciplines[(i+1)%disciplines.length];
    edge('disc-'+region.id+'-'+region.branches[2].id+'-8','disc-'+next.id+'-'+next.branches[0].id+'-8');
    edge('disc-'+region.id+'-'+region.branches[4].id+'-6','disc-'+next.id+'-'+next.branches[5].id+'-6');
  });
  const definition={id:'atlas-disciplinas-03a',nodes,edges,metadata,regions};
  validateClassCatalog(definition);
  return freeze(definition);
}
const grades=new Set(['minor','notable','specialization','mastery','keystone']);
function validateEffect(effect,kind,owner){
  check(effect&&typeof effect==='object','Falta efecto');
  if(kind==='maestría'){
    check(effect.type==='choice'&&effect.options.length===2&&new Set(effect.options.map(o=>o.id)).size===2,'Opciones de maestría inválidas');
    for(const o of effect.options)validateEffect(o.effect,'opción',owner);
    check(JSON.stringify(effect.options[0].effect)!==JSON.stringify(effect.options[1].effect)&&
      JSON.stringify(effect.options[0].effect.compatibility)===JSON.stringify(effect.options[1].effect.compatibility),'Maestría duplicada o inconsistente');
    return;
  }
  const scope=effect.compatibility;
  check(Array.isArray(scope)&&scope.length&&new Set(scope).size===scope.length&&scope.every(c=>classes.includes(c))&&scope.includes(owner),'Compatibilidad inválida');
  if(kind==='engarce'){
    check(effect.type==='socket'&&effect.maxJewels===1&&effect.socketGroup==='pasiva'&&scope.length===7,'Engarce inválido');
    return;
  }
  const type=kind==='clave'?'tradeoff':kind==='especialización'?'window':'modifier';
  check(effect.type===type&&Object.hasOwn(contexts,effect.context)&&Array.isArray(effect.mods)&&effect.mods.length,'Tipo o contexto inválido');
  if(Object.hasOwn(exclusive,effect.context))check(scope.length===1&&scope[0]===exclusive[effect.context],'Contexto exclusivo incompatible');
  const allowed={menor:['minor'],notable:['notable','minor'],'especialización':['specialization'],clave:['keystone'],'opción':['mastery']}[kind];
  check(effect.mods.every(m=>Object.hasOwn(stats,m.stat)&&grades.has(m.grade)&&allowed.includes(m.grade)&&[1,-1].includes(m.direction))&&new Set(effect.mods.map(m=>m.stat)).size===effect.mods.length,'Modificador inválido');
  const beneficial=m=>m.direction===(lower.has(m.stat)?-1:1);
  if(type==='tradeoff')check(effect.penaltyContext==='allocated'&&effect.mods.length===2&&beneficial(effect.mods[0])&&!beneficial(effect.mods[1]),'Clave sin desventaja');
  else check(effect.mods.every(beneficial),'Penalización inesperada');
  if(kind==='menor')check(effect.mods.length===1,'Menor inválido');
  if(kind==='notable')check(effect.mods.length===2&&effect.mods.some(m=>m.grade==='notable'),'Notable inválido');
  if(type==='window'){
    const w=effect.window;
    check(w&&Object.hasOwn(events,w.event)&&Number.isSafeInteger(w.durationMs)&&w.durationMs>0&&
      Number.isSafeInteger(w.cooldownMs)&&w.cooldownMs>w.durationMs&&w.maxStacks===1&&w.canTrigger===false&&
      w.source==='direct-player-or-owned-command'&&effect.mods.length===1,'Ventana insegura');
  }
}
export function validateClassCatalog(d){
  check(d.regions.length===7&&new Set(d.regions.map(r=>r.id)).size===7&&new Set(d.regions.map(r=>r.owner)).size===7,'Regiones inválidas');
  check(d.nodes.length===427&&new Set(d.nodes.map(n=>n.id)).size===427&&Object.keys(d.metadata).length===427,'Catálogo incompleto');
  for(const region of d.regions){
    check(classes.includes(region.owner)&&region.id===classes.indexOf(region.owner)*3+1,'Región o propietario inválido');
    const nodes=d.nodes.filter(n=>n.region===region.id);
    check(nodes.length===61&&nodes.filter(n=>n.root===region.owner).length===1,'Raíz o tamaño inválido');
    const signatures=new Set();
    for(const n of nodes){
      const m=d.metadata[n.id];
      check(m&&typeof m.branch==='string'&&m.branch.length>0&&n.discipline===region.name&&typeof n.label==='string'&&n.label.length>0,'Metadatos inválidos');
      if(n.root){check(m.effect===null&&n.cost===0,'Raíz con poder');continue;}
      check(Object.hasOwn(expected,n.kind)&&n.cost===(n.kind==='clave'?2:1),'Tipo o coste inválido');
      validateEffect(m.effect,n.kind,region.owner);
      if(n.kind==='maestría')check(n.options.length===2&&n.options.every(o=>m.effect.options.some(x=>x.id===o)),'Maestría inconsistente');
      if(m.effect.type!=='socket'){
        const signature=JSON.stringify(m.effect);
        check(!signatures.has(signature),'Efecto duplicado en región');
        signatures.add(signature);
      }
    }
    for(const [kind,count] of Object.entries(expected))check(nodes.filter(n=>n.kind===kind).length===count,'Cuota incorrecta de '+kind);
  }
  return true;
}
export async function classCatalog(){
  const d=classCatalogDefinition();
  // La identidad semántica separa la edición de ensayo de cambios de intención
  // o compatibilidad, sin modificar la huella ni el esquema 3 del núcleo.
  const semantic=effect=>effect?.type==='choice'?{...effect,options:effect.options.map(({id,effect})=>({id,effect}))}:effect;
  const rules=d.nodes.map(n=>[n.id,semantic(d.metadata[n.id].effect)]).sort(([a],[b])=>a<b?-1:a>b?1:0);
  const digest=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(JSON.stringify(rules)));
  const semanticHash=Array.from(new Uint8Array(digest),v=>v.toString(16).padStart(2,'0')).join('');
  const atlas=await createAtlas({id:d.id+'/'+semanticHash,nodes:d.nodes,edges:d.edges});
  return freeze({atlas,metadata:d.metadata,regions:d.regions,semanticHash});
}
