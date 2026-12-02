import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

// Contrato de DOM mínimo para ejecutar los handlers reales cuando Chromium no está disponible.
// No mide layout, accesibilidad, estilo, eventos nativos ni sustituye visual-smoke.py.
class Element {
  constructor(tag='div',text=''){this.tag=tag;this.children=[];this._text=text;this._value='';this.disabled=false;this.checked=false;this.dataset={};this.style={setProperty(){}};this.classList={toggle(){}};this.handlers={};}
  get textContent(){return this._text+this.children.map(x=>x.textContent).join(' ');}
  set textContent(v){this._text=String(v);this.children=[];}
  get options(){return this.children;}
  get value(){return this._value;}
  set value(v){this._value=String(v);}
  get valueAsNumber(){return Number(this.value);}
  append(...nodes){this.children.push(...nodes);}
  replaceChildren(...nodes){this._text='';this.children=[...nodes];if(this.tag==='select')this._value=nodes[0]?.value??'';}
  add(option){if(!this.children.length)this.value=option.value;this.append(option);}
  createTHead(){const node=new Element('thead');this.append(node);return node;}
  createTBody(){const node=new Element('tbody');this.append(node);return node;}
  insertRow(){const node=new Element('tr');this.append(node);return node;}
  insertCell(){const node=new Element('td');this.append(node);return node;}
  setAttribute(){}
  addEventListener(type,callback){this.handlers[type]=callback;}
  click(){assert.equal(this.disabled,false,'Control deshabilitado');(this.onclick??this.handlers.click)?.();}
  change(value){this.value=value;this.onchange?.();}
}
class Option extends Element {
  constructor(label,value){super('option',String(label));this.value=value;}
}

test('contrato DOM del Cubo: controles, catálogo, extracción, asignación, duplicado, recetas y reset',async()=>{
  const html=readFileSync(new URL('../../loot-lab/index.html',import.meta.url),'utf8'),elements=new Map();
  for(const m of html.matchAll(/<(\w+)\b[^>]*\bid="([^"]+)"[^>]*>/g)){
    assert.ok(!elements.has(m[2]),'ID duplicado: '+m[2]);elements.set(m[2],new Element(m[1]));
  }
  for(const m of html.matchAll(/<select id="([^"]+)">([\s\S]*?)<\/select>/g))for(const o of m[2].matchAll(/<option(?: value="([^"]*)")?>([^<]+)<\/option>/g))elements.get(m[1]).add(new Option(o[2],o[1]??o[2]));
  const flags=[...html.matchAll(/data-condition="([^"]+)"/g)].map(m=>Object.assign(new Element('input'),{dataset:{condition:m[1]}}));
  const $=id=>{assert.ok(elements.has(id),'ID ausente: '+id);return elements.get(id);};
  const previous={document:globalThis.document,Option:globalThis.Option,confirm:globalThis.confirm,innerWidth:globalThis.innerWidth};
  Object.assign(globalThis,{document:{getElementById:$,createElement:tag=>new Element(tag),querySelectorAll:()=>flags},Option,confirm:()=>true,innerWidth:1440});
  try{
    await import('../../loot-lab/app.mjs');
    const message=txt=>assert.equal($('notice').textContent,txt);
    assert.match($('notice').textContent,/Laboratorio listo/);
    assert.equal($('cube-count').textContent,'0/21 poderes desbloqueados');
    assert.equal($('cube-catalog').children[0].children[1].children.length,21);
    $('unique-choice').change('juramento');$('unique-sample').click();
    assert.match($('cube-item').textContent,/Juramento de Hierro/);
    assert.equal($('cube-extract').disabled,false);
    $('cube-extract').click();message('Poder extraído.');assert.equal($('cube-count').textContent,'1/21 poderes desbloqueados');
    $('cube-weapon-choice').change('juramento');$('cube-weapon-assign').click();message('Poder del Cubo asignado.');assert.match($('cube-status').textContent,/Juramento de Hierro/);
    $('unique-sample').click();assert.match($('comparison').textContent,/Duplicado en equipo/);
    $('equip').click();assert.match($('cube-status').textContent,/Duplicado en equipo/);
    $('cube-weapon-clear').click();message('Poder del Cubo retirado.');assert.match($('cube-status').textContent,/Sin poderes/);
    $('set-choice').change('fragua');$('set-slot').change('casco');$('set-sample').click();
    $('cube-transmute-slot').change('pecho');$('cube-transmute').click();message('Pieza de set transmutada.');assert.match($('selected').textContent,/Coraza · Hermandad de la Fragua/);
    $('cube-distill').click();message('Materiales destilados.');
    $('filter-rarity').change('épico');
    for(const tile of $('items').children){tile.click();if(!$('cube-ascend').disabled)break;}
    assert.equal($('cube-ascend').disabled,false);$('cube-ascend').click();message('Pieza ascendida.');
    assert.match($('selected').textContent,/Legendario|Mítico|Primordial/);
    $('reset').click();message('Sesión reiniciada.');assert.equal($('cube-count').textContent,'0/21 poderes desbloqueados');
  }finally{Object.assign(globalThis,previous);}
});
