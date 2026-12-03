import '../presentation/main.mjs';
import {combatActive, liveLock, dodgeStatus, releaseInput, createDangerReader, targetStatus, dodgePose} from './combat.mjs';

function install() {
  if(!window.__ready || window.__arpgSafe2D)return;
  const danger=createDangerReader();
  const reduced=matchMedia('(prefers-reduced-motion: reduce)');
  let focusLost=false;
  const active=()=>combatActive({character:C,paused:PAUSE,hidden:document.hidden||focusLost,
    rendererState:R3?window.__arpgThreeState:'error'});
  let dodgeAt=-Infinity,dodgeCharacter=null,visualFailed=false;
  const release=()=>{releaseInput(K,C,cv);JS=null;HOV.hold=0;GPon=false;};
  const resetScene=()=>{release();danger.reset();dodgeAt=-Infinity;dodgeCharacter=null;if(C)C.lock=null;};

  // Keyboard, pointer and gamepad must not leave stale movement after leaving play.
  window.addEventListener('blur',()=>{focusLost=true;release();});
  window.addEventListener('focus',()=>{focusLost=false;});
  window.addEventListener('gamepaddisconnected',release);
  document.addEventListener('visibilitychange',()=>{if(document.hidden)release();});
  cv.addEventListener('lostpointercapture',ev=>{if(cv.dn||JS?.id===ev.pointerId)release();});
  window.addEventListener('keydown',ev=>{
    if(REMAP)return; // options own their remapping input
    const editable=ev.target?.closest?.('input,select,textarea,[contenteditable="true"]');
    if(editable){release();ev.stopImmediatePropagation();return;}
    const k=ev.key.length>1?ev.key:ev.key.toLowerCase();
    // Do not block the original menu/diary keys or accessibility navigation.
    const move=['w','a','s','d','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(mv(k));
    const action=[KB.s1,KB.s2,KB.s3,KB.s4,KB.s5,KB.s6,KB.r,KB.q].includes(k);
    // Space on a focused control belongs to native button activation.
    if(k===' '&&ev.target?.closest?.('button,summary')){ev.stopImmediatePropagation();return;}
    if(!active()&&(move||action)){release();ev.preventDefault();ev.stopImmediatePropagation();}
  },true);

  const oldCast=cast;
  cast=function(...args){if(active())return oldCast.apply(this,args);};
  const oldRoll=roll;
  roll=function(...args){
    if(!active()||C.rc>0)return;
    const before=C;
    const result=oldRoll.apply(this,args);
    if(C===before&&C.rc>0){dodgeAt=performance.now();dodgeCharacter=C;}
    return result;
  };
  const oldPoll=gpPoll;
  gpPoll=function(...args){
    if(focusLost||document.hidden){release();return;}
    const value=oldPoll.apply(this,args);
    if(!active())release();
    return value;
  };
  const oldMenu=menu;
  menu=function(...args){const was=PAUSE;const value=oldMenu.apply(this,args);if(PAUSE||was)release();return value;};
  const oldTab=showTab;
  showTab=function(...args){const was=PAUSE;const value=oldTab.apply(this,args);if(PAUSE||was)release();return value;};
  const oldLoad=loadZone;
  loadZone=function(...args){const v=oldLoad.apply(this,args);resetScene();return v;};
  const oldRun=runQ;
  runQ=function(...args){const v=oldRun.apply(this,args);resetScene();return v;};

  // An enemy from a previous cached zone must never remain an attack target.
  const oldNearest=nearest;
  nearest=function(...args){
    if(C?.lock&&!liveLock(C.lock,E))C.lock=null;
    return oldNearest.apply(this,args);
  };
  const oldAnimate=animate3;
  animate3=function(...args){
    const v=oldAnimate.apply(this,args);
    if(PL?.g&&C===dodgeCharacter&&active())PL.g.rotation.z+=dodgePose(performance.now()-dodgeAt,reduced.matches);
    return v;
  };

  const button=document.querySelector('#kb [data-k=" "]');
  if(button){
    // Use the exact same action as the keyboard/mando, irrespective of key remapping.
    button.removeAttribute('data-k');
    button.id='arpg-dodge';
    button.type='button';
    button.onclick=()=>roll();
    button.setAttribute('aria-label','Esquivar');
  }
  let lastText;
  function updateDodge(){
    if(!button)return;
    const state=dodgeStatus(C,active());
    const label=state.text;
    if(label!==lastText){button.textContent=label;lastText=label;}
    button.disabled=!state.ready;
    button.classList.toggle('arpg-dodge-ready',state.ready);
  }

  function drawFeedback(){
    if(!active())return;
    const hazards=danger.read(TG,C,pr,W,H);
    const target=nearest();
    const indicator=targetStatus(target,C,pr,target===C.lock,W,H);
    cx.save();
    try{
      cx.setTransform(1,0,0,1,0,0);
      // Keep the existing top/minimap and bottom ability HUD unobstructed.
      cx.beginPath();cx.rect(0,76,W,H-176);cx.clip();
      if(indicator){
        const {x,y,rx,ry,locked,inRange}=indicator;
        cx.strokeStyle=inRange?'#f4d399':'#c3d9ee';
        cx.lineWidth=locked?2.6:1.8;
        cx.setLineDash(locked?[]:[4,3]);
        cx.beginPath();cx.ellipse(x,y,rx,ry,0,0,Math.PI*2);cx.stroke();
        cx.setLineDash([]);
      }
      for(const h of hazards){
        // Exact projected danger radius and remaining simulated time; no new attack.
        cx.strokeStyle=h.inside?'#fff0b0':'#ffbe89';
        cx.lineWidth=h.inside?3:1.8;
        cx.setLineDash([5,3]);
        cx.beginPath();cx.ellipse(h.x,h.y,h.rx,h.ry,0,0,Math.PI*2);cx.stroke();
        cx.setLineDash([]);
        cx.strokeStyle='#ffe1ac';
        cx.lineWidth=3;
        cx.beginPath();cx.ellipse(h.x,h.y,h.rx,h.ry,0,-Math.PI/2,-Math.PI/2+Math.PI*2*h.progress);cx.stroke();
      }
      const threat=hazards.find(h=>h.inside);
      if(threat){
        cx.font='bold 11px system-ui,sans-serif';cx.textAlign='center';
        const label='SALÍ DEL ÁREA · '+(Math.ceil(threat.remaining*10)/10).toFixed(1)+' s';
        const w=cx.measureText(label).width+16;
        cx.fillStyle='#18141a';cx.fillRect(W/2-w/2,H/2+26,w,20);
        cx.fillStyle='#ffe0ab';cx.fillText(label,W/2,H/2+40);
      }
    }finally{cx.restore();}
  }
  const oldDraw=draw;
  draw=function(...args){
    const v=oldDraw.apply(this,args);
    // Do not allow an optional visual effect failure to break the main loop.
    if(!visualFailed)try{
      updateDodge();
      if(reduced.matches)wrap.style.transform='';
      drawFeedback();
    }catch(error){visualFailed=true;console.error('ARPG combat feedback',error);}
    return v;
  };
  updateDodge();
  document.documentElement.dataset.combatPresentation='v1';
}
try{install();}catch(error){console.error('ARPG combat integration',error);}
