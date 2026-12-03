import {CLASS_MODELS,WEAPON_LABELS,ACCESSORY_LABELS,TWO_HANDED,characterModel,weaponModel,accessoryModel} from '../js/models-v2/catalog.mjs';
import {BOSS_MODELS,ENEMY_MODELS,THARUN_MODELS,creatureModel} from '../js/models-v2/creatures.mjs';
import {createModelFactory,applyPose,modelStats} from '../js/models-v2/runtime.mjs';
import {CLIPS,CREATURE_CLIPS} from '../js/models-v2/animation.mjs';
const $=id=>document.getElementById(id);
const CLIP_LABELS={idle:'Reposo',walk:'Desplazamiento',attack:'Ataque',dodge:'Esquiva',hit:'Impacto',defeat:'Derrota'};
const mapLabels=obj=>Object.fromEntries(Object.entries(obj).map(([id,v])=>[id,v.label]));
const list={character:mapLabels(CLASS_MODELS),weapon:WEAPON_LABELS,accessory:ACCESSORY_LABELS,boss:mapLabels(BOSS_MODELS),enemy:mapLabels(ENEMY_MODELS),tharun:mapLabels(THARUN_MODELS)};
const isAnimated=k=>k==='character'||k==='boss'||k==='enemy'||k==='tharun';
function options(el,entries){el.replaceChildren(...entries.map(([id,name])=>{const o=document.createElement('option');o.value=id;o.textContent=name;return o;}));}
function start(){
 if(!window.THREE){$('status').textContent='No se pudo cargar Three.js. Comprobá la conexión y recargá.';return;}
 const T=window.THREE,canvas=$('canvas'),factory=createModelFactory(T);
 let renderer;
 try{renderer=new T.WebGLRenderer({canvas,alpha:true,antialias:true});}
 catch(e){$('status').textContent='WebGL no disponible. Probá otro navegador.';return;}
 renderer.setPixelRatio(Math.min(devicePixelRatio,1.75));renderer.outputEncoding=T.sRGBEncoding;
 const scene=new T.Scene(),cam=new T.OrthographicCamera(-25,25,25,-25,.1,250);
 scene.add(new T.HemisphereLight('#e1e7ef','#71634d',1.1));
 const light=new T.DirectionalLight('#ffe4bf',1.25);light.position.set(40,60,30);scene.add(light);
 const rim=new T.DirectionalLight('#b0d8e9',.7);rim.position.set(-30,30,-30);scene.add(rim);
 const disk=new T.Mesh(new T.CylinderGeometry(16,16,1.2,48),new T.MeshLambertMaterial({color:'#424c50'}));disk.position.y=-.8;scene.add(disk);
 const grid=new T.GridHelper(48,16,'#656e73','#465058');grid.position.y=-.15;scene.add(grid);
 let stopped=false,model,instances=[],spec,t=0,last=performance.now(),playing=!matchMedia('(prefers-reduced-motion: reduce)').matches,wire=false,drag=null,framing={x:0,y:14,z:0,r:25};
 // Lab-only measurement: ?bench=N renders N instances (1-64) and reports real renderer.info data.
 const bench=Math.max(1,Math.min(64,Math.floor(+new URLSearchParams(location.search).get('bench')||1)));
 const frames=[];let perfTick=0;
 function perfReport(){
   const s=[...frames].sort((a,b)=>a-b),q=p=>s.length?s[Math.min(s.length-1,Math.floor(p*(s.length-1)))]:0;
   const info=renderer.info.render,mem=renderer.info.memory;
   const r={model:spec?.id,instances:instances.length,calls:info.calls,triangles:info.triangles,geometries:mem.geometries,programs:renderer.info.programs?renderer.info.programs.length:null,p50:+q(.5).toFixed(1),p95:+q(.95).toFixed(1),samples:s.length};
   window.__modelLabPerf=r;
   $('perf').textContent=`${r.instances} instancia${r.instances>1?'s':''} · ${r.calls} llamadas de dibujo · ${r.triangles.toLocaleString('es-AR')} triángulos dibujados · cuadro p50 ${String(r.p50).replace('.',',')} ms / p95 ${String(r.p95).replace('.',',')} ms`;
 }
 function selection(){
   options($('model'),Object.entries(list[$('category').value]));detail();
 }
 function detail(){
   const k=$('category').value,c=CLASS_MODELS[$('model').value],isChar=k==='character',anim=isAnimated(k);
   $('outfit').hidden=!isChar;$('anim-controls').hidden=!anim;
   if(isChar){options($('weapon'),[['','Sin arma'],...c.weapons.map(w=>[w,WEAPON_LABELS[w]])]);$('weapon').value=c.weapon;secondary();}
   if(anim){
    const clipMap=isChar?CLIPS:CREATURE_CLIPS,prev=$('clip').value;
    options($('clip'),Object.keys(clipMap).map(id=>[id,CLIP_LABELS[id]||id]));
    $('clip').value=Object.hasOwn(clipMap,prev)?prev:'idle';
   }
   rebuild();
 }
 function secondary(){
   const c=CLASS_MODELS[$('model').value],previous=$('off').value;
   const allowed=TWO_HANDED.includes($('weapon').value)?[]:c.off;
   options($('off'),[['','Sin accesorio'],...allowed.map(k=>[k,ACCESSORY_LABELS[k]])]);$('off').value=allowed.includes(previous)?previous:'';
 }
 function rebuild(){
   const id=$('model').value,k=$('category').value,anim=isAnimated(k);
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
   model.traverse(n=>{if(n.isMesh)n.material.wireframe=wire;});
   $('play').textContent=playing?'Pausar':'Reproducir';
 }
 function render(now){
   if(stopped)return;
   const rawDt=(now-last)/1000,dt=Math.min(.05,rawDt);last=now;
   const w=canvas.clientWidth,h=canvas.clientHeight;if(w>0&&h>0){
     if(renderer.domElement.width!==Math.round(w*renderer.getPixelRatio())||renderer.domElement.height!==Math.round(h*renderer.getPixelRatio()))renderer.setSize(w,h,false);
     const a=+ $('angle').value*Math.PI/180,zoom=+ $('zoom').value/100,aspect=w/h,r=framing.r/zoom*Math.max(1,1/aspect);
     const dist=Math.max(68,framing.r*2.4);
     cam.left=-r*aspect;cam.right=r*aspect;cam.top=r;cam.bottom=-r;cam.far=Math.max(400,dist+framing.r*3.5);cam.updateProjectionMatrix();
     cam.position.set(framing.x+Math.cos(a)*dist,framing.y+dist*.53,framing.z+Math.sin(a)*dist);cam.lookAt(framing.x,framing.y,framing.z);
     if(spec.kind==='character'||spec.kind==='creature'){if(playing)t+=dt;const clip=$('clip').value,clipMap=spec.kind==='creature'?CREATURE_CLIPS:CLIPS,d=clipMap[clip].duration,time=clipMap[clip].loop?t:t%(d+.55);for(const m of instances)applyPose(m,clip,time);}
     renderer.render(scene,cam);
     if(rawDt>0&&rawDt<.25){frames.push(rawDt*1000);if(frames.length>120)frames.shift();}
     if(++perfTick%30===0)perfReport();
   }requestAnimationFrame(render);
 }
 $('category').onchange=selection;$('model').onchange=detail;
 for(const id of ['off','skin','clip'])$(id).onchange=rebuild;
 $('weapon').onchange=()=>{secondary();rebuild();};
 $('play').onclick=()=>{playing=!playing;$('play').textContent=playing?'Pausar':'Reproducir';};
 $('restart').onclick=()=>{t=0;};$('wire').onclick=()=>{wire=!wire;$('wire').textContent=wire?'Ver superficie':'Ver aristas';model.traverse(n=>{if(n.isMesh)n.material.wireframe=wire;});};
 $('reset').onclick=()=>{$('angle').value=42;$('zoom').value=100;};
 canvas.onpointerdown=e=>{drag={id:e.pointerId,x:e.clientX,a:+$('angle').value};canvas.setPointerCapture(e.pointerId);};
 canvas.onpointermove=e=>{if(drag?.id===e.pointerId)$('angle').value=(((drag.a+(e.clientX-drag.x)*.65+180)%360+360)%360)-180;};
 canvas.onpointerup=canvas.onpointercancel=canvas.onlostpointercapture=()=>{drag=null;};
 canvas.addEventListener('webglcontextlost',()=>{stopped=true;$('status').textContent='Contexto gráfico perdido. Recargá para continuar.';});
 selection();requestAnimationFrame(render);
 window.addEventListener('pagehide',e=>{if(!e.persisted){stopped=true;factory.dispose();renderer.dispose();}});
}
try{start();}catch(e){console.error(e);$('status').textContent='Error del visor: '+e.message;}
