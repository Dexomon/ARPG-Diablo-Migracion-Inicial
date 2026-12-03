// Original, provisional visual designs. Units: engine units, +X forward, +Y up.
// Rigid articulated parts, not skinned meshes. No gameplay attributes.
const part=(name,shape,material,pos,size,rot=[0,0,0])=>({name,shape,material,pos,size,rot,children:[]});
const group=(name,pos=[0,0,0],children=[],rot=[0,0,0])=>({name,pos,rot,children});
const plate=(n,m,p,s,r)=>part(n,'plate',m,p,s,r);
const taper=(n,m,p,s,r)=>part(n,'taper',m,p,s,r);
const gem=(n,m,p,s,r)=>part(n,'gem',m,p,s,r);
const rod=(n,m,p,s,r)=>part(n,'rod',m,p,s,r);
const box=(n,m,p,s,r)=>part(n,'box',m,p,s,r);
const rib=(n,m,p,s,r)=>part(n,'rib',m,p,s,r);
const materials={
  steel:'#87939d',edge:'#d7dedc',gunmetal:'#39454c',iron:'#515c60',brass:'#ad8951',
  leather:'#5b4030',dark:'#252c32',wood:'#79573b',linen:'#d8cdb6',skin:'#bd9278',
  ivory:'#ccc4ad',ink:'#202a2e',eye:'#282b2c',crystal:'#80ccca',cord:'#c7bda4',
  bronze:'#957257',pale:'#ceb6a0'
};
export const CLASS_MODELS=Object.freeze({
  guerrero:{label:'Guerrero',color:'#874739',trim:'#a6abb1',shape:'heavy',weapon:'mandoble',weapons:['mandoble','martillo','hacha'],off:['escudo','daga2'],width:1.14,height:1.03},
  cazador:{label:'Cazador',color:'#4f6c57',trim:'#ad8951',shape:'hood',weapon:'arco',weapons:['arco','daga'],off:['carcaj','daga2'],width:.91,height:1},
  arcanista:{label:'Arcanista',color:'#4c587f',trim:'#a9b7c9',shape:'mantle',weapon:'baculo',weapons:['baculo','guadana','varita'],off:['orbe'],width:.91,height:1.02},
  paladin:{label:'Paladín',color:'#bab4a3',trim:'#b8985c',shape:'knight',weapon:'maza',weapons:['maza','hacha'],off:['escudo'],width:1.06,height:1.04},
  asesino:{label:'Asesino',color:'#3d5360',trim:'#70948e',shape:'mask',weapon:'garras',weapons:['daga','garras'],off:['daga2'],width:.88,height:.96},
  nigromante:{label:'Nigromante',color:'#574c63',trim:'#c4b9a1',shape:'bones',weapon:'guadana',weapons:['baculo','guadana','varita'],off:['orbe'],width:.94,height:1.03},
  monje:{label:'Monje',color:'#a77c4e',trim:'#739b9c',shape:'wrap',weapon:'nudillos',weapons:['nudillos'],off:[],width:.94,height:.98}
});
export const WEAPON_LABELS=Object.freeze({mandoble:'Mandoble',martillo:'Martillo',hacha:'Hacha',maza:'Maza',daga:'Daga',garras:'Garras',nudillos:'Nudillos',arco:'Arco',baculo:'Báculo',guadana:'Guadaña',varita:'Varita'});
export const ACCESSORY_LABELS=Object.freeze({escudo:'Escudo',carcaj:'Carcaj',orbe:'Orbe',daga2:'Daga secundaria'});
export const TWO_HANDED=Object.freeze(['martillo']);
const skinColors=[null,'#994b46','#465878','#536e5d','#b39655'];
export const classId=id=>id==='paladín'?'paladin':id;
function segment(name,material,a,b,r=.6){
  const [x,y,z]=a,[u,v,w]=b;
  // Bow and scythe are drawn in the XY plane.
  if(z!==w)throw new Error('segment outside XY');
  const dx=u-x,dy=v-y;
  return rod(name,material,[(x+u)/2,(y+v)/2,z],[r,Math.hypot(dx,dy),r], [0,0,-Math.atan2(dx,dy)]);
}
function haft(len=20){return [rod('asta','wood',[0,len*.38,0],[1.35,len,1.35]),rod('empuñadura','leather',[0,-1.5,0],[1.7,4.4,1.7]),plate('remate','brass',[0,-4,0],[1.7,.9,1.7])];}
function sword(length,width){
  return [plate('hoja','steel',[0,length*.48,0],[1.15,length,width]),
    rib('nervadura','edge',[.58,length*.46,0],[.22,length*.82,width*.30]),
    taper('punta','edge',[0,length*.98+1.42,0],[1.15,3,width], [0,0,0]),
    plate('guarda','brass',[0,.1,0],[1.8,1.6,width+3]),rod('puño','leather',[0,-2.1,0],[1.35,3.8,1.35]),gem('pomo','gunmetal',[0,-4.5,0],[1.7,1.7,1.7])];
}
const weaponParts={
 mandoble:()=>sword(18,3.2),daga:()=>sword(8,2),
 martillo:()=>[...haft(19),plate('cabeza','gunmetal',[0,17,0],[8,5.3,5.5]),plate('cara anterior','steel',[4,17,0],[1.7,5.9,6]),plate('cara posterior','steel',[-4,17,0],[1.7,5.9,6]),gem('incrustación','brass',[0,17,3],[2,2,1])],
 hacha:()=>[...haft(19),plate('cuña','steel',[3.4,17,0],[7.5,8,1.7],[0,0,-.15]),rib('filo','edge',[7.1,17,0],[.8,7.2,1.9]),plate('contrapeso','gunmetal',[-2,17,0],[3.5,3,2])],
 maza:()=>[...haft(13),gem('cabeza','gunmetal',[0,12.5,0],[6,7,6]),...[-1,1].flatMap(s=>[plate('aleta X '+s,'steel',[s*2.5,12.5,0],[1.2,5.5,2]),plate('aleta Z '+s,'steel',[0,12.5,s*2.5],[2,5.5,1.2])]),gem('corona','brass',[0,16,0],[2,2,2])],
 garras:()=>[plate('guante','gunmetal',[0,0,0],[3.2,4,4.7]),...[-1.5,0,1.5].flatMap((z,i)=>[plate('garra '+i,'steel',[1.6,3,z],[.85,5,0.8],[0,0,-.35]),taper('punta '+i,'edge',[2.75,5.7,z],[.65,2,.75],[0,0,-.35])])],
 nudillos:()=>[plate('guardamano','leather',[0,0,0],[3.2,3.6,4.2]),...[-1.4,0,1.4].map((z,i)=>plate('placa '+i,'brass',[1.7,.4,z],[1.25,2,1.1]))],
 arco:()=>{
   const points=[[-1,-11,0],[2,-8,0],[3,-3,0],[2,0,0],[3,3,0],[2,8,0],[-1,11,0]];
   return [...points.slice(1).map((p,i)=>segment('lámina '+i,i===2||i===3?'leather':'wood',points[i],p,1.35)),
     segment('cuerda','cord',points[0],points.at(-1),.22),
     gem('puntera superior','brass',points.at(-1),[1.8,2,1.8]),gem('puntera inferior','brass',points[0],[1.8,2,1.8])];},
 baculo:()=>[...haft(25),rod('anillo','brass',[0,22.4,0],[2.8,1.8,2.8]),...[-1,1].map(s=>plate('ala '+s,'gunmetal',[s*1.9,25.3,0],[1.2,5.7,2],[0,0,s*.30])),gem('foco','crystal',[0,26,0],[3.8,5.4,3.8])],
 guadana:()=>[...haft(25),plate('arco interior','gunmetal',[2.6,23.5,0],[6,2,1.6],[0,0,-.12]),plate('hoja exterior','steel',[6.4,22.4,0],[5.8,2.1,1.4],[0,0,-.4]),taper('punta','edge',[9.1,20.4,0],[1.5,3.8,1.5],[0,0,2.1]),gem('sello','brass',[0,24,0],[1.8,2.3,2])],
 varita:()=>[...haft(9),taper('anillo','brass',[0,8.2,0],[2.2,3,2.2]),gem('foco','crystal',[0,10.4,0],[2.4,3.5,2.4])]
};
const accessoryParts={
 escudo:()=>[plate('cuerpo','gunmetal',[0,1,0],[2,11,8]),plate('borde','brass',[.65,1,0],[1.2,11.7,8.4]),plate('panel','dark',[1.4,1,0],[.8,9.4,6.8]),gem('sello','brass',[2,1,0],[1.4,3.4,3.4])],
 carcaj:()=>[rod('funda','leather',[0,0,0],[3,10,3]),rod('boca','brass',[0,5,0],[3.2,1,3.2]),...[-.8,0,.8].flatMap((z,i)=>[rod('flecha '+i,'wood',[0,4,z],[.3,13,.3]),plate('pluma '+i,'linen',[0,10,z],[.2,2.2,.9])])],
 orbe:()=>[gem('foco','crystal',[0,0,0],[4,4.5,4]),...[-1,1].map(s=>plate('aro '+s,'brass',[s*1.8,0,0],[.7,3.8,2]))],
 daga2:()=>sword(8,2)
};
export function weaponModel(id){
  if(!Object.hasOwn(weaponParts,id))throw new RangeError('Arma desconocida: '+id);
  return {id,label:WEAPON_LABELS[id],kind:'weapon',materials:{...materials},root:group('weapon-'+id,[0,0,0],weaponParts[id]())};
}
export function accessoryModel(id){
  if(!Object.hasOwn(accessoryParts,id))throw new RangeError('Accesorio desconocido: '+id);
  return {id,label:ACCESSORY_LABELS[id],kind:'accessory',materials:{...materials},root:group('accessory-'+id,[0,0,0],accessoryParts[id]())};
}

