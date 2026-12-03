// A detached graph and allocation ledger. Callers supply the earned point budget.
export const classes = Object.freeze(['guerrero','cazador','arcanista','paladin','asesino','nigromante','monje']);

function requireRule(ok, message) {
  if (!ok) throw new RangeError(message);
}

function natural(n) {
  return Number.isSafeInteger(n) && n >= 0;
}

export function createAtlas({id, nodes, edges}) {
  requireRule(typeof id === 'string' && id.length, 'Atlas sin versión');
  const catalog = new Map(), neighbors = new Map(), roots = new Map();
  for (const {id: key, region, cost, root} of nodes) {
    requireRule(typeof key === 'string' && key.length && !catalog.has(key), 'ID inválido o repetido');
    requireRule(Number.isInteger(region) && region >= 1 && region <= 28, 'Región inválida');
    requireRule(natural(cost) && (root === undefined ? cost > 0 : cost === 0), 'Coste inválido');
    if (root !== undefined) {
      requireRule(classes.includes(root) && !roots.has(root), 'Raíz inválida');
      roots.set(root,key);
    }
    catalog.set(key,Object.freeze({id:key,region,cost,root}));
    neighbors.set(key,new Set());
  }
  requireRule(roots.size === classes.length,'Faltan raíces');
  for (const [a,b] of edges) {
    requireRule(a !== b && neighbors.has(a) && neighbors.has(b) && !neighbors.get(a).has(b),'Arista inválida');
    neighbors.get(a).add(b);
    neighbors.get(b).add(a);
  }
  function reachable(start, allowed) {
    const visited = new Set([start]), queue = [start];
    for (let i=0; i<queue.length; i++) {
      for (const next of neighbors.get(queue[i])) {
        if (allowed(next) && !visited.has(next)) {
          visited.add(next);
          queue.push(next);
        }
      }
    }
    return visited;
  }
  const assignable = catalog.size - roots.size;
  for (const start of roots.values()) {
    requireRule(reachable(start,key => !catalog.get(key).root).size === assignable + 1,'Región inaccesible');
  }

  function validate(state, budget) {
    requireRule(natural(budget),'Presupuesto inválido');
    requireRule(state?.atlas === id && state.version === 1 && roots.has(state.cls),'Perfil incompatible');
    requireRule(Array.isArray(state.allocated) && state.allocated.length <= assignable,'Asignación inválida');
    const selected = new Set(state.allocated);
    requireRule(selected.size === state.allocated.length,'Asignación duplicada');
    let spent = 0;
    for (const key of selected) {
      const node = catalog.get(key);
      requireRule(node && !node.root,'Nodo no asignable');
      spent += node.cost;
      requireRule(Number.isSafeInteger(spent) && spent <= budget,'Presupuesto excedido');
    }
    requireRule(reachable(roots.get(state.cls),key => selected.has(key)).size === selected.size + 1,'Asignación desconectada');
    return {spent, remaining:budget-spent};
  }
  function normalized(state, budget) {
    validate(state,budget);
    return Object.freeze({version:1,atlas:id,cls:state.cls,allocated:Object.freeze([...state.allocated].sort())});
  }
  return Object.freeze({
    nodes:Object.freeze([...catalog.values()]),
    adjacent(key) {
      requireRule(neighbors.has(key),'Nodo desconocido');
      return [...neighbors.get(key)];
    },
    empty(cls) { return normalized({version:1,atlas:id,cls,allocated:[]},0); },
    validate,
    allocate(state,key,budget) {
      validate(state,budget);
      return normalized({...state,allocated:[...state.allocated,key]},budget);
    },
    refund(state,key,budget) {
      validate(state,budget);
      requireRule(state.allocated.includes(key),'Nodo no asignado');
      return normalized({...state,allocated:state.allocated.filter(n => n !== key)},budget);
    },
    serialize(state,budget) {return JSON.stringify(normalized(state,budget));},
    deserialize(raw,budget) {return normalized(JSON.parse(raw),budget);}
  });
}
