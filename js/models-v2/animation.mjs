// Pose channels are euler XYZ radians. Exporter and live game share this function.
// No root motion, damage event, or input writes.
export const CLIPS=Object.freeze({idle:{duration:2,loop:true},walk:{duration:.8,loop:true},attack:{duration:.4,loop:false},dodge:{duration:.35,loop:false},defeat:{duration:.8,loop:false}});
export const JOINTS=['torso','head','armR','forearmR','handR','armL','forearmL','handL','legR','shinR','footR','legL','shinL','footL'];
export function pose(clip,time,weapon=null){
  const cfg=CLIPS[clip];if(!cfg)throw new RangeError('Animación desconocida');
  const u=cfg.loop?((time%cfg.duration+cfg.duration)%cfg.duration)/cfg.duration:Math.max(0,Math.min(1,time/cfg.duration));
  const a=u*Math.PI*2,s=Math.sin(a),b=Math.sin(Math.PI*u);
  const out=Object.fromEntries(JOINTS.map(k=>[k,[0,0,0]]));
  // Elbows slightly bent in all resting/locomotion poses.
  out.forearmR[2]=.22;out.forearmL[2]=.22;
  if(clip==='idle'){out.torso[2]=s*.018;out.head[1]=s*.045;out.armR[0]=.08;out.armL[0]=-.08;if(weapon==='arco')out.armL[2]=.42;}
  if(clip==='walk'){
    out.legR[2]=s*.43;out.legL[2]=-s*.43;
    out.shinR[2]=Math.max(0,-s)*.45;out.shinL[2]=Math.max(0,s)*.45;
    out.armR[2]=-s*.35;out.armL[2]=s*.35;
    out.torso[2]=-.045;out.torso[1]=s*.065;out.head[1]=-s*.04;
  }
  if(clip==='attack'){
    if(weapon==='arco'){out.armL[2]=1.05*b;out.armR[2]=.8*b;out.forearmR[2]=.22+.7*b;out.torso[1]=-.32*b;}
    else if(['baculo','varita','guadana'].includes(weapon)){out.armR[2]=1.5*b;out.forearmR[2]=.22+.5*b;out.armL[2]=.5*b;out.torso[1]=.32*b;}
    else {out.armR[2]=1.3*b;out.armR[1]=-.85*b;out.forearmR[2]=.22+.5*b;out.torso[1]=.45*b;if(['garras','nudillos','mandoble','martillo'].includes(weapon))out.armL[2]=b*.9;}
  }
  if(clip==='dodge'){out.torso[2]=-.46*b;out.legR[2]=-.55*b;out.legL[2]=.55*b;out.shinR[2]=.48*b;out.shinL[2]=.48*b;out.armR[2]=.3*b;out.armL[2]=.3*b;}
  if(clip==='defeat'){out.torso[2]=-.7*u;out.legR[2]=.3*u;out.legL[2]=.3*u;out.shinR[2]=.85*u;out.shinL[2]=.85*u;out.armR[2]=-.3*u;out.armL[2]=-.3*u;out.head[2]=-.2*u;}
  return out;
}
export function quaternion([x,y,z]){
  const a=x/2,b=y/2,c=z/2,s1=Math.sin(a),c1=Math.cos(a),s2=Math.sin(b),c2=Math.cos(b),s3=Math.sin(c),c3=Math.cos(c);
  return [s1*c2*c3+c1*s2*s3,c1*s2*c3-s1*c2*s3,c1*c2*s3+s1*s2*c3,c1*c2*c3-s1*s2*s3];
}