export function characterModel(id,{weapon,off=null,skin=0,appearance=null}={}){
  id=classId(id);
  if(!Object.hasOwn(CLASS_MODELS,id))throw new RangeError('Clase desconocida: '+id);
  const c=CLASS_MODELS[id],shape=c.shape;
  weapon=weapon===undefined?c.weapon:weapon;
  if(weapon!==null&&!c.weapons.includes(weapon))throw new RangeError('Arma incompatible');
  if(off!==null&&(!c.off.includes(off)||TWO_HANDED.includes(weapon)))throw new RangeError('Accesorio incompatible');
  const heavy=['heavy','knight'].includes(shape),robe=['mantle','bones'].includes(shape),hood=['hood','mask','bones'].includes(shape);
  const color=(value,fallback)=>typeof value==='string'&&/^#[0-9a-f]{6}$/i.test(value)?value.toLowerCase():fallback;
  const palette={...materials,skin:color(appearance?.skin,materials.skin),hair:color(appearance?.hair,materials.dark),
    cloth:skinColors[skin]||color(appearance?.cloth,c.color),trim:c.trim,
    armor:heavy?'#69767b':shape==='bones'?'#a69a87':shape==='mask'?'#384951':'#665c4e'};
  const torso=[taper('chaqueta','cloth',[0,4.3,0],[7.2,10,8.9]),
    plate('coraza','armor',[2.2,4.5,0],[4.4,8.2,heavy?9.2:7.3]),
    plate('borde','trim',[3.8,7.5,0],[1,1.2,7.7]),
    plate('faja','leather',[0,-.6,0],[7.6,2.2,8.7]),
    gem('hebilla','trim',[4.1,-.5,0],[1.5,2.2,2.3]),
    ...[-1,1].map(s=>plate('faldón '+s,'cloth',[.4,-2.1,s*3],[4.6,3.5,3.7],[s*.16,0,0]))];
  if(heavy)torso.push(...[-1,1].flatMap(s=>[plate('placa pecho '+s,'steel',[3.6,4.5,s*2],[1.1,5.7,3.5],[s*.12,0,0]),rib('remache '+s,'brass',[4.3,7,s*3],[.9,1.1,1.1])]));
  if(robe||shape==='hood')torso.push(plate('capa','cloth',[-3.5,1,0],[1.3,14,8.6],[0,0,-.10]),...[-1,1].map(s=>plate('borde capa '+s,'trim',[-4.1,1,s*3.9],[.5,13,.75],[0,0,-.10])));
  if(robe)torso.push(...[-1,1].map(s=>plate('panel túnica '+s,'cloth',[.1,-4.8,s*3.8],[6,7,1.65],[s*.12,0,0])));
  if(shape==='bones')for(let i=0;i<3;i++)torso.push(plate('ribete óseo '+i,'ivory',[4,3+i*1.5,0],[.8,.62,6-i*.65]));
  if(shape==='wrap')torso.push(plate('banda cruzada','trim',[4,4,0],[.8,8,2.1],[.58,0,0]));
  if(shape==='mask')torso.push(plate('bandolera','trim',[3.9,4,0],[.7,9,1.2],[-.55,0,0]));
  if(shape==='knight')torso.push(plate('tabardo','cloth',[4.1,-2,0],[.75,8.5,4]),gem('emblema','trim',[4.7,4.8,0],[.7,2,2]));
  const head=[plate('cuello','skin',[0,-.8,0],[2.7,2.1,3.3]),plate('rostro','skin',[.4,2.1,0],[5,5.7,5.2]),
    ...[-1,1].map(s=>plate('ojo '+s,'eye',[3,2.7,s*1.13],[.25,.45,.68]))];
  if(heavy)head.push(plate('yelmo','steel',[-.6,3,0],[5.9,5.4,6.3]),plate('visor','gunmetal',[2.75,2.8,0],[.8,2.2,5.3]),plate('cresta','trim',[-.4,6,0],[4.2,1.4,.8]));
  else if(hood)head.push(taper('capucha','cloth',[-.55,3.9,0],[6.7,6.9,6.6]),plate('máscara','dark',[3.1,1.35,0],[.45,2.9,4.9]),...[-1,1].map(s=>plate('ribete capucha '+s,'trim',[2.6,3.05,s*2.5],[.7,4.6,.75])));
  else if(shape==='mantle')head.push(gem('tocado','trim',[-.2,6.1,0],[4.8,3.1,4.8]),plate('diadema','armor',[2.9,4.4,0],[.65,1,5.3]));
  else head.push(plate('cabello','hair',[-.65,4.7,0],[5.7,2.3,5.7]),plate('cinta','trim',[2.8,4.25,0],[.55,1.1,5.6]));
  function arm(s){
    const side=s>0?'R':'L';
    const armArt=[plate('brazo','cloth',[0,-2.6,0],[2.9,5.6,3.35]),
      plate('hombro','armor',[0,.3,s*.4],[4.8,3.6,heavy?5.9:4.2],[s*.15,0,0]),
      plate('ribete hombro','trim',[.3,1.6,s*.6],[4.5,.85,heavy?5.5:3.9])];
    if(shape==='mask'&&s===1)armArt.push(plate('protector asimétrico','trim',[.3,-1.6,s*.9],[3.5,3.8,3.5]));
    const hand=group('hand'+side,[0,-4.5,0],[plate('mano','skin',[.1,-.75,0],[2.2,2.3,2.45])]);
    if(weapon&&((weapon==='arco'&&s<0)||(weapon!=='arco'&&s>0)||weapon==='nudillos'||weapon==='garras')){
      const w=weaponModel(weapon).root;w.pos=[1.5,-.3,0];w.rot=[0,0,weapon==='arco'?0:-.62];hand.children.push(w);
    }
    if(s<0&&off&&off!=='carcaj'){const a=accessoryModel(off).root;a.pos=[2.8,-.1,-.5];hand.children.push(a);}
    armArt.push(group('forearm'+side,[0,-5.3,0],[plate('brazal','armor',[0,-2.3,0],[3.1,4.5,3.2]),plate('banda','trim',[.1,-3.9,0],[3.2,.9,3.3]),hand]));
    return group('arm'+side,[0,7.5,s*5.3*c.width],armArt);
  }
  function leg(s){
    const side=s>0?'R':'L';
    return group('leg'+side,[0,11,s*2.5],[plate('muslo','dark',[0,-2.8,0],[3.6,5.6,3.65]),
      group('shin'+side,[0,-5.5,0],[plate('greba','armor',[0,-2.1,0],[3.15,4.4,3.25]),plate('borde','trim',[.9,-.4,0],[1.8,1,3.3]),
        group('foot'+side,[0,-4.4,0],[plate('bota','dark',[.83,-.2,0],[4.3,1.9,3.4]),plate('puntera','armor',[2.25,-.25,0],[1.65,1.6,3.1])])])]);
  }
  const body=group('torso',[0,11.5,0],[...torso,group('head',[0,11.1,0],head),arm(1),arm(-1)]);
  if(off==='carcaj'){const a=accessoryModel(off).root;a.pos=[-4.6,5,2.5];a.rot=[.25,0,.22];body.children.push(a);}
  const root=group('rig-'+id,[0,0,0],[leg(1),leg(-1),body]);
  root.scale=[1,c.height,c.width];
  return {id,label:c.label,kind:'character',materials:palette,root,weapon,off};
}

export function walkNodes(root,fn){fn(root);for(const n of root.children)walkNodes(n,fn);}
