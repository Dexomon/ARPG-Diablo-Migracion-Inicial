// Original dark gothic medieval 3D assets for ARPG-008C2.
// Units: engine units (1/16 m per unit), +X forward, +Y up, ground at y=0.
// Rigid articulated parts, no gameplay stats or engine mutations.
const part=(name,shape,material,pos,size,rot=[0,0,0])=>({name,shape,material,pos,size,rot,children:[]});
const group=(name,pos=[0,0,0],children=[],rot=[0,0,0])=>({name,pos,rot,children});
const plate=(n,m,p,s,r)=>part(n,'plate',m,p,s,r);
const taper=(n,m,p,s,r)=>part(n,'taper',m,p,s,r);
const gem=(n,m,p,s,r)=>part(n,'gem',m,p,s,r);
const rod=(n,m,p,s,r)=>part(n,'rod',m,p,s,r);
const box=(n,m,p,s,r)=>part(n,'box',m,p,s,r);
const rib=(n,m,p,s,r)=>part(n,'rib',m,p,s,r);

const basePalette={
  bone:'#d8d0be',boneDark:'#9e9583',steel:'#7c8892',iron:'#475056',
  gunmetal:'#2e363c',brass:'#b38a4c',gold:'#cfa355',dark:'#1f2429',
  cloth:'#4d282c',leather:'#563b2a',linen:'#cfc4ae',skin:'#b88d73',wood:'#79573b',
  chitin:'#2b2624',chitinAlt:'#5c4d3c',stone:'#5e676e',basalt:'#2c2829',
  magma:'#f26422',ember:'#f59e28',frost:'#72b7d4',voidCore:'#9a5ce6',
  voidRim:'#52307a',goblin:'#5b7d43',goblinAsh:'#7d755e',eyeRed:'#d9463e',
  eyeAmber:'#e8a838',eyeCyan:'#5eead4',eyeVoid:'#c084fc'
};

export const BOSS_MODELS=Object.freeze({
  'rey-esqueleto':{label:'Rey Esqueleto',gameId:'Rey Esqueleto',bossIndex:0,loreId:'BO-001',biome:'Bosque Maldito',rig:'heavy',scale:1.38},
  'matriarca-arana':{label:'Matriarca Araña',gameId:'Matriarca Araña',bossIndex:1,loreId:'BO-002',biome:'Desierto de Ceniza',rig:'arachnid',scale:1.45},
  'coloso-magma':{label:'Coloso de Magma',gameId:'Coloso de Magma',bossIndex:2,loreId:'BO-003',biome:'Cumbres Heladas',rig:'heavy',scale:1.62},
  'senor-vacio':{label:'Señor del Vacío',gameId:'Señor del Vacío',bossIndex:3,loreId:'BO-004',biome:'Ciudadela Caída',rig:'floating',scale:1.42},
  'dragon-ancestral':{label:'Dragón Ancestral',gameId:'Dragón Ancestral',bossIndex:4,loreId:'BO-005',biome:'Abismo Infernal',rig:'dragon',scale:1.5}
});

export const ENEMY_MODELS=Object.freeze({
  'skeleton-crypt':{label:'Esqueleto de Cripta',family:'skeleton',variant:'crypt',biome:'Bosque Maldito',rig:'biped',scale:.92},
  'skeleton-citadel':{label:'Esqueleto de Ciudadela',family:'skeleton',variant:'citadel',biome:'Ciudadela Caída',rig:'biped',scale:.96},
  'goblin-forest':{label:'Trasgo del Bosque',family:'goblin',variant:'forest',biome:'Bosque Maldito',rig:'biped',scale:.76},
  'goblin-ash':{label:'Trasgo de Ceniza',family:'goblin',variant:'ash',biome:'Desierto de Ceniza',rig:'biped',scale:.78},
  'spider-cave':{label:'Araña de Caverna',family:'spider',variant:'cave',biome:'Bosque Maldito',rig:'arachnid',scale:.75},
  'spider-ash':{label:'Araña de Ceniza',family:'spider',variant:'ash',biome:'Desierto de Ceniza',rig:'arachnid',scale:.82},
  'golem-frost':{label:'Gólem de Escarcha',family:'golem',variant:'frost',biome:'Cumbres Heladas',rig:'heavy',scale:1.28},
  'golem-abyss':{label:'Gólem del Abismo',family:'golem',variant:'abyss',biome:'Abismo Infernal',rig:'heavy',scale:1.32}
});

