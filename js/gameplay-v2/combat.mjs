// ARPG-008B1: read the real engine state, never simulate damage or cooldowns.
const finite = Number.isFinite;
const clamp01 = n => Math.max(0, Math.min(1, n));

export function combatActive({character, paused, hidden, rendererState}) {
  return !!(character?.on && !character.dead && !paused && !hidden && rendererState === 'ready');
}
export function liveLock(lock, enemies) {
  return !!(lock && !lock.dead && enemies.includes(lock));
}
export function dodgeStatus(character, active) {
  const remaining = finite(character?.rc) ? Math.max(0, character.rc) : 0;
  return {ready:!!active && remaining === 0, remaining,
    text:remaining > 0 ? 'Esquiva · '+(Math.ceil(remaining*10)/10).toFixed(1)+' s' : 'Esquiva · lista'};
}
export function releaseInput(keys, character, canvas) {
  for (const key of Object.keys(keys)) keys[key] = false;
  if (character) character.tgt = null;
  if (canvas) canvas.dn = 0;
  // Channelled skills end through the existing zoneTick once their key is released.
}
export function projectedCircle(x,y,r,project) {
  if (![x,y,r].every(finite) || r<=0) return null;
  const [px,py]=project(x,y);
  const [ax,ay]=project(x+r,y);
  const [bx,by]=project(x,y+r);
  // Axis-aligned isometric projection (also follows the game's current zoom).
  const rx=Math.hypot(ax-px,bx-px),ry=Math.hypot(ay-py,by-py);
  return [px,py,rx,ry].every(finite)&&rx>0&&ry>0?{x:px,y:py,rx,ry}:null;
}
export function createDangerReader() {
  let initial = new WeakMap();
  return {
    reset(){initial=new WeakMap();},
    read(telegraphs,player,project,width,height){
      const visible=[];
      for (const g of telegraphs) {
        // TG.fx is an allied/non-damaging effect; only actual pending damage is shown.
        if (!g || g.fx || !(g.dmg>0) || !finite(g.t) || g.t<=0) continue;
        if(!initial.has(g))initial.set(g,g.t);
        const circle=projectedCircle(g.x,g.y,g.r,project);
        if (!circle) continue;
        const {x,y,rx,ry}=circle;
        if(x+rx<0||x-rx>width||y+ry<0||y-ry>height)continue;
        const inside=Math.hypot(player.x-g.x,player.y-g.y)<g.r;
        visible.push({...circle,inside,remaining:g.t,progress:clamp01(1-g.t/initial.get(g))});
      }
      // Render urgent areas before distant decoration and cap per-frame overhead.
      visible.sort((a,b)=>Number(b.inside)-Number(a.inside)||a.remaining-b.remaining);
      return visible.slice(0,24);
    }
  };
}
export function targetStatus(target,player,project,locked,width,height) {
  if(!target || target.dead || !finite(target.hp) || !(target.hp>0) || !(target.r>0))return null;
  const circle=projectedCircle(target.x,target.y,target.r+5,project);
  if(!circle || circle.x+circle.rx<0 || circle.x-circle.rx>width ||
      circle.y+circle.ry<0 || circle.y-circle.ry>height)return null;
  return {...circle,locked:!!locked,
    inRange:Math.hypot(player.x-target.x,player.y-target.y)<player.rg+target.r};
}
// Cosmetic pose only; no movement, invulnerability, or hitbox writes.
export function dodgePose(elapsed,reducedMotion) {
  if(reducedMotion || !finite(elapsed)||elapsed<0||elapsed>=220)return 0;
  return Math.sin(elapsed/220*Math.PI)*.24;
}
