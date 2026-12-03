import {classes,createAtlas} from '../js/passives-v2/atlas.mjs';
import {limits,receipts} from '../js/passives-v2/progression.mjs';
import {describeEffect} from '../js/passives-v2/catalog.mjs';

export function stressAtlas(){
  const nodes=[],edges=[];
  for(let i=0;i<1680;i++){
    const id='s'+i,region=1+Math.floor(i/60);
    nodes.push({id,region,cost:1,kind:i%60===59?'clave':'menor',label:'Muestra '+(i+1),discipline:'Sector '+region});
    edges.push([id,'s'+((i+1)%1680)],[id,'s'+((i+11)%1680)]);
    if(i<1451) edges.push([id,'s'+((i+60)%1680)]);
  }
  classes.forEach((root,i)=>{
    nodes.push({id:root,root,region:1+i*4,cost:0,kind:'raíz',label:root,discipline:'Sector '+(1+i*4)});
    edges.push([root,'s'+(i*240)]);
  });
  return createAtlas({id:'ensayo-pas02',nodes,edges});
}

export function grant(authority,type){
  if(!Object.hasOwn(limits,type))throw Error('Fuente desconocida');
  const received=new Set(authority.earned);
  for(let n=1;n<=limits[type];n++){
    const id=type+'/'+n;
    if(!received.has(id))return {...authority,earned:receipts([...received,id])};
  }
  throw Error('Fuente agotada');
}
export function indexAtlas(atlas,metadata={},regions=[]){
  const nodes=new Map(atlas.nodes.map(n=>[n.id,n]));
  const adjacent=new Map(atlas.nodes.map(n=>[n.id,[]]));
  for(const [a,b] of atlas.edges){adjacent.get(a).push(b);adjacent.get(b).push(a);}
  const owners=new Map(Object.entries(atlas.roots).map(([cls,id])=>[nodes.get(id).region,cls]));
  for(const r of regions)owners.set(r.id,r.owner);
  return {nodes,adjacent,owners,metadata};
}
export function statuses(atlas,index,state,authority){
  const active=new Set([atlas.roots[state.cls],...state.allocated]);
  const available=new Set();
  for(const from of active)for(const id of index.adjacent.get(from)){
    if(active.has(id)||available.has(id)||index.nodes.get(id).root)continue;
    try{atlas.allocate(state,id,authority);available.add(id);}catch(error){if(!(error instanceof RangeError))throw error;}
  }
  return {active,available,planned:new Set(state.plan)};
}
export function status(id,s){
  if(s.active.has(id))return 'asignado';
  if(s.available.has(id))return 'disponible';
  return 'bloqueado';
}
const fold=s=>s.normalize('NFD').replace(/\p{M}/gu,'').toLowerCase();
export function matches(n,f,index,s){
  return (!f.region||n.region===Number(f.region))&&(!f.kind||n.kind===f.kind)&&
    (!f.owner||(index.owners.get(n.region)??'compartida')===f.owner)&&
    (!f.state||(f.state==='planificado'?s.planned.has(n.id):status(n.id,s)===f.state))&&
    (!f.q||fold(n.label+' '+n.discipline+' '+n.id+' '+(index.metadata[n.id]?.branch??'')+' '+(index.metadata[n.id]?.effect?describeEffect(index.metadata[n.id].effect):'')).includes(fold(f.q.trim())));
}
export function edgeState(a,b,s,routeEdges,key=edgeKey(a,b)){
  if(routeEdges.has(key))return 'ruta';
  if(s.active.has(a)&&s.active.has(b))return 'asignado';
  if((s.planned.has(a)&& (s.active.has(b)||s.planned.has(b)))||
     (s.planned.has(b)&&s.active.has(a)))return 'planificado';
  if((s.active.has(a)&&s.available.has(b))||(s.active.has(b)&&s.available.has(a)))return 'disponible';
  return 'bloqueado';
}
export function edgeKey(a,b){return JSON.stringify(a<b?[a,b]:[b,a]);}
export function pathEdges(path,index,active){
  const result=new Set();
  if(path.length){
    const first=index.adjacent.get(path[0]).find(id=>active.has(id));
    if(first)result.add(edgeKey(first,path[0]));
    for(let i=1;i<path.length;i++)result.add(edgeKey(path[i-1],path[i]));
  }
  return result;
}