export const THARUN_MODELS=Object.freeze({
  'tharun-civil':{label:'Tharun Civil (Consejo)',faction:'FAC-017',loreRef:'NPC-020/022',rig:'biped',scale:2.95},
  'tharun-corona':{label:'Tharun Corona de Hierro',faction:'FAC-018',loreRef:'NPC-021',rig:'heavy',scale:3.05}
});

export const CREATURE_MODELS=Object.freeze({...BOSS_MODELS,...ENEMY_MODELS,...THARUN_MODELS});

function bipedLimb(s,legMat,greaveMat,bootMat,trimMat){
  const side=s>0?'R':'L';
  return group('leg'+side,[0,11,s*2.6],[
    plate('muslo',legMat,[0,-2.8,0],[3.4,5.6,3.5]),
    group('shin'+side,[0,-5.5,0],[
      plate('greba',greaveMat,[0,-2.1,0],[3.1,4.5,3.2]),
      plate('rodillera',trimMat,[.9,-.4,0],[1.7,1,3.2]),
      group('foot'+side,[0,-4.4,0],[
        plate('bota',bootMat,[.85,-.2,0],[4.4,1.9,3.4]),
        plate('puntera',greaveMat,[2.3,-.25,0],[1.6,1.5,3])
      ])
    ])
  ]);
}

function bipedArm(s,{armMat,pauldronMat,trimMat,bracerMat,handMat,weaponNodes=[]}){
  const side=s>0?'R':'L';
  const hand=group('hand'+side,[0,-4.5,0],[plate('mano',handMat,[.1,-.75,0],[2.2,2.3,2.4]),...weaponNodes]);
  return group('arm'+side,[0,7.5,s*5.5],[
    plate('brazo',armMat,[0,-2.6,0],[2.8,5.6,3.2]),
    plate('hombro',pauldronMat,[0,.4,s*.4],[5,3.8,5.4],[s*.15,0,0]),
    plate('ribete hombro',trimMat,[.3,1.8,s*.6],[4.6,.9,5]),
    group('forearm'+side,[0,-5.3,0],[
      plate('brazal',bracerMat,[0,-2.3,0],[3,4.5,3.1]),
      hand
    ])
  ]);
}

function buildReyEsqueleto(){
  const sword=[
    plate('hoja','steel',[0,11,0],[1.4,22,3.8]),
    rib('filo','brass',[.75,10.5,0],[.35,19,1.2]),
    taper('punta','steel',[0,23.5,0],[1.4,3.5,3.8]),
    plate('guarda','gold',[0,.2,0],[2.4,1.8,8.5]),
    gem('gema guarda','eyeCyan',[1.3,.2,0],[1.2,1.6,1.6]),
    rod('puño','leather',[0,-2.5,0],[1.4,4.5,1.4]),
    gem('pomo','gold',[0,-5.2,0],[2,2,2])
  ];
  const crownSpikes=[-2,-1,0,1,2].map(i=>taper('púa corona '+i,'gold',[Math.cos(i*.55)*2.4,6.4,Math.sin(i*.55)*2.4],[1,3.2,1]));
  const head=group('head',[0,11.2,0],[
    plate('cuello','boneDark',[0,-.8,0],[2.4,2.2,2.6]),
    plate('cráneo','bone',[.3,2.3,0],[4.8,5.4,4.8]),
    box('mandíbula','boneDark',[1.4,-.3,0],[3.2,1.8,3.6]),
    plate('ojo R','eyeCyan',[2.8,2.6,1.1],[.4,.7,.9]),
    plate('ojo L','eyeCyan',[2.8,2.6,-1.1],[.4,.7,.9]),
    rod('aro corona','gold',[0,4.8,0],[5.6,1.2,5.6]),
    ...crownSpikes
  ]);
  const ribs=[0,1,2,3].map(i=>plate('costilla '+i,'bone',[1.4,1.8+i*1.6,0],[4.4,.85,7.4-i*.4]));
  const torso=group('torso',[0,11.5,0],[
    plate('espina','boneDark',[-.8,4.2,0],[2.4,9.8,2.6]),
    ...ribs,
    plate('peto roto','iron',[2.2,4.8,0],[3.2,7.2,8.4]),
    plate('faja','leather',[0,-.7,0],[7.2,2.1,8.2]),
    gem('hebilla','gold',[3.9,-.6,0],[1.6,2.2,2.4]),
    plate('manto real','cloth',[-3.8,.5,0],[1.4,16,9.8],[0,0,-.12]),
    ...[-1,1].map(s=>plate('borde manto '+s,'gold',[-4.4,.5,s*4.4],[.6,15,.9],[0,0,-.12])),
    head,
    bipedArm(1,{armMat:'boneDark',pauldronMat:'iron',trimMat:'gold',bracerMat:'iron',handMat:'bone',weaponNodes:[group('arma-mandoble',[1.6,-.4,0],sword,[0,0,-.58])]}),
    bipedArm(-1,{armMat:'boneDark',pauldronMat:'iron',trimMat:'gold',bracerMat:'iron',handMat:'bone'})
  ]);
  return group('rig-rey-esqueleto',[0,0,0],[bipedLimb(1,'boneDark','iron','gunmetal','gold'),bipedLimb(-1,'boneDark','iron','gunmetal','gold'),torso]);
}

