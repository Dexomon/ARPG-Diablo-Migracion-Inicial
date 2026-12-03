// Orden total reproducible: coste, claves consumidas, ID.
function before(a,b) {
  if (a.cost !== b.cost) return a.cost < b.cost;
  if (a.keys !== b.keys) return a.keys < b.keys;
  return a.id < b.id;
}

class Frontier {
  items = [];
  push(step) {
    const items = this.items;
    let i = items.length;
    items.push(step);
    while (i > 0) {
      const parent = Math.floor((i-1)/2);
      if (!before(step,items[parent])) break;
      items[i] = items[parent];
      i = parent;
    }
    items[i] = step;
  }
  pop() {
    const items = this.items, first = items[0], last = items.pop();
    if (items.length) {
      let i = 0;
      while (2*i+1 < items.length) {
        let child = 2*i+1;
        if (child+1 < items.length && before(items[child+1],items[child])) child++;
        if (!before(items[child],last)) break;
        items[i] = items[child];
        i = child;
      }
      items[i] = last;
    }
    return first;
  }
}

export function cheapestRoute(start, target, selected, nodes, adjacent, keySlots) {
  const queue = new Frontier();
  const best = Array.from({length:keySlots+1},()=>new Map());
  best[0].set(start,0);
  queue.push({id:start,cost:0,keys:0,prior:null});
  while (queue.items.length) {
    const step = queue.pop();
    if (best[step.keys].get(step.id) !== step.cost) continue;
    if (step.id === target) {
      const path = [];
      for (let cursor=step; cursor.prior; cursor=cursor.prior)
        if (!selected.has(cursor.id)) path.push(cursor.id);
      return {path:path.reverse(),cost:step.cost};
    }
    for (const id of adjacent.get(step.id)) {
      const node = nodes.get(id);
      if (node.root) continue;
      const buy = !selected.has(id);
      const keys = step.keys + Number(buy && node.kind==='clave');
      const cost = step.cost + (buy ? node.cost : 0);
      if (keys>keySlots || !Number.isSafeInteger(cost) || cost >= (best[keys].get(id) ?? Infinity)) continue;
      best[keys].set(id,cost);
      queue.push({id,keys,cost,prior:step});
    }
  }
  throw new RangeError('Sin ruta elegible');
}
