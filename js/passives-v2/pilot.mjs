import {classes, createAtlas} from './atlas.mjs';

// IDs de catálogo estables; cada entrada describe una posición del piloto.
export function pilotDefinition() {
  const nodes = [], edges = [];
  for (let region = 1; region <= 28; region++) {
    const key = slot => 'r'+region+'-n'+slot;
    const count = region <= 8 ? 5 : 4;
    for (let slot = 1; slot <= count; slot++) {
      nodes.push({id:key(slot),region,cost:1});
      if (slot > 1) edges.push([key(slot-1),key(slot)]);
    }
    edges.push([key(1),'r'+(region%28+1)+'-n1']);
    if ((region-1)%4 === 0) {
      const root = classes[(region-1)/4];
      nodes.push({id:'root-'+root,region,cost:0,root});
      edges.push(['root-'+root,key(1)]);
    }
  }
  return {id:'disciplinas-piloto-v1',nodes,edges};
}
export function pilotAtlas() {return createAtlas(pilotDefinition());}