function buildSpiderRig(id,{bodyMat,bellyMat,legMat,eyeMat,spineMat,heavy}){
  const legs=[];
  const zOffsets=[3.6,1.4,-1.4,-3.6];
  const angles=[.55,.2,-.2,-.55];
  for(let i=0;i<4;i++){
    const n=i+1,z=zOffsets[i],ang=angles[i];
    for(const s of [1,-1]){
      const side=s>0?'R':'L';
      const lScale=heavy?1.25:1;
      legs.push(group(`leg${side}${n}`,[z*.9,6.5,s*4.2*lScale],[
        plate('fémur',bodyMat,[0,1.2,s*4.5*lScale],[1.6*lScale,1.5*lScale,8.5*lScale],[s*-.35,ang*s,0]),
        plate('tibia',legMat,[0,-2.6,s*8.2*lScale],[1.2*lScale,7.5*lScale,1.3*lScale],[s*.22,0,0])
      ]));
    }
  }
  const eyes=[-1.8,-.9,.9,1.8].map((z,i)=>plate('ojo '+i,eyeMat,[4.4,1.6+(i%2)*.7,z],[.5,.7,.7]));
  const head=group('head',[4.5,6.2,0],[
    plate('cabeza',bodyMat,[0,.8,0],[5.5,4.2,5.8]),
    ...eyes,
    group('fangR',[2.6,-.8,1.5],[taper('colmillo R',spineMat,[1.2,-1.2,0],[1.1,3.2,1.1],[0,0,.45])]),
    group('fangL',[2.6,-.8,-1.5],[taper('colmillo L',spineMat,[1.2,-1.2,0],[1.1,3.2,1.1],[0,0,.45])])
  ]);
  const abdomen=group('abdomen',[-4.8,7.2,0],[
    plate('saco',bellyMat,[-4.8,1.5,0],[11.5,8.5,10.5],[0,0,.15]),
    plate('placa dorsal',bodyMat,[-4.2,5.4,0],[8.5,2.2,7.2],[0,0,.1]),
    ...[-1,0,1].map(i=>taper('espina '+i,spineMat,[-3.5-i*2.4,6.8,0],[1.3,2.8,1.3],[0,0,-.2]))
  ]);
  const torso=group('torso',[0,6.5,0],[
    plate('cefalotórax',bodyMat,[0,0,0],[8.5,5.2,8]),
    plate('cresta',spineMat,[.4,2.8,0],[6.2,1.2,4.2])
  ]);
  return group('rig-'+id,[0,0,0],[torso,head,abdomen,...legs]);
}

