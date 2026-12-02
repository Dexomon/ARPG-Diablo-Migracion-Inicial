import test from 'node:test';
import assert from 'node:assert/strict';
import vm from 'node:vm';
import { readFileSync } from 'node:fs';
import { saveKey } from '../../js/game-v2/controller.mjs';
const read=path=>readFileSync(new URL('../../'+path,import.meta.url),'utf8');

test('boot: clave clásica idéntica, experimental separada y error de inicio borra sólo la clave activa',()=>{
  for(const [search,enabled] of [['',false],['?loot2=0',false],['?preview=1&loot2=1',true]]){
    const store=new Map([['arpg-fase5','clásico'],['arpg-fase5-loot2-exp-v1','experimental']]);
    let handler,errorHtml;
    const context={window:{addEventListener:(ev,f)=>handler=f},location:{search},URLSearchParams,
      localStorage:{getItem:k=>store.get(k),setItem:(k,v)=>store.set(k,v),removeItem:k=>store.delete(k)},
      document:{createElement:()=>({style:{}}),body:{appendChild:d=>errorHtml=d.innerHTML}}};
    vm.runInNewContext(read('js/boot.js'),context);
    assert.equal(context.window.__arpgLoot2Mode,enabled);assert.equal(context.window.__arpgSaveKey,saveKey(enabled));
    handler({message:'error',lineno:1});assert.match(errorHtml,/localStorage.removeItem\(window.__arpgSaveKey\)/);
    assert.equal(store.get('arpg-fase5'),'clásico');assert.equal(store.get('arpg-fase5-loot2-exp-v1'),'experimental');
  }
  const html=read('index.html');assert.ok(html.indexOf('js/boot.js')<html.indexOf('js/main.js'));
  assert.ok(html.indexOf('js/main.js')<html.indexOf('js/game-v2/bridge.mjs'));
  assert.match(read('js/main.js'),/const KEY=window.__arpgSaveKey\|\|'arpg-fase5';/);
});

// DOM mínimo: ejercita el módulo y los callbacks sin afirmar que sea un navegador.
class Element {
  constructor(tag){this.tagName=tag.toUpperCase();this.children=[];this.dataset={};this.style={};this.listeners={};this.textContent='';this.value='';this.disabled=false;}
  append(...nodes){this.children.push(...nodes);if(this.tagName==='SELECT'&&!this.value&&nodes.length)this.value=nodes[0].value;}
  replaceChildren(...nodes){this.children=nodes;}
  setAttribute(k,v){this[k]=v;}
  addEventListener(k,f){this.listeners[k]=f;}
  all(predicate){const found=predicate(this)?[this]:[];return [...found,...this.children.flatMap(x=>x.all(predicate))];}
  querySelector(query){
    return this.all(e=>query==='.bx'?e.className==='bx':query==='[data-loot2-entry]'?e.dataset.loot2Entry!==undefined:
      query==='[data-a="new:guerrero"]'?e.dataset.a==='new:guerrero':query==='[data-a="adm"]'?e.dataset.a==='adm':false)[0]??null;
  }
  click(){if(!this.disabled){this.listeners.click?.();this.onclick?.();}}
}
test('bridge real con globales léxicos del script clásico: menú, bajas persistentes, taller y vuelta sin tocar guardado original',async()=>{
  const store=new Map([['arpg-fase5','sentinela clásico']]);
  globalThis.document={createElement:tag=>new Element(tag)};
  globalThis.window={__arpgLoot2Mode:true,__ready:1};
  globalThis.location={href:'http://local/index.html?loot2=1',assign(url){this.assigned=url;}};
  globalThis.localStorage={getItem:k=>store.get(k)??null,setItem:(k,v)=>store.set(k,v)};
  vm.runInThisContext(`
    const KEY='arpg-fase5-loot2-exp-v1',S={cls:'paladin',level:1,adm:{ed:1,eh:1,pd:1,xp:1,god:0,il:0}},ov=document.createElement('div');
    let NOSAVE=0,C={on:true,dead:0},Q={zone:true},ZID='town',E=[],PAUSE=0,noticeLog=[],dif={value:'0'};
    const $=id=>dif;
    function msg(m){noticeLog.push(m);}
    function save(){localStorage.setItem(KEY,JSON.stringify({S}));}
    function menu(k){ov.replaceChildren();ov.style.display=k?'block':'none';PAUSE=k?1:0;if(k){const b=document.createElement('div');b.className='bx';const n=document.createElement('button');n.dataset.a='new:guerrero';b.append(n);const a=document.createElement('button');a.dataset.a='adm';b.append(a);ov.append(b);}}
    function mk(){return {hp:10,dead:0};}
    function mkT(){return {hp:10,dead:0};}
    function loadZone(z){ZID=z;E=[mkT()];return z;}
    function kill(e){e.dead=1;return 7;}
    function riftQ(){Q={txt:'Fisura',t:900};}
    function end(){C.on=false;}
    function runTests(){return ['tests originales'];}
    menu('main');save();
    globalThis.engineHarness={S,ov,menu:k=>menu(k),load:z=>loadZone(z),kill:()=>{const e=E[0];e.hp=0;return kill(e);},getMob:()=>E[0],runTests:()=>runTests(),getNotices:()=>noticeLog,save:()=>save()};
  `);
  await import('../../js/game-v2/bridge.mjs?test=experimental');
  const h=globalThis.engineHarness,entry=h.ov.querySelector('[data-loot2-entry]');
  assert.ok(entry);assert.equal(h.S.loot2.cls,'paladín');
  assert.equal(h.ov.querySelector('[data-a="adm"]').disabled,true);
  entry.click();assert.ok(h.ov.all(e=>e.textContent.includes('Loot 2.0 · Prueba integrada')).length);
  assert.ok(h.ov.all(e=>e.textContent.includes('DPS mixto')).length);
  assert.ok(!h.ov.all(e=>e.textContent==='Generar 10').length);
  h.menu();h.load('f0');assert.equal(h.kill(),7);
  assert.equal(h.S.loot2.kills,1);assert.equal(h.S.loot2.shop.wallet.gold,18);
  h.kill();assert.equal(h.S.loot2.kills,1);
  assert.equal(JSON.parse(store.get(saveKey(true))).S.loot2.kills,1);
  assert.equal(store.get(saveKey(false)),'sentinela clásico');
  h.S.adm.god=1;h.load('f0');h.kill();assert.equal(h.S.loot2.kills,1);
  h.S.adm.god=0;h.load('town');h.menu('pause');h.ov.querySelector('[data-loot2-entry]').click();
  assert.ok(h.ov.all(e=>e.textContent.includes('1 bajas')).length);
  const back=h.ov.all(e=>e.textContent==='Volver al juego clásico')[0];back.click();
  assert.equal(location.assigned,'http://local/index.html');
  assert.match(h.runTests()[0],/descartable/);
  const newer=JSON.parse(store.get(saveKey(true)));newer.S.loot2.revision++;store.set(saveKey(true),JSON.stringify(newer));
  h.save();assert.equal(JSON.parse(store.get(saveKey(true))).S.loot2.revision,newer.S.loot2.revision);
  assert.ok(h.getNotices().some(t=>t.includes('otra pestaña')));
});
