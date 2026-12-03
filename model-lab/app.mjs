import {CLASS_MODELS,WEAPON_LABELS,ACCESSORY_LABELS,TWO_HANDED,characterModel,weaponModel,accessoryModel} from '../js/models-v2/catalog.mjs';
import {BOSS_MODELS,ENEMY_MODELS,THARUN_MODELS,creatureModel} from '../js/models-v2/creatures.mjs';
import {createModelFactory,applyPose,modelStats} from '../js/models-v2/runtime.mjs';
import {CLIPS,CREATURE_CLIPS} from '../js/models-v2/animation.mjs';
import {loadGlbModel} from '../js/models-v2/glb-loader.mjs';

const $=id=>document.getElementById(id);
const CLIP_LABELS={idle:'Reposo',walk:'Desplazamiento',run:'Carrera',attack:'Ataque',dodge:'Esquiva',hit:'Impacto',defeat:'Derrota'};
const V3_CLIPS=['idle','walk','run','attack','hit','defeat'];
const V3_LOOP=new Set(['idle','walk','run']);
const V3_MODELS={
  warrior_v3:'Guerrero de Edran (v3 · Blender)',
  warrior_compare:'Comparativa: Guerrero v3 vs v1'
};
const mapLabels=obj=>Object.fromEntries(Object.entries(obj).map(([id,v])=>[id,v.label]));
const list={
  character:mapLabels(CLASS_MODELS),
  weapon:WEAPON_LABELS,
  accessory:ACCESSORY_LABELS,
  boss:mapLabels(BOSS_MODELS),
  enemy:mapLabels(ENEMY_MODELS),
  tharun:mapLabels(THARUN_MODELS),
  v3:V3_MODELS
};
const isAnimated=k=>k==='character'||k==='boss'||k==='enemy'||k==='tharun'||k==='v3';

function options(el,entries){
  el.replaceChildren(...entries.map(([id,name])=>{const o=document.createElement('option');o.value=id;o.textContent=name;return o;}));
}

function buildStudioEnvironment(T,renderer){
  try{
    const pmrem=new T.PMREMGenerator(renderer);
    const envScene=new T.Scene();
    envScene.background=new T.Color('#182028');
    const panels=[
      ['#fff0d8',[14,16,12],[10,10,1]],
      ['#98bde0',[-14,12,-10],[12,10,1]],
      ['#c9d8e8',[0,18,0],[16,1,16]],
      ['#3b3026',[0,-10,0],[18,1,18]]
    ];
    for(const [col,pos,sc] of panels){
      const m=new T.Mesh(new T.BoxGeometry(1,1,1),new T.MeshBasicMaterial({color:col}));
      m.position.set(...pos);m.scale.set(...sc);envScene.add(m);
    }
    const rt=pmrem.fromScene(envScene,0.04);
    pmrem.dispose();
    return rt;
  }catch(_){return null;}
}