function buildColosoMagma(){
  const head=group('head',[0,12,0],[
    plate('cuello','basalt',[0,-.6,0],[4.2,2.2,4.2]),
    plate('yelmo roca','basalt',[.3,2.6,0],[6.2,6,6]),
    plate('cresta magma','magma',[-.2,5.8,0],[5.2,1.6,1.6]),
    plate('ojo R','ember',[3.4,2.9,1.5],[.5,.8,1.2]),
    plate('ojo L','ember',[3.4,2.9,-1.5],[.5,.8,1.2])
  ]);
  const arm=(s)=>{
    const side=s>0?'R':'L';
    const fist=s>0
      ?[plate('maza magma','basalt',[.5,-2.5,0],[5.4,5.8,5.4]),gem('grieta puño','magma',[2.8,-2.5,0],[1.4,3.4,3.4])]
      :[plate('escudo losa','basalt',[1.4,-1,0],[3.2,9.5,6.8]),gem('runa losa','ember',[3.1,-1,0],[.9,4.2,2.8])];
    return group('arm'+side,[0,8.2,s*7.4],[
      plate('hombro roca','basalt',[0,.8,s*.5],[6.8,5.6,6.8],[s*.15,0,0]),
      plate('veta hombro','magma',[2.5,1.2,s*1.5],[1.8,3.6,3.2]),
      plate('brazo','stone',[0,-3.2,0],[4.2,6.2,4.2]),
      group('forearm'+side,[0,-6.2,0],[
        plate('antebrazo','basalt',[0,-2.6,0],[4.8,5.8,4.8]),
        group('hand'+side,[0,-5.4,0],fist)
      ])
    ]);
  };
  const leg=(s)=>{
    const side=s>0?'R':'L';
    return group('leg'+side,[0,10.5,s*3.4],[
      plate('muslo','stone',[0,-2.6,0],[4.8,5.6,4.8]),
      group('shin'+side,[0,-5.3,0],[
        plate('greba roca','basalt',[0,-2.2,0],[5,4.8,5]),
        group('foot'+side,[0,-4.5,0],[plate('pie roca','basalt',[.8,-.2,0],[5.8,2.2,4.8])])
      ])
    ]);
  };
  const torso=group('torso',[0,11.2,0],[
    plate('torso roca','basalt',[0,4.8,0],[9.8,11.8,12.2]),
    gem('núcleo magma','magma',[4.8,5.2,0],[2.4,5.4,5.4]),
    plate('collar anclaje','iron',[.2,10.4,0],[8.8,1.8,11.2]),
    ...[-1,1].map(s=>gem('runa anclaje '+s,'ember',[4.4,10.4,s*3.2],[1,1.6,1.6])),
    head,arm(1),arm(-1)
  ]);
  return group('rig-coloso-magma',[0,0,0],[leg(1),leg(-1),torso]);
}

function buildSenorVacio(){
  const head=group('head',[0,11.5,0],[
    taper('capucha','dark',[-.4,3.4,0],[6.4,7.4,6.4]),
    plate('rostro vacío','gunmetal',[2.6,2.1,0],[1.6,4.4,4.2]),
    plate('ojo R','eyeVoid',[3.5,2.5,1.1],[.3,.6,.8]),
    plate('ojo L','eyeVoid',[3.5,2.5,-1.1],[.3,.6,.8]),
    plate('tercer ojo','eyeVoid',[3.5,3.7,0],[.35,.8,.5]),
    ...[-1,1].map(s=>taper('cuerno '+s,'voidRim',[.6,6.8,s*2.4],[1.1,4.6,1.1],[s*.28,0,-.2]))
  ]);
  const haloShards=[0,1,2,3,4,5].map(i=>{
    const a=i*Math.PI/3;
    return gem('esquirla '+i,i%2?'voidCore':'voidRim',[0,Math.cos(a)*8.2,Math.sin(a)*8.2],[1.4,2.6,1.4]);
  });
  const halo=group('halo',[-4.2,6.5,0],haloShards);
  const skirt=group('skirt',[0,-1.5,0],[
    taper('túnica inferior','dark',[0,-4.5,0],[7.2,10.5,8.2],[0,0,Math.PI]),
    ...[-1,0,1].map(i=>plate('jiron '+i,'voidRim',[-1.5,-7.5,i*2.8],[1.6,7,1.8],[0,0,.15]))
  ]);
  const arm=(s)=>{
    const side=s>0?'R':'L';
    return group('arm'+side,[0,7.8,s*5.2],[
      plate('hombro','voidRim',[0,.6,s*.6],[4.6,3.8,4.8],[s*.2,0,0]),
      plate('brazo','dark',[0,-2.8,0],[2.4,5.8,2.4]),
      group('forearm'+side,[0,-5.6,0],[
        plate('brazal','voidRim',[0,-2.4,0],[2.6,4.8,2.6]),
        group('hand'+side,[0,-4.8,0],[
          plate('garra','gunmetal',[.4,-1,0],[2.2,3.2,2.2]),
          ...(s>0?[gem('foco vacío','voidCore',[2.2,-1.5,0],[2.6,4.2,2.6])]:[])
        ])
      ])
    ]);
  };
  const torso=group('torso',[0,15.5,0],[
    taper('tórax','dark',[0,4.5,0],[6.8,10.8,8.4]),
    gem('grieta vacío','voidCore',[3.5,5,0],[1.6,5.2,3.2]),
    plate('collarón','voidRim',[1.2,9.2,0],[6.2,1.6,8.6]),
    head,halo,skirt,arm(1),arm(-1)
  ]);
  return group('rig-senor-vacio',[0,0,0],[torso]);
}

