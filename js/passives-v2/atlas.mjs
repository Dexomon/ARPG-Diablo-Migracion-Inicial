import {receipts} from './progression.mjs';
import {cheapestRoute} from './graph.mjs';

export const classes = Object.freeze(['guerrero','cazador','arcanista','paladin','asesino','nigromante','monje']);
const kinds = ['menor','notable','especialización','engarce','maestría','clave','raíz'];
const text = s => typeof s==='string' && s.length>0;
const natural = n => Number.isSafeInteger(n) && n>=0;
function check(ok,message){if(!ok)throw new RangeError(message);}
function ordered(ids){
  check(Array.isArray(ids) && Array.from(ids).every(text) && new Set(ids).size===ids.length,'IDs inválidos o repetidos');
  return Object.freeze([...ids].sort());
}
function pairs(value){
  check(Array.isArray(value) && Array.from(value).every(p=>Array.isArray(p)&&p.length===2&&text(p[0])&&text(p[1])),'Selección inválida');
  ordered(value.map(([id])=>id));
  return Object.freeze(value.map(p=>Object.freeze([...p])).sort(([a],[b])=>a<b?-1:1));
}

export async function createAtlas({id,nodes,edges}) {
  check(text(id),'Atlas sin versión');
  const catalog=new Map(), neighbors=new Map(), roots=new Map();
  for(const entry of nodes){
    const {id:key,region,cost,root,label,kind,discipline}=entry;
    check(text(key)&&!catalog.has(key)&&text(label)&&text(discipline)&&kinds.includes(kind),'Nodo inválido');
    check(Number.isInteger(region)&&region>=1&&region<=28,'Región inválida');
    check(natural(cost)&&(root===undefined?cost>0&&kind!=='raíz':cost===0&&kind==='raíz'),'Coste inválido');
    if(root!==undefined){
      check(classes.includes(root)&&!roots.has(root),'Raíz inválida');
      roots.set(root,key);
    }
    const options=ordered(entry.options??[]), requirements=ordered(entry.requirements??[]);
    check(kind==='maestría'?options.length>=2:options.length===0,'Opciones inválidas');
    check(requirements.length === (kind==='maestría' ? 2 : 0),'Cantidad de requisitos inválida');
    catalog.set(key,Object.freeze({id:key,region,cost,root,kind,label,discipline,options,requirements}));
    neighbors.set(key,new Set());
  }
  check(roots.size===classes.length,'Faltan raíces');
  for(const node of catalog.values())for(const key of node.requirements)
    check(catalog.get(key)?.kind==='notable' && catalog.get(key).region===node.region,'Requisito inválido');
  for(const edge of edges){
    check(Array.isArray(edge)&&edge.length===2,'Arista inválida');
    const [a,b]=edge;
    check(a!==b&&neighbors.has(a)&&neighbors.has(b)&&!neighbors.get(a).has(b),'Arista inválida');
    neighbors.get(a).add(b);neighbors.get(b).add(a);
  }
  for(const [key,values] of neighbors)neighbors.set(key,[...values].sort());
  function reachable(start,allowed){
    const seen=new Set([start]), queue=[start];
    for(let i=0;i<queue.length;i++)for(const next of neighbors.get(queue[i])){
      if(!seen.has(next)&&allowed(next)){seen.add(next);queue.push(next);}
    }
    return seen.size;
  }
  for(const root of roots.values())check(reachable(root,k=>!catalog.get(k).root)===nodes.length-roots.size+1,'Región inaccesible');
  // Excluye presentación de la identidad de reglas; incluye costes, opciones y conexiones.
  const rules=[...catalog.keys()].sort().map(k=>{
    const n=catalog.get(k);
    return [k,n.region,n.cost,n.root??null,n.kind,n.options,n.requirements,neighbors.get(k)];
  });
  const digest=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(JSON.stringify(rules)));
  const hash=Array.from(new Uint8Array(digest),b=>b.toString(16).padStart(2,'0')).join('');

  function normalize(s,authority){
    check(s?.version===3&&s.atlas===id&&s.hash===hash&&roots.has(s.cls)&&natural(s.revision),'Perfil incompatible');
    check(text(authority?.characterId) && authority.characterId.trim().length>0 &&
      s.characterId===authority.characterId && s.cls===authority.cls,'Personaje o clase sin autorización');
    const earned=receipts(s.earned), available=new Set(receipts(authority.earned));
    check(earned.every(key=>available.has(key)),'Recibo sin respaldo');
    const allocated=ordered(s.allocated), selected=new Set(allocated);
    let spent=0,keys=0;
    for(const key of selected){
      const n=catalog.get(key);
      check(n&&!n.root,'Nodo no asignable');
      spent+=n.cost;
      if(n.kind==='clave')keys++;
    }
    check(keys<=3&&spent<=earned.length,'Presupuesto excedido');
    check(reachable(roots.get(s.cls),k=>selected.has(k))===selected.size+1,'Asignación desconectada');
    const masteries=pairs(s.masteries), jewels=pairs(s.jewels), plan=ordered(s.plan);
    for(const [key,choice] of masteries){
      const node=catalog.get(key);
      check(selected.has(key)&&node.options.includes(choice)&&node.requirements.every(k=>selected.has(k)),'Maestría no elegible');
    }
    const owned=new Set(ordered(authority.jewels??[]));
    ordered(jewels.map(([,jewel])=>jewel));
    for(const [key,jewel] of jewels)check(selected.has(key)&&catalog.get(key).kind==='engarce'&&owned.has(jewel),'Joya incompatible');
    check(plan.every(key=>catalog.has(key)&&!catalog.get(key).root),'Plan inválido');
    return Object.freeze({version:3,atlas:id,hash,characterId:s.characterId,cls:s.cls,revision:s.revision,allocated,earned,masteries,jewels,plan});
  }
  function change(state,authority,patch){
    normalize(state,authority);
    return normalize({...state,...patch,revision:state.revision+1},authority);
  }
  function replaceChoice(list,key,value){
    const next=list.filter(([id])=>id!==key);
    if(value!==null)next.push([key,value]);
    return next;
  }
  const sortedNodes = Object.freeze([...catalog.keys()].sort().map(key=>catalog.get(key)));
  const connections = sortedNodes.flatMap(node=>neighbors.get(node.id)
    .filter(next=>node.id<next).map(next=>Object.freeze([node.id,next])));
  const regions = [...Map.groupBy(sortedNodes,node=>node.region)].sort(([a],[b])=>a-b)
    .map(([region,group])=>Object.freeze({id:region,nodeIds:Object.freeze(group.map(node=>node.id))}));
  return Object.freeze({
    nodes:sortedNodes, edges:Object.freeze(connections), regions:Object.freeze(regions),
    roots:Object.freeze(Object.fromEntries(classes.map(cls=>[cls,roots.get(cls)]))),
    empty(cls,authority){return normalize({version:3,atlas:id,hash,characterId:authority?.characterId,cls,revision:0,allocated:[],
      earned:authority.earned,masteries:[],jewels:[],plan:[]},authority);},
    syncPoints(s,a){return change(s,a,{earned:a.earned});},
    balance(s,a){
      normalize(s,a);
      const spent=s.allocated.reduce((sum,key)=>sum+catalog.get(key).cost,0);
      return {spent,remaining:s.earned.length-spent};
    },
    quote(s,target,a){
      const balance=this.balance(s,a);
      check(catalog.has(target)&&!catalog.get(target).root,'Destino inválido');
      const keys=s.allocated.filter(key=>catalog.get(key).kind==='clave').length;
      const route=cheapestRoute(roots.get(s.cls),target,new Set(s.allocated),catalog,neighbors,3-keys);
      return {...route,affordable:route.cost<=balance.remaining};
    },
    allocate(s,key,a){return change(s,a,{allocated:[...s.allocated,key]});},
    refund(s,key,a){
      check(s.allocated.includes(key),'Nodo no asignado');
      return change(s,a,{allocated:s.allocated.filter(k=>k!==key),
        masteries:s.masteries.filter(([k])=>k!==key),jewels:s.jewels.filter(([k])=>k!==key)});
    },
    reset(s,a){return change(s,a,{allocated:[],jewels:[],masteries:[]});},
    plan(s,ids,a){return change(s,a,{plan:ids});},
    mastery(s,key,choice,a){return change(s,a,{masteries:replaceChoice(s.masteries,key,choice)});},
    socket(s,key,jewel,a){return change(s,a,{jewels:replaceChoice(s.jewels,key,jewel)});},
    serialize(s,a){return JSON.stringify(normalize(s,a));},
    deserialize(raw,a,expectedRevision){
      const s=normalize(JSON.parse(raw),a);
      check(expectedRevision===undefined||s.revision===expectedRevision,'Revisión inesperada');
      return s;
    }
  });
}
