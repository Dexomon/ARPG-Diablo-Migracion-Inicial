// Cargado DESPUÉS de js/main.js. Sus variables léxicas globales pertenecen al script clásico.
// No modificar las cadenas de calc(), hurt(), ouch(), gen() ni la IA en 007I1.
import { createController, difficultyLimit, saveKey } from './controller.mjs';
import { installRewardHooks } from './hooks.mjs';
import { renderPanel } from './panel.mjs';

const experimental=window.__arpgLoot2Mode===true;
let controller=null,notice='',error='',selected=null,persisting=false;
const modeUrl=enabled=>{const url=new URL(location.href);if(enabled)url.searchParams.set('loot2','1');else url.searchParams.delete('loot2');return url.href;};
const switchMode=enabled=>{location.assign(modeUrl(enabled));};
const currentDifficulty=()=>Number($('dif').value);
const canOperate=()=>ZID==='town'&&Q?.zone&&!Q.sea&&Q.isle===undefined&&!C?.dead;
const safe=()=>!error&&!NOSAVE&&!!S.adm&&['ed','eh','pd','xp'].every(k=>S.adm[k]===1)&&!S.adm.god&&!S.adm.il;
const eligibleZone=()=>!!(Q?.zone&&/^(?:[fchlsrm][0-4]|d0|i[0-3])$/.test(ZID)&&!Q.sea&&Q.isle===undefined&&!Q.gr);
function reportError(e){
  const text='Loot 2.0: '+(e?.message??String(e));
  if(text!==notice){notice=text;msg(text);}
  if(controller?.blocked())error=text;
}
function reward(r){
  if(r.items.length||r.gemCount)msg('Loot 2.0: +'+r.items.length+' piezas, +'+r.gemCount+' gemas · +'+r.gain.gold+' oro 2.0'+(r.overflow?' (mochila llena)':''));
}
function saveProfile(next){
  // El juego guarda S entero en una única escritura. Confirmar que sigue siendo la versión esperada.
  const before=S.loot2,raw=localStorage.getItem(KEY),stored=raw?JSON.parse(raw).S?.loot2:undefined;
  if((before?.revision??null)!==(stored?.revision??null)||(before?.seed??null)!==(stored?.seed??null))throw new Error('Partida modificada en otra pestaña; recargá');
  S.loot2=next;
  try{
    persisting=true;
    save();
    const actual=JSON.parse(localStorage.getItem(KEY)).S?.loot2;
    if(actual?.revision!==next.revision||actual?.session!==next.session||actual?.seed!==next.seed)throw new Error('No se pudo confirmar el guardado');
  }catch(e){if(before===undefined)delete S.loot2;else S.loot2=before;throw e;}finally{persisting=false;}
}
function openPanel(){
  PAUSE=C&&C.on?1:0;ov.style.display='block';ov.replaceChildren();
  const root=document.createElement('div');root.className='bx';root.id='loot2-live-panel';ov.append(root);
  try{
    if(!error)controller.sync();
    renderPanel(root,controller,{canOperate:canOperate()&&safe(),engineDifficulty:currentDifficulty(),selected,notice,error,
      onSelect:id=>{selected=id;openPanel();},onCommand:command=>{
        try{const r=controller.command(command);notice='Operación aplicada y guardada: '+command.type+'.';if(r.state.shop.items.some(i=>i.original.id===command.itemId))selected=command.itemId;}
        catch(e){reportError(e);}
        openPanel();
      },onClose:()=>menu(),onExit:()=>switchMode(false)});
  }catch(e){
    root.replaceChildren();const p=document.createElement('p');p.textContent='Loot 2.0 no disponible: '+e.message;root.append(p);
    const b=document.createElement('button');b.textContent='Volver al juego clásico';b.onclick=()=>switchMode(false);root.append(b);
    const c=document.createElement('button');c.textContent='Cerrar';c.onclick=()=>menu();root.append(c);
  }
}
function addMenuEntry(){
  const box=ov.querySelector('.bx');if(!box||box.querySelector('[data-loot2-entry]'))return;
  const entry=document.createElement('button');entry.className='s';entry.dataset.loot2Entry='1';entry.type='button';
  entry.textContent=experimental?'◆ Loot 2.0 · Taller experimental':'◆ Probar Loot 2.0 (partida separada)';
  entry.onclick=()=>experimental?openPanel():switchMode(true);box.append(entry);
  if(experimental){
    const back=document.createElement('button');back.className='s';back.type='button';back.textContent='← Volver al juego clásico';back.onclick=()=>switchMode(false);box.append(back);
    const admin=box.querySelector('[data-a="adm"]');if(admin)admin.disabled=true;
  }
}
function install(){
  if(!window.__ready)return;
  const oldMenu=menu;
  menu=function(k,...args){
    if(experimental&&k==='admin'){msg('Admin deshabilitado en esta partida de Loot 2.0');return;}
    const value=oldMenu.call(this,k,...args);if(k==='main'||k==='pause')addMenuEntry();return value;
  };
  // La ventana principal fue dibujada por el motor antes de cargar los módulos.
  if(ov.style.display==='block'&&ov.querySelector('[data-a="new:guerrero"]'))addMenuEntry();
  if(!experimental)return;
  try{
    if(KEY!==saveKey(true))throw new Error('No se activó la clave de guardado experimental');
    const seed=crypto.getRandomValues(new Uint32Array(1))[0];
    controller=createController({read:()=>S.loot2,persist:saveProfile,
      player:()=>({cls:S.cls,level:S.level,difficultyIndex:currentDifficulty()}),safe,canOperate},seed);
    controller.initialize();
    const oldSave=save;
    save=function(...args){
      if(!persisting&&!NOSAVE&&S.loot2){
        try{
          const stored=JSON.parse(localStorage.getItem(KEY)).S?.loot2;
          if(stored?.session!==S.loot2.session||stored?.revision!==S.loot2.revision||stored?.seed!==S.loot2.seed)throw new Error('Partida modificada en otra pestaña; recargá');
        }catch(e){error='Loot 2.0: '+e.message;reportError(e);return;}
      }
      return oldSave.apply(this,args);
    };
    // Bloquear el administrador y las pruebas destructivas en esta partida. La original no cambia.
    runTests=()=>['⚠ Pruebas internas: usá una partida clásica descartable, no la experimental.'];
    const api={
      get mk(){return mk;},set mk(v){mk=v;},
      get mkT(){return mkT;},set mkT(v){mkT=v;},
      get loadZone(){return loadZone;},set loadZone(v){loadZone=v;},
      get kill(){return kill;},set kill(v){kill=v;},
      get riftQ(){return riftQ;},set riftQ(v){riftQ=v;},
      get end(){return end;},set end(v){end=v;},
      enemies:()=>E,quest:()=>Q,eligibleZone,
      activeEnemy:e=>!!(safe()&&C?.on&&!C.dead&&!PAUSE&&e&&!e.dead&&e.hp<=0&&E.includes(e)&&!e.own&&!e.mi),
      isRift:q=>!q.zone&&typeof q.txt==='string'&&q.txt.startsWith('Fisura'),
      error:reportError,reward
    };
    installRewardHooks(api,controller);
    // La dificultad seleccionada libremente en el motor no abre Tormentos 2.0.
    notice='Loot 2.0 listo. Cambiá la dificultad desde Pausa; el botín 2.0 requiere la dificultad desbloqueada.';
    if(eligibleZone())for(const e of E)controller.registerEnemy(e);
  }catch(e){error='Loot 2.0 bloqueado: '+e.message;reportError(e);}
}
install();