function buildDragonAncestral(){
  const jaw=group('jaw',[2.8,-.6,0],[plate('mandíbula inf','basalt',[2.2,-.3,0],[4.8,1.3,3.2])]);
  const head=group('head',[5.5,4.8,0],[
    plate('cráneo','basalt',[2.2,1.2,0],[6.4,3.4,4.2]),
    plate('hocico','dark',[5.6,.6,0],[3.2,2.2,2.8]),
    plate('ojo R','ember',[4.4,1.9,1.8],[.5,.7,.8]),
    plate('ojo L','ember',[4.4,1.9,-1.8],[.5,.7,.8]),
    ...[-1,1].map(s=>taper('cuerno '+s,'boneDark',[-.8,3.2,s*1.6],[1.2,5.5,1.2],[s*.22,0,-.7])),
    jaw
  ]);
  const neck=group('neck',[8,5.5,0],[
    plate('cuello base','basalt',[2.4,2.2,0],[6.2,4.4,4.4],[0,0,.48]),
    plate('placa cuello','ember',[1.2,4.2,0],[4.2,1,2.2],[0,0,.48]),
    head
  ]);
  const wing=(s)=>{
    const side=s>0?'R':'L';
    return group('wing'+side,[1.5,6.2,s*4.5],[
      plate('hueso ala 1','basalt',[0,3.2,s*6.5],[1.6,1.6,13.5],[s*.38,0,0]),
      plate('membrana int','cloth',[-2.2,2.6,s*6.8],[6.2,.45,13],[s*.38,0,0]),
      plate('hueso ala 2','dark',[-.5,5.8,s*15],[1.3,1.3,11],[s*-.12,s*-.25,0]),
      plate('membrana ext','cloth',[-3.4,4.8,s*15.5],[7.4,.4,11.5],[s*-.12,s*-.25,0])
    ]);
  };
  const tail2=group('tail2',[-8,-.8,0],[
    taper('cola punta','basalt',[-5.5,-.2,0],[2.2,11,2.2],[0,0,Math.PI/2]),
    gem('aguijón','ember',[-11.2,-.2,0],[2.2,2.8,1.8])
  ]);
  const tail1=group('tail1',[-8.5,1.5,0],[
    plate('cola base','basalt',[-4,-.4,0],[8.5,3.8,3.8]),
    plate('espina cola','ember',[-4,1.8,0],[6.2,1.2,1.2]),
    tail2
  ]);
  const hind=(s)=>group('leg'+(s>0?'R':'L'),[-5.5,9,s*4.4],[
    plate('muslo','basalt',[0,-3.2,0],[4.2,6.2,3.8]),
    plate('garra tras','dark',[1.2,-7.4,0],[4.6,2.2,3.6])
  ]);
  const fore=(s)=>group('arm'+(s>0?'R':'L'),[5.2,9,s*4.6],[
    plate('brazo','basalt',[0,-3.2,0],[3.8,6.2,3.6]),
    plate('garra del','dark',[1.2,-7.4,0],[4.4,2.2,3.4])
  ]);
  const torso=group('torso',[0,11.5,0],[
    plate('pecho dragón','basalt',[1.2,2.2,0],[16.5,8.2,8.6]),
    plate('peto escamas','ember',[3.5,-.5,0],[11.5,3.2,6.2]),
    ...[-1,0,1].map(i=>taper('espina dorsal '+i,'boneDark',[i*4.2,7,0],[1.4,3.2,1.4])),
    neck,wing(1),wing(-1),tail1
  ]);
  return group('rig-dragon-ancestral',[0,0,0],[hind(1),hind(-1),fore(1),fore(-1),torso]);
}

