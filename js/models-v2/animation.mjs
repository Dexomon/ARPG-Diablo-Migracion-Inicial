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

export const CREATURE_CLIPS=Object.freeze({
  idle:{duration:2,loop:true},
  walk:{duration:.9,loop:true},
  attack:{duration:.5,loop:false},
  hit:{duration:.35,loop:false},
  defeat:{duration:.9,loop:false}
});

export const RIG_JOINTS=Object.freeze({
  biped:[...JOINTS],
  heavy:[...JOINTS],
  floating:['torso','head','armR','forearmR','handR','armL','forearmL','handL','skirt','halo'],
  arachnid:['torso','head','abdomen','fangR','fangL','legR1','legR2','legR3','legR4','legL1','legL2','legL3','legL4'],
  dragon:['torso','neck','head','jaw','wingR','wingL','tail1','tail2','legR','legL','armR','armL']
});

export const CREATURE_JOINTS=Object.freeze([...new Set(Object.values(RIG_JOINTS).flat())]);

export function creaturePose(rig,clip,time){
  const joints=RIG_JOINTS[rig];if(!joints)throw new RangeError('Rig desconocido: '+rig);
  const cfg=CREATURE_CLIPS[clip];if(!cfg)throw new RangeError('Animación desconocida: '+clip);
  const u=cfg.loop?((time%cfg.duration+cfg.duration)%cfg.duration)/cfg.duration:Math.max(0,Math.min(1,time/cfg.duration));
  const a=u*Math.PI*2,s=Math.sin(a),c=Math.cos(a),b=Math.sin(Math.PI*u);
  const out=Object.fromEntries(joints.map(k=>[k,[0,0,0]]));

  if(rig==='biped'||rig==='heavy'){
    const k=rig==='heavy'?.78:1;
    out.forearmR[2]=.24;out.forearmL[2]=.24;
    if(clip==='idle'){out.torso[2]=s*.025*k;out.head[1]=s*.05;out.armR[0]=.1;out.armL[0]=-.1;}
    else if(clip==='walk'){
      out.legR[2]=s*.42*k;out.legL[2]=-s*.42*k;
      out.shinR[2]=Math.max(0,-s)*.42*k;out.shinL[2]=Math.max(0,s)*.42*k;
      out.armR[2]=-s*.34*k;out.armL[2]=s*.34*k;
      out.torso[2]=-.05*k;out.torso[1]=s*.07*k;out.head[1]=-s*.04;
    }else if(clip==='attack'){
      out.torso[1]=.48*b;out.torso[2]=-.16*b;
      out.armR[2]=1.45*b;out.armR[1]=-.7*b;out.forearmR[2]=.24+.5*b;
      out.armL[2]=.65*b;out.head[2]=.12*b;
    }else if(clip==='hit'){
      out.torso[2]=.28*b;out.head[2]=.35*b;out.armR[2]=-.45*b;out.armL[2]=-.45*b;
    }else if(clip==='defeat'){
      out.torso[2]=-.85*u;out.head[2]=-.3*u;
      out.legR[2]=.35*u;out.legL[2]=.35*u;out.shinR[2]=.9*u;out.shinL[2]=.9*u;
      out.armR[2]=-.4*u;out.armL[2]=-.4*u;
    }
    return out;
  }

  if(rig==='floating'){
    out.forearmR[2]=.35;out.forearmL[2]=.35;
    if(clip==='idle'){
      out.torso[2]=s*.03;out.head[1]=s*.06;out.skirt[2]=-s*.05;out.halo[0]=a;
      out.armR[2]=.15+c*.06;out.armL[2]=.15-c*.06;
    }else if(clip==='walk'){
      out.torso[2]=-.18;out.skirt[2]=.22+s*.08;out.halo[0]=a*2;
      out.armR[2]=-.25+s*.12;out.armL[2]=-.25-s*.12;out.head[2]=.12;
    }else if(clip==='attack'){
      out.torso[2]=-.22*b;out.armR[2]=1.4*b;out.armL[2]=1.4*b;
      out.forearmR[2]=.35+.5*b;out.forearmL[2]=.35+.5*b;out.halo[2]=b*.8;
    }else if(clip==='hit'){
      out.torso[2]=.32*b;out.head[2]=.38*b;out.halo[0]=b*1.2;out.armR[2]=-.4*b;out.armL[2]=-.4*b;
    }else if(clip==='defeat'){
      out.torso[2]=-.65*u;out.head[2]=-.45*u;out.skirt[2]=.5*u;
      out.armR[2]=-.8*u;out.armL[2]=-.8*u;out.halo[2]=1.4*u;
    }
    return out;
  }

  if(rig==='arachnid'){
    if(clip==='idle'){
      out.abdomen[2]=s*.05;out.head[2]=-s*.04;out.fangR[1]=s*.12;out.fangL[1]=-s*.12;
      for(let i=1;i<=4;i++){out['legR'+i][2]=s*.04*(i%2?1:-1);out['legL'+i][2]=-s*.04*(i%2?1:-1);}
    }else if(clip==='walk'){
      out.abdomen[2]=s*.06;out.torso[0]=s*.05;
      for(let i=1;i<=4;i++){
        const p=i%2?s:-s;
        out['legR'+i][1]=p*.32;out['legR'+i][0]=Math.max(0,p)*.22;
        out['legL'+i][1]=p*.32;out['legL'+i][0]=-Math.max(0,-p)*.22;
      }
    }else if(clip==='attack'){
      out.torso[2]=.25*b;out.abdomen[2]=-.18*b;
      out.fangR[1]=.45*b;out.fangL[1]=-.45*b;
      out.legR1[2]=.55*b;out.legL1[2]=.55*b;out.legR1[0]=.4*b;out.legL1[0]=-.4*b;
    }else if(clip==='hit'){
      out.torso[2]=.22*b;out.abdomen[2]=.25*b;out.head[2]=.25*b;
      for(let i=1;i<=4;i++){out['legR'+i][0]=-.22*b;out['legL'+i][0]=.22*b;}
    }else if(clip==='defeat'){
      out.torso[2]=-.35*u;out.abdomen[2]=-.25*u;
      for(let i=1;i<=4;i++){out['legR'+i][0]=-.75*u;out['legL'+i][0]=.75*u;}
    }
    return out;
  }

  if(rig==='dragon'){
    if(clip==='idle'){
      out.torso[2]=s*.02;out.neck[2]=s*.06;out.head[2]=-s*.05;out.jaw[2]=-.08-s*.06;
      out.wingR[0]=s*.12;out.wingL[0]=-s*.12;out.tail1[1]=s*.15;out.tail2[1]=c*.2;
    }else if(clip==='walk'){
      out.torso[0]=s*.04;out.neck[2]=-.08+s*.06;out.wingR[0]=s*.25;out.wingL[0]=-s*.25;
      out.legR[2]=s*.36;out.legL[2]=-s*.36;out.armR[2]=-s*.32;out.armL[2]=s*.32;
      out.tail1[1]=s*.22;out.tail2[1]=-s*.28;
    }else if(clip==='attack'){
      out.neck[2]=-.35*b;out.head[2]=.28*b;out.jaw[2]=-.55*b;
      out.wingR[0]=-.55*b;out.wingL[0]=.55*b;out.tail1[2]=.2*b;
    }else if(clip==='hit'){
      out.neck[2]=.32*b;out.head[2]=.35*b;out.jaw[2]=-.3*b;
      out.wingR[0]=.3*b;out.wingL[0]=-.3*b;
    }else if(clip==='defeat'){
      out.torso[2]=-.5*u;out.neck[2]=-.65*u;out.head[2]=-.35*u;out.jaw[2]=-.4*u;
      out.wingR[0]=.85*u;out.wingL[0]=-.85*u;out.tail1[2]=-.2*u;
    }
    return out;
  }

  return out;
}
