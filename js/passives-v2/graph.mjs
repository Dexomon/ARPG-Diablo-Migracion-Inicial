// Dijkstra con presupuesto de claves. El catálogo ordena las adyacencias por ID.
export function cheapestRoute(start, target, selected, nodes, adjacent, keySlots) {
  const queue=[{id:start,cost:0,keys:0,prior:null}], best=new Map();
  while(queue.length){
    queue.sort((a,b)=>b.cost-a.cost || b.keys-a.keys || (a.id<b.id?1:a.id>b.id?-1:0));
    const step=queue.pop();
    const signature=JSON.stringify([step.id,step.keys]);
    if(best.has(signature))continue;
    best.set(signature,step.cost);
    if(step.id===target){
      const path=[];
      for(let cursor=step;cursor.prior;cursor=cursor.prior)
        if(!selected.has(cursor.id))path.push(cursor.id);
      return {path:path.reverse(),cost:step.cost};
    }
    for(const id of adjacent.get(step.id)){
      const node=nodes.get(id);
      if(node.root)continue;
      const buy=!selected.has(id);
      const keys=step.keys+Number(buy && node.kind==='clave');
      const cost=step.cost+(buy?node.cost:0);
      if(keys<=keySlots && Number.isSafeInteger(cost) && !best.has(JSON.stringify([id,keys])))
        queue.push({id,keys,cost,prior:step});
    }
  }
  throw new RangeError('Sin ruta elegible');
}