function buildSkeleton(variant){
  const cit=variant==='citadel';
  const bone=cit?'boneDark':'bone';
  const armor=cit?'gunmetal':'iron';
  const trim=cit?'voidCore':'brass';
  const cloth=cit?'voidRim':'cloth';
  const weapon=cit
    ?[rod('asta','wood',[0,11,0],[1.1,24,1.1]),plate('alabarda','steel',[2.2,21,0],[4.5,6.5,1.2]),taper('punta','steel',[0,24.5,0],[1.4,3.5,1.4])]
    :[plate('hoja','iron',[0,8,0],[1.1,15,2.4]),plate('guarda','brass',[0,.2,0],[1.8,1.2,4.6]),rod('puño','leather',[0,-2,0],[1.2,3.4,1.2])];
  const head=group('head',[0,10.8,0],[
    plate('cuello',bone,[0,-.7,0],[2,1.8,2]),
    plate('cráneo',bone,[.2,2,0],[4.4,4.8,4.4]),
    plate('ojo R',cit?'eyeVoid':'eyeRed',[2.5,2.3,1],[.3,.5,.7]),
    plate('ojo L',cit?'eyeVoid':'eyeRed',[2.5,2.3,-1],[.3,.5,.7]),
    ...(cit?[plate('celada',armor,[-.4,3.2,0],[5,3.6,5])]:[])
  ]);
  const torso=group('torso',[0,11.5,0],[
    plate('espina',bone,[-.6,4,0],[2,9,2.2]),
    ...[0,1,2].map(i=>plate('costilla '+i,bone,[1.2,2+i*1.8,0],[3.8,.75,6.6-i*.4])),
    plate('harapos',cloth,[0,-.5,0],[6.4,2.8,7]),
    ...(cit?[plate('tabardo',cloth,[3.4,-1,0],[.7,6.5,3.6])]:[]),
    head,
    bipedArm(1,{armMat:bone,pauldronMat:armor,trimMat:trim,bracerMat:armor,handMat:bone,weaponNodes:[group('arma-skel',[1.4,-.3,0],weapon,[0,0,-.55])]}),
    bipedArm(-1,{armMat:bone,pauldronMat:armor,trimMat:trim,bracerMat:armor,handMat:bone,weaponNodes:cit?[]:[plate('rodela',armor,[2.2,0,0],[1.4,7.5,7.5])]})
  ]);
  return group('rig-skeleton-'+variant,[0,0,0],[bipedLimb(1,bone,armor,armor,trim),bipedLimb(-1,bone,armor,armor,trim),torso]);
}

