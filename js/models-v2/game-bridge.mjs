import {characterModel,CLASS_MODELS,classId,TWO_HANDED} from './catalog.mjs';
import {createModelFactory,applyPose} from './runtime.mjs';

// Explicit preview only. Doesn't touch damage, hitboxes, inputs, save or old models.
export function installModels(){
  if(!window.__ready||window.__arpgSafe2D||new URLSearchParams(location.search).get('models')!=='1')return false;
  const appearanceKey=()=>JSON.stringify([S.cc?.cloth,S.cc?.hair,S.cc?.skin]);
  let factory,api,previous,rollAt=-Infinity,defeatAt=-Infinity;
  const oldMk=mkPl;
  mkPl=function(c,...args){
    const id=classId(c);if(!Object.hasOwn(CLASS_MODELS,id))return oldMk.call(this,c,...args);
    try{
      if(api!==THREE){api=THREE;factory=createModelFactory(THREE);}
      const own=c===S.cls,def=CLASS_MODELS[id];
      const wt=own?(S.eq.arma?.wt??null):def.weapon;
      const ot=own?(S.eq.off?.ot??null):null;
      if(wt!==null&&!def.weapons.includes(wt)||ot!==null&&(!def.off.includes(ot)||TWO_HANDED.includes(wt)))return oldMk.call(this,c,...args);
      const model=factory.create(characterModel(id,{weapon:wt,off:ot,skin:own?S.skin:0,appearance:own?S.cc:null}));
      const root=new THREE.Group();
      root.add(model,P('c','#000',0,.3,0,11,.2,11,{transparent:true,opacity:.4}));
      root.userData.articulated=model;root.userData.appearanceKey=own?appearanceKey():null;
      return root;
    }catch(e){console.warn('ARPG model preview fallback',e);return oldMk.call(this,c,...args);}
  };
  const oldAnimate=animate3;
  animate3=function(...args){
    const v=oldAnimate.apply(this,args);
    const m=PL?.g?.userData?.articulated;
    if(!m||!C)return v;
    if(PL.g.userData.appearanceKey!==appearanceKey())PL.cls=null;
    const now=performance.now()/1000;
    if(!previous||previous.character!==C||previous.model!==m){
      previous={character:C,model:m,x:C.x,y:C.y,rc:C.rc||0};rollAt=defeatAt=-Infinity;
    }
    const moving=Math.hypot(C.x-previous.x,C.y-previous.y)>.2;
    if((C.rc||0)>previous.rc+.2)rollAt=now;
    if(C.dead&&defeatAt===-Infinity)defeatAt=now;
    if(!C.dead)defeatAt=-Infinity;
    if(C.dead)applyPose(m,'defeat',now-defeatAt);
    else if(now-rollAt<.35)applyPose(m,'dodge',now-rollAt);
    else if(PL.atk>0)applyPose(m,'attack',Math.max(0,.4-PL.atk));
    else applyPose(m,moving&&!PAUSE?'walk':'idle',now);
    previous={character:C,model:m,x:C.x,y:C.y,rc:C.rc||0};
    return v;
  };
  // Recreate only the player visual on next render; engine continues normally.
  if(PL)PL.cls=null;
  document.documentElement.dataset.modelPreview='v2';
  return true;
}