function start(){
  if(!window.THREE){$('status').textContent='No se pudo cargar Three.js. Comprobá la conexión y recargá.';return;}
  const T=window.THREE,canvas=$('canvas'),factory=createModelFactory(T);
  let renderer;
  try{renderer=new T.WebGLRenderer({canvas,alpha:true,antialias:true});}
  catch(e){$('status').textContent='WebGL no disponible. Probá otro navegador.';return;}
  renderer.setPixelRatio(Math.min(devicePixelRatio,1.75));
  renderer.outputEncoding=T.sRGBEncoding;
  renderer.toneMapping=T.ACESFilmicToneMapping;
  renderer.toneMappingExposure=1.08;

  const scene=new T.Scene(),cam=new T.OrthographicCamera(-25,25,25,-25,.1,400);
  const envRT=buildStudioEnvironment(T,renderer);
  if(envRT)scene.environment=envRT.texture;

  const hemi=new T.HemisphereLight('#e1e7ef','#71634d',1.05);scene.add(hemi);
  const light=new T.DirectionalLight('#ffe4bf',1.35);light.position.set(40,60,30);scene.add(light);
  const rim=new T.DirectionalLight('#b0d8e9',.8);rim.position.set(-30,30,-30);scene.add(rim);
  const disk=new T.Mesh(new T.CylinderGeometry(16,16,1.2,48),new T.MeshLambertMaterial({color:'#424c50'}));disk.position.y=-.8;scene.add(disk);
  const grid=new T.GridHelper(48,16,'#656e73','#465058');grid.position.y=-.15;scene.add(grid);

  const clayMatSkinned=new T.MeshStandardMaterial({color:'#b8b2a6',roughness:.75,metalness:.05,skinning:true});
  const clayMatRigid=new T.MeshStandardMaterial({color:'#b8b2a6',roughness:.75,metalness:.05});
  const normMatSkinned=new T.MeshNormalMaterial({skinning:true});
  const normMatRigid=new T.MeshNormalMaterial();

  const params=new URLSearchParams(location.search);
  const bench=Math.max(1,Math.min(64,Math.floor(+params.get('bench')||1)));

  let stopped=false,model,instances=[],spec,t=0,last=performance.now();
  let playing=!matchMedia('(prefers-reduced-motion: reduce)').matches;
  let wire=false,drag=null,framing={x:0,y:14,z:0,r:25},camElev=.53;
  let showSkeleton=false,showSockets=false,v3Buffer=null,v3Instances=[],legacyCompare=null;
  let skelHelpers=[],socketMarkers=[],buildSeq=0;
  const frames=[];let perfTick=0;

  function applyLighting(){
    const mode=$('lighting')?.value||'gothic';
    if(mode==='torch'){hemi.color.set('#f6cba0');hemi.groundColor.set('#3d2318');hemi.intensity=.85;light.color.set('#ffaa5a');light.intensity=1.75;rim.color.set('#6888b0');rim.intensity=.65;}
    else if(mode==='moon'){hemi.color.set('#9ab8e0');hemi.groundColor.set('#222a38');hemi.intensity=.9;light.color.set('#b8d4ff');light.intensity=1.25;rim.color.set('#ffd9a0');rim.intensity=.55;}
    else if(mode==='neutral'){hemi.color.set('#ffffff');hemi.groundColor.set('#808080');hemi.intensity=1.15;light.color.set('#ffffff');light.intensity=1.15;rim.color.set('#e0e0e0');rim.intensity=.6;}
    else{hemi.color.set('#e1e7ef');hemi.groundColor.set('#71634d');hemi.intensity=1.05;light.color.set('#ffe4bf');light.intensity=1.35;rim.color.set('#b0d8e9');rim.intensity=.8;}
  }

  function applyMaterialMode(){
    if(!model)return;
    const mode=$('category').value==='v3'?($('matMode')?.value||'pbr'):'pbr';
    model.traverse(n=>{
      if(!n.isMesh)return;
      if(!n.userData.origMat)n.userData.origMat=n.material;
      if(mode==='clay')n.material=n.isSkinnedMesh?clayMatSkinned:clayMatRigid;
      else if(mode==='normal')n.material=n.isSkinnedMesh?normMatSkinned:normMatRigid;
      else n.material=n.userData.origMat;
      if(n.material&&'wireframe' in n.material)n.material.wireframe=wire;
    });
  }

  function applyEquipmentToggles(){
    const map={
      eq_helmet:$('eqHelmet')?.checked??true,
      eq_weapon_mandoble:$('eqWeapon')?.checked??true,
      eq_shield:$('eqShield')?.checked??true,
      mesh_cloak_fabric:$('eqCloak')?.checked??true
    };
    for(const inst of v3Instances){
      for(const [key,vis] of Object.entries(map)){
        if(inst.equipment[key])inst.equipment[key].visible=vis;
      }
    }
  }

  function clearV3Helpers(){
    for(const h of skelHelpers)scene.remove(h);
    skelHelpers=[];
    for(const m of socketMarkers)m.parent?.remove(m);
    socketMarkers=[];
    for(const inst of v3Instances)inst.dispose();
    v3Instances=[];
    legacyCompare=null;
  }

  function syncV3Helpers(){
    for(const h of skelHelpers)h.visible=showSkeleton;
    for(const m of socketMarkers)m.visible=showSockets;
    $('skelBtn').textContent=showSkeleton?'Ocultar esqueleto':'Ver esqueleto';
    $('sockBtn').textContent=showSockets?'Ocultar sockets':'Ver sockets';
  }

  function playV3Clip(clipName){
    for(const inst of v3Instances){
      inst.mixer.stopAllAction();
      const clip=inst.clips[clipName]||inst.clips.idle;
      if(!clip)continue;
      const act=inst.mixer.clipAction(clip);
      act.reset();
      act.setLoop(V3_LOOP.has(clipName)?T.LoopRepeat:T.LoopOnce,Infinity);
      act.clampWhenFinished=!V3_LOOP.has(clipName);
      act.play();
    }
    t=0;
  }

  function perfReport(){
    const s=[...frames].sort((a,b)=>a-b),q=p=>s.length?s[Math.min(s.length-1,Math.floor(p*(s.length-1)))]:0;
    const info=renderer.info.render,mem=renderer.info.memory;
    const nInst=v3Instances.length||instances.length;
    const r={model:spec?.id,instances:nInst,calls:info.calls,triangles:info.triangles,geometries:mem.geometries,programs:renderer.info.programs?renderer.info.programs.length:null,p50:+q(.5).toFixed(1),p95:+q(.95).toFixed(1),samples:s.length};
    window.__modelLabPerf=r;
    $('perf').textContent=`${r.instances} instancia${r.instances>1?'s':''} · ${r.calls} llamadas de dibujo · ${r.triangles.toLocaleString('es-AR')} triángulos dibujados · cuadro p50 ${String(r.p50).replace('.',',')} ms / p95 ${String(r.p95).replace('.',',')} ms`;
  }

  function selection(){
    options($('model'),Object.entries(list[$('category').value]));
    detail();
  }

  function detail(){
    const k=$('category').value,c=CLASS_MODELS[$('model').value],isChar=k==='character',isV3=k==='v3',anim=isAnimated(k);
    $('outfit').hidden=!isChar;
    $('anim-controls').hidden=!anim;
    $('v3-controls').hidden=!isV3;
    if(isChar){
      options($('weapon'),[['','Sin arma'],...c.weapons.map(w=>[w,WEAPON_LABELS[w]])]);
      $('weapon').value=c.weapon;
      secondary();
    }
    if(anim){
      const clipKeys=isV3?V3_CLIPS:Object.keys(isChar?CLIPS:CREATURE_CLIPS);
      const prev=$('clip').value;
      options($('clip'),clipKeys.map(id=>[id,CLIP_LABELS[id]||id]));
      $('clip').value=clipKeys.includes(prev)?prev:'idle';
    }
    rebuild();
  }

  function secondary(){
    const c=CLASS_MODELS[$('model').value],previous=$('off').value;
    const allowed=TWO_HANDED.includes($('weapon').value)?[]:c.off;
    options($('off'),[['','Sin accesorio'],...allowed.map(k=>[k,ACCESSORY_LABELS[k]])]);
    $('off').value=allowed.includes(previous)?previous:'';
  }

  function applyCameraPreset(){
    const p=$('preset')?.value||'iso';
    if(p==='front'){$('angle').value=0;camElev=.08;$('zoom').value=105;}
    else if(p==='back'){$('angle').value=180;camElev=.12;$('zoom').value=105;}
    else if(p==='face'){$('angle').value=-18;camElev=.04;$('zoom').value=235;}
    else{$('angle').value=42;camElev=.53;$('zoom').value=100;}
    updateFramingTarget();
  }

  function updateFramingTarget(){
    if(!model)return;
    const box=new T.Box3().setFromObject(model),ctr=box.getCenter(new T.Vector3()),size=box.getSize(new T.Vector3());
    const p=$('category').value==='v3'?($('preset')?.value||'iso'):'iso';
    if(p==='face'&&$('model').value==='warrior_v3'){
      framing={x:ctr.x,y:box.max.y-size.y*.13,z:ctr.z,r:size.y*.42};
    }else{
      framing={x:ctr.x,y:ctr.y,z:ctr.z,r:Math.max(size.x,size.y,size.z)*.68+2};
    }
  }

  async function rebuildV3(id,seq){
    $('status').textContent='Cargando GLB de Blender…';
    if(!v3Buffer){
      const res=await fetch('../assets/models-v3/warrior_reference.glb');
      if(!res.ok)throw new Error('HTTP '+res.status+' cargando warrior_reference.glb');
      v3Buffer=await res.arrayBuffer();
    }
    if(seq!==buildSeq)return;
    if(model)scene.remove(model);
    clearV3Helpers();
    instances=[];
    model=new T.Group();
    const isCompare=id==='warrior_compare';
    const count=isCompare?1:bench;
    const scaleToEngine=16; // 1m = 16 engine units (matches 008C1 scale)

    const cols=Math.ceil(Math.sqrt(count)),gap=24;
    for(let i=0;i<count;i++){
      const loaded=await loadGlbModel(T,v3Buffer);
      if(seq!==buildSeq){loaded.dispose();return;}
      loaded.root.scale.setScalar(scaleToEngine);
      loaded.root.rotation.y=Math.PI/2; // Align glTF +Z forward with 008C1 +X forward
      if(isCompare){
        loaded.root.position.set(0,0,12);
      }else if(count>1){
        loaded.root.position.set((Math.floor(i/cols)-(cols-1)/2)*gap,0,(i%cols-(cols-1)/2)*gap);
      }
      model.add(loaded.root);
      v3Instances.push(loaded);

      // SkeletonHelper & Socket markers
      const sh=new T.SkeletonHelper(loaded.root);
      sh.material.linewidth=2;
      sh.visible=showSkeleton;
      scene.add(sh);
      skelHelpers.push(sh);

      const sockGeo=new T.OctahedronGeometry(0.035);
      const sockMat=new T.MeshBasicMaterial({color:'#38bdf8',depthTest:false});
      for(const sock of loaded.sockets){
        const mk=new T.Mesh(sockGeo,sockMat);
        mk.renderOrder=10;
        mk.visible=showSockets;
        sock.add(mk);
        socketMarkers.push(mk);
      }
    }

    if(isCompare){
      const oldSpec=characterModel('guerrero',{weapon:'mandoble',off:'escudo'});
      legacyCompare=factory.create(oldSpec);
      legacyCompare.position.set(0,0,-12);
      applyPose(legacyCompare,'idle',0);
      model.add(legacyCompare);
    }

    scene.add(model);
    spec={id,label:V3_MODELS[id],kind:'v3'};
    applyEquipmentToggles();
    playV3Clip($('clip').value||'idle');
    for(const inst of v3Instances)inst.mixer.update(0);

    const st=v3Instances[0].stats;
    const mb=(st.byteLength/(1024*1024)).toFixed(2).replace('.',',');
    $('name').textContent=spec.label;
    $('metrics').textContent=isCompare
      ?`v3: ${st.triangles.toLocaleString('es-AR')} tris · ${st.skins[0].joints} huesos · ${st.materials} PBR (${mb} MB) vs v1: 2.504 tris · 46 mallas rígidas`
      :`${st.triangles.toLocaleString('es-AR')} triángulos · ${st.meshes} mallas (${st.primitives} prims) · ${st.materials} mat PBR · ${st.skins[0].joints} huesos · ${mb} MB`;

    disk.visible=grid.visible=true;
    const gScale=isCompare?1.55:(count>1?Math.ceil(Math.sqrt(count))*1.2:1);
    disk.scale.set(gScale,1,gScale);grid.scale.set(gScale,1,gScale);
    frames.length=0;perfTick=0;
    applyLighting();
    applyMaterialMode();
    syncV3Helpers();
    updateFramingTarget();
    $('status').textContent='Modelo listo';
    $('play').textContent=playing?'Pausar':'Reproducir';
  }

  function rebuild(){
    const seq=++buildSeq;
    const id=$('model').value,k=$('category').value,anim=isAnimated(k);
    if(k==='v3'){
      rebuildV3(id,seq).catch(e=>{console.error(e);$('status').textContent='Error cargando v3: '+e.message;});
      return;
    }
    clearV3Helpers();
    camElev=.53;
    spec=k==='character'?characterModel(id,{weapon:$('weapon').value||null,off:$('off').value||null,skin:+$('skin').value}):k==='weapon'?weaponModel(id):k==='accessory'?accessoryModel(id):creatureModel(id);
    if(model)scene.remove(model);
    const first=factory.create(spec),size0=new T.Box3().setFromObject(first).getSize(new T.Vector3());
    instances=[first];for(let i=1;i<bench;i++)instances.push(factory.create(spec));
    model=new T.Group();const cols=Math.ceil(Math.sqrt(instances.length)),gap=Math.max(size0.x,size0.z)*1.15+2;
    instances.forEach((m,i)=>{m.position.x+=(Math.floor(i/cols)-(cols-1)/2)*gap;m.position.z+=(i%cols-(cols-1)/2)*gap;model.add(m);});
    scene.add(model);frames.length=0;perfTick=0;
    if(anim)for(const m of instances)applyPose(m,$('clip').value,0);
    const box=new T.Box3().setFromObject(model),ctr=box.getCenter(new T.Vector3()),size=box.getSize(new T.Vector3());
    framing={x:ctr.x,y:ctr.y,z:ctr.z,r:Math.max(size.x,size.y,size.z)*.72+2};
    const stats=modelStats(spec),heightM=(size0.y/16).toFixed(2).replace('.',',');
    $('name').textContent=spec.label;$('metrics').textContent=stats.triangles.toLocaleString('es-AR')+' triángulos · '+stats.meshes+' mallas · '+stats.materials+' materiales'+(anim?' · '+heightM+' m':'');
    $('status').textContent='Modelo listo';t=0;disk.visible=grid.visible=anim;
    const groundScale=(k==='tharun'?2.4:k==='boss'?1.6:1)*(bench>1?Math.ceil(Math.sqrt(bench)):1);disk.scale.set(groundScale,1,groundScale);grid.scale.set(groundScale,1,groundScale);
    applyMaterialMode();
    $('play').textContent=playing?'Pausar':'Reproducir';
  }

  function render(now){
    if(stopped)return;
    const rawDt=(now-last)/1000,dt=Math.min(.05,rawDt);last=now;
    const w=canvas.clientWidth,h=canvas.clientHeight;
    if(w>0&&h>0&&spec){
      if(renderer.domElement.width!==Math.round(w*renderer.getPixelRatio())||renderer.domElement.height!==Math.round(h*renderer.getPixelRatio()))renderer.setSize(w,h,false);
      const a=+$('angle').value*Math.PI/180,zoom=+$('zoom').value/100,aspect=w/h,r=framing.r/zoom*Math.max(1,1/aspect);
      const dist=Math.max(68,framing.r*2.4);
      cam.left=-r*aspect;cam.right=r*aspect;cam.top=r;cam.bottom=-r;cam.far=Math.max(400,dist+framing.r*3.5);cam.updateProjectionMatrix();
      cam.position.set(framing.x+Math.cos(a)*dist,framing.y+dist*camElev,framing.z+Math.sin(a)*dist);cam.lookAt(framing.x,framing.y,framing.z);
      if(spec.kind==='v3'){
        const spd=+($('speed')?.value||1);
        if(playing){
          for(const inst of v3Instances)inst.mixer.update(dt*spd);
          t+=dt*spd;
          if(legacyCompare){
            const lClip=CLIPS[$('clip').value]?$('clip').value:($('clip').value==='run'?'walk':'idle');
            const d=CLIPS[lClip].duration;
            applyPose(legacyCompare,lClip,CLIPS[lClip].loop?t:t%(d+.55));
          }
        }
      }else if(spec.kind==='character'||spec.kind==='creature'){
        if(playing)t+=dt;
        const clip=$('clip').value,clipMap=spec.kind==='creature'?CREATURE_CLIPS:CLIPS,d=clipMap[clip].duration,time=clipMap[clip].loop?t:t%(d+.55);
        for(const m of instances)applyPose(m,clip,time);
      }
      renderer.render(scene,cam);
      if(rawDt>0&&rawDt<.25){frames.push(rawDt*1000);if(frames.length>120)frames.shift();}
      if(++perfTick%30===0)perfReport();
    }
    requestAnimationFrame(render);
  }

  $('category').onchange=selection;
  $('model').onchange=detail;
  for(const id of ['off','skin'])$(id).onchange=rebuild;
  $('clip').onchange=()=>{if($('category').value==='v3')playV3Clip($('clip').value);else rebuild();};
  $('weapon').onchange=()=>{secondary();rebuild();};
  $('play').onclick=()=>{playing=!playing;$('play').textContent=playing?'Pausar':'Reproducir';};
  $('restart').onclick=()=>{if($('category').value==='v3')playV3Clip($('clip').value);else t=0;};
  $('wire').onclick=()=>{wire=!wire;$('wire').textContent=wire?'Ver superficie':'Ver aristas';applyMaterialMode();};
  $('reset').onclick=()=>{$('angle').value=42;$('zoom').value=100;camElev=.53;if($('preset'))$('preset').value='iso';updateFramingTarget();};
  $('preset').onchange=applyCameraPreset;
  $('lighting').onchange=applyLighting;
  $('matMode').onchange=applyMaterialMode;
  $('skelBtn').onclick=()=>{showSkeleton=!showSkeleton;syncV3Helpers();};
  $('sockBtn').onclick=()=>{showSockets=!showSockets;syncV3Helpers();};
  for(const id of ['eqHelmet','eqWeapon','eqShield','eqCloak'])$(id).onchange=applyEquipmentToggles;

  canvas.onpointerdown=e=>{drag={id:e.pointerId,x:e.clientX,a:+$('angle').value};canvas.setPointerCapture(e.pointerId);};
  canvas.onpointermove=e=>{if(drag?.id===e.pointerId)$('angle').value=(((drag.a+(e.clientX-drag.x)*.65+180)%360+360)%360)-180;};
  canvas.onpointerup=canvas.onpointercancel=canvas.onlostpointercapture=()=>{drag=null;};
  canvas.addEventListener('webglcontextlost',()=>{stopped=true;$('status').textContent='Contexto gráfico perdido. Recargá para continuar.';});

  // Allow direct deep-link via ?category=v3&model=warrior_compare for reproducible inspection
  if(params.get('category')&&Object.hasOwn(list,params.get('category'))){
    $('category').value=params.get('category');
    options($('model'),Object.entries(list[$('category').value]));
    if(params.get('model')&&Object.hasOwn(list[$('category').value],params.get('model'))){
      $('model').value=params.get('model');
    }
    detail();
  }else{
    selection();
  }
  requestAnimationFrame(render);
  window.addEventListener('pagehide',e=>{if(!e.persisted){stopped=true;clearV3Helpers();factory.dispose();envRT?.dispose();renderer.dispose();}});
}
try{start();}catch(e){console.error(e);$('status').textContent='Error del visor: '+e.message;}