function buildGoblin(variant){
  const ash=variant==='ash';
  const skin=ash?'goblinAsh':'goblin';
  const gear=ash?'boneDark':'leather';
  const weapon=ash
    ?[plate('cimitarra','steel',[1.2,7.5,0],[2.8,13,1.2],[0,0,-.2]),plate('guarda','brass',[0,.2,0],[1.6,1.1,3.6])]
    :[rod('garrote','leather',[0,6.5,0],[2.2,13,2.2]),gem('punta','iron',[0,12,0],[2.8,2.8,2.8])];
  const head=group('head',[0,10.2,0],[
    plate('cabeza',skin,[.6,2.2,0],[5.2,4.8,5.4]),
    taper('oreja R',skin,[-.4,2.8,3.6],[1.2,4.2,1.2],[1.1,0,0]),
    taper('oreja L',skin,[-.4,2.8,-3.6],[1.2,4.2,1.2],[-1.1,0,0]),
    plate('nariz',skin,[3.4,1.8,0],[1.8,1.2,1.4]),
    plate('ojo R',ash?'eyeAmber':'eyeRed',[3.1,2.6,1.3],[.35,.55,.8]),
    plate('ojo L',ash?'eyeAmber':'eyeRed',[3.1,2.6,-1.3],[.35,.55,.8]),
    ...(ash?[plate('máscara hueso','bone',[2.8,1.2,0],[1,2.4,4.2])]:[taper('capucha',gear,[-.4,3.4,0],[5.8,5.2,5.8])])
  ]);
  const torso=group('torso',[0,11,0],[
    taper('pecho',skin,[0,4.2,0],[6.4,9.2,7.6]),
    plate('chaleco',gear,[1.4,4.2,0],[4.4,7.2,7.4]),
    plate('cinto',gear,[0,-.6,0],[6.8,2,7.8]),
    head,
    bipedArm(1,{armMat:skin,pauldronMat:gear,trimMat:'brass',bracerMat:gear,handMat:skin,weaponNodes:[group('arma-gob',[1.4,-.2,0],weapon,[0,0,-.6])]}),
    bipedArm(-1,{armMat:skin,pauldronMat:gear,trimMat:'brass',bracerMat:gear,handMat:skin})
  ]);
  return group('rig-goblin-'+variant,[0,0,0],[bipedLimb(1,skin,gear,'dark','brass'),bipedLimb(-1,skin,gear,'dark','brass'),torso]);
}

function buildGolem(variant){
  const frost=variant==='frost';
  const body=frost?'stone':'basalt';
  const core=frost?'frost':'magma';
  const head=group('head',[0,11.6,0],[
    plate('cabeza',body,[.3,2.4,0],[5.8,5.4,5.8]),
    plate('ojo R',core,[3.2,2.6,1.4],[.5,.8,1.1]),
    plate('ojo L',core,[3.2,2.6,-1.4],[.5,.8,1.1]),
    ...(frost?[taper('cristal corona',core,[0,5.8,0],[2.4,3.6,2.4])]:[plate('cresta',core,[0,5.4,0],[4.2,1.4,1.6])])
  ]);
  const arm=(s)=>group('arm'+(s>0?'R':'L'),[0,8,s*6.8],[
    plate('hombro',body,[0,.6,s*.4],[6.2,5.2,6.2]),
    plate('brazo',body,[0,-3,0],[4,5.8,4]),
    group('forearm'+(s>0?'R':'L'),[0,-5.8,0],[
      plate('antebrazo',body,[0,-2.4,0],[4.4,5.2,4.4]),
      group('hand'+(s>0?'R':'L'),[0,-5,0],[plate('puño',body,[.4,-1.8,0],[4.8,4.8,4.8]),gem('runa puño',core,[2.6,-1.8,0],[1.2,2.6,2.6])])
    ])
  ]);
  const torso=group('torso',[0,11.2,0],[
    plate('bloque torso',body,[0,4.8,0],[9,11,11]),
    gem('núcleo',core,[4.5,5,0],[2,4.4,4.4]),
    head,arm(1),arm(-1)
  ]);
  return group('rig-golem-'+variant,[0,0,0],[bipedLimb(1,body,body,'gunmetal',core),bipedLimb(-1,body,body,'gunmetal',core),torso]);
}

