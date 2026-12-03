import test from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';
import {readFileSync} from 'node:fs';
import * as combat from '../../js/gameplay-v2/combat.mjs';
const read=p=>readFileSync(new URL('../../'+p,import.meta.url),'utf8');
const pr=(x,y)=>[180+.8*(x-y),200+.4*(x+y)];

test('active guard: only live, unpaused, visible 3D session',()=>{
  const good={character:{on:true},paused:false,hidden:false,rendererState:'ready'};
  assert.equal(combat.combatActive(good),true);
  for(const change of [{paused:true},{hidden:true},{rendererState:'warming'},{rendererState:'error'},{character:{on:true,dead:true}},{character:null}])
    assert.equal(combat.combatActive({...good,...change}),false);
});
test('dodge status mirrors actual cooldown and respects pause',()=>{
  assert.deepEqual(combat.dodgeStatus({rc:1.01},true),{ready:false,remaining:1.01,text:'Esquiva · 1.1 s'});
  assert.equal(combat.dodgeStatus({rc:0},true).ready,true);
  assert.equal(combat.dodgeStatus({rc:0},false).ready,false);
  assert.equal(combat.dodgeStatus({},true).remaining,0);
});
test('input release clears held keys and pointer, not mechanics or channel state',()=>{
  const keys={w:true,'1':true,ArrowLeft:true},c={tgt:[1,2],hp:100,rc:1,chn:0},cv={dn:1};
  combat.releaseInput(keys,c,cv);
  assert.deepEqual(keys,{w:false,'1':false,ArrowLeft:false});
  assert.deepEqual(c,{tgt:null,hp:100,rc:1,chn:0});
  assert.equal(cv.dn,0);
});
test('target lock must reference a live entity in current zone',()=>{
  const e={hp:10};assert.equal(combat.liveLock(e,[e]),true);
  assert.equal(combat.liveLock(e,[{hp:10}]),false);
  e.dead=true;assert.equal(combat.liveLock(e,[e]),false);
});
test('projection uses actual isometric zoom and danger radius',()=>{
  const p=combat.projectedCircle(0,0,10,pr);
  assert.equal(p.x,180);assert.equal(p.y,200);
  assert.ok(Math.abs(p.rx-8*Math.SQRT2)<1e-9);
  assert.ok(Math.abs(p.ry-4*Math.SQRT2)<1e-9);
  assert.equal(combat.projectedCircle(0,0,0,pr),null);
  assert.equal(combat.projectedCircle(NaN,0,10,pr),null);
});
test('hazard reader keeps actual simulation time, excludes allied and off-screen zones',()=>{
  const reader=combat.createDangerReader(),player={x:0,y:0};
  const threat={x:1,y:1,r:10,dmg:15,t:1.2},ally={x:0,y:0,r:10,t:1,fx:1,dmg:20};
  const distant={x:2000,y:0,r:10,dmg:1,t:.1};
  const first=reader.read([threat,ally,distant],player,pr,360,400);
  assert.equal(first.length,1);assert.equal(first[0].inside,true);assert.equal(first[0].progress,0);
  threat.t=.6;const before={...threat};const second=reader.read([threat],player,pr,360,400);
  assert.equal(second[0].progress,.5);assert.deepEqual(threat,before);
  player.x=11;assert.equal(reader.read([threat],player,pr,360,400)[0].inside,false);
  reader.reset();assert.equal(reader.read([threat],player,pr,360,400)[0].progress,0);
});
test('hazards: prioritizes inside, then imminent; bounded at 24',()=>{
  const list=Array.from({length:70},(_,i)=>({x:30,y:0,r:5,dmg:1,t:1+i}));
  const inside={x:0,y:0,r:15,dmg:2,t:60};
  const found=combat.createDangerReader().read([...list,inside],{x:0,y:0},pr,360,400);
  assert.equal(found.length,24);assert.ok(found[0].inside);assert.equal(found[1].remaining,1);
});
test('range indicator uses strict original melee/autoattack threshold',()=>{
  const target={x:60,y:0,r:10,hp:20};
  assert.equal(combat.targetStatus(target,{x:0,y:0,rg:50},pr,true,360,400).inRange,false);
  assert.equal(combat.targetStatus(target,{x:1,y:0,rg:50},pr,true,360,400).inRange,true);
  assert.equal(combat.targetStatus({...target,dead:true},{x:0,y:0,rg:50},pr,true,360,400),null);
});
test('dodge pose is bounded, short and respects reduced motion',()=>{
  assert.ok(Math.abs(combat.dodgePose(110,false)-.24)<1e-9);
  for(const x of [-1,220,1000,NaN])assert.equal(combat.dodgePose(x,false),0);
  assert.equal(combat.dodgePose(110,true),0);
});

