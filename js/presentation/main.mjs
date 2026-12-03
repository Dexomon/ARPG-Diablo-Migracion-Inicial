import '../game-v2/bridge.mjs';
import {installModels} from '../models-v2/game-bridge.mjs';
import {rendererStatus, locationSnapshot, createTransitionDirector, portalColors} from './scene.mjs';

function install() {
  if (!window.__ready || window.__arpgSafe2D) return;

  const root = document.documentElement;
  const gate = document.querySelector('#arpg-render-status');
  const begin = performance.now();
  let lastStatus;
  const blockedChildren = new Set();
  function status() {
    const state = rendererStatus({diagnostic:window.__arpgSafe2D, state:window.__arpgThreeState,
      ready:!!R3, elapsed:performance.now()-begin});
    if (state === lastStatus) return;
    lastStatus = state;
    root.dataset.presentationStatus = state;
    gate.hidden = state === 'ready';
    if (gate.hidden) {
      for (const el of blockedChildren) el.inert = false;
      blockedChildren.clear();
    } else {
      for (const el of document.body.children) {
        if (el !== gate && !el.inert && !['SCRIPT','STYLE'].includes(el.tagName)) {
          el.inert = true; blockedChildren.add(el);
        }
      }
    }
  }
  status();
  setInterval(status, 200);
  // Gate is outside the transformed scene. Reduced motion is handled in CSS.
  wrap.classList.add('arpg-stage');
  const curtain = document.createElement('div');
  curtain.id = 'arpg-transition';
  curtain.setAttribute('aria-live','polite');
  curtain.innerHTML = '<div><span>Entrando en</span><strong></strong><small></small></div>';
  wrap.append(curtain);
  let animation = 0, timeout;
  function arrival(destination) {
    if (!R3 || window.__arpgThreeState !== 'ready') return;
    curtain.querySelector('strong').textContent = destination.title;
    curtain.querySelector('small').textContent = destination.subtitle;
    curtain.classList.remove('arrive');
    cancelAnimationFrame(animation);clearTimeout(timeout);
    // Restart even when two entrances occur within the same frame.
    void curtain.offsetWidth;
    animation = requestAnimationFrame(()=>{
      curtain.classList.add('arrive');
      timeout = setTimeout(()=>curtain.classList.remove('arrive'),800);
    });
  }
  const transition = createTransitionDirector(
    ()=>locationSnapshot(ZID,Q),arrival);
  loadZone = transition(loadZone);
  runQ = transition(runQ);
  startWorld = transition(startWorld);

  // Reuse the engine's cached primitive geometry and materials (3 extra meshes
  // per entrance). No changes to hitboxes, portal destinations or collision.
  const oldDoor = addDoor;
  addDoor = function(d) {
    const group = oldDoor(d);
    const {metal,glow}=portalColors(d.to);
    const ring=P('t',glow,0,.7,0,19,19,.5,{emissive:metal});
    ring.rotation.x=-Math.PI/2;
    group.add(ring,P('o',glow,0,5,22,2.8,5,2.8,{emissive:metal}),
      P('o',glow,0,5,-22,2.8,5,2.8,{emissive:metal}));
    return group;
  };
  function lightPalette() {
    if (!SC) return;
    for (const light of SC.children) {
      if (light.isHemisphereLight) {light.color.set('#d5e3f5');light.groundColor.set('#4a4654');}
      if (light.isDirectionalLight) light.color.set('#ffe1bb');
    }
  }
  const oldInit=init3;
  init3=function(...args){const result=oldInit.apply(this,args);lightPalette();return result;};
  if(R3){lightPalette();rebuild3();}

  function group(box,label,nodes) {
    if (!nodes.length) return;
    const details=document.createElement('details');
    details.className='arpg-menu-group';
    const heading=document.createElement('summary');
    heading.textContent=label;
    details.append(heading);
    box.append(details);
    for(const node of nodes) details.append(node);
  }
  function simplify(k) {
    const box=ov.querySelector('.bx');if(!box||box.dataset.arpgSimplified) return;
    box.dataset.arpgSimplified='1';
    if(k==='main'){
      const buttons=[...box.querySelectorAll('[data-a^="new:"]')];
      const labels=[...box.querySelectorAll(':scope > label')];
      group(box,'Nueva aventura',[...labels,...buttons]);
    }
    const dev=[...box.querySelectorAll('[data-a="adm"],[data-loot2-entry]')];
    const back=[...box.querySelectorAll(':scope > button')].filter(b=>b.textContent.includes('Volver al juego clásico'));
    group(box,'Desarrollo y pruebas',[...dev,...back]);
    if(k==='pause'){
      group(box,'Sesión',[...box.querySelectorAll('[data-a="stop"],[data-a="snd"],[data-a="main"]')]);
    }
  }
  const oldMenu=menu;
  menu=function(k,...args){const result=oldMenu.call(this,k,...args);if(k==='main'||k==='pause')simplify(k);return result;};
  if(ov.querySelector('[data-a^="new:"]'))simplify('main');

  // A single in-game journal for character, bag, build, quests, map and codex.
  // Contextual NPC/crafting panels keep their original functionality.
  const toolbar=document.createElement('nav');
  toolbar.className='arpg-journal-nav';toolbar.setAttribute('aria-label','Panel del aventurero');
  const buttons=new Map();
  for(const [key,label] of [['pj','Personaje'],['inv','Mochila'],['arb','Talentos'],['avn','Misiones'],['map','Mapa'],['cod','Códice'],['cmb','Cerrar']]){
    const b=document.createElement('button');b.type='button';b.className='s sm';b.textContent=label;
    b.onclick=()=>showTab(key);buttons.set(key,b);toolbar.append(b);
  }
  const oldClose=pn.firstElementChild;
  if(oldClose?.querySelector('button[onclick*="showTab"]'))oldClose.hidden=true;
  pn.prepend(toolbar);
  const oldTab=showTab;
  showTab=function(t,...args){
    const v=oldTab.call(this,t,...args);
    for(const [key,b] of buttons)b.setAttribute('aria-pressed',String(t===key));
    return v;
  };
  root.dataset.presentation='3d';
}
try {install();installModels();} catch(error) {
  // Presentation cannot silently switch the game to 2D.
  console.error('ARPG presentation',error);
}