function buildTharun(variant){
  const mil=variant==='corona';
  const tunic=mil?'cloth':'linen';
  const armor=mil?'iron':'leather';
  const trim=mil?'steel':'brass';
  const weapon=mil
    ?[rod('asta','dark',[0,14,0],[1.5,32,1.5]),plate('cuchilla','steel',[3.4,24,0],[6.4,10,1.4]),taper('punta','steel',[0,30.5,0],[1.8,4,1.8])]
    :[rod('vara agrimensor','wood',[0,13,0],[1.4,30,1.4]),gem('remate bronce','brass',[0,28.5,0],[2.6,3,2.6])];
  const head=group('head',[0,11.2,0],[
    plate('cuello','skin',[0,-.8,0],[3,2.2,3.4]),
    plate('rostro','skin',[.4,2.2,0],[5.2,5.8,5.4]),
    plate('ojo R','dark',[3.1,2.7,1.2],[.3,.5,.7]),
    plate('ojo L','dark',[3.1,2.7,-1.2],[.3,.5,.7]),
    ...(mil
      ?[plate('yelmo corona','iron',[-.5,3.2,0],[6,5.4,6.2]),plate('cresta corona','steel',[-.2,6.4,0],[4.6,1.8,1])]
      :[plate('barba','leather',[2.4,.2,0],[2.2,3.2,4.2]),plate('cabello','dark',[-.6,4.6,0],[5.6,2.6,5.8])])
  ]);
  const torso=group('torso',[0,11.5,0],[
    taper('túnica',tunic,[0,4.4,0],[8.2,10.6,9.8]),
    plate('peto',armor,[2.4,4.6,0],[4.8,8.4,9.2]),
    plate('cinturón','leather',[0,-.7,0],[8.6,2.4,9.6]),
    gem('hebilla',trim,[4.6,-.6,0],[1.8,2.4,2.6]),
    ...(mil?[plate('tabardo corona','cloth',[4.6,-2.2,0],[.9,8.8,4.6]),gem('corona hierro','steel',[5.2,4.8,0],[1.1,2.6,3.2])]:[plate('mandil maestro','leather',[4.2,1.2,0],[1.2,9.5,6.4])]),
    head,
    bipedArm(1,{armMat:tunic,pauldronMat:armor,trimMat:trim,bracerMat:armor,handMat:'skin',weaponNodes:[group('arma-tharun',[1.6,-.4,0],weapon,[0,0,-.52])]}),
    bipedArm(-1,{armMat:tunic,pauldronMat:armor,trimMat:trim,bracerMat:armor,handMat:'skin',weaponNodes:mil?[plate('escudo brazo','iron',[2.6,0,0],[1.8,10,6.5])]:[]})
  ]);
  return group('rig-tharun-'+variant,[0,0,0],[bipedLimb(1,tunic,armor,'leather',trim),bipedLimb(-1,tunic,armor,'leather',trim),torso]);
}

export function creatureModel(id){
  if(!Object.hasOwn(CREATURE_MODELS,id))throw new RangeError('Criatura desconocida: '+id);
  const meta=CREATURE_MODELS[id];
  const category=Object.hasOwn(BOSS_MODELS,id)?'boss':Object.hasOwn(ENEMY_MODELS,id)?'enemy':'tharun';
  let root;
  if(id==='rey-esqueleto')root=buildReyEsqueleto();
  else if(id==='matriarca-arana')root=buildSpiderRig(id,{bodyMat:'chitin',bellyMat:'cloth',legMat:'dark',eyeMat:'eyeRed',spineMat:'boneDark',heavy:true});
  else if(id==='coloso-magma')root=buildColosoMagma();
  else if(id==='senor-vacio')root=buildSenorVacio();
  else if(id==='dragon-ancestral')root=buildDragonAncestral();
  else if(id==='skeleton-crypt')root=buildSkeleton('crypt');
  else if(id==='skeleton-citadel')root=buildSkeleton('citadel');
  else if(id==='goblin-forest')root=buildGoblin('forest');
  else if(id==='goblin-ash')root=buildGoblin('ash');
  else if(id==='spider-cave')root=buildSpiderRig(id,{bodyMat:'chitin',bellyMat:'dark',legMat:'chitin',eyeMat:'eyeRed',spineMat:'iron',heavy:false});
  else if(id==='spider-ash')root=buildSpiderRig(id,{bodyMat:'chitinAlt',bellyMat:'leather',legMat:'chitin',eyeMat:'eyeAmber',spineMat:'boneDark',heavy:false});
  else if(id==='golem-frost')root=buildGolem('frost');
  else if(id==='golem-abyss')root=buildGolem('abyss');
  else if(id==='tharun-civil')root=buildTharun('civil');
  else if(id==='tharun-corona')root=buildTharun('corona');

  root.scale=[meta.scale,meta.scale,meta.scale];
  return {
    id,
    label:meta.label,
    kind:'creature',
    category,
    gameId:meta.gameId||meta.family||id,
    rig:meta.rig,
    scale:meta.scale,
    materials:{...basePalette},
    root,
    weapon:null,
    off:null
  };
}