test('real bridge in mock engine: action guards, input reset, stale target, rendering and direct dodge',()=>{
  const events={},docEvents={},canvasEvents={},calls={cast:0,roll:0,draw:0,poll:0,arc:0};
  const button={classList:{toggle(){}},removeAttribute(){},setAttribute(){},textContent:''};
  const cx=new Proxy({measureText:s=>({width:s.length*6})},{get(o,k){return k in o?o[k]:(...args)=>{if(k==='ellipse')calls.arc++}}});
  const el={dn:1,addEventListener:(n,cb)=>canvasEvents[n]=cb};
  const enemy={x:20,y:5,r:5,hp:10};
  const context={...combat,window:{__ready:1,__arpgThreeState:'ready',addEventListener:(n,cb)=>events[n]=cb},
    document:{hidden:false,documentElement:{dataset:{}},querySelector:()=>button,addEventListener:(n,cb)=>docEvents[n]=cb},
    C:{on:1,rc:0,rg:50,x:0,y:0,hp:100,tgt:[10,10]},K:{w:true},cv:el,R3:{},PAUSE:false,
    JS:{id:5},HOV:{hold:1},GPon:true,REMAP:null,KB:{r:' ',q:'q',s1:'1'},mv:k=>k,
    E:[enemy],TG:[{x:0,y:0,r:10,dmg:2,t:1}],pr,W:360,H:400,
    PL:{g:{rotation:{z:0}}},wrap:{style:{}},cx,matchMedia:()=>({matches:false}),
    performance:{now:()=>1000},console,
    cast(){calls.cast++},roll(){calls.roll++;context.C.rc=2.5},gpPoll(){calls.poll++;context.K.w=true},
    menu(k){context.PAUSE=!!k},showTab(t){context.PAUSE=t!=='cmb'},
    loadZone(){context.E=[]},runQ(){context.C={...context.C,lock:enemy}},
    nearest(){return context.C.lock??context.E[0]},animate3(){context.PL.g.rotation.z=0},
    draw(){calls.draw++}};
  const src=read('js/gameplay-v2/bridge.mjs').replace(/^import .*;\s*$/gm,'');
  vm.runInNewContext(src,context);
  assert.equal(context.document.documentElement.dataset.combatPresentation,'v1');
  context.cast(0);assert.equal(calls.cast,1);
  button.onclick();assert.equal(calls.roll,1);
  context.draw();assert.equal(button.disabled,true);assert.ok(calls.arc>=3);
  button.onclick();assert.equal(calls.roll,1);
  context.C.rc=0;context.menu('pause');
  assert.equal(context.K.w,false);assert.equal(context.C.tgt,null);assert.equal(context.JS,null);
  context.cast(0);context.roll();assert.equal(calls.cast,1);assert.equal(calls.roll,1);
  context.gpPoll();assert.equal(context.K.w,false);
  context.menu();context.C.lock=enemy;context.loadZone('f0');assert.equal(context.C.lock,null);
  context.C.lock=enemy;assert.equal(context.nearest(),undefined);assert.equal(context.C.lock,null);
  context.K.w=true;events.blur();assert.equal(context.K.w,false);
  context.window.__arpgThreeState='error';context.cast(0);assert.equal(calls.cast,1);
});
test('integration loads after 008A and keeps original engine untouched',()=>{
  const html=read('index.html');assert.ok(html.indexOf('js/gameplay-v2/bridge.mjs')>html.indexOf('js/presentation/main.mjs'));
  assert.match(read('js/gameplay-v2/bridge.mjs'),/window\.__arpgSafe2D\)return/);
});
