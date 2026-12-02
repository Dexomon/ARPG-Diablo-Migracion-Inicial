import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';
import {rendererStatus, locationSnapshot, createTransitionDirector, portalColors, STARTUP_TIMEOUT} from '../../js/presentation/scene.mjs';
const read=path=>readFileSync(new URL('../../'+path,import.meta.url),'utf8');

test('renderer: 3D obligatorio, diagnóstico explícito, timeout recuperable y pérdida de contexto',()=>{
  const check=(state,ready,elapsed=0,diagnostic=false)=>rendererStatus({state,ready,elapsed,diagnostic});
  assert.equal(check('loading',false),'loading');
  assert.equal(check('loading',false,STARTUP_TIMEOUT),'timeout');
  assert.equal(check('timeout',false),'timeout');
  assert.equal(check('warming',true),'loading');
  assert.equal(check('ready',true,STARTUP_TIMEOUT),'ready');
  assert.equal(check('ready',false),'error');
  assert.equal(check('error',false),'error');
  assert.equal(check('error',false,0,true),'diagnostic');
});
test('boot: ignora el antiguo flag automático sin modificar guardados',()=>{
  for(const [search,diagnostic] of [['',false],['?loot2=1',false],['?safe2d=1&loot2=1',true]]){
    const html={dataset:{}}, callbacks={};
    const w={addEventListener:(name,cb)=>callbacks[name]=cb};
    const localStorage={getItem:()=>{throw Error('no leer flag anterior')},setItem:()=>{throw Error('no persistir flag')}};
    vm.runInNewContext(read('js/boot.js'),{window:w,location:{search},URLSearchParams,document:{documentElement:html},localStorage});
    assert.equal(w.__arpgSafe2D,diagnostic);
    assert.equal(html.dataset.renderer,diagnostic?'diagnostic':'loading');
    const event={key:'w',preventDefault(){this.prevented=true},stopImmediatePropagation(){this.stopped=true}};
    callbacks.keydown(event);assert.equal(!!event.stopped,!diagnostic);
  }
});
test('transiciones anidadas: mostrar destino real una sola vez, sin alterar retorno',()=>{
  let zone='town',q={zone:1,zn:'Refugio'};const arrivals=[];
  const wrap=createTransitionDirector(()=>locationSnapshot(zone,q),d=>arrivals.push(d));
  const load=wrap(function(z){zone=z;q.zn='Bosque';return this;});
  const run=wrap(()=>load.call('token','f0'));
  const start=wrap(()=>run());
  assert.equal(start(),'token');assert.equal(arrivals.length,1);assert.equal(arrivals[0].title,'Bosque');
  start();assert.equal(arrivals.length,1);
  q={zone:1,zn:'Archipiélago'};const island=wrap(()=>{zone='w0';q.zn='Isla desconocida';});
  island();assert.equal(arrivals.at(-1).title,'Isla desconocida');
  const floor=wrap(()=>{zone='d0';q.zn='Piso 1'});floor();
  const next=wrap(()=>{q.zn='Piso 2'});next();assert.equal(arrivals.at(-1).title,'Piso 2');
});
test('transiciones: no reportar éxito si falla la operación, misma fisura no repite',()=>{
  let q={txt:'Refugio'};const results=[];
  const wrap=createTransitionDirector(()=>locationSnapshot('town',q),d=>results.push(d.title));
  const fail=wrap(()=>{throw Error('falló');});assert.throws(fail,/falló/);assert.deepEqual(results,[]);
  const enter=wrap(()=>{q={txt:'Fisura 5'}});enter();assert.deepEqual(results,['Fisura 5']);
  wrap(()=>{})();assert.equal(results.length,1);
});
test('portales: contraste semántico estable sin modificar destinos',()=>{
  assert.notDeepEqual(portalColors('town'),portalColors('l2'));
  assert.deepEqual(portalColors('f2'),portalColors('c3'));
  assert.ok(portalColors(undefined).glow);
});
test('contrato de integración: orden, ausencia de selector 2D y detención de simulación',()=>{
  const html=read('index.html'),main=read('js/main.js');
  assert.ok(html.indexOf('arpg-render-status')<html.indexOf('js/main.js'));
  assert.ok(html.indexOf('js/game-v2/bridge.mjs')<html.indexOf('js/presentation/main.mjs'));
  assert.ok(!main.includes("data-a='g3d'"));
  assert.match(main,/if\(!window.__arpgSafe2D&&!R3\)\{last=now;requestAnimationFrame\(loop\);return\}/);
  assert.match(main,/s3.onerror=.*__arpgSetRendererState\('error'\)/);
  assert.match(main,/webglcontextlost.*__arpgSetRendererState\('error'\)/);
});
