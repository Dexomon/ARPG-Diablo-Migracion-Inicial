import {SHAPES} from './geometry.mjs';
import {pose,creaturePose,JOINTS,CREATURE_JOINTS} from './animation.mjs';
import {walkNodes} from './catalog.mjs';

const ALL_JOINTS=new Set([...JOINTS,...CREATURE_JOINTS]);

// Shared immutable geometries and materials; never cloned per character.
export function createModelFactory(T){
  const geo=new Map(),mats=new Map();
  function geometry(id){
    if(!geo.has(id)){
      const shape=SHAPES[id];if(!shape)throw new RangeError('Forma no reconocida: '+id);
      const g=new T.BufferGeometry();
      g.setAttribute('position',new T.Float32BufferAttribute(shape.positions,3));
      g.setAttribute('normal',new T.Float32BufferAttribute(shape.normals,3));
      geo.set(id,g);
    }
    return geo.get(id);
  }
  function material(color){
    if(!mats.has(color))mats.set(color,new T.MeshLambertMaterial({color,flatShading:true}));
    return mats.get(color);
  }
  function create(spec){
    const joints=new Map();
    function build(n){
      const o=n.shape?new T.Mesh(geometry(n.shape),material(spec.materials[n.material])):new T.Group();
      o.name=n.name;o.position.set(...n.pos);o.rotation.set(...(n.rot||[0,0,0]));
      if(n.size)o.scale.set(...n.size);else if(n.scale)o.scale.set(...n.scale);
      if(ALL_JOINTS.has(n.name))joints.set(n.name,o);
      for(const c of n.children)o.add(build(c));
      return o;
    }
    const root=build(spec.root);
    root.userData.modelV2={id:spec.id,weapon:spec.weapon,rig:spec.rig||null,joints};
    return root;
  }
  return {create,counts:()=>({geometries:geo.size,materials:mats.size}),
    dispose(){for(const g of geo.values())g.dispose();for(const m of mats.values())m.dispose();geo.clear();mats.clear();}};
}
export function applyPose(model,clip,time){
  const r=model?.userData?.modelV2;if(!r)return;
  const p=r.rig?creaturePose(r.rig,clip,time):pose(clip,time,r.weapon);
  for(const [name,rot] of Object.entries(p)){
    r.joints.get(name)?.rotation.set(...rot);
  }
}
export function modelStats(spec){
  let meshes=0,triangles=0,nodes=0;const colors=new Set();
  walkNodes(spec.root,n=>{nodes++;if(n.shape){meshes++;triangles+=SHAPES[n.shape].triangles;colors.add(spec.materials[n.material]);}});
  return {meshes,triangles,nodes,materials:colors.size};
}
