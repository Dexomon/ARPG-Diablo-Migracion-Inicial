// Sólo encadena las funciones finales del motor clásico. El controlador nunca llama al motor.
export function installRewardHooks(api,controller){
  const attempt=fn=>{try{return fn();}catch(e){api.error(e);return null;}};
  const maybeTag=e=>{
    if(api.eligibleZone())attempt(()=>controller.registerEnemy(e));
    return e;
  };
  for(const key of ['mk','mkT']){
    const original=api[key];api[key]=function(...args){return maybeTag(original.apply(this,args));};
  }
  const load=api.loadZone;
  api.loadZone=function(...args){
    const value=load.apply(this,args);
    if(api.eligibleZone())for(const e of api.enemies())maybeTag(e);
    return value;
  };
  const kill=api.kill;
  api.kill=function(e,...args){
    // Capturar antes: una baja válida requiere transición de un enemigo vivo, presente y con HP agotado.
    const q=api.quest(),eligible=api.activeEnemy(e),zone=api.eligibleZone();
    const source=e?.boss?'jefe':e?.mini?'minijefe':e?.el?'élite':'normal';
    const value=kill.call(this,e,...args);
    if(eligible&&e.dead)attempt(()=>{
      if(q&&!zone)controller.guardian(q,e);
      else if(zone){const r=controller.killEnemy(e,source);if(r)api.reward(r);}
    });
    return value;
  };
  const rift=api.riftQ;
  api.riftQ=function(tier,...args){
    const before=api.quest(),value=rift.call(this,tier,...args),q=api.quest();
    if(q&&q!==before&&api.isRift(q))attempt(()=>controller.registerRift(q,tier));
    return value;
  };
  const end=api.end;
  api.end=function(win,...args){
    const q=api.quest(),value=end.call(this,win,...args);
    if(q)attempt(()=>{const r=controller.finishRift(q,!!win);if(r)api.reward(r);});
    return value;
  };
}
