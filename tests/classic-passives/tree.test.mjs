import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import vm from 'node:vm';

// Ejecuta el catálogo y los manejadores clásicos tal como los carga el script global.
const source=readFileSync(new URL('../../js/main.js',import.meta.url),'utf8');
const tree=source.slice(source.indexOf('const ARMS='),source.indexOf('var TV='));
const expansion=source.slice(source.indexOf('(()=>{const T=TREE,'),source.indexOf("$('tree').style.cssText"));
const profiles=source.slice(source.indexOf('function prfSave('),source.indexOf('const r7=render;'));
function engine(level,par){
  const context=vm.createContext({S:{level,par,cls:'monje',tr:new Set(),prf:{},pp:{},ps:[],rn:{}},
    Set,render(){},msg(){}});
  return vm.runInContext(tree+expansion+profiles+'\n;({S,TREE,pts,tapNode,validatedTree,trimTree,prfSave,prfLoad})',context);
}
test('puntos naturales, raíz gratuita, conexión y rechazo de una compra fuera de presupuesto',()=>{
  const e=engine(2,0);
  for(const id of ['s','missing','a0r2','a0r1','a0r2','a0r3','a0r1'])e.tapNode(id);
  assert.deepEqual([...e.S.tr],['a0r1','a0r2']);
  assert.equal(e.pts(),0);
  e.tapNode('a0r2');assert.equal(e.pts(),1);
});
test('redondeo de Paragon y todas las reducciones conservan el máximo conectado',()=>{
  const e=engine(1,0),ids=Object.keys(e.TREE).filter(id=>id!=='s');
  assert.equal(ids.length,600);
  const input=['s','missing','__proto__',...ids,...ids];
  for(let level=1;level<=70;level++)for(const par of [0,2,3,5,6,100]){
    Object.assign(e.S,{level,par});
    const a=e.validatedTree(input),b=e.validatedTree(input.toReversed());
    assert.deepEqual(a,b);
    assert.equal(a.size,Math.min(ids.length,level+Math.floor(par/3)));
    assert.deepEqual(e.validatedTree(a),a);
    // Oráculo independiente: llegar a la raíz desde cada conjunto conservado.
    const reached=new Set(['s']);
    for(let i=0;i<a.size;i++)for(const id of a)
      if(e.TREE[id].adj.some(n=>reached.has(n)))reached.add(id);
    assert.equal(reached.size,a.size+1);
  }
});
test('valida el conjunto completo antes de recortar; sólo sobreviven nodos alcanzables',()=>{
  const e=engine(2,0),raw=['a5r7','a0r3','missing','a0r2','a0r1','s','a0r2'];
  assert.deepEqual([...e.validatedTree(raw)],['a0r2','a0r1']);
  assert.deepEqual([...e.validatedTree(null)],[]);
  assert.deepEqual([...e.validatedTree(['a0r2','a0r3'])],[]);
});
test('la restauración nunca reescribe el perfil y puede recuperar su árbol al volver el saldo',()=>{
  const e=engine(2,3);
  for(const id of ['a0r1','a0r2','a0r3'])e.tapNode(id);
  e.prfSave(1);const snapshot=JSON.stringify(e.S.prf);
  e.S.par=0;e.trimTree();e.prfLoad(1);assert.equal(e.S.tr.size,2);
  e.S.pp.dmg=42;e.S.ps.push(1);e.S.rn.foo=0;
  assert.equal(JSON.stringify(e.S.prf),snapshot);
  e.S.par=3;e.prfLoad(1);assert.equal(e.S.tr.size,3);assert.equal(e.pts(),0);
});
