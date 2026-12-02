window.__arpgLoot2Mode=new URLSearchParams(location.search).get('loot2')==='1';window.__arpgSaveKey=window.__arpgLoot2Mode?'arpg-fase5-loot2-exp-v1':'arpg-fase5';
window.__arpgSafe2D=new URLSearchParams(location.search).get('safe2d')==='1';
window.__arpgThreeState=window.__arpgSafe2D?'diagnostic':'loading';
if(document.documentElement)document.documentElement.dataset.renderer=window.__arpgSafe2D?'diagnostic':'loading';
window.__arpgSetRendererState=function(state){window.__arpgThreeState=state;if(document.documentElement)document.documentElement.dataset.renderer=state;const gate=document.getElementById?.('arpg-render-status');if(gate)gate.hidden=state==='ready'||state==='diagnostic'};
window.__ready=0;
window.setTimeout?.(()=>{if(['loading','warming'].includes(window.__arpgThreeState))window.__arpgSetRendererState('timeout')},15000);
window.addEventListener('keydown',function(e){if(!['diagnostic','ready'].includes(window.__arpgThreeState)&&!e.target?.closest?.('#arpg-render-status,#arpg-boot-error')){if(e.key!=='Tab')e.preventDefault();e.stopImmediatePropagation()}},true);
window.addEventListener('error',function(e){if(window.__ready)return;var d=document.createElement('div');d.id='arpg-boot-error';d.style.cssText='position:fixed;left:0;top:0;right:0;bottom:0;z-index:300;background:#1a0000;color:#fff;padding:16px;font:13px monospace;overflow:auto';d.innerHTML='<b>Error al iniciar el juego</b><br>'+(e.message||'')+' (linea '+e.lineno+')<br><br><button onclick="location.reload()">Reintentar</button> <button onclick="if(!confirm(&quot;¿Borrar la partida activa?&quot;))return;try{localStorage.removeItem(window.__arpgSaveKey)}catch(x){};location.reload()">Borrar partida y reiniciar</button>';document.body.appendChild(d)})
