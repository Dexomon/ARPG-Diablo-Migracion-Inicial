/* ============ DATOS (editables: todo lo balanceable vive aquí) ============ */
const CFG={
 itemScale:1.035,            // multiplicador exponencial por iLvl
 enemy:{hp:5000,dmg:150},    // enemigo base a nivel 70 (escala lineal con tu nivel)
 hpScale:1.6, dmgScale:1.35, // fórmulas de dificultad
 classes:{
  guerrero:{n:'Guerrero',main:'str',w:['mandoble'],skill:'Daño de Furia'},
  cazador:{n:'Cazador',main:'dex',w:['arco','daga'],skill:'Daño de Precisión'},
  arcanista:{n:'Arcanista',main:'int',w:['baculo','guadana'],skill:'Daño Arcano'}},
 weapons:{mandoble:{n:'Mandoble Furia',d:[14,22],aps:.9,c:'guerrero'},arco:{n:'Arco Rúnico',d:[10,18],aps:1.1,c:'cazador'},
  daga:{n:'Daga',d:[6,11],aps:1.5,c:'cazador'},baculo:{n:'Báculo',d:[12,20],aps:1,c:'arcanista'},guadana:{n:'Guadaña',d:[13,21],aps:.95,c:'arcanista'}},
 slots:{casco:['Casco',1],pecho:['Peto',1.5],guantes:['Guantes',.8],botas:['Botas',.8],anillo:['Anillo',0],amuleto:['Amuleto',0]},
 suffix:['del Alba','de Ceniza','del Abismo','Rúnico','de la Tormenta','Ancestral','del Vacío'],
 // rareza: m=mult. de stats, q=rango de calidad de roll, pr/se=nº afijos primarios/secundarios, w=peso de drop base
 rar:[
  {n:'Común',c:'#9a9aa8',m:1,q:[0,.6],pr:[0,0],se:[1,1],w:60},
  {n:'Poco común',c:'#3b82f6',m:1.15,q:[.1,.8],pr:[1,2],se:[1,1],w:25},
  {n:'Épico',c:'#a855f7',m:1.35,q:[.5,1],pr:[3,3],se:[1,1],w:10},
  {n:'Legendario',c:'#f97316',m:1.6,q:[.6,1],pr:[4,4],se:[2,2],w:4,pow:1},
  {n:'Mítico',c:'#dc143c',m:2.08,q:[.7,1],pr:[5,5],se:[2,2],w:.9,pow:1,bn:{dmg:15}},                // 1.6 × 1.3
  {n:'Primordial Divino',c:'#06b6d4',m:3.12,q:[1,1],pr:[5,5],se:[2,2],w:.05,pow:1,bn:{dmg:30,hp:10},perfect:1} // Mítico × 1.5, 100% roll
 ],
 src:{normal:['Enemigos normales',[1,1,1,1,1,1]],jefe:['Jefe de Acto',[.2,.6,2,3,3,4]],alijo:['Alijo del Acto (Leg/Mít)',[0,0,0,1,1.5,0]],
      gr:['Guardián de Fisura Extrema',[0,0,.3,3,6,40]]},
 // afijos: t='f' plano (escala con iLvl) | 'p' porcentaje (escala suave) | pri=primario
 afx:[
  {id:'str',l:'Fuerza',t:'f',r:[20,60],pri:1},{id:'dex',l:'Destreza',t:'f',r:[20,60],pri:1},
  {id:'int',l:'Inteligencia',t:'f',r:[20,60],pri:1},{id:'vit',l:'Vitalidad',t:'f',r:[20,60],pri:1},
  {id:'crit',l:'Prob. Crítico',t:'p',r:[1,4],pri:1},{id:'critdmg',l:'Daño Crítico',t:'p',r:[10,40],pri:1},
  {id:'aspd',l:'Vel. de Ataque',t:'p',r:[3,9],pri:1},{id:'dmg',l:'Daño',t:'p',r:[5,15],pri:1},
  {id:'cdr',l:'Reducc. Enfriamiento',t:'p',r:[2,6]},{id:'ls',l:'Robo de Vida',t:'p',r:[.3,1.5]},
  {id:'armor',l:'Armadura',t:'f',r:[30,90]},{id:'res',l:'Resist. Total',t:'f',r:[20,60]},{id:'exp',l:'Bono EXP',t:'p',r:[5,15]},
  {id:'skill',l:'(clase)',t:'p',r:[10,30],pri:1,wOnly:1}   // afijo exclusivo de arma de clase
 ],
 pow:{guerrero:['Tus ataques básicos lanzan una onda de choque que inflige 400% de daño de arma.','Matar élites te da +20% velocidad de ataque 5s.'],
  cazador:['Tus críticos disparan un proyectil extra con 250% de daño de arma.','Esquivar te vuelve invisible 2s.'],
  arcanista:['Tus ataques básicos lanzan una nova que inflige 400% de daño de arma.','Los hechizos tienen 15% de reiniciar su enfriamiento.']},
 myth:'Sinergia de clase: tu atributo principal también otorga +0.5% de daño de habilidad por punto.',
 divine:'Pasivo Divino: +30% daño y +10% vida máxima (activo).'
};
/* ============ FÓRMULAS ============ */
const ri=(a,b)=>a+Math.floor(Math.random()*(b-a+1)), rf=(a,b)=>a+Math.random()*(b-a);
const F=n=>{const u=['','K','M','B','T','Qa','Qi'];let i=0;if(Math.abs(n)>=1e21)return n.toExponential(2);while(Math.abs(n)>=1000&&i<6){n/=1000;i++}return(i?n.toFixed(2):n>=100?Math.round(n):+n.toFixed(1))+u[i]};
const scale=il=>Math.pow(CFG.itemScale,il-1);                       // escala exponencial de ítem
const ROM=['I','II','III','IV','V','VI','VII','VIII','IX','X','XI','XII','XIII','XIV','XV','XVI','XVII','XVIII','XIX','XX'];
const DIFS=['Normal','Difícil','Experto','Maestro',...ROM.map(r=>'Tormento '+r)];
const tier=d=>Math.max(0,d-3);
function xpBonus(d){ if(d<4)return[0,20,60,120][d]; const t=d-3;       // % extra de EXP
 return t<=10?300*Math.pow(4000/300,(t-1)/9):4000*Math.pow(25000/4000,(t-10)/10)}
const hpMult=d=>Math.pow(CFG.hpScale,d)*(1+.15*Math.max(0,d-3)), dmgMult=d=>Math.pow(CFG.dmgScale,d);
function weights(d,src){const T=tier(d),bt=[1,1,1,1+.15*T,1+.25*T,1+.4*T];return CFG.rar.map((r,i)=>r.w*bt[i]*CFG.src[src][1][i])}
function rollRar(d,src){const w=weights(d,src),s=w.reduce((a,b)=>a+b);let x=Math.random()*s;for(let i=0;i<w.length;i++){if((x-=w[i])<0)return i}return 0}
/* ============ GENERADOR DE ÍTEMS ============ */
function gen(il,r,d){
 const R=CFG.rar[r],sc=scale(il),all=Object.keys(CFG.slots).concat(['arma','arma']);
 const slot=all[ri(0,all.length-1)],it={slot,il,r,af:[],bn:R.bn};
 if(slot==='arma'){const k=Object.keys(CFG.weapons),wt=k[ri(0,k.length-1)],W=CFG.weapons[wt];
  it.wt=wt;it.cl=W.c;it.d=W.d.map(v=>Math.round(v*sc*Math.sqrt(R.m)));it.base=W.n}
 else{it.base=CFG.slots[slot][0];if(CFG.slots[slot][1])it.armor=Math.round(15*sc*R.m*CFG.slots[slot][1])}
 const pool=p=>CFG.afx.filter(a=>!!a.pri===p&&(!a.wOnly||slot==='arma')), used=new Set();
 const pick=(p,n)=>{for(let i=0;i<n;i++){const c=pool(p).filter(a=>!used.has(a.id));if(!c.length)break;
  const a=c[ri(0,c.length-1)];used.add(a.id);
  const q=R.perfect?1:qband(R.q);let v=a.r[0]+(a.r[1]-a.r[0])*q;
  v=a.t==='f'?Math.round(v*sc*R.m):+(v*pcs(il)*R.m).toFixed(1);   // % escala suave
  it.af.push({id:a.id,l:a.id==='skill'?CFG.classes[it.cl].skill:a.l,v,t:a.t,q})}};
 pick(true,ri(...R.pr));pick(false,ri(...R.se));
 const cl=it.cl||Object.keys(CFG.classes)[ri(0,2)];skAff(it,R,il,cl,r);
 if(R.pow){const p=CFG.pow[cl];it.pw=p[ri(0,p.length-1)]}
 if(r===4)it.my=CFG.myth;if(r===5)it.dv=CFG.divine;
 it.name=it.base+' '+CFG.suffix[ri(0,CFG.suffix.length-1)];return it}
/* ============ ESTADO Y STATS ============ */
const S={cls:'guerrero',level:1,inv:[],eq:{},tr:new Set(),xp:0,par:0,pp:{},tab:0,sel:null};
const $=id=>document.getElementById(id);
function calc(){
 const c=CFG.classes[S.cls],L=S.level,t={str:10+2*L,dex:10+2*L,int:10+2*L,vit:10+3*L};t[c.main]+=3*L+5;
 const P={crit:5,critdmg:50,aspd:0,dmg:0,skill:0,cdr:0,ls:0,armor:0,res:0,exp:0,hp:0,basedmg:0,armorpct:0,respct:0,resmul:0,critzero:0,armorToDmg:0};
 let wd=[2,4],aps=1;
 for(const k in S.eq){const it=S.eq[k];
  for(const a of it.af){if(a.cls&&a.cls!==S.cls)continue;if(t[a.id]!=null)t[a.id]+=a.v;else P[a.id]=(P[a.id]||0)+a.v}
  if(it.bn)for(const b in it.bn)P[b]+=it.bn[b];
  if(it.slot==='arma'){wd=it.d;aps=CFG.weapons[it.wt].aps}else if(it.armor)P.armor+=it.armor}
 const fx=o=>{for(const k in o){if(t[k]!=null)t[k]+=o[k];else P[k]=(P[k]||0)+o[k]}};
 S.tr.forEach(id=>{const nd=TREE[id];if(nd)fx(nd.fx)});                                  // árbol pasivo
 if(S.level>=70)for(const g of PARA)for(const [k,,p] of g.a){const n=S.pp[k]||0;if(n)fx({[k]:n*p})}  // Paragon
 let armor=(P.armor+t.str)*(1+P.armorpct/100);if(P.armorToDmg){P.dmg+=armor*.02;armor=0}  // keystone Alquimia
 const main=t[c.main],avg=(wd[0]+wd[1])/2*(1+P.basedmg/100);
 const dm=(1+main/100)*(1+P.dmg/100)*(1+P.skill/100);               // +1% daño por punto de atributo principal
 const as=Math.min(4,aps*(1+(P.aspd+t.dex*.01)/100)),cc=P.critzero?0:Math.min(100,P.crit),cm=1+cc/100*P.critdmg/100;
 const res=(P.res+t.int*.5)*(1+P.respct/100)*(1+P.resmul/100),hp=Math.max(1,(60+t.vit*4)*(1+P.hp/100));
 const sc=Math.pow(1.035,Le()-1),aR=Math.min(.6,armor/(armor+250*sc+250)),rR=Math.min(.55,res/(res+150*sc+150));
 return{t,P,main,avg,dm,as,cc,cm,dps:avg*dm*as*cm,hp,armor,res,aR,rR,dodge:Math.min(50,t.dex/(t.dex+400)*100)}}
/* ============ FASE 2: ÁRBOL PASIVO + PARAGON ============ */
const LBL={str:'Fuerza',dex:'Destreza',int:'Inteligencia',vit:'Vitalidad',crit:'Prob. Crítico',critdmg:'Daño Crítico',aspd:'Vel. de Ataque',dmg:'Daño',cdr:'Reducc. Enfriamiento',ls:'Robo de Vida',armor:'Armadura',res:'Resist. Total',exp:'Bono EXP',hp:'Vida máx.',basedmg:'Daño base del arma',resmul:'Resistencias',armorpct:'Armadura',respct:'Resistencias',regen:'Regen. de vida/s',areadmg:'Daño de Área',cost:'Costo de recursos',lph:'Vida por golpe',gf:'Hallazgo oro/ítems'};
const FLAT=new Set(['str','dex','int','vit','armor','res','regen','lph']);
const fxTxt=o=>Object.entries(o).map(([k,v])=>k==='critzero'?'Tu prob. de crítico es 0%':k==='armorToDmg'?'Tu armadura pasa a 0 y se convierte en daño (+0.02% por punto)':`${v>0?'+':''}${v}${FLAT.has(k)?'':'%'} ${LBL[k]}`).join(' · ');
// Cada brazo: n=nombre, m=2 nodos menores, N=2 notables, K=keystone. Edita/añade brazos aquí.
const ARMS=[
 {n:'Guerra',m:[{str:10},{dmg:3}],N:[['Sed de Sangre',{critdmg:15,ls:2}],['Furia Implacable',{dmg:10,aspd:5}]],K:['Ojo de Cristal',{critzero:1,basedmg:50}]},
 {n:'Cacería',m:[{dex:10},{aspd:2}],N:[['Golpe Certero',{crit:3,critdmg:10}],['Danza Fatal',{aspd:8,crit:2}]],K:['Cañón de Cristal',{dmg:100,hp:-50}]},
 {n:'Arcano',m:[{int:10},{res:20}],N:[['Maestro Elemental',{dmg:10,res:40}],['Flujo Arcano',{cdr:8,int:20}]],K:['Mente Arcana',{cdr:30,hp:-25}]},
 {n:'Vitalidad',m:[{vit:10},{hp:2}],N:[['Piel Curtida',{armor:150,hp:5}],['Sangre Vital',{vit:30,ls:1}]],K:['Pacto de Sangre',{ls:8,resmul:-50}]},
 {n:'Defensa',m:[{armor:40},{res:25}],N:[['Muralla',{armor:300,res:60}],['Voluntad de Hierro',{hp:8,res:80}]],K:['Alquimia de Hierro',{armorToDmg:1}]},
 {n:'Fortuna',m:[{exp:2},{crit:1}],N:[['Cazador de Tesoros',{exp:10,dmg:5}],['Mente Aguda',{crit:2,cdr:3}]],K:['Velocista',{aspd:40,dmg:-20}]}];
const TREE={};(()=>{
 const add=(id,x,y,t,n,fx)=>TREE[id]={id,x,y,t,n,fx,adj:[]},lk=(a,b)=>{TREE[a].adj.push(b);TREE[b].adj.push(a)};
 add('s',0,0,'s','Inicio',{});
 ARMS.forEach((A,a)=>{const an=(a*60-90)*Math.PI/180;
  for(let r=1;r<=7;r++){const t=r==7?'k':(r==3||r==5)?'n':'m',[n,f]=t=='k'?A.K:t=='n'?A.N[r==3?0:1]:['Nodo de '+A.n,A.m[r%2?0:1]];
   add(`a${a}r${r}`,Math.cos(an)*r*44,Math.sin(an)*r*44,t,n,f);lk(`a${a}r${r}`,r==1?'s':`a${a}r${r-1}`)}});
 ARMS.forEach((A,a)=>[2,5].forEach(r=>{const an=(a*60-60)*Math.PI/180,id=`x${a}r${r}`;   // puentes entre brazos
  add(id,Math.cos(an)*r*44,Math.sin(an)*r*44,'m','Puente',ARMS[(a+1)%6].m[0]);lk(id,`a${a}r${r}`);lk(id,`a${(a+1)%6}r${r}`)}));
})();
const treeBudget=()=>S.level+Math.floor(S.par/3);
const pts=()=>treeBudget()-S.tr.size;
const on=id=>id==='s'||S.tr.has(id);

function validatedTree(ids){
 const wanted=new Set(Array.isArray(ids)||ids instanceof Set?ids:[]);
 const kept=new Set(), queue=['s'], budget=treeBudget();
 // BFS por adyacencias del catálogo: cada prefijo queda conectado a la raíz gratuita.
 for(let i=0;i<queue.length && kept.size<budget;i++){
  for(const next of TREE[queue[i]].adj){
   if(next==='s'||!wanted.has(next)||kept.has(next))continue;
   kept.add(next);queue.push(next);
   if(kept.size===budget)break;
  }
 }
 // Conserva el orden de contribución original de los nodos supervivientes.
 return new Set([...wanted].filter(id=>kept.has(id)));
}
function trimTree(){
 const before=S.tr.size;
 S.tr=validatedTree(S.tr);
 if(S.tr.size<before)msg('Árbol ajustado: se conservaron '+S.tr.size+' nodos.');
}
function tapNode(id){if(!Object.hasOwn(TREE,id))return;S.sel=id;if(id==='s')return render();
 if(S.tr.has(id)){const t=new Set(S.tr);t.delete(id);if(validatedTree(t).size!==t.size)return msg('No puedes quitar un nodo que desconecta a otros.');S.tr=t}
 else{if(!TREE[id].adj.some(on))return msg('Debe estar conectado a un nodo asignado.');if(pts()<1)return msg('Sin puntos de pasiva.');S.tr.add(id)}
 msg('');render()}
var TV={cx:0,cy:0,w:1500,r:1.1,drag:0};
function renderTree(){let l='',c='';const col={m:'#8a8fa3',n:'#f59e0b',k:'#e11d48',s:'#16a34a'};
 for(const id in TREE){const n=TREE[id];
  for(const a of n.adj)if(id<a)l+=`<line x1='${n.x}' y1='${n.y}' x2='${TREE[a].x}' y2='${TREE[a].y}' stroke='${on(id)&&on(a)?col[n.t=='m'?'n':'n']:'var(--bd)'}' stroke-width='${on(id)&&on(a)?3:1.5}'/>`;
  const R={m:7,n:10,k:14,s:11}[n.t],av=!on(id)&&n.adj.some(on);
  c+=`<circle cx='${n.x}' cy='${n.y}' r='${R}' fill='${on(id)?col[n.t]:'var(--card)'}' stroke='${col[n.t]}' stroke-width='${av?4:2}'/><circle cx='${n.x}' cy='${n.y}' r='17' fill='transparent' onclick="tapNode('${id}')" style='cursor:pointer'/>`}
 TV.r=($('tree').clientHeight||420)/($('tree').clientWidth||380);$('tree').innerHTML=`<svg viewBox='${TV.cx-TV.w/2} ${TV.cy-TV.w*TV.r/2} ${TV.w} ${TV.w*TV.r}' style='width:100%;height:100%;touch-action:none;display:block'>${l}${c}</svg>`;
 const n=TREE[S.sel];$('tinfo').innerHTML=n?`<b>${n.n}</b> (${{m:'Menor',n:'Notable',k:'Clave',s:'Inicio'}[n.t]}) — ${fxTxt(n.fx)||'punto de partida gratuito'}`:'Toca un nodo para ver su efecto.';
 $('pts').textContent=pts()}
// Paragon: [clave, etiqueta, valor por punto, tope]
const PARA=[
 {n:'Básico',a:[['str','Fuerza',2],['dex','Destreza',2],['int','Inteligencia',2],['vit','Vitalidad',2]]},
 {n:'Ofensivo',a:[['aspd','Vel. de Ataque',.2,50],['cdr','Reducc. Enfriamiento',.2,50],['crit','Prob. Crítico',.1,50],['critdmg','Daño Crítico',1,50]]},
 {n:'Defensivo',a:[['hp','% Vida',.5],['armorpct','% Armadura',1],['respct','% Todas las Resist.',1],['regen','Regen. de vida/s',5]]},
 {n:'Utilidad',a:[['areadmg','Daño de Área',.5],['cost','Reducc. costo recursos',.4],['lph','Vida por golpe',10],['gf','Hallazgo oro/ítems',1]]}];
const need=L=>100*Math.pow(1.12,Math.min(L,70)-1)*(L>=70?1+.05*S.par:1);   // EXP para subir
const mobXp=()=>100*Math.pow(1.12,Math.min(S.level,70)-1)/60;
function killMobs(n){const s=calc(),d=+$('dif').value,x=n*mobXp()*(1+xpBonus(d)/100)*(1+(s.P.exp||0)/100);let up=0;S.xp+=x;
 while(S.xp>=need(S.level)&&up<5000){S.xp-=need(S.level);up++;if(S.level<70)S.level++;else S.par++}
 msg(`+${F(x)} EXP${up?` · ${up} nivel(es) ganado(s)`:''}`);render()}
const used=()=>Object.values(S.pp).reduce((a,b)=>a+b,0);
function para(k,d){if(S.level<70)return msg('Paragon se desbloquea al nivel 70.');const cap=PARA.flatMap(g=>g.a).find(a=>a[0]===k)[3]||1e9,cur=S.pp[k]||0;
 S.pp[k]=Math.max(0,Math.min(cap,cur+d,cur+S.par-used()));render()}
function renderPara(){const pl=S.level>=70,nd=need(S.level);
 let h=`<div>Nivel <b>${pl?'70 + Paragon '+S.par:S.level}</b> · EXP ${F(S.xp)} / ${F(nd)} (${(S.xp/nd*100).toFixed(0)}%)</div><div class='m'>${pl?`Puntos Paragon libres: <b>${S.par-used()}</b>`:'Paragon se desbloquea al llegar al nivel 70.'}</div><div style='margin:6px 0'>${PARA.map((g,i)=>`<button class='sm ${i==S.tab?'':'s'}' onclick='S.tab=${i};render()'>${g.n}</button>`).join('')}</div>`;
 h+=PARA[S.tab].a.map(([k,l,p,cap])=>{const n=S.pp[k]||0;return`<div class='row'><span>${l}<br><span class='m'>${n}${cap?'/'+cap:''} pts · +${+(n*p).toFixed(2)}${FLAT.has(k)?'':'%'}</span></span><span><button class='s sm' onclick="para('${k}',-1)">−</button><button class='sm' onclick="para('${k}',1)">+</button><button class='sm' onclick="para('${k}',10)">+10</button></span></div>`}).join('');
 $('para').innerHTML=h}
/* ============ UI ============ */
const msg=m=>{$('msg').textContent=m};
function card(it,btn){const R=CFG.rar[it.r];
 return`<div class="it" style="border-left-color:${R.c}"><h3 style="color:${R.c}">${it.name} <span class="m">· ${R.n} · iLvl ${it.il}</span></h3>
 ${it.d?`<div>Daño: <b>${F(it.d[0])}–${F(it.d[1])}</b> · ${CFG.weapons[it.wt].aps} ataques/s <span class="m">(solo ${CFG.classes[it.cl].n})</span></div>`:''}
 ${it.armor?`<div>Armadura base: <b>${F(it.armor)}</b></div>`:''}
 ${it.af.map(a=>`<div>+${a.t==='f'?F(a.v):a.v+'%'} ${a.l}${R.perfect?' ★':''}</div>`).join('')}
 ${it.bn?`<div>Bono ${R.n}: ${Object.entries(it.bn).map(([k,v])=>'+'+v+'% '+(k==='dmg'?'daño':'vida')).join(', ')}</div>`:''}
 ${it.pw?`<div class="pw">⚡ ${it.pw}</div>`:''}${it.my?`<div class="pw">🔴 ${it.my}</div>`:''}${it.dv?`<div class="pw">✨ ${it.dv}</div>`:''}${btn||''}</div>`}
function render(){
 const s=calc(),T=s.t,c=CFG.classes[S.cls];
 $('lvl').textContent=S.level;renderTree();renderPara();if(window.advReady)renderAdv();
 const rows=[['Fuerza',T.str],['Destreza',T.dex],['Inteligencia',T.int],['Vitalidad',T.vit],
  ['Atributo principal',c.n+' ('+c.main.toUpperCase()+')'],['Multiplicador de daño','×'+F(s.dm)],['Daño de arma',F(s.avg)],['Ataques/s',s.as.toFixed(2)],
  ['Prob. crítico',s.cc.toFixed(1)+'%'],['Daño crítico','+'+s.P.critdmg.toFixed(0)+'%'],['DPS',F(s.dps)],['Vida máx.',F(s.hp)],
  ['Armadura',F(s.armor)+' ('+(s.aR*100).toFixed(1)+'%)'],['Resist. total',F(s.res)+' ('+(s.rR*100).toFixed(1)+'%)'],
  ['Esquivar',s.dodge.toFixed(1)+'%'],['CDR',s.P.cdr.toFixed(1)+'%'],['Regen. vida',F(s.P.regen||0)+'/s'],['Daño de área','+'+(s.P.areadmg||0).toFixed(1)+'%'],['Vida por golpe',F(s.P.lph||0)],['Hallazgo oro/ítems','+'+(s.P.gf||0).toFixed(1)+'%'],['Costo recursos','-'+(s.P.cost||0).toFixed(1)+'%'],['Robo de vida',s.P.ls.toFixed(1)+'%'],['Bono EXP',s.P.exp.toFixed(1)+'%']];
 $('stats').innerHTML=rows.map(r=>`<div><span>${r[0]}</span><b>${r[1]}</b></div>`).join('');
 const slots=['arma',...Object.keys(CFG.slots)];
 $('eq').innerHTML=slots.map(k=>S.eq[k]?card(S.eq[k],`<button class="s" onclick="unequip('${k}')">Quitar</button>`):`<div class="m">${k==='arma'?'Arma':CFG.slots[k][0]}: vacío</div>`).join('');
 $('n').textContent=S.inv.length;
 $('inv').innerHTML=S.inv.length?S.inv.map((it,i)=>card(it,`<button onclick="equip(${i})">Equipar</button><button class="s" onclick="drop(${i})">Tirar</button>`)).join(''):'<div class="m">Vacía. Genera ítems arriba.</div>';
 const E=CFG.enemy,k=L=>S.level/70;let h='<table><tr><th>Dificultad</th><th>Vida</th><th>Daño</th><th>EXP</th><th>Matar</th><th>Aguantas</th></tr>';
 DIFS.forEach((n,d)=>{const eh=E.hp*k()*hpMult(d),ed=E.dmg*k()*dmgMult(d)*(1-s.aR)*(1-s.rR);
  h+=`<tr><td>${n}</td><td>${F(eh)}</td><td>${F(ed)}</td><td>+${F(xpBonus(d))}%</td><td>${F(eh/s.dps)}s</td><td>${F(s.hp/ed)} golpes</td></tr>`});
 $('dtab').innerHTML=h+'</table>'}
function equip(i){const it=S.inv[i];
 if(it.slot==='arma'&&!CFG.classes[S.cls].w.includes(it.wt))return msg(`${CFG.weapons[it.wt].n} es exclusivo de ${CFG.classes[it.cl].n}.`);
 const old=S.eq[it.slot];S.eq[it.slot]=it;S.inv.splice(i,1);if(old)S.inv.push(old);msg('');render()}
function unequip(k){S.inv.push(S.eq[k]);delete S.eq[k];render()}
function drop(i){S.inv.splice(i,1);render()}
function give(n){const il=Math.max(1,+$('ilvl').value||1),d=+$('dif').value,src=$('src').value;
 for(let i=0;i<n;i++){if(S.inv.length>=60){msg('Mochila llena (60).');break}S.inv.push(gen(il,rollRar(d,src),d))}
 S.inv.sort((a,b)=>b.r-a.r);render()}
$('cls').innerHTML=Object.entries(CFG.classes).map(([k,c])=>`<option value="${k}">${c.n} (${c.main.toUpperCase()})</option>`).join('');
$('src').innerHTML=Object.entries(CFG.src).map(([k,v])=>`<option value="${k}">${v[0]}</option>`).join('');
$('dif').innerHTML=DIFS.map((n,i)=>`<option value="${i}">${n}</option>`).join('');
$('cls').onchange=e=>{S.cls=e.target.value;for(const k in S.eq)if(k==='arma'&&!CFG.classes[S.cls].w.includes(S.eq[k].wt))unequip(k);render()};
$('lv').oninput=e=>{S.level=+e.target.value;S.xp=0;trimTree();render()};
$('g1').onclick=()=>give(1);$('g10').onclick=()=>give(10);
$('sim').onclick=()=>{const d=+$('dif').value,src=$('src').value,c=Array(6).fill(0),N=1000;
 for(let i=0;i<N;i++)c[rollRar(d,src)]++;
 $('simout').innerHTML=CFG.rar.map((r,i)=>`<span style="color:${r.c}">${r.n}: <b>${c[i]}</b> (${(c[i]/N*100).toFixed(2)}%)</span>`).join('<br>')};
render();
/* ============ FASE 3: COMBATE EN TIEMPO REAL ============ */
const CL={guerrero:{c:'#ef4444',rg:50,pr:0},cazador:{c:'#22c55e',rg:220,pr:1},arcanista:{c:'#3b82f6',rg:190,pr:1}};   // rg=alcance, pr=proyectil
// Habilidades. t: aoe|dash|fan|proj|buff|shield · cd en s (afectado por CDR) · m=multiplicador de daño de arma · r=radio
const SK={
 guerrero:[{n:'Golpe Sísmico',cd:4,t:'aoe',m:2.5,r:90},{n:'Carga',cd:6,t:'dash',m:2,r:55,dist:130},{n:'Grito de Guerra',cd:12,t:'buff',dur:6}],
 cazador:[{n:'Lluvia de Flechas',cd:5,t:'aoe',m:2.5,r:80,at:1},{n:'Salto Evasivo',cd:6,t:'dash',m:0,r:0,dist:-130,inv:1.5},{n:'Disparo Múltiple',cd:3,t:'fan',m:1.2,k:7}],
 arcanista:[{n:'Nova de Hielo',cd:4,t:'aoe',m:2.2,r:100,slow:1},{n:'Bola de Fuego',cd:2.5,t:'proj',m:4,r:50},{n:'Escudo Arcano',cd:12,t:'shield',dur:5}]};
const BOSSES=['Rey Esqueleto','Matriarca Araña','Coloso de Magma','Señor del Vacío','Dragón Ancestral'];
const cv=$('cv'),cx=cv.getContext('2d'),W=360,H=400,K={};let E=[],PJ=[],FT=[],TG=[],C=null,last=0,LOG=[];
const cl=(v,a,b)=>Math.max(a,Math.min(b,v)),txt=(x,y,s,c)=>FT.push({x,y,s,c,t:.8});
function mk(x,y,boss,el){const f=Math.max(1,S.level)/70,d=+$('dif').value,hp=refDPS()*hpMult(d)*(boss?BAL.boss[0]:el?BAL.el[0]:BAL.mob[0])*(Q?Q.hx:1)*S.adm.eh;
 return{x,y,hp,max:hp,dmg:refHP()*dmgMult(d)*(boss?BAL.boss[1]:el?BAL.el[1]:BAL.mob[1])*(Q?Q.dx:1)*S.adm.ed,r:boss?26:el?15:9+Math.random()*3,sp:boss?45:55+Math.random()*25,at:1,boss,slow:0,dead:0,col:boss?'#a855f7':el?'#f59e0b':'#9ca3af',el,t4:4,t10:10}}
function startCombat(mode){if(mode<3)Q=null;MW=W;MH=H;OB=[];EP=[];C={s:calc(),mode,x:W/2,y:H*.8,at:0,cd:[0,0,0,0,0,0],buff:0,inv:0,sh:0,shT:0,tgt:null,kills:0,on:1,rg:CL[S.cls].rg};
 C.max=C.hp=C.s.hp;E=[];PJ=[];FT=[];TG=[];ZN=[];LOG=[];
 if(mode==3)Q.spawn();else if(mode==2){const b=mk(W/2,70,1);b.name=BOSSES[ri(0,4)];E.push(b)}else for(let i=0;i<12;i++)E.push(mk(20+Math.random()*(W-40),20+Math.random()*H*.45));
 $('sk').innerHTML=SK[S.cls].map((k,i)=>`<button class='s' id='sk${i}' onclick='cast(${i})'></button>`).join('');
 msg(mode==3?Q.txt:mode==2?'¡Jefe!':'¡Elimina a la horda!');last=performance.now();if(!LP){LP=1;requestAnimationFrame(loop)}}
function stopCombat(){if(C)C.on=0;msg('Combate detenido.')}
function nearest(){let b=null,bd=1e9;for(const e of E)if(!e.dead){const d=Math.hypot(e.x-C.x,e.y-C.y);if(d<bd){bd=d;b=e}}return b}
function aim(){const n=nearest();if(!n)return[0,-1];const d=Math.hypot(n.x-C.x,n.y-C.y)||1;return[(n.x-C.x)/d,(n.y-C.y)/d]}
function hurt(e,m){const s=C.s;let d=s.avg*s.dm*m*(C.buff>0?1.4:1)*S.adm.pd*((e.boss||e.el)?1+(s.P.kd||0)/100:1);const cr=Math.random()*100<s.cc;if(cr)d*=1+s.P.critdmg/100;
 e.hp-=d;txt(e.x,e.y-e.r,F(d),cr?'#fbbf24':'#fff');C.hp=Math.min(C.max,C.hp+d*Math.min(20,s.P.ls||0)/100+Math.min(s.P.lph||0,C.max*.02));if(e.hp<=0&&!e.dead)kill(e)}
function boom(x,y,r,m,slow){m*=1+(C.s.P.areadmg||0)/100;TG.push({x,y,r,t:.33,fx:1});for(const e of E)if(!e.dead&&Math.hypot(e.x-x,e.y-y)<r+e.r){hurt(e,m);if(slow)e.slow=2.5}}
function shoot(a,m,r){PJ.push({x:C.x,y:C.y,vx:Math.cos(a)*360,vy:Math.sin(a)*360,m,r,life:1.2})}
function cast(i){if(!C||!C.on||C.cd[i]>0)return;const k=SK[S.cls][i],s=C.s,n=nearest();C.cd[i]=k.cd*(1-Math.min(75,s.P.cdr||0)/100);
 if(k.t==='aoe')boom(k.at&&n?n.x:C.x,k.at&&n?n.y:C.y,k.r,k.m,k.slow);
 else if(k.t==='dash'){const a=aim();C.x=cl(C.x+a[0]*k.dist,12,W-12);C.y=cl(C.y+a[1]*k.dist,12,H-12);if(k.m)boom(C.x,C.y,k.r,k.m);if(k.inv)C.inv=k.inv}
 else if(k.t==='fan'){const a=aim(),b=Math.atan2(a[1],a[0]);for(let j=0;j<k.k;j++)shoot(b+(j-(k.k-1)/2)*.18,k.m,0)}
 else if(k.t==='proj'){const a=aim();shoot(Math.atan2(a[1],a[0]),k.m,k.r)}
 else if(k.t==='buff')C.buff=k.dur;else{C.sh=C.max*.3;C.shT=k.dur}}
function ouch(raw){if(C.inv>0||!C.on||S.adm.god)return;const s=C.s;if(Math.random()*100<s.dodge)return txt(C.x,C.y-14,'Esquiva','#93c5fd');
 let d=raw*(1-s.aR)*(1-s.rR)*(1-Math.min(30,s.P.dr||0)/100);if(C.sh>0){const a=Math.min(C.sh,d);C.sh-=a;d-=a}C.hp-=d;txt(C.x,C.y-14,F(d),'#f87171');if(C.hp<=0)end(0)}
function loot(src){if(S.inv.length>=60)return;const it=gen(Math.max(1,+$('ilvl').value||1),rollRar(+$('dif').value,src),0);S.inv.push(it);
 LOG.unshift(`<span style='color:${CFG.rar[it.r].c}'>${it.name} (${CFG.rar[it.r].n})</span>`);$('clog').innerHTML='Botín: '+LOG.slice(0,6).join(' · ')}
function kill(e){e.dead=1;C.kills++;const d=+$('dif').value;let up=0;S.gold+=Math.round(goldFor(0,.004)*(1+(C.s.P.gf||0)/100));S.xp+=S.adm.xp*mobXp()*(e.boss?30:1)*(1+Math.min(3,(C.ks||0)/50))*(S.hc?1.5:1)*(1+xpBonus(d)/100)*(1+(C.s.P.exp||0)/100);
 while(S.xp>=need(S.level)&&up<500){S.xp-=need(S.level);up++;if(S.level<70)S.level++;else S.par++}
 if(up){C.s=calc();C.max=C.s.hp;C.hp=C.max;txt(C.x,C.y-30,'¡Nivel!','#fbbf24')}
 if(Q)Q.kill(e);else if(e.boss){C.won=1;for(let i=ri(3,5);i>0;i--)loot('jefe')}else if(Math.random()<.1)loot('normal')}
function end(win){C.on=0;if(Q&&Q.end)Q.end(win);S.inv.sort((a,b)=>b.r-a.r);$('lv').value=Math.min(S.level,70);
 msg(Q&&Q.res?Q.res:win?`¡Victoria! ${C.kills} bajas.`:'Has muerto. Ajusta equipo o dificultad.');render()}
function step(dt){const s=C.s;let vx=(K.d||K.ArrowRight?1:0)-(K.a||K.ArrowLeft?1:0),vy=(K.s||K.ArrowDown?1:0)-(K.w||K.ArrowUp?1:0);
 if(vx||vy){const ix=vx,iy=vy;vx=ix+iy;vy=iy-ix}if(!vx&&!vy&&C.tgt){const dx=C.tgt[0]-C.x,dy=C.tgt[1]-C.y,d=Math.hypot(dx,dy);if(d>6){vx=dx/d;vy=dy/d}}
 if(vx||vy){const m=Math.hypot(vx,vy);const sp=140*(1+Math.min(100,s.P.ms||0)/100)*(C.mnt?1.6:1);C.x=cl(C.x+vx/m*sp*dt,12,MW-12);C.y=cl(C.y+vy/m*sp*dt,12,MH-12)}
 C.cd=C.cd.map(v=>Math.max(0,v-dt));C.buff-=dt;C.inv-=dt;if((C.shT-=dt)<=0)C.sh=0;C.hp=Math.min(C.max,C.hp+Math.min(s.P.regen||0,C.max*.03)*dt);
 zoneTick(dt);if(Q&&Q.tick)Q.tick(dt);const n=nearest();C.at-=dt;
 if(n&&C.at<=0&&Math.hypot(n.x-C.x,n.y-C.y)<C.rg+n.r){C.at=1/(s.as*(C.buff>0?1.3:1));if(CL[S.cls].pr)shoot(Math.atan2(n.y-C.y,n.x-C.x),1,0);else hurt(n,1)}
 for(const p of PJ){p.x+=p.vx*dt;p.y+=p.vy*dt;p.life-=dt;for(const e of E)if(!e.dead&&p.life>0&&Math.hypot(e.x-p.x,e.y-p.y)<e.r+4){if(p.pr){if(!p.h.has(e)){p.h.add(e);hurt(e,p.m)}}else{p.life=0;p.r?boom(p.x,p.y,p.r,p.m):hurt(e,p.m);break}}}
 PJ=PJ.filter(p=>p.life>0);
 for(const e of E){if(e.dead)continue;e.slow-=dt;const d=Math.hypot(C.x-e.x,C.y-e.y);if(e.ag===0){if(d>230)continue;e.ag=1}if(e.flee){if(d<520){const a=Math.atan2(C.y-e.y,C.x-e.x);e.x=cl(e.x-Math.cos(a)*e.sp*dt,20,MW-20);e.y=cl(e.y-Math.sin(a)*e.sp*dt,20,MH-20);e.fl=(e.fl||14)-dt;if(e.fl<=0){e.dead=1;msg('El duende del tesoro escapó...')}}continue}if(e.rg){arq(e,d,dt);continue}
  if(d>e.r+12){const sp=e.sp*(e.slow>0?.4:1)*dt;e.x+=(C.x-e.x)/d*sp;e.y+=(C.y-e.y)/d*sp}else if((e.at-=dt)<=0){e.at=1.2;ouch(e.dmg)}
  if(e.boss){if((e.t4-=dt)<=0){e.t4=4;TG.push({x:C.x,y:C.y,r:70,t:1,dmg:e.dmg*3})}   // ataque con aviso en el suelo
   if((e.t10-=dt)<=0){e.t10=10;if(minN(e)<6)for(let i=0;i<3;i++)E.push(OWN(e,mk(e.x+i*20-20,e.y+30,0)))}}}      // invoca esbirros
 for(const g of TG)if((g.t-=dt)<=0&&!g.fx&&Math.hypot(C.x-g.x,C.y-g.y)<g.r)ouch(g.dmg);
 TG=TG.filter(g=>g.t>0);FT.forEach(f=>f.t-=dt);FT=FT.filter(f=>f.t>0);
 if(C.on&&(C.won||(C.mode==1&&E.every(e=>e.dead))||(Q&&Q.win&&Q.win())))end(1);E=E.filter(e=>!e.dead||C.on&&e.boss&&false)}
function draw(){cx.fillStyle='#14141c';cx.fillRect(0,0,W,H);cx.strokeStyle='#22222e';
 for(let i=0;i<W;i+=40){cx.beginPath();cx.moveTo(i,0);cx.lineTo(i,H);cx.stroke()}for(let i=0;i<H;i+=40){cx.beginPath();cx.moveTo(0,i);cx.lineTo(W,i);cx.stroke()}
 const circ=(x,y,r,f,s)=>{cx.beginPath();cx.arc(x,y,r,0,6.283);if(f){cx.fillStyle=f;cx.fill()}if(s){cx.strokeStyle=s;cx.stroke()}};
 TG.forEach(g=>g.fx?circ(g.x,g.y,g.r,null,`rgba(251,191,36,${g.t*3})`):circ(g.x,g.y,g.r,`rgba(239,68,68,${.15+.3*(1-g.t)})`,'#ef4444'));
 E.forEach(e=>{circ(e.x,e.y,e.r,e.slow>0?'#7dd3fc':e.col);cx.fillStyle='#450a0a';cx.fillRect(e.x-e.r,e.y-e.r-6,e.r*2,3);cx.fillStyle='#ef4444';cx.fillRect(e.x-e.r,e.y-e.r-6,e.r*2*Math.max(0,e.hp/e.max),3)});
 PJ.forEach(p=>circ(p.x,p.y,4,'#fde047'));circ(C.x,C.y,11,C.inv>0?'#ffffff88':CL[S.cls].c,C.sh>0?'#38bdf8':null);
 cx.font='12px sans-serif';FT.forEach(f=>{cx.fillStyle=f.c;cx.fillText(f.s,f.x-8,f.y-(.8-f.t)*30)});
 cx.fillStyle='#450a0a';cx.fillRect(8,8,140,8);cx.fillStyle='#22c55e';cx.fillRect(8,8,140*Math.max(0,C.hp/C.max),8);
 cx.fillStyle='#fff';cx.fillText(`${F(Math.max(0,C.hp))}/${F(C.max)} · bajas ${C.kills}`,8,42);
 const b=E.find(e=>e.boss&&!e.dead);if(b){cx.fillStyle='#450a0a';cx.fillRect(160,8,192,8);cx.fillStyle='#a855f7';cx.fillRect(160,8,192*Math.max(0,b.hp/b.max),8);cx.fillStyle='#fff';cx.fillText(b.name+' · '+F(Math.max(0,b.hp)),160,30)}}
function loop(now){if(!C||!C.on){LP=0;return}if(!window.__arpgSafe2D&&!R3){last=now;requestAnimationFrame(loop);return}const dt=Math.min(.05,(now-last)/1000);last=now;if(!PAUSE)step(dt);if(C.on)SK[S.cls].forEach((k,i)=>{const b=$('sk'+i);if(b){b.textContent=S.level<UNLK[i]?'🔒 Nv '+UNLK[i]:k.n+' ('+COST[S.cls][i]+')'+(C.cd[i]>0?' '+C.cd[i].toFixed(1)+'s':'');b.disabled=C.cd[i]>0||S.level<UNLK[i]}});draw();if(!window.__arpgSafe2D&&R3&&['warming','timeout'].includes(window.__arpgThreeState))window.__arpgSetRendererState('ready');drawZ();if(Q&&Q.hud)Q.hud();if(C.on)requestAnimationFrame(loop);else LP=0}
const setT=e=>{const r=cv.getBoundingClientRect();if(C){const u=(e.clientX-r.left)*W/r.width-W/2,v=(e.clientY-r.top)*H/r.height-H/2,p=u/IA,q=v/IB;C.tgt=[C.x+(p+q)/2,C.y+(q-p)/2]}};
cv.onpointerdown=e=>{cv.setPointerCapture(e.pointerId);cv.dn=1;setT(e)};cv.onpointermove=e=>{if(cv.dn)setT(e)};cv.onpointerup=cv.onpointercancel=()=>{cv.dn=0;if(C)C.tgt=null};
window.addEventListener('keydown',e=>{const k=e.key.length>1?e.key:e.key.toLowerCase();K[mv(k)]=1;if(C&&C.on){const si=[KB.s1,KB.s2,KB.s3,KB.s4,KB.s5,KB.s6].indexOf(k);if(si>=0)cast(si);if(k.startsWith('Arrow'))e.preventDefault()}});
window.addEventListener('keyup',e=>{K[mv(e.key.length>1?e.key:e.key.toLowerCase())]=0});
$('cls').addEventListener('change',()=>{if(C)C.on=0});
/* ============ FASE 4: MODO AVENTURA + FISURAS ============ */
let Q=null,LP=0;   // Q = contexto de misión activo (hace que el motor de combate cambie de reglas)
const ACTS=['Bosque Maldito','Desierto de Ceniza','Cumbres Heladas','Ciudadela Caída','Abismo Infernal'];
const PREF=['casco','pecho','arma','amuleto','anillo'],PREFN=['cascos','petos','armas','amuletos','anillos'];   // botín dirigido de cada jefe
const BT=[['Limpiar cueva','cave'],['Matar élite','elite'],['Sobrevivir a una horda','horde']];
const newBounties=()=>Array.from({length:5},()=>({t:BT[ri(0,2)],done:0}));
Object.assign(S,{gold:0,mats:0,stones:1,grMax:1,grT:1,acts:ACTS.map(newBounties)});
const ilv=a=>Math.max(1,+$('ilvl').value||1)+2*a,goldFor=(a,f)=>Math.round(300*(a+1)*(1+S.level/5)*(1+tier(+$('dif').value)*.3)*f);
const pos=(y0,y1)=>[20+Math.random()*(MW-40),y0+Math.random()*(y1-y0)];
function runQ(o){const D={hx:1,dx:1,spawn(){},kill(){},tick(){},end(){},hud(){},win:null,res:''};for(const k in D)if(!(k in o))o[k]=D[k];Q=o;startCombat(3);cv.scrollIntoView({behavior:'smooth',block:'center'})}
function lootX(src,il,pref,tr,tag){if(S.inv.length>=60){S.gold+=100;return}let it;
 for(let t=0;t<(pref?15:1);t++){const w=weights(+$('dif').value,src);if(tr){w[3]*=1+tr/50;w[4]*=1+tr/30;w[5]*=1+tr/15}   // mejor suerte a mayor tier
  let x=Math.random()*w.reduce((a,b)=>a+b),r=0;while(r<5&&(x-=w[r])>=0)r++;it=gen(il,r,0);if(!pref||it.slot===pref)break}
 if(tag)it.name+=' ('+tag+')';S.inv.push(it);LOG.unshift(`<span style='color:${CFG.rar[it.r].c}'>${it.name} (${CFG.rar[it.r].n})</span>`);$('clog').innerHTML='Botín: '+LOG.slice(0,6).join(' · ')}
function bounty(a,i){const b=S.acts[a][i],k=b.t[1],q={hx:1+.25*a,dx:1+.1*a,txt:`${ACTS[a]}: ${b.t[0]}`,t:40,w:0,
 spawn(){if(k==='cave')for(let j=0;j<12+2*a;j++)E.push(mk(...pos(20,H*.45)));
  else if(k==='elite'){q.el=mk(W/2,60,0,1);E.push(q.el);for(let j=0;j<6;j++)E.push(mk(...pos(20,100)))}else E.push(mk(W/2,40))},
 tick(dt){if(k==='horde'){q.t-=dt;if((q.w-=dt)<=0){q.w=4;for(let j=0;j<4;j++)E.push(mk(...pos(15,45)))}}},
 win:()=>k==='cave'?E.every(e=>e.dead):k==='elite'?q.el.dead:q.t<=0,
 kill(e){if(e.el)lootX('jefe',ilv(a),null,0);else if(Math.random()<.08)lootX('normal',ilv(a),null,0)},
 end(w){if(!w){q.res='Misión fallida.';return}b.done=1;const g=goldFor(a,.2);S.gold+=g;S.mats+=2;q.res=`¡Misión completada! +${F(g)} oro${S.acts[a].every(x=>x.done)?' · ¡Alijo listo!':''}`},
 hud(){if(k==='horde'){cx.fillStyle='#fff';cx.font='12px sans-serif';cx.fillText(`Sobrevive: ${Math.max(0,Math.ceil(q.t))}s`,W/2-40,H-8)}}};
 runQ(q)}
function openCache(a){const g=goldFor(a,1);S.gold+=g;S.mats+=10+5*a;S.xp+=need(S.level)*.5*(1+xpBonus(+$('dif').value)/100);
 for(let u=0;u<500&&S.xp>=need(S.level);u++){S.xp-=need(S.level);if(S.level<70)S.level++;else S.par++}
 LOG=[];for(let i=0;i<3;i++)lootX('alijo',ilv(a),null,0,ACTS[a]);S.acts[a]=newBounties();S.inv.sort((x,y)=>y.r-x.r);
 msg(`Alijo: +${F(g)} oro, +${10+5*a} materiales y 3 ítems legendarios o mejores.`);$('lv').value=Math.min(S.level,70);render()}
function actBoss(a){const nm=BOSSES[a],q={hx:1+.25*a,dx:1+.1*a,txt:'Jefe: '+nm,
 spawn(){const b=mk(W/2,70,1);b.name=nm;E.push(b)},kill(e){if(e.boss)q.fin=1},win:()=>q.fin,
 end(w){if(!w)return;LOG=[];for(let i=0;i<2;i++)lootX('jefe',ilv(a)+4,null,0,nm);for(let i=ri(1,3);i>0;i--)lootX('jefe',ilv(a)+4,null,0,nm);const g=goldFor(a,1);S.gold+=g;q.res=`¡${nm} derrotado! +${F(g)} oro y botín.`}};runQ(q)}
function riftQ(tr){const gr=tr>0;if(gr&&S.stones<1)return msg('Necesitas una Piedra de Fisura Extrema.');if(gr)S.stones--;
 const il=Math.max(1,+$('ilvl').value||1)+tr,q={hx:gr?Math.pow(1.12,tr):1,dx:gr?Math.pow(1.08,tr):1,p:0,t:900,w:0,txt:gr?`Fisura Extrema T${tr} (15 min)`:'Fisura normal: llena la barra',
  fill(){while(!q.g&&E.filter(e=>!e.dead).length<10)E.push(mk(...pos(15,65),Math.random()<.12?0:0,Math.random()<.12))},
  spawn(){q.fill()},
  kill(e){if(e.boss){q.fin=1;return}q.p=Math.min(100,q.p+(e.el?8:2.5));if(!gr&&Math.random()<(e.el?.5:.08))lootX(e.el?'jefe':'normal',il,null,0);
   if(q.p>=100&&!q.g){q.g=1;const b=mk(W/2,60,1);b.name='Guardián de la Fisura';E.push(b)}},
  tick(dt){q.t-=dt;if(gr&&q.t<=0)end(0);else if(!q.g&&(q.w-=dt)<=0){q.w=1.5;q.fill()}},
  win:()=>q.fin,
  end(w){if(!w){q.res=gr?`Fisura fallida (${Math.floor(q.p)}%): pierdes la piedra.`:`Fisura abandonada (${Math.floor(q.p)}%).`;return}
   LOG=[];const n=gr?6+Math.floor(tr/5):ri(4,6);for(let i=0;i<n;i++)lootX(gr?'gr':'jefe',il,null,tr);
   const st=gr?ri(0,1):ri(1,2);S.stones+=st;if(gr&&tr>=S.grMax)S.grMax=tr+1;const g=goldFor(0,gr?tr+1:1);S.gold+=g;
   q.res=`¡Guardián vencido! ${n} ítems, +${st} piedra(s), +${F(g)} oro${gr?` · Tier ${S.grMax} desbloqueado`:''}.`},
  hud(){cx.fillStyle='#1f2937';cx.fillRect(0,H-12,W,12);cx.fillStyle=q.g?'#f43f5e':'#38bdf8';cx.fillRect(0,H-12,W*q.p/100,12);cx.fillStyle='#fff';cx.font='11px sans-serif';
   cx.fillText((q.g?'¡Guardián!':Math.floor(q.p)+'%')+(gr?' · '+Math.floor(Math.max(0,q.t)/60)+':'+String(Math.floor(Math.max(0,q.t)%60)).padStart(2,'0'):''),6,H-14)}};
 runQ(q)}
function grGo(){S.grT=Math.min(S.grMax,Math.max(1,+$('grt').value||1));riftQ(S.grT)}
function renderAdv(){$('gold').textContent=F(S.gold);$('mats').textContent=S.mats;$('stones').textContent=S.stones;
 $('adv').innerHTML=ACTS.map((n,a)=>{const bs=S.acts[a],dn=bs.filter(b=>b.done).length;
  return`<div class='it' style='border-left-color:var(--ac)'><h3>Acto ${a+1} · ${n} <span class='m'>(${dn}/5)</span></h3>`+bs.map((b,i)=>`<div class='row'><span>${b.done?'✅':'⬜'} ${b.t[0]}</span>${b.done?'':`<button class='sm' onclick='bounty(${a},${i})'>Ir</button>`}</div>`).join('')+
  `<div style='margin-top:4px'><button class='sm' ${dn<5?'disabled':''} onclick='openCache(${a})'>🎁 Abrir Alijo</button><button class='sm' onclick='world(${a})'>🌍 Explorar</button><button class='s sm' onclick='actBoss(${a})'>☠ ${BOSSES[a]} <span class='m'>(botín general)</span></button></div></div>`}).join('');
 $('rift').innerHTML=`<button onclick='riftQ(0)'>Fisura normal</button><div style='margin-top:8px'><label>Tier de Fisura Extrema (máx. desbloqueado: ${S.grMax})</label><input type='number' id='grt' min='1' value='${Math.min(S.grMax,S.grT)}'><button onclick='grGo()'>Entrar (usa 1 piedra)</button></div>`}
window.advReady=1;renderAdv();
/* ============ FASE 5: INTERFAZ (pestañas, cabecera, mochila, guardado) ============ */
const TABS=[['pj','Personaje','⚔️'],['inv','Mochila','🎒'],['arb','Árbol','🌳'],['avn','Aventura','🗺️'],['cmb','Combate','💥']];
[['stats','pj'],['eq','pj'],['dtab','pj'],['g1','inv'],['inv','inv'],['tree','arb'],['para','arb'],['adv','avn'],['rift','avn'],['cv','cmb']].forEach(([i,t])=>$(i).closest('section').dataset.tab=t);
document.querySelector('h1').remove();
const hdr=document.createElement('div');hdr.id='top';
hdr.innerHTML=`<div class='r'><b>⚔️ ARPG</b><span>Nv <b id='hl'></b></span><span>🪙 <b id='hg'></b></span><span class='m'>Dificultad:</span><span id='dslot'></span><button class='s sm' onclick="menu('pause')">⏸ Menú</button></div>`;
document.body.prepend(hdr);$('dif').previousElementSibling.remove();$('dslot').appendChild($('dif'));hdr.appendChild($('msg'));   // dificultad y avisos siempre visibles
const nav=document.createElement('div');nav.id='nav';
nav.innerHTML=TABS.map(([k,n,i])=>`<button id='t_${k}' onclick="showTab('${k}')">${i}<br>${n}</button>`).join('');document.body.append(nav);
function showTab(t){document.querySelectorAll('section').forEach(s=>s.style.display=s.dataset.tab===t?'':'none');TABS.forEach(([k])=>$('t_'+k).classList.toggle('on',k===t));scrollTo(0,0)}
// La dificultad se bloquea solo dentro de una Fisura Extrema
const sc0=startCombat;startCombat=function(m){$('dif').disabled=false;sc0(m);showTab('cmb')};
const rq0=riftQ;riftQ=function(t){rq0(t);if(t>0&&Q&&Q.txt.indexOf('Extrema')>=0&&C&&C.on)$('dif').disabled=true};
const en0=end;end=function(w){en0(w);$('dif').disabled=false};
const sp0=stopCombat;stopCombat=function(){sp0();$('dif').disabled=false};
// Mochila: filtros, orden, comparación de DPS y venta
const RN=CFG.rar.map(r=>r.n),worth=it=>Math.round(10*Math.pow(it.r+1,2)*(1+it.il/10));
function gain(it){if(it.slot==='arma'&&!CFG.classes[S.cls].w.includes(it.wt))return null;const o=S.eq[it.slot],d0=calc().dps;S.eq[it.slot]=it;const d1=calc().dps;if(o)S.eq[it.slot]=o;else delete S.eq[it.slot];return d0?(d1/d0-1)*100:0}
function sell(i){S.gold+=worth(S.inv[i]);S.inv.splice(i,1);render()}
function sellBulk(mx){let g=0;S.inv=S.inv.filter(it=>{if(it.r<=mx){g+=worth(it);return false}return true});S.gold+=g;msg(`Vendidos por ${F(g)} oro.`);render()}
function sortInv(k){if(k==1)S.inv.sort((a,b)=>b.r-a.r||b.il-a.il);else{const m=new Map(S.inv.map(it=>[it,gain(it)??-1e9]));S.inv.sort((a,b)=>m.get(b)-m.get(a))}render()}
function renderInv(){const f=S.fr||0,sl=S.fs||'';
 let h=`<div class='row'><span>Rareza ≥ <select onchange='S.fr=+this.value;renderInv()'>${RN.map((n,i)=>`<option value='${i}' ${i==f?'selected':''}>${n}</option>`).join('')}</select></span><span><select onchange='S.fs=this.value;renderInv()'><option value=''>Todos</option>${['arma',...Object.keys(CFG.slots)].map(k=>`<option ${k==sl?'selected':''}>${k}</option>`).join('')}</select></span></div>
 <div style='margin:6px 0'><button class='s sm' onclick='sortInv(1)'>Ordenar: rareza</button><button class='s sm' onclick='sortInv(2)'>Ordenar: mejora de DPS</button><button class='s sm' onclick='sellBulk(1)'>Vender comunes y poco comunes</button><button class='s sm' onclick='sellBulk(2)'>Vender hasta Épico</button></div>`;
 h+=S.inv.map((it,i)=>[it,i]).filter(([it])=>it.r>=f&&(!sl||it.slot===sl)).map(([it,i])=>{const g=gain(it);
  return card(it,`<div class='m'>${g==null?'No equipable por tu clase':`DPS ${g>=0?'▲':'▼'} ${Math.abs(g).toFixed(1)}%`} · vale ${F(worth(it))} oro</div><button onclick='equip(${i})'>Equipar</button><button class='s' onclick='stashIn(${i})'>Alijo</button><button class='s' onclick='openCraft(${i})'>🔨</button><button class='s' onclick='openCmp(${i})'>⇄</button>${it.pw&&!it.uq&&PWID[it.pw]?`<button class='s' onclick='cube(${i})'>Cubo</button>`:''}${(it.ns||0)>(it.sk||[]).length?`<button class='s' onclick='sock(${i})'>💎</button>`:''}<button class='s' onclick='sell(${i})'>Vender</button><button class='s' onclick='reforge(${i})'>Reforjar (${5*(it.r+1)} mat.)</button><button class='s' onclick='corrupt(${i})'>Corromper (${10*(it.r+1)} mat.)</button>`)}).join('')||`<div class='m'>Sin ítems con ese filtro.</div>`;
 $('inv').innerHTML=h}
// Guardado en el navegador
const KEY=window.__arpgSaveKey||'arpg-fase5';let NOSAVE=0,wp=0;
function save(){if(NOSAVE)return;try{localStorage.setItem(KEY,JSON.stringify({S,u:{il:$('ilvl').value,dif:$('dif').value,src:$('src').value}},(k,v)=>v instanceof Set?[...v]:v))}catch(e){$('sv').textContent='Guardado no disponible en este navegador.'}}
function load(){try{const d=JSON.parse(localStorage.getItem(KEY));if(!d)return;Object.assign(S,d.S);S.tr=new Set(d.S.tr);S.sel=null;$('cls').value=S.cls;$('lv').value=Math.min(S.level,70);$('ilvl').value=d.u.il;$('dif').value=d.u.dif;$('src').value=d.u.src}catch(e){}}
function wipe(){if(!wp){wp=1;msg('Pulsa otra vez para borrar tu partida.');setTimeout(()=>wp=0,3000);return}NOSAVE=1;try{localStorage.removeItem(KEY)}catch(e){}location.reload()}
const r0=render;render=function(){r0();renderInv();$('hl').textContent=S.level>=70?'70+P'+S.par:S.level;$('hg').textContent=F(S.gold);save()};
addEventListener('pagehide',save);
/* ============ v2: BALANCE, 6 HABILIDADES, STATS DE HABILIDAD, MENÚS Y ADMIN ============ */
Object.assign(S,{adm:{ed:1,eh:1,pd:1,xp:1,god:0,il:0}});let PAUSE=0,ZN=[];
// Poder esperado por nivel (curvas de referencia). Los enemigos se calculan contra esto, NO contra tu equipo.
const BAL={mob:[1.5,.05],el:[8,.1],boss:[40,.12]};   // [vida = x segundos de tu DPS esperado, daño = fracción de la vida esperada]
function Le(){return Math.max(1,S.level)+(S.level>=70?S.par:0)}
function refDPS(){return 20*Math.pow(1.08,Le()-1)}
function refHP(){return 130*Math.pow(1.055,Le()-1)}
// 6 habilidades por clase
SK.guerrero.push({n:'Torbellino',cd:9,t:'zone',m:.8,r:70,dur:3,follow:1},{n:'Furia Titán',cd:11,t:'aoe',m:5,r:130},{n:'Recuperación',cd:18,t:'heal',pct:.35});
SK.cazador.push({n:'Trampa Explosiva',cd:8,t:'zone',m:1.2,r:70,dur:4,at:1,slow:1},{n:'Flecha Perforante',cd:5,t:'proj',m:4,pierce:1},{n:'Marca de Muerte',cd:14,t:'buff',dur:8});
SK.arcanista.push({n:'Lluvia de Meteoros',cd:10,t:'zone',m:1.5,r:90,dur:4,at:1},{n:'Rayo Perforante',cd:5,t:'proj',m:3.5,pierce:1},{n:'Sifón Vital',cd:16,t:'heal',pct:.3});
function shoot(a,m,r,pr){PJ.push({x:C.x,y:C.y,vx:Math.cos(a)*360,vy:Math.sin(a)*360,m,r,pr,h:new Set(),life:1.2})}
function cast(i){if(!C||!C.on||C.cd[i]>0)return;const k=SK[S.cls][i];if(!k)return;const s=C.s,n=nearest(),m=(k.m||0)*(1+(s.P['sk'+i]||0)/100);
 C.cd[i]=k.cd*(1-Math.min(75,s.P.cdr||0)/100)*(1-Math.min(60,s.P['kc'+i]||0)/100);
 if(k.t==='aoe')boom(k.at&&n?n.x:C.x,k.at&&n?n.y:C.y,k.r,m,k.slow);
 else if(k.t==='dash'){const a=aim();C.x=cl(C.x+a[0]*k.dist,12,MW-12);C.y=cl(C.y+a[1]*k.dist,12,MH-12);if(m)boom(C.x,C.y,k.r,m);if(k.inv)C.inv=k.inv}
 else if(k.t==='fan'){const a=aim(),b=Math.atan2(a[1],a[0]);for(let j=0;j<k.k;j++)shoot(b+(j-(k.k-1)/2)*.18,m,0)}
 else if(k.t==='proj'){const a=aim();shoot(Math.atan2(a[1],a[0]),m,k.r||0,k.pierce)}
 else if(k.t==='zone')ZN.push({x:k.at&&n?n.x:C.x,y:k.at&&n?n.y:C.y,r:k.r,m,t:k.dur,tk:0,fl:k.follow,slow:k.slow});
 else if(k.t==='heal')C.hp=Math.min(C.max,C.hp+C.max*k.pct);
 else if(k.t==='buff')C.buff=k.dur;else{C.sh=C.max*.3;C.shT=k.dur}}
function zoneTick(dt){for(const z of ZN){z.t-=dt;if(z.fl){z.x=C.x;z.y=C.y}if((z.tk-=dt)<=0){z.tk=.4;for(const e of E)if(!e.dead&&Math.hypot(e.x-z.x,e.y-z.y)<z.r+e.r){hurt(e,z.m);if(z.slow)e.slow=1}}}ZN=ZN.filter(z=>z.t>0)}
function drawZ(){for(const z of ZN){cx.beginPath();cx.arc(z.x,z.y,z.r,0,6.283);cx.fillStyle='rgba(251,146,60,.18)';cx.fill();cx.strokeStyle='#fb923c';cx.stroke()}}
// Stats de habilidad en objetos: +% de daño o -% de enfriamiento de UNA habilidad, crece con el iLvl
function skAff(it,R,il,cl,r){const n=[0,.1,.35,.7,1,1][r]>Math.random()?(r>=4?ri(1,2):1):0;
 for(let i=0;i<n;i++){const idx=ri(0,5),cd=Math.random()<.3,b=cd?[5,12]:[12,30],q=R.perfect?1:rf(.5,1),v=+((b[0]+(b[1]-b[0])*q)*scs(il)*R.m).toFixed(1);
  it.af.push({id:(cd?'kc':'sk')+idx,l:(cd?'reduc. de enfriamiento de ':'daño de ')+SK[cl][idx].n+' ('+CFG.classes[cl].n+')',v,t:'p',cls:cl})}}
function kit(){if(S.eq.arma)return;const W=CFG.classes[S.cls].w;for(let t=0;t<80;t++){const it=gen(1,0,0);if(it.slot==='arma'&&W.includes(it.wt)){S.eq.arma=it;return}}}   // arma inicial
const r1=render;render=function(){kit();if(!S.adm.il)$('ilvl').value=Le();r1()};   // iLvl automático = nivel (+Paragon)
// ---- Menús ----
const ov=document.createElement('div');ov.id='ov';document.body.append(ov);
function menu(k){if(!k){ov.style.display='none';PAUSE=0;last=performance.now();return}PAUSE=C&&C.on?1:0;ov.style.display='block';let h='';
 if(k==='main')h=`<h2 style='text-align:center'>⚔️ ARPG</h2><p class='m' style='text-align:center'>Hack and slash con botín, árbol pasivo, Paragon, Fisuras y Tormento.</p><button data-a='close'>▶ Continuar</button><label>Nueva partida (borra el guardado)</label>${Object.entries(CFG.classes).map(([c,o])=>`<button class='s' data-a='new:${c}'>${o.n} (${o.main.toUpperCase()})</button>`).join('')}<button class='s' data-a='opt'>⚙ Opciones</button><button class='s' data-a='adm'>🛠 Menú admin</button>`;
 else if(k==='pause')h=`<h2>⏸ Pausa</h2><button data-a='close'>▶ Reanudar</button><button class='s' data-a='tab:inv'>🎒 Inventario</button><button class='s' data-a='tab:pj'>⚔️ Personaje</button><button class='s' data-a='stop'>🏳 Abandonar combate</button><button class='s' data-a='adm'>🛠 Admin</button><button class='s' data-a='opt'>⚙ Opciones</button><button class='s' data-a='snd'>🔊 Sonido on/off</button><button class='s' data-a='main'>🏠 Menú principal</button>`;
 else h=adminHTML();ov.innerHTML=`<div class='bx'>${h}</div>`}
function adminHTML(){const s=calc(),d=+$('dif').value,mh=refDPS()*hpMult(d)*BAL.mob[0]*S.adm.eh,md=refHP()*dmgMult(d)*BAL.mob[1]*S.adm.ed*(1-s.aR)*(1-s.rR);
 const mu=[['ed','Daño enemigo ×'],['eh','Vida enemiga ×'],['pd','Tu daño ×'],['xp','EXP ×']];
 return`<h2>🛠 Admin</h2><label>Generar ítems</label><select id='ar' style='width:auto'><option value='-1'>Rareza según drop</option>${RN.map((n,i)=>`<option value='${i}'>${n}</option>`).join('')}</select> <select id='as' style='width:auto'><option value=''>Cualquier tipo</option>${['arma',...Object.keys(CFG.slots)].map(k=>`<option>${k}</option>`).join('')}</select> <input id='an' type='number' value='5' min='1' max='30'> <button class='ib' data-a='gen'>Generar</button>
 <label>Atajos</label>${[['lv5','+5 niveles'],['lv70','Nivel 70'],['par','+10 Paragon'],['gold','+100k oro'],['stones','+3 piedras'],['quests','Completar misiones'],['tier','+10 tier máx.'],['clear','Vaciar mochila'],['unq','Generar único']].map(([a,t])=>`<button class='ib s sm' data-a='${a}'>${t}</button>`).join('')}
 <label>Balance en vivo</label>${mu.map(([k,t])=>`<div class='row'><span>${t}</span><input type='number' step='0.1' min='0.1' data-k='${k}' value='${S.adm[k]}'></div>`).join('')}
 <label><input type='checkbox' data-k='god' ${S.adm.god?'checked':''}> Inmortal</label><label><input type='checkbox' data-k='il' ${S.adm.il?'checked':''}> iLvl manual (usa el campo del generador)</label>
 <label>Laboratorio</label><div class='m'>Poder esperado nv ${Le()}: DPS ${F(refDPS())} · Vida ${F(refHP())}<br>Tu poder: DPS ${F(s.dps)} (${(s.dps/refDPS()*100).toFixed(0)}%) · Vida ${F(s.hp)} (${(s.hp/refHP()*100).toFixed(0)}%)<br>Enemigo común: vida ${F(mh)}, lo matas en ${(mh/s.dps).toFixed(1)}s · te pega ${F(md)}, aguantas ${Math.floor(s.hp/md)} golpes</div><button data-a='close'>Cerrar</button>`}
const cheat=f=>{f();$('lv').value=Math.min(S.level,70);render();msg('Hecho.');menu('admin')};
function adminGen(){const r=+$('ar').value,sl=$('as').value,n=Math.min(30,+$('an').value||1),il=Math.max(1,+$('ilvl').value||Le());let g=0;
 for(let i=0;i<n&&S.inv.length<60;i++){let it;const rr=r<0?rollRar(+$('dif').value,'normal'):r;for(let t=0;t<80;t++){it=gen(il,rr,0);if(!sl||it.slot===sl)break}S.inv.push(it);g++}
 S.inv.sort((a,b)=>b.r-a.r);render();msg(g+' ítems generados.');menu('admin')}
const ACT={close:()=>menu(),main:()=>menu('main'),adm:()=>menu('admin'),tab:t=>{menu();showTab(t)},stop:()=>{stopCombat();menu();showTab('avn')},gen:adminGen,
 new:c=>{NOSAVE=1;try{localStorage.removeItem(KEY);localStorage.setItem(KEY+'c',c)}catch(e){}location.reload()},
 lv5:()=>cheat(()=>S.level=Math.min(70,S.level+5)),lv70:()=>cheat(()=>S.level=70),par:()=>cheat(()=>{S.level=70;S.par+=10}),gold:()=>cheat(()=>S.gold+=1e5),stones:()=>cheat(()=>S.stones+=3),
 quests:()=>cheat(()=>S.acts.forEach(a=>a.forEach(b=>b.done=1))),tier:()=>cheat(()=>S.grMax+=10),clear:()=>cheat(()=>S.inv=[])};
ov.onclick=e=>{const a=e.target.dataset.a;if(a){const[f,p]=a.split(':');ACT[f](p)}};
ov.onchange=e=>{const k=e.target.dataset.k;if(k){S.adm[k]=e.target.type==='checkbox'?+e.target.checked:Math.max(.1,+e.target.value||1);save()}};
addEventListener('keydown',e=>{if(e.key==='Escape'||e.key==='p'&&e.target.tagName!=='INPUT')ov.style.display==='block'?menu():menu('pause')});
function newc(){try{const c=localStorage.getItem(KEY+'c');if(c){localStorage.removeItem(KEY+'c');S.cls=c;$('cls').value=c}}catch(e){}}
/* ============ v3: MUNDO ABIERTO, CÁMARA, TIPOS DE ENEMIGO Y DISEÑOS ============ */
let MW=360,MH=400,OB=[],EP=[],CX=0,CY=0;
// Biomas (uno por acto): colores, obstáculos y qué enemigos habitan
const BIO=[
 {n:'Bosque Maldito',bg:'#14231a',gr:'#1b2f22',ob:['#1f5130','#2d6a3f'],tint:'#6b8f5a',obk:'tree',ros:['grunt','rusher','grunt','arq']},
 {n:'Desierto de Ceniza',bg:'#2a2118',gr:'#35291d',ob:['#6b5a45','#4a3d2e'],tint:'#c0925a',ros:['rusher','arq','rusher','grunt']},
 {n:'Cumbres Heladas',bg:'#16222b',gr:'#1d2e3a',ob:['#9fc3d6','#6d8fa3'],tint:'#8ec5e6',ros:['arq','brute','grunt','arq']},
 {n:'Ciudadela Caída',bg:'#1d1b24',gr:'#26232f',ob:['#5b5670','#3c384d'],tint:'#9a8fc4',ros:['grunt','brute','arq','brute']},
 {n:'Abismo Infernal',bg:'#2a1414',gr:'#391a1a',ob:['#7a2a1a','#3d1410'],tint:'#e0603a',ros:['rusher','brute','arq','grunt']}];
// Tipos: [vida, daño, velocidad, tamaño]
function tyMod(e,ty){const M={grunt:[1,1,1,1],rusher:[.6,.7,1.9,.8],arq:[.7,.9,1,.9],brute:[3.5,2,.55,1.5]}[ty];e.ty=ty;e.hp*=M[0];e.max=e.hp;e.dmg*=M[1];e.sp*=M[2];e.r*=M[3];
 if(ty==='rusher')e.col='#a16207';if(ty==='arq')e.col='#cbd5e1';if(ty==='brute')e.col='#7f1d1d'}
const mk0=mk;mk=function(x,y,b,el){const e=mk0(x,y,b,el);if(!b&&!el&&!(Q&&Q.bio))tyMod(e,['grunt','grunt','rusher','arq','brute'][ri(0,4)]);return e};   // variedad en arenas y fisuras
function mkT(x,y,ty,B){const e=mk0(x,y,0,0);tyMod(e,ty);if(B)e.col=B.tint;return e}
function arq(e,d,dt){e.t4-=dt;const a=Math.atan2(C.y-e.y,C.x-e.x);   // el arquero mantiene la distancia y dispara
 if(d<150){e.x-=Math.cos(a)*e.sp*dt;e.y-=Math.sin(a)*e.sp*dt}else if(d>210){e.x+=Math.cos(a)*e.sp*dt;e.y+=Math.sin(a)*e.sp*dt}
 if(e.t4<=0&&d<260){e.t4=2.2;EP.push({x:e.x,y:e.y,vx:Math.cos(a)*220,vy:Math.sin(a)*220,dmg:e.dmg*1.2,life:1.6})}}
const push=(a,o,r)=>{const dx=a.x-o.x,dy=a.y-o.y,m=o.r+r;if(dx>m||dx<-m||dy>m||dy<-m)return;const d=Math.hypot(dx,dy);if(d<m&&d>0){a.x=o.x+dx/d*m;a.y=o.y+dy/d*m}};
function zoneTick(dt){for(const z of ZN){z.t-=dt;if(z.fl){z.x=C.x;z.y=C.y}if((z.tk-=dt)<=0){z.tk=.4;for(const e of E)if(!e.dead&&Math.hypot(e.x-z.x,e.y-z.y)<z.r+e.r){hurt(e,z.m);if(z.slow)e.slow=1}}}ZN=ZN.filter(z=>z.t>0);
 for(const p of EP){p.x+=p.vx*dt;p.y+=p.vy*dt;p.life-=dt;if(Math.hypot(p.x-C.x,p.y-C.y)<13){p.life=0;ouch(p.dmg)}}EP=EP.filter(p=>p.life>0);
 for(const o of near3(C.x,C.y))push(C,o,11);for(const e of E)if(!e.dead)for(const o of near3(e.x,e.y))push(e,o,e.r)}   // colisiones con árboles y rocas
// ---- Mundo abierto por acto ----
function world(a){const B=BIO[a],bs=S.acts[a],q={hx:1+.25*a,dx:1+.1*a,txt:'Explorando: '+B.n,bio:B,mk:[],
 spawn(){MW=4000;MH=3000;C.x=MW/2;C.y=MH-90;OB=[];
  for(let i=0;i<420;i++){const x=40+Math.random()*(MW-80),y=40+Math.random()*(MH-200);if(Math.hypot(x-C.x,y-C.y)>100)OB.push({x,y,r:14+Math.random()*14,k:i%2})}
  const camp=(x,y,n,el)=>{const g=[];for(let i=0;i<n;i++){const e=mkT(x+rf(-60,60),y+rf(-60,60),B.ros[ri(0,B.ros.length-1)],B);e.ag=0;E.push(e);g.push(e)}
   if(el){const e=mk0(x,y,0,1);e.ag=0;E.push(e);g.push(e)}return g};
  for(let i=0;i<26;i++)camp(rf(150,MW-150),rf(120,MH-420),ri(4,7));                 // campamentos libres
  bs.forEach((b,i)=>{if(b.done)return;const k=b.t[1],x=150+i*(MW-300)/4,y=rf(250,MH-450);   // misiones del acto = campamentos marcados con !
   q.mk.push({x,y,b,c:{cave:'#38bdf8',elite:'#f59e0b',horde:'#f43f5e'}[k],g:camp(x,y,k==='elite'?5:k==='horde'?16:10+2*a,k==='elite')})});
  const bb=mk0(MW/2,90,1);bb.name=BOSSES[a];bb.ag=0;bb.col=B.tint;E.push(bb);q.boss=bb},
 tick(){q.mk.forEach(m=>{if(!m.done&&m.g.every(e=>e.dead)){m.done=1;m.b.done=1;const g=goldFor(a,.2);S.gold+=g;S.mats+=2;
   msg(`¡${m.b.t[0]} completada! +${F(g)} oro${S.acts[a].every(x=>x.done)?' · ¡Alijo listo!':''}`);renderAdv()}})},
 kill(e){if(e.boss){for(let i=ri(3,5);i>0;i--)lootX('jefe',ilv(a)+4,null,0,BOSSES[a]);msg(`¡${BOSSES[a]} derrotado!`)}else if(e.el)lootX('jefe',ilv(a),null,0);else if(Math.random()<.1)lootX('normal',ilv(a),null,0)},
 end(w){if(!w)q.res='Caíste en '+B.n+'. Vuelve a entrar desde Aventura.'},
 hud(){cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(`Misiones ${bs.filter(b=>b.done).length}/5 · Jefe ${q.boss.dead?'derrotado':'vivo'}`,74,H-52)}};
 runQ(q)}
// ---- Diseños ----
function drawE(e){const a=Math.atan2(C.y-e.y,C.x-e.x),r=e.r,t=e.ty;cx.save();cx.translate(e.x,e.y);cx.fillStyle='rgba(0,0,0,.35)';cx.beginPath();cx.ellipse(0,r*.6,r,r*.5,0,0,6.283);cx.fill();cx.rotate(a);
 cx.fillStyle=e.slow>0?'#7dd3fc':e.col;cx.beginPath();
 if(t==='rusher'){cx.ellipse(0,0,r*1.5,r*.8,0,0,6.283);cx.fill();cx.beginPath();cx.moveTo(r,-r*.5);cx.lineTo(r*1.6,-r*.9);cx.lineTo(r*1.3,-r*.1);cx.moveTo(r,r*.5);cx.lineTo(r*1.6,r*.9);cx.lineTo(r*1.3,r*.1);cx.fill()}
 else if(t==='brute'){cx.arc(0,0,r,0,6.283);cx.fill();cx.fillStyle='#1f2937';for(let i=0;i<6;i++){const g=i*1.047;cx.beginPath();cx.moveTo(Math.cos(g-.2)*r,Math.sin(g-.2)*r);cx.lineTo(Math.cos(g)*(r+6),Math.sin(g)*(r+6));cx.lineTo(Math.cos(g+.2)*r,Math.sin(g+.2)*r);cx.fill()}}
 else{cx.arc(0,0,r*(t==='arq'?.85:1),0,6.283);cx.fill();if(t==='arq'){cx.strokeStyle='#d6c7a1';cx.lineWidth=2;cx.beginPath();cx.arc(r*.9,0,r*1.2,-1,1);cx.stroke()}
  else{cx.fillStyle='#e5e7eb';cx.beginPath();cx.moveTo(-r*.2,-r*.8);cx.lineTo(-r*.6,-r*1.5);cx.lineTo(r*.2,-r*.9);cx.moveTo(-r*.2,r*.8);cx.lineTo(-r*.6,r*1.5);cx.lineTo(r*.2,r*.9);cx.fill()}}
 cx.fillStyle=e.boss?'#fde047':'#f87171';cx.beginPath();cx.arc(r*.5,-r*.3,r*.16,0,6.283);cx.arc(r*.5,r*.3,r*.16,0,6.283);cx.fill();
 if(e.boss||e.el){cx.strokeStyle=e.boss?'#c084fc':'#f59e0b';cx.lineWidth=2;cx.beginPath();cx.arc(0,0,r+4,0,6.283);cx.stroke()}cx.restore();
 cx.fillStyle='#450a0a';cx.fillRect(e.x-r,e.y-r-8,r*2,3);cx.fillStyle='#ef4444';cx.fillRect(e.x-r,e.y-r-8,r*2*Math.max(0,e.hp/e.max),3)}
function drawPl(){const c=CL[S.cls].c;cx.save();cx.translate(C.x,C.y);cx.fillStyle='rgba(0,0,0,.35)';cx.beginPath();cx.ellipse(0,7,12,6,0,0,6.283);cx.fill();cx.rotate(C.fa||0);
 cx.globalAlpha=C.inv>0?.45:1;cx.fillStyle=c;cx.strokeStyle='#e5e7eb';cx.lineWidth=2;cx.beginPath();
 if(S.cls==='guerrero'){cx.arc(0,0,11,0,6.283);cx.fill();cx.fillStyle='#9ca3af';cx.beginPath();cx.arc(-1,-9,5,0,6.283);cx.arc(-1,9,5,0,6.283);cx.fill();cx.beginPath();cx.moveTo(8,7);cx.lineTo(30,7);cx.stroke()}   // armadura y espada
 else if(S.cls==='cazador'){cx.moveTo(12,0);cx.lineTo(-9,-10);cx.lineTo(-9,10);cx.closePath();cx.fill();cx.strokeStyle='#d6c7a1';cx.beginPath();cx.arc(10,0,14,-1.2,1.2);cx.stroke()}   // capucha y arco
 else{cx.moveTo(10,0);cx.lineTo(-11,-11);cx.lineTo(-11,11);cx.closePath();cx.fill();cx.beginPath();cx.moveTo(-4,12);cx.lineTo(18,12);cx.stroke();cx.fillStyle='#60a5fa';cx.beginPath();cx.arc(20,12,4,0,6.283);cx.fill()}   // túnica y bastón
 cx.restore();if(C.sh>0){cx.strokeStyle='#38bdf8';cx.beginPath();cx.arc(C.x,C.y,16,0,6.283);cx.stroke()}}
function draw(){const B=(Q&&Q.bio)||{bg:'#14141c',gr:'#22222e',ob:['#3a3a4a','#2a2a38']};CX=cl(C.x-W/2,0,Math.max(0,MW-W));CY=cl(C.y-H/2,0,Math.max(0,MH-H));
 const n0=nearest();C.fa=n0?Math.atan2(n0.y-C.y,n0.x-C.x):C.tgt?Math.atan2(C.tgt[1]-C.y,C.tgt[0]-C.x):(C.fa||0);
 cx.fillStyle=B.bg;cx.fillRect(0,0,W,H);cx.save();cx.translate(-CX,-CY);cx.strokeStyle=B.gr;cx.lineWidth=1;
 for(let i=Math.floor(CX/40)*40;i<CX+W+40;i+=40){cx.beginPath();cx.moveTo(i,CY);cx.lineTo(i,CY+H);cx.stroke()}
 for(let i=Math.floor(CY/40)*40;i<CY+H+40;i+=40){cx.beginPath();cx.moveTo(CX,i);cx.lineTo(CX+W,i);cx.stroke()}
 cx.strokeStyle='#ef444455';cx.strokeRect(0,0,MW,MH);
 const circ=(x,y,r,f,s)=>{cx.beginPath();cx.arc(x,y,r,0,6.283);if(f){cx.fillStyle=f;cx.fill()}if(s){cx.strokeStyle=s;cx.stroke()}};
 OB.forEach(o=>{if(o.x<CX-40||o.x>CX+W+40||o.y<CY-40||o.y>CY+H+40)return;if(B.obk==='tree'){circ(o.x,o.y+o.r*.4,o.r*.35,'#3b2a1a');circ(o.x,o.y-o.r*.2,o.r,B.ob[o.k])}else{circ(o.x,o.y,o.r,B.ob[o.k]);circ(o.x-o.r*.3,o.y-o.r*.3,o.r*.45,B.ob[1-o.k])}});
 ((Q&&Q.mk)||[]).forEach(m=>{if(!m.done){circ(m.x,m.y,28,null,m.c);cx.fillStyle=m.c;cx.font='bold 14px sans-serif';cx.fillText('!',m.x-3,m.y-34)}});
 TG.forEach(g=>g.fx?circ(g.x,g.y,g.r,null,`rgba(251,191,36,${g.t*3})`):circ(g.x,g.y,g.r,`rgba(239,68,68,${.15+.3*(1-g.t)})`,'#ef4444'));
 E.forEach(e=>{if(e.x>CX-40&&e.x<CX+W+40&&e.y>CY-40&&e.y<CY+H+40)drawE(e)});PJ.forEach(p=>circ(p.x,p.y,4,'#fde047'));EP.forEach(p=>circ(p.x,p.y,4,'#f87171'));drawPl();
 cx.font='12px sans-serif';FT.forEach(f=>{cx.fillStyle=f.c;cx.fillText(f.s,f.x-8,f.y-(.8-f.t)*30)});cx.restore();
 if(!R3){cx.fillStyle='#450a0a';cx.fillRect(8,8,140,8);cx.fillStyle='#22c55e';cx.fillRect(8,8,140*Math.max(0,C.hp/C.max),8);cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(`${F(Math.max(0,C.hp))}/${F(C.max)} · bajas ${C.kills}`,8,42);}
 const b=E.find(e=>e.boss&&!e.dead&&e.ag!==0);if(b){cx.fillStyle='#450a0a';cx.fillRect(8,50,140,8);cx.fillStyle='#a855f7';cx.fillRect(8,50,140*Math.max(0,b.hp/b.max),8);cx.fillStyle='#fff';cx.fillText((b.name||'Jefe')+' · '+F(Math.max(0,b.hp)),8,70)}
 if(MW>W){const k=70/MW,x0=W-78;cx.fillStyle='rgba(0,0,0,.55)';cx.fillRect(x0,8,70,MH*k);((Q&&Q.mk)||[]).forEach(m=>{if(!m.done){cx.fillStyle=m.c;cx.fillRect(x0+m.x*k-2,8+m.y*k-2,4,4)}});
  if(Q&&Q.boss&&!Q.boss.dead){cx.fillStyle='#c084fc';cx.fillRect(x0+Q.boss.x*k-3,8+Q.boss.y*k-3,6,6)}cx.fillStyle='#fff';cx.fillRect(x0+C.x*k-2,8+C.y*k-2,4,4)}}
function drawZ(){cx.save();cx.translate(-CX,-CY);for(const z of ZN){cx.beginPath();cx.arc(z.x,z.y,z.r,0,6.283);cx.fillStyle='rgba(251,146,60,.18)';cx.fill();cx.strokeStyle='#fb923c';cx.stroke()}cx.restore()}
/* ============ v4: BUGS, BALANCE DE DROPS, STATS NUEVAS, SONIDO ============ */
// BUG arma inicial: ahora se entrega UNA sola vez por clase (antes reaparecía al quitarla = ítems infinitos)
function kit(){S.kit=S.kit||{};if(S.eq.arma||S.kit[S.cls])return;S.kit[S.cls]=1;const W=CFG.classes[S.cls].w;for(let t=0;t<80;t++){const it=gen(1,0,0);if(it.slot==='arma'&&W.includes(it.wt)){S.eq.arma=it;return}}}
// BUG Paragon: las curvas de referencia crecían 1.055^nivel sin freno (1e71 a Paragon 3000). Ahora, tras el 70, siguen el crecimiento real del equipo (×1.035 por iLvl)
function refDPS(){const L=Math.max(1,S.level),P=S.level>=70?S.par:0;return 20*Math.pow(1.08,Math.min(L,70)-1)*Math.pow(1.071,P)}
function refHP(){const L=Math.max(1,S.level),P=S.level>=70?S.par:0;return 130*Math.pow(1.055,Math.min(L,70)-1)*Math.pow(1.035,P)}
// Rarezas bloqueadas por nivel y dificultad: [nivel mínimo, dificultad mínima]. Las comunes importan al inicio.
const UNL=[[1,0],[1,0],[8,0],[20,0],[45,3],[70,5]];
CFG.rar[3].w=2.5;CFG.rar[4].w=.5;CFG.rar[5].w=.03;CFG.src.alijo[1]=[0,.6,3,2,.3,0];CFG.src.jefe[1]=[.1,.4,1.5,1.5,1.5,2];
function weights(d,src){const T=Math.max(0,d-3),bt=[1,1,1,1+.15*T,1+.25*T,1+.4*T],L=Le(),gr=src==='gr';
 const w=CFG.rar.map((r,i)=>(L>=UNL[i][0]&&(d>=UNL[i][1]||gr)?1:0)*r.w*bt[i]*CFG.src[src][1][i]);return w.some(x=>x>0)?w:CFG.rar.map((r,i)=>i===1?1:0)}
// Stats nuevas (todas con efecto real en combate)
CFG.afx.push({id:'ms',l:'Vel. de Movimiento',t:'p',r:[3,8]},{id:'dr',l:'Reducc. de Daño',t:'p',r:[2,5]},{id:'kd',l:'Daño a Élites y Jefes',t:'p',r:[8,20],pri:1},{id:'areadmg',l:'Daño de Área',t:'p',r:[6,15],pri:1},
 {id:'regen',l:'Regen. de Vida/s',t:'f',r:[2,8]},{id:'lph',l:'Vida por Golpe',t:'f',r:[3,10]},{id:'gf',l:'Hallazgo de Oro',t:'p',r:[10,30]},
 {id:'hp',l:'% Vida',t:'p',r:[3,8]},{id:'armorpct',l:'% Armadura',t:'p',r:[5,12]},{id:'respct',l:'% Resistencias',t:'p',r:[5,12]});
// Desguace y reforja: las comunes dan materiales y los materiales mejoran lo que usas
function sellBulk(mx){let g=0,m=0;S.inv=S.inv.filter(it=>{if(it.r<=mx){g+=worth(it);m+=it.r+1;return false}return true});S.gold+=g;S.mats+=m;msg(`Vendidos por ${F(g)} oro y desguazados: +${m} materiales.`);render()}
function reforge(i){const it=S.inv[i],c=5*(it.r+1);if(S.mats<c)return msg(`Necesitas ${c} materiales.`);S.mats-=c;let n;for(let t=0;t<120;t++){n=gen(it.il,it.r,0);if(n.slot===it.slot&&(!it.wt||n.wt===it.wt))break}S.inv[i]=n;msg('Reforjado: nuevos afijos.');render()}
// Sonido (WebAudio, sin archivos). Activa/desactiva en Menú > Sonido.
let AC=null,lh=0;const snd=(f,d=.06,t='square',v=.05)=>{if(S.adm.mute)return;try{AC=AC||new(window.AudioContext||window.webkitAudioContext)();const o=AC.createOscillator(),g=AC.createGain();o.type=t;o.frequency.value=f;g.gain.value=v*((self.OPT||{}).vol??1);g.gain.exponentialRampToValueAtTime(.0001,AC.currentTime+d);o.connect(g);g.connect(AC.destination);o.start();o.stop(AC.currentTime+d)}catch(e){}};
const h0=hurt;hurt=function(e,m){h0(e,m);const n=performance.now();if(n-lh>60){lh=n;snd(e.dead?180:300+Math.random()*80,.05)}};
const c0=cast;cast=function(i){const w=C&&C.cd[i]>0;c0(i);if(!w)snd(520,.12,'sawtooth')};
const o0=ouch;ouch=function(r){const h=C&&C.hp;o0(r);if(C&&C.hp<h)snd(110,.1,'sawtooth',.07)};
const l0=lootX;lootX=function(s,il,p,t,g){const n=S.inv.length;l0(s,il,p,t,g);if(S.inv.length>n)snd(500+S.inv[S.inv.length-1].r*150,.15,'triangle',.06)};
const e0=end;end=function(w){e0(w);snd(w?880:80,.4,'triangle',.08)};
ACT.snd=()=>{S.adm.mute=S.adm.mute?0:1;msg(S.adm.mute?'Sonido apagado.':'Sonido encendido.');save()};
/* ============ v5: MUNDO POR ZONAS EN TIEMPO REAL (poblado, puertas, paneles con teclas) ============ */
document.head.append(Object.assign(document.createElement('style'),{textContent:'#pn{display:none;position:fixed;inset:0;z-index:15;background:rgba(0,0,0,.65);overflow:auto;padding:calc(10px + env(safe-area-inset-top,0px)) 8px calc(10px + env(safe-area-inset-bottom,0px))}#pn section{max-width:720px;margin:8px auto}#msg{position:fixed;top:calc(8px + env(safe-area-inset-top,0px));left:50%;transform:translateX(-50%);z-index:30;background:rgba(0,0,0,.75);color:#fff;padding:4px 12px;border-radius:8px;pointer-events:none;min-height:0}#msg:empty{display:none}body{padding-bottom:12px}'}));
const pn=document.createElement('div');pn.id='pn';document.body.append(pn);
document.body.append($('msg'));const advS=$('adv').closest('section');advS.insertAdjacentHTML('afterbegin','<label>Dificultad (no se puede cambiar dentro de una Fisura Extrema)</label><div id=\'dsl\'></div>');$('dsl').append($('dif'));
$('top').style.display='none';$('nav').style.display='none';
['pj','inv','arb','avn'].forEach(t=>document.querySelectorAll('section[data-tab='+t+']').forEach(s=>pn.append(s)));
pn.insertAdjacentHTML('beforeend',"<section data-tab='map'><h2>🗺 Mapa y viajes</h2><div id='mapl'></div></section><section data-tab='shop'><h2>🛒 Mercader</h2><div id='shopl'></div></section>");
pn.insertAdjacentHTML('afterbegin',"<div style='text-align:right;max-width:720px;margin:auto'><button class='s sm' onclick=\"showTab('cmb')\">✖ Cerrar (Esc)</button></div>");
const cs=$('cv').closest('section');cs.querySelector('h2').remove();cs.querySelectorAll(':scope>button').forEach(b=>b.remove());cs.querySelector('p').remove();
$('sk').insertAdjacentHTML('beforebegin',"<div id='kb' style='margin-top:6px'>"+[['i','🎒 I'],['c','👤 C'],['t','🌳 T'],['b','📜 B'],['m','🗺 M'],['e','💬 E'],['q','🧪 Q']].map(([k,t])=>`<button class='s sm' data-k='${k}'>${t}</button>`).join('')+"</div>");
$('clog').insertAdjacentHTML('afterend',"<p class='m'>Moverte: WASD o mantener toque · 1-6 habilidades · E hablar · Q poción · I inventario · C personaje · T árbol y Paragon · B misiones · M mapa · Esc pausa</p>");
$('kb').onclick=e=>{const k=e.target.dataset.k;if(k)dispatchEvent(new KeyboardEvent('keydown',{key:k}))};
let PT=null,ZID='town',DR=[],NP=[],CH=[],NEAR=null,SH=null;
function showTab(t){if(!t||t==='cmb'){PT=null;pn.style.display='none';PAUSE=C&&C.dead?1:0;last=performance.now();return}PT=t;pn.style.display='block';pn.querySelectorAll('section').forEach(s=>s.style.display=s.dataset.tab===t?'':'none');PAUSE=1;if(t==='map')mapP();if(t==='shop')shopP();pn.scrollTop=0}
const KT={i:'inv',c:'pj',t:'arb',b:'avn',m:'map'};
addEventListener('keydown',e=>{const tg=e.target.tagName;if(tg==='INPUT'||tg==='SELECT'||!C)return;const k=e.key.toLowerCase();
 if(C.dead){if(k==='escape'||k==='p')e.stopImmediatePropagation();return}if(ov.style.display==='block')return;
 if(k==='escape'&&PT){e.stopImmediatePropagation();showTab('cmb')}else if(KT[k])showTab(PT===KT[k]?'cmb':KT[k]);else if(k===KB.e&&!PAUSE&&NEAR)showTab(NEAR.pn);else if(k===KB.q)potion()},true);
function potion(){if(!C||C.pc>0||C.dead||PAUSE)return;C.hp=Math.min(C.max,C.hp+C.max*.4);C.pc=8;txt(C.x,C.y-20,'Poción','#4ade80');snd(660,.15,'triangle')}
// ---- Zonas ----
const TB={bg:'#2b2a22',gr:'#34332a',ob:['#6b4a2b','#4a3320'],tint:'#d6c7a1',ros:[]},ZR={c:['spider','bat','slime','skeleton'],h:['ghost','skeleton','imp','goblin']},ZK={f:'Campos',c:'Cueva',h:'Casa abandonada',l:'Guarida'};
[['goblin','wolf','spider','archer'],['skeleton','bat','mage','ogre'],['ghost','golem','archer','wolf'],['skeleton','golem','mage','ghost'],['imp','ogre','bat','mage']].forEach((r,i)=>BIO[i].ros=r);
function zinfo(z){if(z==='town')return{n:'Refugio',kind:'t',w:1100,h:800,bio:TB};const k=z[0],a=+z[1];return{n:ZK[k]+' · '+BIO[a].n,kind:k,a,bio:BIO[a],w:{f:4000,c:1800,h:800,l:1400}[k],h:{f:3000,c:1400,h:600,l:1000}[k]}}
function loadZone(z,from){const I=zinfo(z),B=I.bio,a=I.a||0;S.vis=S.vis||{};S.vis[z]=1;ZID=z;SH=null;MW=I.w;MH=I.h;OB=[];E=[];PJ=[];EP=[];ZN=[];TG=[];DR=[];NP=[];CH=[];
 Q.bio=B;Q.mk=[];Q.boss=null;Q.hx=1+.25*a;Q.dx=1+.1*a;Q.zn=I.n;
 const door=(x,y,to,l)=>DR.push({x,y,to,l}),obs=n=>{for(let i=0;i<n;i++)OB.push({x:rf(40,MW-40),y:rf(40,MH-40),r:rf(14,28),k:i%2})},
  camp=(x,y,n,el,ros)=>{const g=[];for(let i=0;i<n;i++){const e=mkT(x+rf(-60,60),y+rf(-60,60),(ros||B.ros)[ri(0,(ros||B.ros).length-1)]);e.ag=0;E.push(e);g.push(e)}if(el){const e=mk(x,y,0,1);e.ag=0;E.push(e);g.push(e)}return g};
 if(I.kind==='t'){[[200,200],[500,170],[820,200],[550,580]].forEach(([x,y])=>OB.push({x,y,r:48,k:2}));obs(14);
  NP=[];
  for(let i=0;i<5;i++)door(150+i*200,36,'f'+i,'Acto '+(i+1));door(550,760,'d0','Mazmorra sin fin');door(255,200,'i0','Herrería');door(555,170,'i1','Tienda');door(875,200,'i2','Gremio');door(605,580,'i3','Templo')}
 else if(I.kind==='f'){obs(420);door(MW/2,MH-34,'town','Refugio');if(a>0)door(34,MH/2,'f'+(a-1),'Acto '+a);if(a<4)door(MW-34,MH/2,'f'+(a+1),'Acto '+(a+2));
  door(rf(400,MW-400),rf(300,700),'c'+a,'Cueva');door(rf(400,MW-400),rf(2100,2600),'h'+a,'Casa abandonada');door(MW/2,36,'l'+a,'Guarida del jefe');door(rf(400,MW-400),rf(900,1500),'r'+a,'Ruinas antiguas');
  for(let i=0;i<26;i++)camp(rf(150,MW-150),rf(150,MH-450),ri(4,7));
  S.acts[a].forEach((b,i)=>{if(b.done)return;const k=b.t[1],x=150+i*(MW-300)/4,y=rf(300,MH-600);Q.mk.push({x,y,b,c:{cave:'#38bdf8',elite:'#f59e0b',horde:'#f43f5e'}[k],g:camp(x,y,k==='elite'?5:k==='horde'?16:10+2*a,k==='elite')})})}
 else if(I.kind==='c'){obs(170);door(60,MH/2,'f'+a,'Salida');door(MW-60,MH-80,'m'+a,'Mina profunda');for(let i=0;i<9;i++)camp(rf(300,MW-100),rf(100,MH-100),ri(4,6),i%4==0,ZR.c);CH.push({x:MW-90,y:90,o:0})}
 else if(I.kind==='h'){obs(10);door(MW/2,MH-30,'f'+a,'Salida');door(60,MH/2,'s'+a,'Sótano');for(let i=0;i<3;i++)camp(rf(150,MW-150),rf(80,300),4,i==2,ZR.h);CH.push({x:MW-80,y:60,o:0})}
 else if(I.kind==='i'){const D=INT[+z[1]];door(MW/2,MH-28,'town','Salir');D[1].forEach(f=>OB.push({fk:f[0],x:f[1],y:f[2],r:f[3],k:3}));NP=[].concat(D[2]).map(n=>({...n}))}
 else if(I.kind==='d'){const fl=S.fl,bi=Math.floor((fl-1)/5)%5;Q.hx=1+.12*fl;Q.dx=1+.06*fl;obs(60);door(60,MH/2,fl>1?'d9':'town',fl>1?'Piso anterior':'Salida');door(MW-60,MH/2,'d0','Piso '+(fl+1));
  for(let k=-3;k<=3;k++)OB.push({x:MW-170,y:MH/2+k*22,r:15,k:0,gate:1});LVR={x:rf(300,MW-400),y:rf(100,MH-100),on:0};
  if(fl%5===0){const b=mk(MW-380,MH/2,1);b.name=BOSSES[bi];b.ag=0;E.push(b);Q.boss=b}
  for(let i=0;i<6+Math.min(fl,8);i++)camp(rf(250,MW-350),rf(100,MH-100),ri(4,6),i%4==0);CH.push({x:MW-120,y:MH/2+50,o:0})}
 else if('srm'.includes(I.kind)){const k=I.kind;obs(k==='r'?120:70);door(k==='s'?MW/2:60,k==='s'?MH-30:MH/2,k==='s'?'h'+a:k==='m'?'c'+a:'f'+a,'Salida');for(let i=0;i<(k==='r'?12:6);i++)camp(rf(250,MW-100),rf(100,MH-100),ri(4,6),i%3==0,k==='m'?ZR.c:k==='s'?ZR.h:B.ros);CH.push({x:MW-90,y:90,o:0},{x:MW-90,y:MH-90,o:0})}
 else{obs(60);door(MW/2,MH-34,'f'+a,'Salida');const b=mk(MW/2,130,1);b.name=BOSSES[a];b.ag=0;b.col=B.tint;E.push(b);Q.boss=b;camp(MW/2,260,6)}
 OB=OB.filter(o=>o.k===2||!DR.some(d=>Math.hypot(o.x-d.x,o.y-d.y)<80));
 let x=MW/2,y=MH-100;const d0=DR.find(d=>d.to===from);if(d0){const an=Math.atan2(MH/2-d0.y,MW/2-d0.x);x=d0.x+Math.cos(an)*60;y=d0.y+Math.sin(an)*60}else if(I.kind==='t'){x=550;y=475}
 C.x=x;C.y=y;C.dc=1.2;C.tgt=null;msg(I.n)}
function startWorld(z){const q={zone:1,hx:1,dx:1,txt:'Refugio',mk:[],bio:TB,zn:'',spawn(){loadZone(z)},
 tick(dt){C.dc-=dt;C.pc=Math.max(0,(C.pc||0)-dt);NEAR=null;let bd=60;for(const n of NP){const d=Math.hypot(n.x-C.x,n.y-C.y);if(d<bd){bd=d;NEAR=n}}
  if(C.dc<=0)for(const d of DR)if(Math.hypot(d.x-C.x,d.y-C.y)<26){loadZone(d.to,ZID);break}
  const a=+ZID[1]||0;for(const c of CH)if(!c.o&&Math.hypot(c.x-C.x,c.y-C.y)<26){c.o=1;for(let i=ri(1,2);i>0;i--)lootX('jefe',ilv(a)+2,null,0,'Cof');S.gold+=goldFor(a,.3);msg('¡Cofre abierto!')}
  q.mk.forEach(m=>{if(!m.done&&m.g.every(e=>e.dead)){m.done=1;m.b.done=1;const g=goldFor(a,.2);S.gold+=g;S.mats+=2;msg(`¡${m.b.t[0]} completada! +${F(g)} oro${S.acts[a].every(x=>x.done)?' · ¡Alijo listo!':''}`);renderAdv()}})},
 kill(e){const a=+ZID[1]||0;if(e.boss){for(let i=ri(3,5);i>0;i--)lootX('jefe',ilv(a)+4,null,0,BOSSES[a]);msg(`¡${BOSSES[a]} derrotado!`)}else if(e.el)lootX('jefe',ilv(a),null,0);else if(Math.random()<.1)lootX('normal',ilv(a),null,0)},
 hud(){cx.save();cx.translate(-CX,-CY);for(const d of DR){cx.fillStyle='#7c3aed88';cx.fillRect(d.x-16,d.y-22,32,44);cx.strokeStyle='#c4b5fd';cx.strokeRect(d.x-16,d.y-22,32,44);cx.fillStyle='#fff';cx.font='10px sans-serif';cx.fillText(d.l,d.x-24,d.y-28)}
  for(const c of CH){cx.fillStyle=c.o?'#57534e':'#eab308';cx.fillRect(c.x-10,c.y-8,20,16)}
  for(const n of NP){cx.fillStyle=n.c;cx.beginPath();cx.arc(n.x,n.y,12,0,6.283);cx.fill();cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(n.n,n.x-30,n.y-18)}cx.restore();
  cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(`${q.zn} · Nv ${S.level>=70?'70+P'+S.par:S.level} · ${F(S.gold)} oro${nvTxt()}`,74,H-52);if(NEAR){cx.fillStyle='#fde047';cx.fillText('E: hablar con '+NEAR.n,W/2-60,H-122)}}};
 runQ(q)}
function travel(z){if(!Q||!Q.zone)return msg('No puedes viajar ahora.');showTab('cmb');loadZone(z,ZID)}
function world(a){travel('f'+a)}function bounty(a){travel('f'+a);msg('Las misiones son los campamentos marcados con ! en el mapa del acto.')}function actBoss(a){travel('l'+a)}
function mapP(){const z=Object.keys(S.vis||{});['town',0,1,2,3,4].forEach(a=>{const id=a==='town'?a:'f'+a;if(!z.includes(id))z.push(id)});
 $('mapl').innerHTML='<div class=\'m\'>Estás en: '+zinfo(ZID).n+'</div>'+z.sort().map(id=>`<button class='s' onclick="travel('${id}')">${zinfo(id).n}</button>`).join('')}
function shopP(){if(!SH)SH=Array.from({length:8},()=>gen(Math.max(1,+$('ilvl').value||Le()),rollRar(+$('dif').value,'normal'),0));
 $('shopl').innerHTML=`<div class='m'>Oro: ${F(S.gold)}</div>`+SH.map((it,i)=>it?card(it,`<button onclick='buy(${i})'>Comprar · ${F(worth(it)*6)} oro</button>`):'').join('')}
function buy(i){const it=SH[i],c=worth(it)*6;if(S.gold<c)return msg('Oro insuficiente.');if(S.inv.length>=60)return msg('Mochila llena.');S.gold-=c;S.inv.push(it);SH[i]=null;render();shopP()}
const rf0=reforge;reforge=function(i){if(!NEAR||NEAR.id!=='herrero')return msg('Solo el Herrero del Refugio puede reforjar.');rf0(i)};
// ---- Muerte: no corta el juego ----
ACT.rv=()=>{C.dead=0;C.hp=C.max*.5;C.inv=3;S.gold=Math.floor(S.gold*.95);menu()};
ACT.rt=()=>{C.dead=0;C.hp=C.max;C.inv=2;S.gold=Math.floor(S.gold*.95);menu();loadZone('town',ZID)};
const m1=menu;menu=function(k){if(k==='dead'){PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>☠ Has muerto</h2><button data-a='rv'>✚ Revivir aquí (50% de vida, -5% oro)</button><button class='s' data-a='rt'>🏠 Revivir en el Refugio (vida completa, -5% oro)</button></div>";return}m1(k)};
const e1=end;end=function(w){if(C.dead)return;if(!w&&((Q&&Q.zone)||(S.hc&&C.hp<=0))){C.dead=1;PAUSE=1;menu('dead');return}e1(w);if(Q&&!Q.zone)setTimeout(()=>{if(!C.on)startWorld('town')},2200)};
const sp1=stopCombat;stopCombat=function(){sp1();startWorld('town')};
// ---- Variantes de enemigo: [vida,daño,vel,tamaño,forma,color,_,¿a distancia?] ----
const VAR={goblin:[1,1,1,1,'c','#65a30d',0,0],wolf:[.6,.7,1.9,.8,'e','#78716c',0,0],archer:[.7,.9,1,.9,'c','#a8a29e',0,1],ogre:[3.5,2,.55,1.5,'c','#a16207',0,0],spider:[.7,.8,1.6,.8,'x','#292524',0,0],bat:[.4,.6,2.3,.6,'w','#7c3aed',0,0],
 skeleton:[1.1,1,1,1,'k','#e7e5e4',0,0],mage:[.7,1.6,.9,.9,'m','#6366f1',0,1],ghost:[.8,1.1,1.2,1,'g','#bae6fd',0,0],golem:[6,2.2,.4,1.8,'q','#78716c',0,0],imp:[.6,1.2,1.5,.7,'i','#dc2626',0,1],slime:[1.4,.8,.7,1,'s','#22c55e',0,0]};
VAR.grunt=VAR.goblin;VAR.rusher=VAR.wolf;VAR.arq=VAR.archer;VAR.brute=VAR.ogre;
function tyMod(e,ty){const v=VAR[ty]||VAR.goblin;e.ty=ty;e.hp*=v[0];e.max=e.hp;e.dmg*=v[1];e.sp*=v[2];e.r*=v[3];e.col=v[5];e.rg=v[7]}
function mkT(x,y,ty){const e=mk0(x,y,0,0);tyMod(e,ty);return e}
const mk1=mk;mk=function(x,y,b,el){const e=mk1(x,y,b,el);if(el){const t=ri(0,2);e.afx=['Veloz','Blindado','Furioso'][t];if(t==0)e.sp*=1.6;if(t==1){e.hp*=1.8;e.max=e.hp}if(t==2)e.dmg*=1.7}return e};   // afijos de élite
function drawE(e){const v=VAR[e.ty]||VAR.goblin,r=e.r,s=v[4];cx.save();cx.translate(e.x,e.y);cx.fillStyle='rgba(0,0,0,.35)';cx.beginPath();cx.ellipse(0,r*.6,r,r*.5,0,0,6.283);cx.fill();
 if(s!=='g'&&s!=='m')cx.rotate(Math.atan2(C.y-e.y,C.x-e.x));const f=e.slow>0?'#7dd3fc':e.col;cx.fillStyle=f;cx.strokeStyle=f;cx.lineWidth=2;cx.beginPath();
 if(s==='e'){cx.ellipse(0,0,r*1.5,r*.8,0,0,6.283);cx.fill();cx.fillRect(r,-r*.5,r*.5,r*.3)}
 else if(s==='x'){cx.arc(0,0,r*.8,0,6.283);for(let i=0;i<4;i++){cx.moveTo(0,0);cx.lineTo(r*1.5,(i-1.5)*r*.8);cx.moveTo(0,0);cx.lineTo(-r*1.3,(i-1.5)*r*.8)}cx.fill();cx.stroke()}
 else if(s==='w'){cx.arc(0,0,r*.6,0,6.283);cx.moveTo(0,0);cx.lineTo(-r*.8,-r*1.9);cx.lineTo(r*.6,-r*.5);cx.moveTo(0,0);cx.lineTo(-r*.8,r*1.9);cx.lineTo(r*.6,r*.5);cx.fill()}
 else if(s==='k'){cx.arc(0,0,r*.8,0,6.283);cx.fill();cx.strokeStyle='#44403c';for(let i=-1;i<2;i++){cx.beginPath();cx.moveTo(-r*.9,i*r*.4);cx.lineTo(-r*.2,i*r*.4);cx.stroke()}}
 else if(s==='m'){cx.moveTo(r*1.1,0);cx.lineTo(-r,-r);cx.lineTo(-r,r);cx.fill();cx.fillStyle='#a5b4fc';cx.beginPath();cx.arc(r*1.2,0,r*.35,0,6.283);cx.fill()}
 else if(s==='g'){cx.arc(0,-2,r,0,6.283);cx.moveTo(-r,0);cx.lineTo(-r*.5,r*1.3);cx.lineTo(0,r*.6);cx.lineTo(r*.5,r*1.3);cx.lineTo(r,0);cx.fill()}
 else if(s==='q'){cx.fillRect(-r,-r,r*2,r*2);cx.fillStyle='#57534e';cx.fillRect(-r*.7,-r*.7,r*.6,r*.6);cx.fillRect(r*.1,r*.1,r*.6,r*.6)}
 else if(s==='i'){cx.arc(0,0,r*.8,0,6.283);cx.fill();cx.beginPath();cx.moveTo(r*.3,-r*.6);cx.lineTo(r*.9,-r*1.4);cx.moveTo(r*.3,r*.6);cx.lineTo(r*.9,r*1.4);cx.moveTo(-r*.8,0);cx.lineTo(-r*1.6,r*.6);cx.stroke()}
 else if(s==='s'){cx.ellipse(0,r*.15,r*1.15,r*.8,0,0,6.283);cx.fill();cx.fillStyle='#bbf7d0';cx.beginPath();cx.arc(r*.3,-r*.3,r*.22,0,6.283);cx.fill()}
 else{cx.arc(0,0,r,0,6.283);cx.fill();if(e.ty==='ogre'||e.ty==='brute'){cx.fillStyle='#1f2937';cx.beginPath();cx.arc(-r*.2,-r*.9,r*.35,0,6.283);cx.arc(-r*.2,r*.9,r*.35,0,6.283);cx.fill()}else if(e.ty==='goblin'||e.ty==='grunt'){cx.fillStyle='#e5e7eb';cx.beginPath();cx.moveTo(-r*.2,-r*.8);cx.lineTo(-r*.7,-r*1.5);cx.lineTo(r*.2,-r*.9);cx.moveTo(-r*.2,r*.8);cx.lineTo(-r*.7,r*1.5);cx.lineTo(r*.2,r*.9);cx.fill()}else{cx.strokeStyle='#d6c7a1';cx.beginPath();cx.arc(r*.9,0,r*1.2,-1,1);cx.stroke()}}
 cx.fillStyle=e.boss?'#fde047':'#f87171';cx.beginPath();cx.arc(r*.45,-r*.3,r*.15,0,6.283);cx.arc(r*.45,r*.3,r*.15,0,6.283);cx.fill();
 if(e.boss||e.el){cx.strokeStyle=e.boss?'#c084fc':'#f59e0b';cx.lineWidth=2;cx.beginPath();cx.arc(0,0,r+4,0,6.283);cx.stroke()}cx.restore();
 cx.fillStyle='#450a0a';cx.fillRect(e.x-r,e.y-r-8,r*2,3);cx.fillStyle='#ef4444';cx.fillRect(e.x-r,e.y-r-8,r*2*Math.max(0,e.hp/e.max),3);if(e.afx){cx.fillStyle='#fbbf24';cx.font='10px sans-serif';cx.fillText(e.afx,e.x-12,e.y-r-12)}}
/* ============ v6: ISOMÉTRICO 2.5D, HABILIDADES POR NIVEL, RUNAS, MASCOTAS, EVENTOS, CONTRATOS, JEFES ÚNICOS ============ */
let AL=[];Object.assign(ZK,{s:'Sótano',r:'Ruinas',m:'Mina'});
function zinfo(z){if(z==='town')return{n:'Refugio',kind:'t',w:1100,h:800,bio:TB};const k=z[0],a=+z[1];return{n:ZK[k]+' · '+BIO[a].n,kind:k,a,bio:BIO[a],w:{f:4000,c:1800,h:800,l:1400,s:1000,r:2400,m:2000}[k],h:{f:3000,c:1400,h:600,l:1000,s:800,r:1800,m:1500}[k]}}   // 7 mapas por acto
// ---- Proyección isométrica (2:1). Suelo plano + sprites tipo billboard con profundidad ----
let IA=.8,IB=.4;const pr=(x,y)=>[W/2+IA*((x-C.x)-(y-C.y)),H/2+IB*((x-C.x)+(y-C.y))];
const tr0=cx.translate.bind(cx);cx.translate=(x,y)=>{if(x===-CX&&y===-CY)cx.transform(IA,IB,-IA,IB,W/2-IA*(C.x-C.y),H/2-IB*(C.x+C.y));else tr0(x,y)};
const ft0=cx.fillText.bind(cx);cx.fillText=(s,x,y)=>{const m=cx.getTransform();if(m.b||m.c){const p=m.transformPoint(new DOMPoint(x,y));cx.save();cx.setTransform(1,0,0,1,0,0);ft0(s,p.x,p.y);cx.restore()}else ft0(s,x,y)};
function bb(x,y,f,lift){const[p,q]=pr(x,y);cx.save();cx.setTransform(1,0,0,1,p-x,q-y-(lift||0));f();cx.restore()}
function drawOb(o,B){const[p,q]=pr(o.x,o.y);cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='rgba(0,0,0,.3)';cx.beginPath();cx.ellipse(p,q,o.r,o.r*.5,0,0,6.283);cx.fill();
 if(o.k===2){cx.fillStyle=B.ob[0];cx.fillRect(p-o.r,q-o.r*1.6,o.r*2,o.r*1.6);cx.fillStyle=B.ob[1];cx.beginPath();cx.moveTo(p-o.r-6,q-o.r*1.6);cx.lineTo(p,q-o.r*2.5);cx.lineTo(p+o.r+6,q-o.r*1.6);cx.fill()}
 else if(B.obk==='tree'){cx.fillStyle='#3b2a1a';cx.fillRect(p-3,q-o.r*1.2,6,o.r*1.2);cx.fillStyle=B.ob[o.k];cx.beginPath();cx.ellipse(p,q-o.r*1.5,o.r,o.r*1.1,0,0,6.283);cx.fill()}
 else{cx.fillStyle=B.ob[o.k];cx.beginPath();cx.ellipse(p,q-o.r*.5,o.r,o.r*.9,0,0,6.283);cx.fill();cx.fillStyle=B.ob[1-o.k];cx.beginPath();cx.ellipse(p-o.r*.3,q-o.r*.8,o.r*.4,o.r*.35,0,0,6.283);cx.fill()}cx.restore()}
function drawZ(){}
function draw(){const B=(Q&&Q.bio)||{bg:'#14141c',gr:'#22222e',ob:['#3a3a4a','#2a2a38']};CX=CY=0;
 const n0=nearest();C.fa=n0?Math.atan2(n0.y-C.y,n0.x-C.x):C.tgt?Math.atan2(C.tgt[1]-C.y,C.tgt[0]-C.x):(C.fa||0);
 cx.setTransform(1,0,0,1,0,0);cx.fillStyle=B.bg;cx.fillRect(0,0,W,H);cx.save();cx.translate(-CX,-CY);
 cx.fillStyle=B.gr;cx.fillRect(0,0,MW,MH);cx.strokeStyle=B.bg;cx.lineWidth=1;cx.beginPath();for(let i=0;i<=MW;i+=80){cx.moveTo(i,0);cx.lineTo(i,MH)}for(let i=0;i<=MH;i+=80){cx.moveTo(0,i);cx.lineTo(MW,i)}cx.stroke();cx.strokeStyle='#ef4444';cx.lineWidth=3;cx.strokeRect(0,0,MW,MH);
 const el=(x,y,r,f,s)=>{cx.beginPath();cx.arc(x,y,r,0,6.283);if(f){cx.fillStyle=f;cx.fill()}if(s){cx.lineWidth=2;cx.strokeStyle=s;cx.stroke()}};
 ((Q&&Q.mk)||[]).concat((Q&&Q.ev)||[]).forEach(m=>{if(!m.done)el(m.x,m.y,28,null,m.c)});
 TG.forEach(g=>g.fx?el(g.x,g.y,g.r,null,`rgba(251,191,36,${g.t*3})`):el(g.x,g.y,g.r,`rgba(239,68,68,${.15+.3*(1-g.t)})`,'#ef4444'));ZN.forEach(z=>el(z.x,z.y,z.r,'rgba(251,146,60,.2)','#fb923c'));cx.restore();
 const it=[],on=(x,y)=>{const[p,q]=pr(x,y);return p>-80&&p<W+80&&q>-80&&q<H+120};
 OB.forEach(o=>{if(on(o.x,o.y))it.push([o.x+o.y,()=>drawOb(o,B)])});
 E.forEach(e=>{if(!e.dead&&on(e.x,e.y))it.push([e.x+e.y,()=>bb(e.x,e.y,()=>{const ox=C.x,oy=C.y,dx=ox-e.x,dy=oy-e.y;C.x=e.x+IA*(dx-dy);C.y=e.y+IB*(dx+dy);drawE(e);C.x=ox;C.y=oy},e.r*.6)])});
 AL.forEach(a=>it.push([a.x+a.y,()=>bb(a.x,a.y,()=>{cx.fillStyle=a.c;cx.beginPath();cx.arc(a.x,a.y,a.pet?6:9,0,6.283);cx.fill()},4)]));
 it.push([C.x+C.y,()=>bb(C.x,C.y,()=>{const f=C.fa;C.fa=Math.atan2(IB*(Math.sin(f)+Math.cos(f)),IA*(Math.cos(f)-Math.sin(f)));drawPl();C.fa=f},8)]);
 it.sort((a,b)=>a[0]-b[0]).forEach(i=>i[1]());
 PJ.forEach(p=>{const[a,b]=pr(p.x,p.y);cx.fillStyle='#fde047';cx.beginPath();cx.arc(a,b-10,4,0,6.283);cx.fill()});EP.forEach(p=>{const[a,b]=pr(p.x,p.y);cx.fillStyle='#f87171';cx.beginPath();cx.arc(a,b-10,4,0,6.283);cx.fill()});
 cx.font='12px sans-serif';FT.forEach(f=>{const[a,b]=pr(f.x,f.y);cx.fillStyle=f.c;cx.fillText(f.s,a-8,b-30-(.8-f.t)*30)});
 if(!R3){cx.fillStyle='#450a0a';cx.fillRect(8,8,140,8);cx.fillStyle='#22c55e';cx.fillRect(8,8,140*Math.max(0,C.hp/C.max),8);cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(`${F(Math.max(0,C.hp))}/${F(C.max)} · bajas ${C.kills}`,8,42);}
 const b=E.find(e=>e.boss&&!e.dead&&e.ag!==0);if(b){cx.fillStyle='#450a0a';cx.fillRect(8,50,140,8);cx.fillStyle='#a855f7';cx.fillRect(8,50,140*Math.max(0,b.hp/b.max),8);cx.fillStyle='#fff';cx.fillText((b.name||'Jefe')+' · '+F(Math.max(0,b.hp)),8,70)}
 if(MW>W){const k=70/MW,x0=W-78;cx.fillStyle='rgba(0,0,0,.55)';cx.fillRect(x0,8,70,MH*k);((Q&&Q.mk)||[]).forEach(m=>{if(!m.done){cx.fillStyle=m.c;cx.fillRect(x0+m.x*k-2,8+m.y*k-2,4,4)}});if(Q&&Q.boss&&!Q.boss.dead){cx.fillStyle='#c084fc';cx.fillRect(x0+Q.boss.x*k-3,8+Q.boss.y*k-3,6,6)}cx.fillStyle='#fff';cx.fillRect(x0+C.x*k-2,8+C.y*k-2,4,4)}}
// ---- Habilidades por nivel + runas ----
const UNLK=[1,3,6,10,16,24],RUN={pod:['Poder','+40% daño'],rap:['Rapidez','-25% enfriamiento'],alc:['Alcance','+30% radio'],vam:['Vampírica','cura 4% de vida'],len:['Gélida','ralentiza']};
const c2=cast;cast=function(i){if(S.level<UNLK[i])return msg('Habilidad disponible en el nivel '+UNLK[i]);const o=SK[S.cls][i],rn=(S.rn||{})[S.cls+i];
 if(rn&&S.level>=UNLK[i]+4){SK[S.cls][i]={...o,m:(o.m||0)*(rn==='pod'?1.4:1),r:(o.r||0)*(rn==='alc'?1.3:1),cd:o.cd*(rn==='rap'?.75:1),slow:rn==='len'?1:o.slow};c2(i);SK[S.cls][i]=o;if(rn==='vam')C.hp=Math.min(C.max,C.hp+C.max*.04)}else c2(i)};
pn.insertAdjacentHTML('beforeend',"<section data-tab='pj'><h2>Habilidades y runas</h2><div id='skp'></div></section><section data-tab='avn'><h2>📋 Contratos</h2><div id='qs'></div><button class='s sm' onclick='offerQ();render()'>Nuevas ofertas</button></section>");
function skP(){$('skp').innerHTML=SK[S.cls].map((k,i)=>{const u=S.level>=UNLK[i],r=S.level>=UNLK[i]+4;return`<div class='row'><span>${u?'':'🔒 '}${i+1}. ${k.n} <span class='m'>(Nv ${UNLK[i]})</span></span><select onchange="setRn(${i},this.value)" ${r?'':'disabled'}><option value=''>${r?'Sin runa':'Runa en Nv '+(UNLK[i]+4)}</option>${Object.entries(RUN).map(([id,v])=>`<option value='${id}' ${(S.rn||{})[S.cls+i]===id?'selected':''}>${v[0]}: ${v[1]}</option>`).join('')}</select></div>`}).join('')}
function setRn(i,v){S.rn=S.rn||{};S.rn[S.cls+i]=v;save()}
// ---- Mascotas y compañeros ----
const PETS={lobo:['Lobo',.3,'#a8a29e'],buho:['Búho',.3,'#d6c7a1'],golem:['Gólem de bolsillo',.3,'#78716c']},COMP={templ:['Templario',.9,'#fbbf24'],arq:['Arquera',.9,'#4ade80'],hech:['Hechicera',.9,'#a78bfa']};
function setAl(){AL=[];if(S.pet)AL.push({pet:1,x:C.x,y:C.y,m:PETS[S.pet][1],c:PETS[S.pet][2],t:0});if(S.comp)AL.push({x:C.x,y:C.y,m:COMP[S.comp][1],c:COMP[S.comp][2],t:0})}
function allyTick(dt){for(const a of AL){const dx=C.x-a.x,dy=C.y-a.y,d=Math.hypot(dx,dy);if(d>(a.pet?45:80)){const s=Math.min(d,170*dt);a.x+=dx/d*s;a.y+=dy/d*s}a.t-=dt;if(a.t<=0){let b=null,bd=150;for(const e of E)if(!e.dead){const q=Math.hypot(e.x-a.x,e.y-a.y);if(q<bd){bd=q;b=e}}if(b){a.t=a.pet?1:1.1;hurt(b,a.m)}}}}
const sh0=shopP;shopP=function(){sh0();$('shopl').insertAdjacentHTML('beforeend',"<div class='m' style='margin-top:8px'>Mascotas (400 oro) · Compañeros (2000 oro, nivel 12)</div>"+Object.entries(PETS).map(([k,v])=>`<button class='s sm' onclick="adopt('pet','${k}')">🐾 ${v[0]}</button>`).join('')+Object.entries(COMP).map(([k,v])=>`<button class='s sm' onclick="adopt('comp','${k}')">⚔ ${v[0]}</button>`).join(''))};
function adopt(t,k){const c=t==='pet'?400:2000;if(t==='comp'&&S.level<12)return msg('Compañeros desde el nivel 12.');if(S.gold<c)return msg('Oro insuficiente.');S.gold-=c;S[t]=k;setAl();msg('¡Se une a ti!');render();shopP()}
// ---- Eventos aleatorios: 8 tipos × 26 adjetivos × 5 actos = 1040 eventos distintos ----
const EVT=[['Emboscada',(x,y)=>{for(let i=0;i<8;i++)E.push(mkT(x+rf(-80,80),y+rf(-80,80),Q.bio.ros[ri(0,Q.bio.ros.length-1)]))}],['Cofre custodiado',(x,y)=>{CH.push({x,y,o:0});for(let i=0;i<5;i++){const e=mkT(x+rf(-60,60),y+rf(-60,60),Q.bio.ros[ri(0,Q.bio.ros.length-1)]);e.ag=0;E.push(e)}}],['Altar maldito',(x,y)=>{const e=mk(x,y,0,1);e.rw=2;E.push(e)}],['Fuente curativa',()=>{C.hp=C.max}],['Cristal de poder',()=>{C.buff=30}],['Mercader errante',()=>lootX('jefe',ilv(+ZID[1]||0),null,0,'Regalo')],['Tesoro enterrado',()=>{S.gold+=goldFor(+ZID[1]||0,.5);lootX('normal',ilv(+ZID[1]||0)+2,null,0,'Tesoro')}],['Jefe errante',(x,y)=>{const e=mk(x,y,0,1);e.rw=4;e.hp*=3;e.max=e.hp;E.push(e)}]];
const ADJ=['Olvidado','Susurrante','Sangriento','Dorado','Maldito','Sagrado','Oscuro','Antiguo','Ardiente','Helado','Podrido','Radiante','Hambriento','Silencioso','Furioso','Misterioso','Caído','Eterno','Salvaje','Perdido','Corrupto','Cristalino','Fantasmal','Sombrío','Tormentoso','Legendario'];
function genEvents(){Q.ev=[];if('fcrm'.indexOf(ZID[0])<0)return;const a=+ZID[1],n=ZID[0]==='f'?10:4;for(let i=0;i<n;i++){const t=ri(0,EVT.length-1);Q.ev.push({x:rf(150,MW-150),y:rf(150,MH-150),t,nm:EVT[t][0]+' '+ADJ[ri(0,25)]+' de '+BIO[a].n,c:'#c084fc',done:0})}}
function evTick(){for(const v of Q.ev||[])if(!v.done&&Math.hypot(v.x-C.x,v.y-C.y)<40){v.done=1;EVT[v.t][1](v.x,v.y);msg('Evento: '+v.nm)}}
const lz=loadZone;loadZone=function(z,f){lz(z,f);genEvents();setAl()};
// ---- Contratos: 3 plantillas × variantes × 5 actos × 4 recompensas (>1400). Agrega plantillas a QT ----
const QT=[a=>{const v=BIO[a].ros[ri(0,BIO[a].ros.length-1)],n=ri(1,6)*5;return{k:'v',v,n,tx:`Derrota ${n} enemigos tipo ${v}`}},()=>{const n=ri(1,6)*2;return{k:'e',n,tx:`Derrota ${n} élites`}},()=>{const z='fchrms'[ri(0,5)],n=ri(2,8)*5;return{k:'z',z,n,tx:`Derrota ${n} enemigos en ${ZK[z]}`}}],RW=['oro','materiales','ítem','EXP'];
function offerQ(){S.qo=Array.from({length:5},()=>{const a=ri(0,4),q=QT[ri(0,QT.length-1)](a);q.a=a;q.rw=ri(0,3);q.have=0;q.tx+=` (${BIO[a].n}) · Recompensa: ${RW[q.rw]}`;return q})}
function qk(e){for(const q of S.qa||[])if(q.have<q.n&&(q.k==='v'&&e.ty===q.v||q.k==='e'&&e.el||q.k==='z'&&ZID[0]===q.z))q.have++}
function claimQ(i){const q=S.qa[i];if(q.have<q.n)return;const a=q.a;if(q.rw===0)S.gold+=goldFor(a,2);else if(q.rw===1)S.mats+=15+5*a;else if(q.rw===2){for(let j=0;j<2;j++)lootX('jefe',ilv(a),null,0,'Contrato')}else S.xp+=need(S.level)*.6;S.qa.splice(i,1);msg('¡Contrato completado!');render()}
function accQ(i){S.qa=S.qa||[];if(S.qa.length>=5)return msg('Máximo 5 contratos activos.');S.qa.push(S.qo[i]);S.qo.splice(i,1);render()}
function renderQs(){$('qs').innerHTML='<b>Activos</b>'+((S.qa||[]).map((q,i)=>`<div class='row'><span>${q.tx}<br><span class='m'>${q.have}/${q.n}</span></span><button class='sm' onclick='claimQ(${i})' ${q.have<q.n?'disabled':''}>Reclamar</button></div>`).join('')||`<div class='m'>Ninguno</div>`)+'<br><b>Ofertas</b>'+(S.qo||[]).map((q,i)=>`<div class='row'><span>${q.tx}</span><button class='sm' onclick='accQ(${i})'>Aceptar</button></div>`).join('')}
const k1=kill;kill=function(e){k1(e);if(e.rw)for(let i=e.rw;i>0;i--)lootX('jefe',ilv(+ZID[1]||0),null,0,'Evento');qk(e)};
// ---- Jefes con habilidades únicas ----
function bossTick(dt){for(const e of E){if(!e.boss||e.dead||e.ag===0)continue;e.u=(e.u===undefined?5:e.u)-dt;if(e.u>0)continue;e.u=6;const i=BOSSES.indexOf(e.name),a=Math.atan2(C.y-e.y,C.x-e.x);
 if(i===0){if(minN(e)<8)for(let j=0;j<4;j++)E.push(OWN(e,mkT(e.x+rf(-50,50),e.y+rf(-50,50),'skeleton')))}   // Rey Esqueleto: levanta esqueletos
 else if(i===1)for(let j=-3;j<=3;j++)EP.push({x:e.x,y:e.y,vx:Math.cos(a+j*.16)*210,vy:Math.sin(a+j*.16)*210,dmg:e.dmg*.8,life:2});   // Araña: abanico de telarañas
 else if(i===2)for(let j=0;j<4;j++)TG.push({x:C.x+rf(-110,110),y:C.y+rf(-110,110),r:55,t:1.2,dmg:e.dmg*2.5});   // Coloso: lluvia de magma
 else if(i===3){e.x=C.x+rf(-120,120);e.y=C.y+rf(-120,120);TG.push({x:e.x,y:e.y,r:110,t:.8,dmg:e.dmg*2})}   // Señor del Vacío: teletransporte + nova
 else for(let j=-5;j<=5;j++)EP.push({x:e.x,y:e.y,vx:Math.cos(a+j*.07)*260,vy:Math.sin(a+j*.07)*260,dmg:e.dmg*.7,life:1.6})}}   // Dragón: aliento
const z1=zoneTick;zoneTick=function(dt){z1(dt);allyTick(dt);evTick();bossTick(dt)};
const r2=render;render=function(){r2();skP();renderQs()};
if(!S.qo||!S.qo.length)offerQ();
/* ============ v7: MODELOS 3D (Three.js, cámara ortográfica isométrica alineada con el 2D) ============ */
let SC,CAM,R3,PL,STAT=[],EMp=new Map(),AMp=new Map(),G3={},MTc={};
const cv3=document.createElement('canvas'),wrap=document.createElement('div');wrap.style.cssText='position:relative;max-width:520px;margin-top:8px;background:#14141c;border-radius:10px';cv.before(wrap);wrap.append(cv3,cv);
cv3.style.cssText='position:absolute;left:0;top:0;width:100%;height:100%;border-radius:10px';cv.style.cssText='width:100%;display:block;position:relative;touch-action:none;background:transparent';
function MT(c,o){const k=c+JSON.stringify(o||0);return MTc[k]||(MTc[k]=new THREE.MeshLambertMaterial(Object.assign({color:c,flatShading:false},o||{})))}
function P(g,c,x,y,z,sx,sy,sz,o){const m=new THREE.Mesh(G3[g],MT(c,'doi'.includes(g)?Object.assign({flatShading:true},o||{}):o));m.position.set(x||0,y||0,z||0);m.scale.set(sx||1,sy||sx||1,sz||sx||1);return m}
const GR=(...a)=>{const g=new THREE.Group();a.forEach(m=>g.add(m));return g};
var SG=matchMedia('(pointer:coarse)').matches?10:16;
function init3(){const T=THREE;R3=new T.WebGLRenderer({canvas:cv3,antialias:!matchMedia('(pointer:coarse)').matches});R3.setSize(W*2,H*2,false);SC=new T.Scene();SC.add(new T.HemisphereLight('#ffffff','#555566',.85));const dl=new T.DirectionalLight('#fff7e0',.7);dl.position.set(150,300,80);SC.add(dl);
 const s=1.131;CAM=new T.OrthographicCamera(-W/2/s,W/2/s,H/2/s,-H/2/s,.1,3000);   // 1.131 px por unidad: coincide con la proyección 2:1 del juego
 Object.assign(G3,{b:new T.BoxGeometry(1,1,1),s:new T.SphereGeometry(1,SG,Math.round(SG*.75)),c:new T.CylinderGeometry(1,1,1,SG),k:new T.ConeGeometry(1,1,SG),n:new T.CylinderGeometry(.62,1,1,SG),u:new T.CylinderGeometry(1,.62,1,SG),q:new T.ConeGeometry(1,1,4),o:new T.OctahedronGeometry(1),d:new T.DodecahedronGeometry(1),i:new T.IcosahedronGeometry(1),t:new T.TorusGeometry(1,.12,6,16)});
 PL={g:null,cls:null,px:0,py:0,light:new T.PointLight('#ffd9a0',1.6,520)};SC.add(PL.light)}
// ---- Enemigos: 12 modelos low-poly ----
const EY=(x,y,z,c)=>P('s',c,x,y,z,1.2,1.2,1.2,{emissive:c});
const EN3={
 goblin:()=>GR(P('s','#65a30d',0,10,0,7,9,7),P('s','#84cc16',2,22,0,5.5),P('k','#65a30d',2,28,6,1.6,5,1.6),P('k','#65a30d',2,28,-6,1.6,5,1.6),EY(7,23,2.5,'#ef4444'),EY(7,23,-2.5,'#ef4444'),P('c','#78350f',8,12,8,1.5,14,1.5)),
 wolf:()=>GR(P('b','#78716c',0,10,0,20,8,8),P('b','#a8a29e',12,13,0,8,7,7),P('b','#57534e',17,11,0,5,3,4),P('k','#78716c',-13,13,0,2,9,2),...[[6,3],[6,-3],[-6,3],[-6,-3]].map(([x,z])=>P('b','#57534e',x,4,z,2.5,8,2.5)),EY(15,15,2.5,'#fde047')),
 archer:()=>GR(P('c','#a8a29e',0,9,0,4.5,18,4.5),P('s','#e7e5e4',0,21,0,4.5),P('t','#92400e',8,14,0,9,9,9),P('b','#92400e',-3,12,-5,2,10,3),EY(4,22,1.8,'#ef4444')),
 ogre:()=>GR(P('s','#a16207',0,13,0,9,12,9),P('s','#ca8a04',4,28,0,5.5),P('b','#a16207',0,15,12,4,12,4),P('b','#a16207',0,15,-12,4,12,4),P('c','#44403c',9,16,13,2.5,22,2.5),EY(8,29,2,'#fde047')),
 spider:()=>GR(P('s','#292524',0,6,0,6,4,6),P('s','#1c1917',-8,7,0,8,6,8),P('s','#292524',7,6,0,4,3,4),...[-6,-2,2,6].map(z=>P('b','#1c1917',0,4,z,16,1.2,1.2)),EY(9,7,1.5,'#ef4444'),EY(9,7,-1.5,'#ef4444')),
 bat:()=>GR(P('s','#4c1d95',0,16,0,4,5,4),P('b','#6d28d9',0,18,0,3,.6,17),P('k','#4c1d95',0,22,2.5,1,3,1),P('k','#4c1d95',0,22,-2.5,1,3,1),EY(4,17,1.5,'#fde047')),
 skeleton:()=>GR(P('b','#e7e5e4',0,12,0,5,10,3),P('s','#f5f5f4',0,23,0,4.5),P('b','#d6d3d1',0,13,6.5,1.8,10,1.8),P('b','#d6d3d1',0,13,-6.5,1.8,10,1.8),P('b','#d6d3d1',0,3,2,2,6,2),P('b','#d6d3d1',0,3,-2,2,6,2),P('b','#6b7280',8,14,6.5,1,17,1.5),EY(4,24,1.8,'#ef4444')),
 mage:()=>GR(P('k','#4338ca',0,11,0,8,22,8),P('s','#fcd9b6',0,24,0,4),P('k','#312e81',0,31,0,5,10,5),P('c','#78350f',7,14,7,1,28,1),P('s','#a5b4fc',7,29,7,3.2,3.2,3.2,{emissive:'#6366f1'})),
 ghost:()=>GR(P('s','#bae6fd',0,17,0,8,10,8,{transparent:true,opacity:.7}),P('k','#bae6fd',0,6,0,8,14,8,{transparent:true,opacity:.6}),P('s','#0f172a',5,18,2.5,1.5,1.8,1),P('s','#0f172a',5,18,-2.5,1.5,1.8,1)),
 golem:()=>GR(P('b','#78716c',0,14,0,14,16,11),P('b','#a8a29e',2,27,0,8,7,8),P('b','#57534e',0,15,13,6,15,6),P('b','#57534e',0,15,-13,6,15,6),P('b','#22d3ee',7.2,15,0,.6,5,5,{emissive:'#22d3ee'}),EY(6,28,2.5,'#22d3ee'),EY(6,28,-2.5,'#22d3ee')),
 imp:()=>GR(P('s','#dc2626',0,9,0,5,7,5),P('s','#ef4444',2,18,0,4.5),P('k','#fde047',2,24,3,1,4,1),P('k','#fde047',2,24,-3,1,4,1),P('b','#7f1d1d',-4,13,0,.6,9,11),P('c','#dc2626',-7,5,0,.8,10,.8),EY(6,19,1.8,'#fde047')),
 slime:()=>GR(P('s','#22c55e',0,6,0,10,7,10,{transparent:true,opacity:.8}),P('s','#14532d',6,8,3,1.4,1.4,1.4),P('s','#14532d',6,8,-3,1.4,1.4,1.4))};
EN3.grunt=EN3.goblin;EN3.rusher=EN3.wolf;EN3.arq=EN3.archer;EN3.brute=EN3.ogre;
// ---- Personajes ----
const PM={
 guerrero:()=>GR(P('b','#b91c1c',0,12,0,9,13,7),P('s','#9ca3af',0,19,7,4),P('s','#9ca3af',0,19,-7,4),P('s','#fcd9b6',0,24,0,4.5),P('s','#6b7280',0,26,0,5,3.5,5),P('b','#e5e7eb',9,18,8,1.4,19,1.6),P('b','#fbbf24',9,10,8,1.2,1.5,6),P('b','#1d4ed8',3,13,-9,2,11,9)),
 cazador:()=>GR(P('k','#15803d',0,9,0,6.5,18,6.5),P('k','#14532d',0,24,0,5,9,5),P('s','#fcd9b6',0,22,0,4),P('t','#92400e',9,15,0,10,10,10),P('b','#92400e',-4,15,-5,2,11,3)),
 arcanista:()=>GR(P('k','#1d4ed8',0,12,0,8,24,8),P('s','#fcd9b6',0,25,0,4),P('k','#6d28d9',0,32,0,6,10,6),P('c','#78350f',7,15,8,1,30,1),P('s','#60a5fa',7,31,8,3.5,3.5,3.5,{emissive:'#3b82f6'}))};
function mkPl(c){return GR(PM[c](),P('c','#000',0,.3,0,11,.2,11,{transparent:true,opacity:.4}))}
function mkEn(e){const W2=new THREE.Group(),m=(EN3[e.ty]||EN3.goblin)();m.scale.setScalar(Math.max(.5,e.r/10));W2.add(m,P('c','#000',0,.3,0,e.r,.2,e.r,{transparent:true,opacity:.35}));
 if(e.el||e.boss){const r=P('t',e.boss?'#c084fc':'#f59e0b',0,1,0,e.r+4,e.r+4,e.r+4,{emissive:e.boss?'#a855f7':'#f59e0b'});r.rotation.x=Math.PI/2;W2.add(r)}
 if(e.boss)W2.add(P('k','#e5e7eb',2,e.r*1.7,6,3,12,3),P('k','#e5e7eb',2,e.r*1.7,-6,3,12,3));return W2}
// ---- Decorado: árboles, rocas, casas, cuevas, puertas, cofres y NPCs ----
function addOb(o,B,un){if(o.fk)return addFurn(o);const r=o.r,g=new THREE.Group();
 if(o.k===2){g.add(houseModel(r))}
 else if(un){g.add(P('k',B.ob[o.k],0,r*.9,0,r*.55,r*1.8,r*.55),P('k',B.ob[1-o.k],r*.5,r*.6,r*.3,r*.35,r*1.2,r*.35));if(o.k===0&&(o.x|0)%3===0)g.add(P('o','#38bdf8',-r*.5,r*.7,r*.3,r*.3,r*.8,r*.3,{emissive:'#0ea5e9'}))}   // estalagmitas y cristales
 else if(B.obk==='tree')g.add(P('c','#5b3a1a',0,r*.6,0,r*.18,r*1.2,r*.18),P('k',B.ob[o.k],0,r*1.5,0,r*.9,r*1.2,r*.9),P('k',B.ob[o.k],0,r*2.1,0,r*.7,r*1.1,r*.7),P('k',B.ob[o.k],0,r*2.6,0,r*.45,r*.9,r*.45));
 else g.add(P('d',B.ob[o.k],0,r*.55,0,r,r*.8,r*.9),P('d',B.ob[1-o.k],r*.6,r*.3,r*.4,r*.5,r*.4,r*.5));
 g.position.set(o.x,0,o.y);g.rotation.y=o.k===2?0:(o.x*7)%6.28;return g}
function addDoor(d){const t=d.to[0],g=new THREE.Group();
 if(t==='h'){const rf=P('q','#7f1d1d',0,36,0,24,13,20);rf.rotation.y=Math.PI/4;g.add(P('b','#d6c7a1',0,11,0,30,22,26),rf,P('b','#451a03',15,7,0,2,14,8),P('b','#fde047',15,15,9,1,5,5,{emissive:'#fde047'}))}
 else if(t==='c'||t==='m'){for(let i=0;i<7;i++){const a=Math.abs(i-3);g.add(P('d','#57534e',-6+a*2,12+(3-a)*4,(i-3)*7,10,14+(3-a)*5,10))}g.add(P('b','#020617',-3,10,0,1,18,20))}
 else if(t==='s')g.add(P('b','#78350f',0,2,0,26,3,22),P('b','#451a03',0,4,0,22,1,18),P('b','#fbbf24',8,5,0,2,1,4));
 else if(t==='r')g.add(P('c','#a8a29e',0,17,14,4,34,4),P('c','#a8a29e',0,12,-14,4,24,4),P('b','#78716c',0,36,0,5,5,36),P('d','#78716c',-8,3,-6,4,3,4));
 else if(t==='i')g.add(P('b','#b45309',3,.8,0,8,1,16,{emissive:'#78350f'}));else if(t==='l')g.add(P('c','#1f2937',0,23,16,6,46,6),P('c','#1f2937',0,23,-16,6,46,6),P('k','#dc2626',0,52,16,7,10,7,{emissive:'#7f1d1d'}),P('k','#dc2626',0,52,-16,7,10,7,{emissive:'#7f1d1d'}),P('b','#dc2626',0,16,0,1,30,26,{emissive:'#dc2626'}));
 else g.add(P('c','#a8a29e',0,20,16,4,40,4),P('c','#a8a29e',0,20,-16,4,40,4),P('b','#78716c',0,42,0,5,5,38),P('b','#7c3aed',0,19,0,1,34,28,{emissive:'#7c3aed'}));
 g.position.set(d.x,0,d.y);g.rotation.y=-Math.atan2(MH/2-d.y,MW/2-d.x);return g}
function addChest(c){const g=GR(P('b','#92400e',0,4,0,14,8,10),P('b','#eab308',0,4,0,15,2,11,{emissive:'#a16207'})),lid=P('b','#b45309',0,10,0,14,4,10);g.add(lid);g.userData.lid=lid;g.position.set(c.x,0,c.y);return g}
function addNpc(n){const g=GR(P('c',n.c,0,9,0,5,18,5),P('s','#fcd9b6',0,21,0,4.5));
 if(n.id==='herrero')g.add(P('b','#44403c',12,4,0,10,8,8),P('b','#9ca3af',12,9,0,12,2,5),P('s','#f97316',-5,12,5,2,2,2,{emissive:'#f97316'}));
 else if(n.id==='mercader')g.add(P('b','#b45309',14,5,0,10,10,22),P('b','#dc2626',10,28,0,22,2,26),P('c','#78350f',0,14,12,1,28,1),P('c','#78350f',0,14,-12,1,28,1));
 else if(n.id==='tablon')g.add(P('b','#78350f',10,16,0,2,20,22),P('c','#44403c',10,8,10,1.2,16,1.2),P('c','#44403c',10,8,-10,1.2,16,1.2),P('b','#fde68a',11.2,18,5,.5,6,8));
 else g.add(P('o','#a78bfa',0,36,0,6,9,6,{emissive:'#7c3aed'}));
 g.position.set(n.x,0,n.y);g.rotation.y=-Math.atan2(MH/2-n.y,MW/2-n.x);return g}
function gtex(a,b,rep){const k=document.createElement('canvas');k.width=k.height=128;const g=k.getContext('2d');g.fillStyle=a;g.fillRect(0,0,128,128);g.globalAlpha=.3;for(let i=0;i<300;i++){g.fillStyle=b;g.fillRect(Math.random()*128,Math.random()*128,2+Math.random()*5,2+Math.random()*5)}const t=new THREE.CanvasTexture(k);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(MW/rep,MH/rep);return t}
function ZH3(){cx.font='10px sans-serif';cx.fillStyle='#fff';for(const d of DR){const[p,q]=pr(d.x,d.y);cx.fillText(d.l,p-24,q-52)}for(const n of NP){const[p,q]=pr(n.x,n.y);cx.fillText(n.n,p-30,q-46)}
 cx.font='11px sans-serif';cx.fillText(`${Q.zn} · Nv ${S.level>=70?'70+P'+S.par:S.level} · ${F(S.gold)} oro${nvTxt()}`,74,H-52);if(NEAR){cx.fillStyle='#fde047';cx.fillText('E: hablar con '+NEAR.n,W/2-60,H-122)}}
function releaseStatic(o){
 SC.remove(o);
 if(o.userData.ownedFloor){
  o.material.map.dispose();
  o.material.dispose();
  o.geometry.dispose();
 }
 if(o.isInstancedMesh)o.dispose?.();
}
function rebuild3(){if(!R3)return;STAT.forEach(releaseStatic);STAT=[];const z=!!(Q&&Q.zone),B=(Q&&Q.bio)||{bg:'#14141c',gr:'#2a2a38',ob:['#3a3a4a','#2a2a38']},un=z&&ZID!=='town'&&'cms'.includes(ZID[0]),town=z&&ZID==='town';
 SC.background=new THREE.Color(un?'#2a2420':B.bg);SC.fog=un?new THREE.Fog('#2a2420',700,1600):new THREE.Fog(B.bg,900,2400);PL.light.visible=un;
 const gr=new THREE.Mesh(new THREE.PlaneGeometry(MW,MH),new THREE.MeshLambertMaterial({map:gtex(un?'#4a413a':town?'#5b5a48':B.gr,un?'#6b5f55':B.ob[0],town?200:150)}));gr.userData.ownedFloor=true;gr.rotation.x=-Math.PI/2;gr.position.set(MW/2,0,MH/2);SC.add(gr);STAT.push(gr);
 const add=g=>{SC.add(g);STAT.push(g)};OB.forEach(o=>add(addOb(o,B,un)));DR.forEach(d=>add(addDoor(d)));CH.forEach(c=>{c.m=addChest(c);add(c.m)});NP.forEach(n=>add(addNpc(n)));
 if(un){for(let i=0;i<=MW;i+=26)[0,MH].forEach(y=>add(P('d',B.ob[0],i,20,y,16,34,16)));for(let i=0;i<=MH;i+=26)[0,MW].forEach(x=>add(P('d',B.ob[1],x,20,i,16,34,16)))}   // paredes de roca de la cueva
 if(z)Q.hud=ZH3}
function sy(list,mp,mkf,up){const s=new Set(list);for(const o of list){let m=mp.get(o);if(!m){m=mkf(o);SC.add(m);mp.set(o,m)}up(m,o)}for(const[o,m]of mp)if(!s.has(o)){SC.remove(m);mp.delete(o)}}
function sync3(){const t=performance.now()/1000;CAM.position.set(C.x+368,300,C.y+368);CAM.lookAt(C.x,0,C.y);
 if(PL.cls!==S.cls){if(PL.g)SC.remove(PL.g);PL.g=mkPl(S.cls);SC.add(PL.g);PL.cls=S.cls}
 const mv=Math.hypot(C.x-PL.px,C.y-PL.py)>.3;PL.px=C.x;PL.py=C.y;PL.g.position.set(C.x,mv?Math.abs(Math.sin(t*12))*2:0,C.y);PL.g.rotation.y=-(C.fa||0);PL.light.position.set(C.x,50,C.y);
 sy(E.filter(e=>!e.dead&&Math.abs(e.x-C.x)<520&&Math.abs(e.y-C.y)<520),EMp,mkEn,(m,e)=>{m.position.set(e.x,Math.abs(Math.sin(t*8+e.x))*1.5+(e.ty==='bat'||e.ty==='ghost'?4:0),e.y);m.rotation.y=-Math.atan2(C.y-e.y,C.x-e.x)});
 sy(AL,AMp,a=>{const g=a.pet?petModel(a):mkPl({templ:'guerrero',arq:'cazador',hech:'arcanista'}[S.comp]);if(!a.pet)g.scale.setScalar(.9);return g},(m,a)=>{m.position.set(a.x,0,a.y);m.rotation.y=-Math.atan2(C.y-a.y,C.x-a.x)});
 for(const c of CH)if(c.m)c.m.userData.lid.position.y=c.o?15:9;animate3();R3.render(SC,CAM)}
// Dibujo: 3D debajo; encima el 2D transparente con rings, HUD, minimapa, textos y barras de vida
const draw2=draw;draw=function(){if(!R3){if(window.__arpgSafe2D)draw2();return}sync3();cx.setTransform(1,0,0,1,0,0);cx.clearRect(0,0,W,H);
 const bb0=bb,do0=drawOb,B0=Q&&Q.bio;bb=()=>{};drawOb=()=>{};if(Q)Q.bio={bg:'rgba(0,0,0,0)',gr:'rgba(0,0,0,0)',ob:['#000','#000']};
 try{draw2()}finally{bb=bb0;drawOb=do0;if(Q)Q.bio=B0}
 for(const e of E){if(e.dead)continue;const[p,q]=pr(e.x,e.y);if(p<-20||p>W+20||q<-20||q>H+60)continue;const hh=e.r*3+14;cx.fillStyle='#450a0a';cx.fillRect(p-e.r,q-hh,e.r*2,3);cx.fillStyle='#ef4444';cx.fillRect(p-e.r,q-hh,e.r*2*Math.max(0,e.hp/e.max),3);if(e.afx){cx.fillStyle='#fbbf24';cx.font='10px sans-serif';cx.fillText(e.afx,p-14,q-hh-4)}}};
const lz3=loadZone;loadZone=function(z,f){lz3(z,f);rebuild3()};
const rq3=runQ;runQ=function(o){if(!o.zone){DR=[];NP=[];CH=[]}rq3(o);if(!o.zone)rebuild3()};
const s3=document.createElement('script');s3.src='https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js';s3.onload=()=>{try{init3();rebuild3();window.__arpgSetRendererState(R3?'warming':'error')}catch(e){R3=null;window.__arpgSetRendererState('error')}};s3.onerror=()=>window.__arpgSetRendererState('error');if(!window.__arpgSafe2D)document.head.append(s3);
/* ============ v8: ÍTEMS ÚNICOS Y CORRUPCIÓN ============ */
const UNQ=[   // [nombre, ranura, tipo de arma, [stat único, valor], descripción]
 ['Hoja del Rey Esqueleto','arma','mandoble',['hit5',1],'Cada 5 golpes lanzas una onda de huesos (150% de daño).'],
 ['Arco de la Matriarca','arma','arco',['upierce',1],'Tus disparos atraviesan a los enemigos.'],
 ['Guadaña del Vacío','arma','guadana',['cdreset',15],'15% de reiniciar el enfriamiento de la habilidad que lanzas.'],
 ['Coraza del Coloso','pecho',0,['refl',25],'Reflejas el 25% del daño que recibes.'],
 ['Corona del Dragón','casco',0,['fury',100],'Hasta +100% de daño cuanta menos vida tengas.'],
 ['Anillo del Buscatesoros','anillo',0,['luck',8],'8% de soltar un ítem extra al matar.'],
 ['Amuleto del Alba','amuleto',0,['potcd',50],'La poción se recarga un 50% más rápido.'],
 ['Botas del Viento','botas',0,['ms',40],'+40% de velocidad de movimiento.'],
 ['Guantes del Berserker','guantes',0,['aspd',35],'+35% de velocidad de ataque.']];
function mkUnq(il){const d=UNQ[ri(0,UNQ.length-1)];let it;for(let t=0;t<150;t++){it=gen(il,4,0);if(it.slot===d[1]&&(!d[2]||it.wt===d[2]))break}
 it.name=d[0];it.uq=1;it.af.push({id:d[3][0],l:'efecto único',v:d[3][1],t:'p'});it.pw=d[4];return it}
ACT.unq=()=>cheat(()=>{S.inv.push(mkUnq(Math.max(1,+$('ilvl').value||Le())))});
let hc=0;const hu0=hurt;hurt=function(e,m){const P2=C.s.P,b=m===1;if(P2.fury)m*=1+(1-C.hp/C.max)*P2.fury/100;hu0(e,m);if(P2.hit5&&b&&++hc%5===0)boom(e.x,e.y,70,1.5)};   // Hoja y Corona
const shx=shoot;shoot=function(a,m,r,pr){shx(a,m,r,pr||(C.s.P.upierce?1:0))};   // Arco: atraviesa
const c3=cast;cast=function(i){const w=C&&C.cd[i]>0;c3(i);if(!w&&C&&C.s.P.cdreset&&C.cd[i]>0&&Math.random()*100<C.s.P.cdreset)C.cd[i]=0};   // Guadaña
const o3=ouch;ouch=function(r){const h=C&&C.hp;o3(r);if(C&&C.hp<h&&C.s.P.refl){const n=nearest();if(n){n.hp-=(h-C.hp)*C.s.P.refl/100;if(n.hp<=0&&!n.dead)kill(n)}}};   // Coraza
const k2=kill;kill=function(e){k2(e);if(C.s.P.luck&&Math.random()*100<C.s.P.luck)lootX('normal',ilv(+ZID[1]||0),null,0,'Suerte')};   // Anillo
const pt0=potion;potion=function(){const had=C&&C.pc>0;pt0();if(C&&!had&&C.pc===8&&C.s.P.potcd)C.pc=8*(1-C.s.P.potcd/100)};   // Amuleto
const lx=lootX;lootX=function(s,il,p,t,g){if(Le()>=20&&Math.random()<(s==='jefe'||s==='gr'?.1:.008)&&S.inv.length<60){const it=mkUnq(il);S.inv.push(it);LOG.unshift(`<span style='color:#dc143c'>★ ${it.name}</span>`);$('clog').innerHTML='Botín: '+LOG.slice(0,6).join(' · ');snd(900,.3,'triangle',.08);return}lx(s,il,p,t,g)};   // 10% en jefes, 0,8% en el resto, desde nivel 20
function corrupt(i){const it=S.inv[i];if(!NEAR||NEAR.id!=='herrero')return msg('Solo el Herrero del Refugio puede corromper.');if(it.cor)return msg('Ya está corrompido.');const c=10*(it.r+1);if(S.mats<c)return msg(`Necesitas ${c} materiales.`);S.mats-=c;
 if(Math.random()<.25){S.inv.splice(i,1);msg('¡El ítem se destruyó en la corrupción!');return render()}
 const pl=CFG.afx.filter(x=>x.t==='p'&&x.id!=='skill'),a=pl[ri(0,pl.length-1)];it.af.push({id:a.id,l:a.l+' (corrupto)',v:+(a.r[1]*2*pcs(it.il)*CFG.rar[it.r].m).toFixed(1),t:'p'});it.cor=1;it.name+=' ☠';msg('Corrupción exitosa: afijo de valor doble.');render()}
/* ============ v9: RECURSOS, RUNAS ÚNICAS, CAMPAÑA Y PODERES LEGENDARIOS REALES ============ */
// ---- 3. Recurso por clase: Furia (se gana golpeando y recibiendo daño, decae), Energía y Maná (se regeneran) ----
const RES={guerrero:['Furia','#f97316'],cazador:['Energía','#eab308'],arcanista:['Maná','#3b82f6']},COST={guerrero:[15,20,25,30,40,35],cazador:[15,20,20,25,30,35],arcanista:[20,25,30,35,30,30]};
function resTick(dt){if(C.res===undefined)C.res=S.cls==='guerrero'?0:100;if(S.cls==='guerrero'){C.rt=(C.rt||0)-dt;if(C.rt<=0)C.res=Math.max(0,C.res-4*dt)}else C.res=Math.min(100,C.res+(S.cls==='cazador'?10:8)*dt)}
const z2=zoneTick;zoneTick=function(dt){z2(dt);resTick(dt)};
const hu1=hurt;hurt=function(e,m){hu1(e,m);if(m===1){const W2=C.s.P;if(S.cls==='guerrero'){C.res=Math.min(100,C.res+8);C.rt=4}
 if(W2.nova&&Math.random()<NOVAP)boom(e.x,e.y,70,4);if(W2.critshot&&Math.random()*100<C.s.cc)shoot(Math.atan2(e.y-C.y,e.x-C.x),2.5,0)}};   // poderes legendarios: onda/nova y proyectil extra
const o4=ouch;ouch=function(r){const h=C.hp,iv=C.inv>0;o4(r);if(C.hp<h&&S.cls==='guerrero'){C.res=Math.min(100,C.res+4);C.rt=4}if(C.hp>=h&&!iv&&!C.sh&&C.s.P.dodgeinv&&!C.dead)C.inv=1.5};
// ---- 6. Runas únicas: 3 por habilidad (18 por clase), se desbloquean en Nv habilidad+4 / +14 / +24 ----
const RN2={guerrero:['Sismo Rugiente|Réplica Telúrica|Grieta Ardiente','Carga Arrolladora|Embestida Veloz|Estela de Polvo','Grito Sangriento|Rugido Eterno|Eco de Guerra','Ciclón de Acero|Aspas Veloces|Remolino Tenaz','Titán Furioso|Puño Demoledor|Ira Colosal','Piel de Piedra|Pulso Vital|Sangre Antigua'],
 cazador:['Tormenta de Acero|Aguacero Veloz|Nube Venenosa','Salto Largo|Paso Fantasma|Rodar Veloz','Ráfaga Letal|Abanico Rápido|Dispersión Amplia','Trampa Brutal|Cebo Rápido|Red Pegajosa','Lanza de Viento|Saeta Veloz|Dardo Penetrante','Sentencia|Cazador Veloz|Presa Marcada'],
 arcanista:['Nova Glacial|Escarcha Veloz|Invierno Eterno','Meteoro Menor|Chispa Veloz|Fuego Fatuo','Égida Rúnica|Barrera Veloz|Cúpula Arcana','Cometa Infernal|Lluvia Veloz|Campo Ardiente','Relámpago Mayor|Descarga Veloz|Rayo Atravesante','Pacto de Sangre|Succión Veloz|Fuente Oscura']};
const UT={aoe:{r:1.4,slow:1},dash:{dist:1.5,inv:.6},fan:{k:4},proj:{pierce:1,m:1.15},zone:{dur:1.6},buff:{dur:1.8},shield:{dur:1.6},heal:{pct:1.4}},
 UTT={aoe:'+40% radio y ralentiza',dash:'+50% distancia e invulnerabilidad breve',fan:'+4 proyectiles',proj:'atraviesa y +15% daño',zone:'+60% duración',buff:'+80% duración',shield:'+60% duración',heal:'+40% curación'};
const runeDesc=(k,j)=>[k.m?'+50% daño · cuesta +20%':'-30% de coste','-35% enfriamiento · cuesta -15%',UTT[k.t]][j];
function rmod(i){const id=(S.rn||{})[S.cls+i];if(!/^r[0-2]$/.test(id||''))return null;const n=+id[1];if(S.level<UNLK[i]+4+n*10)return null;const k=SK[S.cls][i];return[k.m?{m:1.5,cost:1.2}:{cost:.7},{cd:.65,cost:.85},UT[k.t]][n]}
const c5=cast;cast=function(i){if(!C||!C.on||C.cd[i]>0||S.level<UNLK[i])return c5(i);const o=SK[S.cls][i],md=rmod(i)||{},cost=Math.round(COST[S.cls][i]*(md.cost||1)*(1-Math.min(50,C.s.P.cost||0)/100));
 if(C.free)C.free=0;else{if(C.res<cost){txt(C.x,C.y-22,'Sin '+RES[S.cls][0],'#93c5fd');return}C.res-=cost}
 const q={...o};for(const k in md){if(k==='cost')continue;if(k==='k'||k==='inv')q[k]=(q[k]||0)+md[k];else if(k==='slow'||k==='pierce')q[k]=1;else q[k]=(q[k]||0)*md[k]}
 SK[S.cls][i]=q;try{c5(i)}finally{SK[S.cls][i]=o}};
function skP(){$('skp').innerHTML=SK[S.cls].map((k,i)=>{const u=S.level>=UNLK[i],nm=[0,1,2].map(x=>EFN[rb(i,x)][0]+' ('+k.n+')'),cur=(S.rn||{})[S.cls+i]||'',j=/^r[0-2]$/.test(cur)?+cur[1]:-1;
 return`<div style='border-bottom:1px dashed var(--bd);padding:4px 0'><div>${u?'':'🔒 '}${i+1}. <b>${k.n}</b> <span class='m'>(Nv ${UNLK[i]} · coste ${COST[S.cls][i]} ${RES[S.cls][0]})</span></div><div>${nm.map((n,x)=>{const at=UNLK[i]+4+x*10,ok=S.level>=at;return`<button class='sm ${j===x?'':'s'}' ${ok?'':'disabled'} onclick="setRn(${i},'${j===x?'':'r'+x}')">${ok?n:'🔒 Nv '+at}</button>`}).join('')}</div>${j>=0?`<div class='m'>${nm[j]}: ${runeDesc(k,j)} · además: ${EFN[rb(i,j)][1]}</div>`:''}</div>`}).join('')}
function setRn(i,v){S.rn=S.rn||{};S.rn[S.cls+i]=v;save();skP()}
// ---- 4. Campaña: 7 pasos por acto con diálogo del Capitán, objetivos reales y recompensa final ----
S.cp=S.cp||ACTS.map(()=>({s:0,n:0}));
const CAMP=[['talk',0,'Habla con el Capitán en el Tablón del Refugio'],['zone','f','Viaja a los Campos del acto (puertas del Refugio o mapa M)'],['kills','f','Derrota enemigos en los Campos'],['kills','c','Derrota enemigos en la Cueva'],['elite',0,'Derrota élites del acto'],['boss',0,'Derrota al jefe en su Guarida'],['talk',1,'Informa al Capitán en el Refugio']],
 INTRO=['Un mal antiguo despierta en el Bosque Maldito. Necesito a alguien que limpie sus caminos.','Las tormentas de ceniza esconden criaturas que devoran caravanas enteras. Detenlas.','En las cumbres, un frío sobrenatural congela hasta la sangre. Su fuente es un jefe en su guarida.','La ciudadela cayó y sus muertos no descansan. Acaba con su señor del vacío.','El Abismo se abre y los demonios avanzan. Eres nuestra última esperanza.'],
 OUTRO=['El bosque respira de nuevo. Toma tu recompensa.','Las caravanas cruzarán el desierto otra vez. Bien hecho.','El hielo cede. Nunca vi tanto valor.','La ciudadela descansa. Que nadie olvide lo que hiciste.','El abismo se cierra... por ahora. Eres una leyenda.'];
const cpN=(a,d)=>d[0]==='elite'?3:d[1]==='f'?40+10*a:15;
function cpObj(a){const p=S.cp[a];if(p.s>=7)return 'Campaña completada';const d=CAMP[p.s];return d[2]+(d[0]==='kills'||d[0]==='elite'?` (${p.n}/${cpN(a,d)})`:'')}
function adv(a){const p=S.cp[a];p.s++;p.n=0;msg(p.s>=7?'Campaña completada':'Campaña: '+cpObj(a))}
function cpEv(t,x){const a=ZID==='town'?-1:+ZID[1];if(!(a>=0))return;const p=S.cp[a];if(p.s>=7)return;const d=CAMP[p.s];
 if(t==='zone'&&d[0]==='zone'&&ZID[0]===d[1])adv(a);
 else if(t==='kill'){if(d[0]==='kills'&&ZID[0]===d[1]||d[0]==='elite'&&x.el){if(++p.n>=cpN(a,d))adv(a)}else if(d[0]==='boss'&&x.boss&&ZID[0]==='l')adv(a)}}
function talk(a){if(!NEAR||NEAR.id!=='tablon')return msg('Habla con el Capitán en el Tablón del Refugio.');const p=S.cp[a],d=CAMP[p.s];if(!d||d[0]!=='talk')return;
 if(p.s===6){const g=goldFor(a,6);S.gold+=g;S.mats+=30;S.xp+=need(S.level)*1.5;LOG=[];for(let i=0;i<3;i++)lootX('jefe',ilv(a)+4,null,0,'Campaña');p.s=7;msg(`¡Campaña completada! +${F(g)} oro, +30 materiales y 3 ítems.`)}else adv(a);render()}
function renderCamp(){$('cmp').innerHTML=ACTS.map((n,a)=>{const p=S.cp[a],d=CAMP[p.s];return`<div class='it' style='border-left-color:var(--ac)'><h3>Acto ${a+1} · ${n} <span class='m'>(${Math.round(Math.min(7,p.s)/7*100)}%)</span></h3><div class='m'>${p.s>=7?'✅ Completada':cpObj(a)}</div>${d&&d[0]==='talk'?`<div style='font-style:italic;margin:4px 0'>“${p.s===0?INTRO[a]:OUTRO[a]}”</div><button class='sm' onclick='talk(${a})'>${p.s===0?'Aceptar la misión':'Informar y reclamar'}</button>`:''}</div>`}).join('')}
advS.insertAdjacentHTML('beforebegin',"<section data-tab='avn'><h2>📖 Campaña</h2><div id='cmp'></div></section>");
const k3=kill;kill=function(e){k3(e);cpEv('kill',e);if(e.el&&C.s.P.elitebuff)C.buff=5};
const lz4=loadZone;loadZone=function(z,f){lz4(z,f);cpEv('zone')};
// ---- 2. Poderes legendarios reales (antes eran solo texto) ----
CFG.myth='Sinergia de clase: tu atributo principal también otorga +0.05% de daño por punto.';
const PWID={'Tus ataques básicos lanzan una onda de choque que inflige 400% de daño de arma.':'nova','Matar élites te da +20% velocidad de ataque 5s.':'elitebuff','Tus críticos disparan un proyectil extra con 250% de daño de arma.':'critshot','Esquivar te vuelve invisible 2s.':'dodgeinv','Tus ataques básicos lanzan una nova que inflige 400% de daño de arma.':'nova','Los hechizos tienen 15% de reiniciar su enfriamiento.':'cdreset'};
const ca=calc;calc=function(){const s=ca();let my=0;for(const k in S.eq){const it=S.eq[k],id=it.pw&&!it.uq&&PWID[it.pw];if(id)s.P[id]=(s.P[id]||0)+(id==='cdreset'?15:1);if(it.my)my=1}if(my){const f=1+.5*(1-Math.exp(-s.main/2500));s.dm*=f;s.dps*=f}return s};
// Barra de recurso y objetivo de campaña en pantalla
const d9=draw;draw=function(){d9();if(!C)return;const r=RES[S.cls];if(!R3){cx.fillStyle='#1f2937';cx.fillRect(8,18,140,6);cx.fillStyle=r[1];cx.fillRect(8,18,140*Math.max(0,Math.min(1,(C.res||0)/100)),6);cx.fillStyle='#fff';cx.font='10px sans-serif';cx.fillText(r[0]+' '+Math.floor(C.res||0),152,24);}
 const a=ZID==='town'?-1:+ZID[1];if(a>=0)cx.fillText('📖 '+cpObj(a),74,H-66)};
const r4=render;render=function(){r4();renderCamp()};
/* ============ v10: BOTÍN AL SUELO, GEMAS CON RANURAS, ALIJO, KADALA, ESQUIVA, ESTADÍSTICAS Y TUTORIAL ============ */
let GD=[],LK=null,LKt=0,SHK=0;S.st=S.st||{k:0,d:0,i:0,t:0};S.gm=S.gm||{};S.stash=S.stash||[];S.tu=S.tu===undefined?0:S.tu;
// ---- Botín al suelo: rayo de color por rareza; las comunes se recogen solas, las Legendarias+ hay que pisarlas ----
const k4=kill;kill=function(e){LK={x:e.x,y:e.y};LKt=performance.now();S.st.k++;k4(e);if(Math.random()<(e.boss?.6:e.el?.08:.01))gemDrop(Math.min(10,1+Math.floor((+$('dif').value||0)*.6)+(e.boss?1:0)))};
const lx2=lootX;lootX=function(s,il,p,t,g){const n=S.inv.length;lx2(s,il,p,t,g);if(S.inv.length>n){S.st.i++;const fr=S.inv.splice(n),p0=performance.now()-LKt<80&&LK?LK:{x:C.x,y:C.y};for(const it of fr)GD.push({it,x:p0.x+rf(-26,26),y:p0.y+rf(-26,26)})}};
const z3=zoneTick;zoneTick=function(dt){z3(dt);S.st.t+=dt;C.rc=Math.max(0,(C.rc||0)-dt);
 for(let i=GD.length-1;i>=0;i--){const g=GD[i];if(Math.hypot(g.x-C.x,g.y-C.y)<(g.it.r>=3?30:70)&&S.inv.length<60){S.inv.push(g.it);GD.splice(i,1);txt(C.x,C.y-30,g.it.name,CFG.rar[g.it.r].c);snd(500+g.it.r*150,.12,'triangle',.05)}}};
const lz5=loadZone;loadZone=function(z,f){for(const g of GD)if(S.inv.length<60)S.inv.push(g.it);GD=[];lz5(z,f)};   // lo que quede en el suelo se recoge al cambiar de zona
// ---- Gemas: 6 tipos, nivel 1-10, se mejoran 3→1 y se engarzan en ranuras (Épico 50% 1, Legendario 1-2, Mítico 2, Primordial 3) ----
const GEMS=[['ruby','Rubí','dmg',4,'#ef4444'],['sapphire','Zafiro','hp',3,'#3b82f6'],['emerald','Esmeralda','critdmg',10,'#22c55e'],['topaz','Topacio','gf',10,'#eab308'],['amethyst','Amatista','ls',.3,'#a855f7'],['diamond','Diamante','armorpct',4,'#e5e7eb']];
const g1=gen;gen=function(il,r,d){const it=g1(il,r,d);it.ns=[0,0,1,2,2,3][r];if(r===2&&Math.random()<.5)it.ns=0;it.sk=[];return it};
const cd0=card;card=function(it,btn){return cd0(it,(it.ns?`<div class='m'>Ranuras: ${Array.from({length:it.ns},(_,i)=>it.sk&&it.sk[i]?'💎'+GEMS.find(x=>x[0]===it.sk[i].g)[1]+' '+it.sk[i].lv:'◇').join(' ')}</div>`:'')+(btn||''))};
function gemDrop(lv){const g=GEMS[ri(0,5)],k=g[0]+':'+lv;S.gm[k]=(S.gm[k]||0)+1;txt(C.x,C.y-34,'💎 '+g[1],g[4])}
function sock(i){const it=S.inv[i];if(!it||(it.ns||0)<=(it.sk||[]).length)return;const t=S.gsel||'ruby',ks=Object.keys(S.gm).filter(k=>k.startsWith(t+':')&&S.gm[k]>0).sort((a,b)=>+b.split(':')[1]-+a.split(':')[1]);if(!ks.length)return msg('No tienes gemas de ese tipo.');
 const k=ks[0],l=+k.split(':')[1],g=GEMS.find(x=>x[0]===t);S.gm[k]--;it.sk=it.sk||[];it.sk.push({g:t,lv:l});it.af.push({id:g[2],l:g[1]+' nv'+l,v:+(g[3]*l).toFixed(1),t:'p',gem:1});msg('Engarzada: '+g[1]+' nv'+l);render()}
function upg(t,l){const k=t+':'+l;if((S.gm[k]||0)<3||l>=10)return msg('Necesitas 3 gemas iguales (máx. nv 10).');S.gm[k]-=3;const k2=t+':'+(l+1);S.gm[k2]=(S.gm[k2]||0)+1;render()}
// ---- Alijo (100 espacios, solo en el Refugio) y Kadala (gasto de oro) ----
function stashIn(i){if(ZID!=='town')return msg('El alijo solo se usa en el Refugio.');if(S.stash.length>=100)return msg('Alijo lleno.');S.stash.push(S.inv.splice(i,1)[0]);render()}
function stashOut(i){if(S.inv.length>=60)return msg('Mochila llena.');S.inv.push(S.stash.splice(i,1)[0]);render()}
const sh2=shopP;shopP=function(){sh2();const c=Math.round(400*(1+Le()/5));$('shopl').insertAdjacentHTML('beforeend',`<div class='m' style='margin-top:8px'>Kadala, la apostadora: ${F(c)} oro por apuesta (el ítem cae a tus pies)</div>`+['arma','casco','pecho','guantes','botas','anillo','amuleto'].map(s=>`<button class='s sm' onclick="gamble('${s}')">🎲 ${s}</button>`).join(''))};
function gamble(s){const c=Math.round(400*(1+Le()/5));if(S.gold<c)return msg('Oro insuficiente.');S.gold-=c;lootX('jefe',Math.max(1,+$('ilvl').value||Le()),s,0,'Kadala');showTab('cmb');render()}
pn.insertAdjacentHTML('beforeend',"<section data-tab='inv'><h2>💎 Gemas</h2><div id='gml'></div></section><section data-tab='inv'><h2>📦 Alijo (solo en el Refugio)</h2><div id='stl'></div></section><section data-tab='pj'><h2>📊 Estadísticas</h2><div id='sts' class='m'></div></section>");
$('para').insertAdjacentHTML('afterend',"<button class='s sm' onclick='S.pp={};render()'>Reiniciar Paragon (gratis)</button>");
function renderGems(){const ks=Object.keys(S.gm).filter(k=>S.gm[k]>0).sort();$('gml').innerHTML=`<div class='m'>Gema para engarzar (botón 💎 en los ítems con ranura): <select onchange='S.gsel=this.value'>${GEMS.map(g=>`<option value='${g[0]}' ${S.gsel===g[0]?'selected':''}>${g[1]}</option>`).join('')}</select></div>`+(ks.map(k=>{const[t,l]=k.split(':'),g=GEMS.find(x=>x[0]===t);return`<div class='row'><span style='color:${g[4]}'>💎 ${g[1]} nv${l} ×${S.gm[k]}</span><button class='sm' onclick="upg('${t}',${l})">Mejorar 3→1</button></div>`}).join('')||`<div class='m'>Sin gemas: caen de los enemigos (5%), élites y mucho más de los jefes.</div>`)}
function renderStash(){$('stl').innerHTML=`<div class='m'>${S.stash.length}/100</div>`+S.stash.map((it,i)=>card(it,`<button onclick='stashOut(${i})'>Sacar</button>`)).join('')}
function renderSt(){const t=S.st.t|0;$('sts').innerHTML=`Bajas: ${S.st.k} · Ítems hallados: ${S.st.i} · Muertes: ${S.st.d} · Tiempo jugado: ${Math.floor(t/3600)}h ${Math.floor(t%3600/60)}m`}
// ---- Esquiva (Espacio / botón 🌀) e impacto de golpes ----
function roll(){if(!C||!C.on||PAUSE||C.dead||C.rc>0)return;const ix=(K.d||K.ArrowRight?1:0)-(K.a||K.ArrowLeft?1:0),iy=(K.s||K.ArrowDown?1:0)-(K.w||K.ArrowUp?1:0);let vx,vy;
 if(ix||iy){vx=ix+iy;vy=iy-ix}else if(C.tgt){vx=C.tgt[0]-C.x;vy=C.tgt[1]-C.y}else{vx=Math.cos(C.fa||0);vy=Math.sin(C.fa||0)}
 const m=Math.hypot(vx,vy)||1;C.x=cl(C.x+vx/m*110,12,MW-12);C.y=cl(C.y+vy/m*110,12,MH-12);C.inv=.45;C.rc=2.5;snd(380,.15,'sine',.05)}
addEventListener('keydown',e=>{const tg=e.target.tagName;if(tg==='INPUT'||tg==='SELECT')return;if(e.key.toLowerCase()===KB.r){e.preventDefault();roll()}else if(e.key==='h'&&S.tu<5)S.tu=5});
$('kb').insertAdjacentHTML('beforeend',"<button class='s sm' data-k=' '>🌀</button>");
const o5=ouch;ouch=function(r){const h=C.hp;o5(r);if(C.hp<h)SHK=performance.now()+110};const bm=boom;boom=function(x,y,r,m,s){bm(x,y,r,m,s);if(m>=2.5)SHK=performance.now()+90};
const m2=menu;menu=function(k){if(k==='dead')S.st.d++;m2(k)};
// ---- Tutorial de 5 pasos (H para saltar) ----
const TUT=['Muévete: mantén el toque/clic o usa WASD','Abre el inventario con I (o el botón 🎒)','Acércate a un NPC y pulsa E (💬)','Sal por una puerta violeta hacia un Campo','Derrota 5 enemigos (atacas solo; habilidades con 1-6)'];
function tutTick(){if(S.tu>=5)return;C.dd=(C.dd||0)+Math.hypot(C.x-(C.lx||C.x),C.y-(C.ly||C.y));C.lx=C.x;C.ly=C.y;
 const ok=[C.dd>150,PT==='inv',!!(PT&&NEAR&&PT===NEAR.pn),ZID[0]==='f',S.st.k>=5][S.tu];if(ok){S.tu++;msg(S.tu>=5?'¡Tutorial completado!':'✔ Bien. Siguiente paso...')}}
const d10=draw;draw=function(){d10();if(!C)return;wrap.style.transform=performance.now()<SHK?`translate(${rf(-3,3)}px,${rf(-3,3)}px)`:'';tutTick();
 for(const g of GD){const[p,q]=pr(g.x,g.y),col=CFG.rar[g.it.r].c,h=g.it.r>=3?70:g.it.r>=2?40:18;cx.globalAlpha=.75;cx.strokeStyle=col;cx.lineWidth=3;cx.beginPath();cx.moveTo(p,q);cx.lineTo(p,q-h);cx.stroke();cx.globalAlpha=1;cx.fillStyle=col;cx.beginPath();cx.arc(p,q,4,0,6.283);cx.fill();if(g.it.r>=2||OPT.ln){cx.font='10px sans-serif';cx.fillText(g.it.name,p-30,q-h-3)}}
 if(S.tu<5){cx.fillStyle='#fde047';cx.font='11px sans-serif';fitTxt('Tutorial '+(S.tu+1)+'/5: '+TUT[S.tu]+' (H: saltar)',74,H-80,W-84)}};
const r5=render;render=function(){r5();renderGems();renderStash();renderSt()};
/* ============ v11: SETS, PASIVAS, CUBO DE KANAI, LOGROS Y REQUISITO DE NIVEL ============ */
S.ps=S.ps||[null,null,null];S.cube=S.cube||[null,null,null];S.ach=S.ach||{};
// ---- Sets de 4 piezas con bonos a 2 y 4 piezas ----
const SETS=[{n:'Coloso Ardiente',p:['casco','pecho','guantes','botas'],b2:[['dmg',20],['armorpct',10]],b4:[['critdmg',50],['dmg',25]]},
 {n:'Sombra del Cazador',p:['casco','pecho','guantes','botas'],b2:[['aspd',15],['ms',10]],b4:[['critdmg',60],['kd',30]]},
 {n:'Vestimenta del Vacío',p:['casco','pecho','guantes','botas'],b2:[['cdr',15],['dmg',15]],b4:[['areadmg',35],['dmg',25]]}],PN={casco:'Yelmo',pecho:'Coraza',guantes:'Guanteletes',botas:'Grebas'};
function mkSet(il){const si=ri(0,2),st=SETS[si],sl=st.p[ri(0,3)];let it;for(let t=0;t<120;t++){it=gen(il,3,0);if(it.slot===sl)break}
 it.name=st.n+': '+PN[sl];it.set=si;it.pw='Set '+st.n+' — (2) '+st.b2.map(b=>'+'+b[1]+'% '+b[0]).join(', ')+' · (4) '+st.b4.map(b=>'+'+b[1]+'% '+b[0]).join(', ');return it}
function dropG(fr,p0){p0=p0||(performance.now()-LKt<80&&LK?LK:{x:C.x,y:C.y});for(const it of fr)GD.push({it,x:p0.x+rf(-26,26),y:p0.y+rf(-26,26)})}
const lx3=lootX;lootX=function(s,il,p,t,g){if(Le()>=15&&Math.random()<(s==='jefe'||s==='gr'?.07:.006)){const it=mkSet(il);S.st.i++;dropG([it]);LOG.unshift(`<span style='color:#f97316'>◆ ${it.name}</span>`);$('clog').innerHTML='Botín: '+LOG.slice(0,6).join(' · ');snd(800,.25,'triangle',.07);return}lx3(s,il,p,t,g)};
// ---- Habilidades pasivas (3 ranuras: Nv 10/25/40) ----
const PAS=[['Sed de sangre','ls',3,'+3% robo de vida'],['Piel de roca','armorpct',15,'+15% armadura'],['Cabeza fría','cdr',10,'+10% reducción de enfriamiento'],['Fortuna','gf',20,'+20% oro'],['Tirador certero','kd',20,'+20% daño a élites y jefes'],['Pies ligeros','ms',15,'+15% velocidad de movimiento'],['Bruto','dmg',15,'+15% daño'],['Piel gruesa','dr',5,'+5% reducción de daño'],['Vitalidad','hp',20,'+20% vida']],PUN=[10,25,40];
// Un ítem virtual inyecta set, pasivas y cubo ANTES del cálculo, así que afectan daño, vida y demás
const ca4=calc;calc=function(){const af=[],cnt={};for(const k in S.eq){const it=S.eq[k];if(it&&it.set!==undefined)cnt[it.set]=(cnt[it.set]||0)+1}
 for(const si in cnt){const st=SETS[si];if(cnt[si]>=2)st.b2.forEach(b=>af.push({id:b[0],v:b[1],t:'p'}));if(cnt[si]>=4)st.b4.forEach(b=>af.push({id:b[0],v:b[1],t:'p'}))}
 S.ps.forEach((pi,i)=>{if(pi!==null&&S.level>=PUN[i]){const p=PAS[pi];af.push({id:p[1],v:p[2],t:'p'})}});
 S.cube.forEach(c=>{const id=c&&PWID[c];if(id)af.push({id,v:id==='cdreset'?15:1,t:'p'})});
 if(!af.length)return ca4();S.eq._v={slot:'pas',af,il:1,r:0};try{return ca4()}finally{delete S.eq._v}};
function setPas(i,v){S.ps[i]=v===''?null:+v;render()}
// ---- Cubo de Kanai: extrae el poder legendario de un ítem (20 materiales, junto al Herrero) ----
function cube(i){const it=S.inv[i];if(!it||!it.pw||it.uq||!PWID[it.pw])return msg('Solo se extraen poderes legendarios.');if(!NEAR||NEAR.id!=='herrero')return msg('Usa el cubo junto al Herrero.');if(S.mats<20)return msg('Necesitas 20 materiales.');
 const s=it.slot==='arma'?0:(it.slot==='anillo'||it.slot==='amuleto')?2:1;S.mats-=20;S.cube[s]=it.pw;S.inv.splice(i,1);msg('Poder extraído al cubo.');render()}
// ---- Logros con recompensa ----
const ACH=[['k100','Cazador novato: 100 bajas',()=>S.st.k>=100,200],['k1k','Exterminador: 1000 bajas',()=>S.st.k>=1000,2000],['k10k','Plaga: 10 000 bajas',()=>S.st.k>=10000,20000],['l10','Nivel 10',()=>S.level>=10,300],['l30','Nivel 30',()=>S.level>=30,1500],['l70','Nivel máximo',()=>S.level>=70,10000],['par','Primer nivel Paragon',()=>S.par>=1,5000],['camp1','Primera campaña completada',()=>S.cp.some(p=>p.s>=7),3000],['camp5','Salvador de los cinco actos',()=>S.cp.every(p=>p.s>=7),50000],['die','Primera muerte',()=>S.st.d>=1,50],['gr5','Fisura Extrema tier 5',()=>S.grMax>5,3000],['gem','Gema nivel 5',()=>Object.keys(S.gm).some(k=>+k.split(':')[1]>=5&&S.gm[k]>0),2000]];
function achTick(){for(const a of ACH)if(!S.ach[a[0]]&&a[2]()){S.ach[a[0]]=1;S.gold+=a[3];msg('🏆 '+a[1]+' (+'+F(a[3])+' oro)')}}
// ---- Requisito de nivel: un ítem pide su iLvl-5 ----
const eq1=equip;equip=function(i){const it=S.inv[i];if(it&&it.il>Le()+5&&!S.adm.il)return msg('Requiere nivel '+(it.il-5)+'.');eq1(i)};
pn.insertAdjacentHTML('beforeend',"<section data-tab='pj'><h2>Habilidades pasivas</h2><div id='psv'></div></section><section data-tab='pj'><h2>🏆 Logros</h2><div id='ach'></div></section><section data-tab='inv'><h2>🧊 Cubo de Kanai</h2><div id='cbo'></div></section>");
const r6=render;render=function(){r6();
 $('psv').innerHTML=PUN.map((u,i)=>S.level>=u?`<div class='row'><span>Ranura ${i+1}</span><select onchange='setPas(${i},this.value)'><option value=''>—</option>${PAS.map((p,j)=>`<option value='${j}' ${S.ps[i]===j?'selected':''}>${p[0]}: ${p[3]}</option>`).join('')}</select></div>`:`<div class='m'>🔒 Ranura ${i+1} en el nivel ${u}</div>`).join('');
 $('ach').innerHTML=ACH.map(a=>`<div class='row'><span>${S.ach[a[0]]?'🏆':'⬜'} ${a[1]}</span><span class='m'>${F(a[3])} oro</span></div>`).join('');
 $('cbo').innerHTML=S.cube.map((c,i)=>`<div class='row'><span>${['Arma','Armadura','Joya'][i]}: ${c||'—'}</span>${c?`<button class='sm s' onclick='S.cube[${i}]=null;render()'>Quitar</button>`:''}</div>`).join('');
 $('sts').insertAdjacentHTML('beforeend',`<br>Mejor Fisura Extrema: tier ${S.grMax-1}`);achTick()};
/* ============ v12: HABILIDADES DE ÍTEM (6720 combinaciones), RUNAS CON EFECTO REAL, ADMIN, CUEVAS CLARAS ============ */
let TM=[];const near=(x,y,r)=>E.filter(e=>!e.dead&&Math.hypot(e.x-x,e.y-y)<r);
// 20 efectos con mecánicas distintas. p = poder (crece con el iLvl), t = objetivo
const EF={explosion:(p,t)=>boom(t.x,t.y,80,2.5*p),
 chain:(p,t)=>{let c=t;const s=new Set([t]);for(let i=0;i<4&&c;i++){hurt(c,1.3*p);const n=near(c.x,c.y,140).find(e=>!s.has(e));s.add(n);c=n}},
 ring:p=>{for(let i=0;i<8;i++)shoot(i*Math.PI/4,1.4*p,0)},heal:p=>{C.hp=Math.min(C.max,C.hp+C.max*.12*Math.min(p,2))},shield:p=>{C.sh=C.max*.18*Math.min(p,2);C.shT=5},haste:p=>{C.buff=4+p},
 blink:(p,t)=>{C.x=t.x-20;C.y=t.y;boom(C.x,C.y,70,2*p)},summon:p=>{AL.push({pet:1,x:C.x,y:C.y,m:.7*p,c:'#a78bfa',t:0,life:12})},
 zone:(p,t)=>{ZN.push({x:t.x,y:t.y,r:80,m:.9*p,t:4,tk:0})},pull:()=>{near(C.x,C.y,200).forEach(e=>{e.x+=(C.x-e.x)*.6;e.y+=(C.y-e.y)*.6})},
 knock:p=>{near(C.x,C.y,130).forEach(e=>{const a=Math.atan2(e.y-C.y,e.x-C.x);e.x+=Math.cos(a)*90;e.y+=Math.sin(a)*90;hurt(e,.8*p)})},
 refill:()=>{C.res=100},reset:()=>{C.cd[ri(0,5)]=0},ward:p=>{C.inv=1+Math.min(p,2)},
 blackhole:(p,t)=>{TM.push({t:1,f:()=>{near(t.x,t.y,150).forEach(e=>{e.x+=(t.x-e.x)*.8;e.y+=(t.y-e.y)*.8});boom(t.x,t.y,90,3*p)}})},
 meteor:(p,t)=>{TG.push({x:t.x,y:t.y,r:70,t:1,fx:1});TM.push({t:1,f:()=>boom(t.x,t.y,70,4*p)})},
 gold:p=>{S.gold+=goldFor(+ZID[1]||0,.15*p);if(Math.random()<.3)lootX('normal',ilv(+ZID[1]||0),null,0,'Poder')},
 barrage:p=>{const a=aim(),b=Math.atan2(a[1],a[0]);for(let j=-3;j<=3;j++)shoot(b+j*.12,p,0)},curse:(p,t)=>{near(t.x,t.y,120).forEach(e=>{e.mk=6})},
 siphon:(p,t)=>{const h=near(t.x,t.y,100);h.forEach(e=>hurt(e,.9*p));C.hp=Math.min(C.max,C.hp+C.max*.025*h.length)}};
const NOTG=['heal','shield','haste','summon','refill','reset','ward','gold','pull','knock','ring','barrage'];
function aplEl(e,el){if(e.dead)return;if(el==='fire')e.poi={t:4,m:.25,k:0};else if(el==='poison')e.poi={t:6,m:.15,k:0};else if(el==='ice')e.slow=3;else if(el==='shock'){if(!e.sp0)e.sp0=e.sp;e.sp=0;TM.push({t:.9,f:()=>{if(e.sp0){e.sp=e.sp0;e.sp0=0}}})}else if(el==='blood')C.hp=Math.min(C.max,C.hp+C.max*.01);else if(el==='void')e.mk=5}
const TRN=[['hit','Cada 4 golpes'],['kill','Al matar'],['elite','Al matar un élite'],['hurt','Al recibir daño'],['cast','Al lanzar una habilidad'],['roll','Al esquivar'],['low','Con poca vida'],['move','Al recorrer distancia']];
const EFN={explosion:['Explosión','detona en el objetivo'],chain:['Cadena','salta entre 4 enemigos'],ring:['Anillo de proyectiles','dispara 8 proyectiles en círculo'],heal:['Curación','restaura vida'],shield:['Escudo','genera un escudo'],haste:['Frenés','sube daño y velocidad'],blink:['Salto cuántico','te teletransporta al enemigo y golpea'],summon:['Invocación','invoca un espíritu 12 s'],zone:['Zona','crea una zona dañina'],pull:['Atracción','arrastra enemigos hacia ti'],knock:['Onda de choque','empuja y daña'],refill:['Recarga','llena tu recurso'],reset:['Reinicio','reinicia una habilidad'],ward:['Aegis','invulnerabilidad breve'],blackhole:['Agujero negro','atrae y colapsa'],meteor:['Meteoro','cae tras 1 s'],gold:['Fortuna','oro y posible botín'],barrage:['Aluvión','7 proyectiles en abanico'],curse:['Maldición','los marcados reciben +30% daño'],siphon:['Succión','daña y te cura por enemigo'],echo:['Eco','repite la habilidad sin coste']};
const ELN={fire:'de Fuego (quema)',ice:'de Escarcha (ralentiza)',shock:'Eléctrico (aturde)',poison:'Venenoso (veneno)',blood:'de Sangre (cura)',void:'del Vacío (marca)'},TWN={normal:'',eco:'Eco (se repite)',amp:'Amplificado (+70%, enfriamiento doble)',rapid:'Veloz (enfriamiento mitad, 60% de poder)',cursed:'Maldito (cuesta 3% de vida, poder doble)',brave:'Valiente (requiere 3+ enemigos)',focus:'Preciso (apunta al más fuerte)'};
function mkAb(il){const t=TRN[ri(0,7)][0],e=Object.keys(EFN)[ri(0,19)],el=Object.keys(ELN)[ri(0,5)],w=Object.keys(TWN)[ri(0,6)];return{t,e,el,w,n:EFN[e][0]+' '+ELN[el].split(' (')[0],d:`${TRN.find(x=>x[0]===t)[1]}: ${EFN[e][1]}. ${ELN[el]}${TWN[w]?' · '+TWN[w]:''}`}}
function fireAb(tr,t){if(!C||C.dead)return;const now=performance.now()/1000;for(const k in S.eq){const it=S.eq[k],a=it&&it.ab;if(!a||a.t!==tr)continue;
 if(tr==='hit'){a.n=(a.n||0)+1;if(a.n<4)continue;a.n=0}else if((a.next||0)>now)continue;
 const tg=t||(a.w==='focus'?E.filter(e=>!e.dead).sort((x,y)=>y.hp-x.hp)[0]:nearest());if(!tg&&!NOTG.includes(a.e))continue;if(a.w==='brave'&&near(C.x,C.y,160).length<3)continue;
 let p=1+.6*Math.log2(1+it.il/40);if(a.w==='amp')p*=1.7;if(a.w==='rapid')p*=.6;if(a.w==='cursed'){C.hp=Math.max(1,C.hp-C.max*.03);p*=2}if(DMGE.includes(a.e))p*=PROCK*Math.pow(.85,Math.max(0,Object.keys(S.eq).filter(q=>S.eq[q]&&S.eq[q].ab).length-1));
 a.next=now+({hit:0,kill:1,elite:0,hurt:4,cast:3,roll:2,low:12,move:5}[tr])*(a.w==='amp'?2:a.w==='rapid'?.5:1);
 const run=()=>{try{EF[a.e](p,tg);if(tg&&!NOTG.includes(a.e))near(tg.x,tg.y,100).forEach(e=>aplEl(e,a.el))}catch(x){er('habilidad de ítem '+a.e+': '+x.message)}};run();if(a.w==='eco')TM.push({t:.6,f:run})}}
const g2=gen;gen=function(il,r,d){const it=g2(il,r,d);if(Math.random()<[0,.03,.15,.6,.85,1][r])it.ab=mkAb(il);return it};
const cd1=card;card=function(it,btn){return cd1(it,(it.ab?`<div class='pw'>✦ ${it.ab.n}: ${it.ab.d}</div>`:'')+(btn||''))};
const hu9=hurt;hurt=function(e,m){const h0=e.hp;hu9(e,m);if(e.mk>0&&!e.dead&&h0>e.hp){e.hp-=(h0-e.hp)*.3;if(e.hp<=0&&!e.dead)kill(e)}if(m===1)fireAb('hit',e)};
const k5=kill;kill=function(e){k5(e);fireAb('kill',e);if(e.el)fireAb('elite',e)};
const o6=ouch;ouch=function(r){const h=C.hp;o6(r);if(C.hp<h)fireAb('hurt')};
const rl=roll;roll=function(){const w=C&&C.rc>0;rl();if(C&&!w&&C.rc>0)fireAb('roll')};
const z4=zoneTick;zoneTick=function(dt){z4(dt);for(const e of E){if(e.dead)continue;if(e.mk>0)e.mk-=dt;if(e.poi){e.poi.t-=dt;if((e.poi.k-=dt)<=0){e.poi.k=.5;e.hp-=C.s.avg*C.s.dm*e.poi.m;if(e.hp<=0&&!e.dead)kill(e)}if(e.poi&&e.poi.t<=0)delete e.poi}}
 TM.forEach(x=>x.t-=dt);const due=TM.filter(x=>x.t<=0);TM=TM.filter(x=>x.t>0);due.forEach(x=>x.f());AL=AL.filter(a=>!a.life||(a.life-=dt)>0);
 if(C.hp<C.max*.35)fireAb('low');C.mv2=(C.mv2||0)+Math.hypot(C.x-(C.px2||C.x),C.y-(C.py2||C.y));C.px2=C.x;C.py2=C.y;if(C.mv2>350){C.mv2=0;fireAb('move')}};
// ---- Runas con efecto real: además de los números, cada runa añade una mecánica (eco, cadena, meteoro, agujero negro...) ----
const BHV=['echo','knock','chain','pull','heal','ward','meteor','ring','curse','siphon','zone','blackhole','haste','reset','explosion','barrage'];
const rb=(i,j)=>BHV[(Object.keys(CFG.classes).indexOf(S.cls)*18+i*3+j)*5%16];
function curRune(i){const id=(S.rn||{})[S.cls+i];if(!/^r[0-2]$/.test(id||''))return -1;const n=+id[1];return S.level>=UNLK[i]+4+n*10?n:-1}
function runBeh(i,j){const b=rb(i,j),t=nearest()||{x:C.x,y:C.y};if(b==='echo'){TM.push({t:.7,f:()=>{if(!C||!C.on)return;C.inEcho=1;C.cd[i]=0;C.free=1;cast(i);C.inEcho=0}});return}try{EF[b](1+.6*Math.log2(1+Le()/30),t)}catch(x){}}
const c7=cast;cast=function(i){const w=!C||!C.on||C.cd[i]>0||S.level<UNLK[i];c7(i);if(w||!C||!(C.cd[i]>0))return;const j=C.inEcho?-1:curRune(i);if(j>=0)runBeh(i,j);fireAb('cast')};
// ---- Admin: simulador de drops y niveles viven aquí ----
$('g1').closest('section').dataset.tab='adm';$('lv').style.display='none';$('lv').previousElementSibling.style.display='none';
const ah0=adminHTML;adminHTML=function(){const so=Object.entries(CFG.src).map(([k,v])=>`<option value='${k}'>${v[0]}</option>`).join('');
 return ah0().replace("<button data-a='close'>Cerrar</button>",`<label>Nivel</label>${[-10,-1,1,10].map(d=>`<button class='ib s sm' data-a='lvd:${d}'>${d>0?'+':''}${d}</button>`).join('')}<label>Simulador de drops (dificultad actual)</label><select id='ss' style='width:auto'>${so}</select> <input id='sn' type='number' value='1000' min='1' max='100000'> <button class='ib' data-a='simd'>Simular</button><div id='so' class='m'></div><button data-a='close'>Cerrar</button>`)};
ACT.lvd=p=>cheat(()=>{S.level=Math.max(1,Math.min(70,S.level+(+p)));trimTree();S.xp=0});
ACT.simd=()=>{const d=+$('dif').value,s=$('ss').value,n=Math.min(100000,+$('sn').value||1000),c=Array(6).fill(0);for(let i=0;i<n;i++)c[rollRar(d,s)]++;$('so').innerHTML=CFG.rar.map((r,i)=>`<span style='color:${r.c}'>${r.n}: <b>${c[i]}</b> (${(c[i]/n*100).toFixed(3)}%)</span>`).join('<br>')};
/* ============ v13 (BLOQUE 1): OPCIONES, PRUEBAS, ERRORES, GUARDADO VERSIONADO, CONTROLES, ADMIN DE PRUEBAS ============ */
var OPT={vol:.7,q:2,fps:0,cb:0,fs:1,lang:'es',joy:1,keys:{}},KB={e:'e',q:'q',r:' '},REMAP=null,JS=null,GPprev=[],GPon=0,FPSn=0,FPS0=performance.now(),FPSv=0;
try{Object.assign(OPT,JSON.parse(localStorage.getItem('arpg-opt'))||{})}catch(e){}
const saveOpt=()=>{try{localStorage.setItem('arpg-opt',JSON.stringify(OPT))}catch(e){}},ERR=[];
const KDEF={inv:'i',pj:'c',arb:'t',avn:'b',map:'m'},KNAME={inv:'Inventario',pj:'Personaje',arb:'Árbol',avn:'Misiones',map:'Mapa',e:'Interactuar',q:'Poción',r:'Esquiva'};
function applyKeys(){for(const k in KT)delete KT[k];for(const p in KDEF)KT[(OPT.keys[p]||KDEF[p])]=p;for(const a of ['e','q','r'])KB[a]=OPT.keys[a]||KB[a]}
const CBP=['#999999','#56B4E9','#CC79A7','#E69F00','#D55E00','#009E73'],CB0=CFG.rar.map(r=>r.c);
function applyCB(){CFG.rar.forEach((r,i)=>r.c=OPT.cb?CBP[i]:CB0[i])}
function applyQ(){if(R3)R3.setSize(W*[1,1.5,2][OPT.q],H*[1,1.5,2][OPT.q],false)}
function applyOpt(){pn.style.zoom=ov.style.zoom=OPT.fs;applyQ();applyCB();applyKeys()}
// ---- Errores en pantalla ----
addEventListener('error',e=>{ERR.push((e.message||'error')+' @'+(e.lineno||''));if(ERR.length>30)ERR.shift()});addEventListener('unhandledrejection',e=>ERR.push('promesa: '+(e.reason&&e.reason.message||e.reason)));
// ---- Guardado con versión, copia de seguridad y saneado ----
const SAVE_V=13;
function save(){if(NOSAVE)return;try{localStorage.setItem(KEY,JSON.stringify({v:SAVE_V,S,u:{il:$('ilvl').value,dif:$('dif').value,src:$('src').value}},(k,v)=>v instanceof Set?[...v]:v))}catch(e){$('sv').textContent='Guardado no disponible en este navegador.'}}
function load(){try{const raw=localStorage.getItem(KEY),d=JSON.parse(raw);if(!d||!d.S)return;if((d.v||0)<SAVE_V)try{localStorage.setItem(KEY+'_bak',raw)}catch(e){}
 Object.assign(S,d.S);
 S.level=Math.max(1,Math.min(70,Math.trunc(Number(S.level))||1));
 const par=Number(S.par);S.par=Number.isFinite(par)&&par>=0?Math.floor(par):0;
 S.tr=validatedTree(d.S.tr);S.sel=null;
 if(!Array.isArray(S.inv))S.inv=[];S.inv=S.inv.filter(it=>it&&it.af);if(!S.eq||typeof S.eq!=='object')S.eq={};delete S.eq._v;
 $('cls').value=S.cls;$('lv').value=S.level;const u=d.u||{};$('ilvl').value=u.il||70;$('dif').value=u.dif||0;$('src').value=u.src||'normal'}catch(e){ERR.push('carga: '+e.message)}}
// ---- Pruebas automáticas ----
const TESTS=[['Curvas de poder crecen y son finitas',()=>{const a=S.level,b=S.par;let ok=true,p=0;for(const L of [1,10,40,70]){S.level=L;S.par=0;const x=refDPS();ok=ok&&isFinite(x)&&x>p;p=x}S.level=70;S.par=3000;ok=ok&&isFinite(refHP())&&isFinite(refDPS());S.level=a;S.par=b;return ok}],
 ['Sin Legendarios por debajo del nivel 20',()=>{const l=S.level;S.level=5;const w=weights(0,'jefe');S.level=l;return w[3]===0&&w[4]===0&&w[5]===0}],
 ['Ítems sin NaN (6 rarezas x 100)',()=>{for(let r=0;r<6;r++)for(let i=0;i<100;i++){if(gen(70,r,0).af.some(a=>!isFinite(a.v)))return false}return true}],
 ['calc() finito',()=>{const s=calc();return [s.dps,s.hp,s.dm].every(isFinite)&&s.hp>0}],
 ['Guardado ida y vuelta',()=>JSON.parse(JSON.stringify(S,(k,v)=>v instanceof Set?[...v]:v)).level===S.level],
 ['Daño enemigo finito (Tormento XX, Paragon 3000)',()=>{const l=S.level,p=S.par;S.level=70;S.par=3000;const x=refHP()*dmgMult(23)*BAL.boss[1];S.level=l;S.par=p;return isFinite(x)}],
 ['Únicos y sets se generan',()=>{for(let i=0;i<20;i++){mkUnq(50);mkSet(50)}return true}],
 ['Todas las zonas cargan y sus puertas existen',()=>{const prev=ZID,ids=['town','d0','i0','i1','i2','i3'];for(let a=0;a<5;a++)'fchlsrm'.split('').forEach(k=>ids.push(k+a));for(const z of ids){loadZone(z,'town');if(!DR.every(d=>ids.includes(d.to)||d.to==='w0'))return false}loadZone(prev,'town');return true}],
 ['Los 20 efectos de habilidad de ítem funcionan',()=>{const d=mkT(C.x+30,C.y,'golem');d.hp=d.max=1e15;E.push(d);for(const k in EF)EF[k](2,d);d.dead=1;return true}],
 ['Tabla de drops válida',()=>weights(0,'normal').every(isFinite)]];
function runTests(){const out=[];for(const[n,f]of TESTS){let ok=false,nm=n;try{ok=!!f()}catch(e){nm+=' ('+e.message+')'}out.push((ok?'✅ ':'❌ ')+nm)}return out}
// ---- Menú de opciones ----
const m3=menu;menu=function(k){if(k==='opts'){PAUSE=C&&C.on?1:0;ov.style.display='block';ov.innerHTML="<div class='bx'>"+optsHTML()+'</div>';return}m3(k)};
function optsHTML(){const o=OPT,sel=(id,vals,cur)=>`<select data-o='${id}' style='width:auto'>${vals.map(([v,t])=>`<option value='${v}' ${String(cur)===String(v)?'selected':''}>${t}</option>`).join('')}</select>`,ck=id=>`<input type='checkbox' data-o='${id}' ${o[id]?'checked':''}>`;
 const kn=a=>{const k=KDEF[a]?Object.keys(KT).find(x=>KT[x]===a):KB[a];return k===' '?'Espacio':(k||'?').toUpperCase()};
 return`<h2>⚙ Opciones</h2><label>Volumen <input type='range' data-o='vol' min='0' max='1' step='.05' value='${o.vol}' style='width:60%'></label><label>Calidad gráfica ${sel('q',[[0,'Baja'],[1,'Media'],[2,'Alta']],o.q)}</label>
 <label>${ck('fps')} Mostrar FPS</label><label>${ck('cb')} Modo daltónico (colores de rareza)</label><label>${ck('joy')} Joystick táctil</label>
 <label>Tamaño de texto ${sel('fs',[[1,'Normal'],[1.15,'Grande'],[1.3,'Muy grande']],o.fs)}</label><label>Idioma ${sel('lang',[['es','Español'],['en','English (parcial)']],o.lang)}</label>
 <label>Teclas (toca y pulsa la nueva)</label>${Object.keys(KNAME).map(a=>`<div class='row'><span>${KNAME[a]}</span><button class='ib s sm' data-a='rmap:${a}'>${REMAP===a?'Pulsa una tecla…':kn(a)}</button></div>`).join('')}
 <label>Registro de errores (${ERR.length})</label><button class='ib s sm' data-a='cerr'>Copiar registro</button>
 <label>Partida: exportar / importar</label><textarea id='exb' rows='3' style='width:100%'></textarea><button class='ib s sm' data-a='exp'>Exportar</button><button class='ib s sm' data-a='imp'>Importar</button>
 <label>Pruebas automáticas</label><button class='ib s sm' data-a='tests'>Ejecutar</button><div id='tres' class='m'></div>
 <p class='m'>ARPG v0.13 · Bloque 1 · Hecho con Claude · Three.js (modelos 3D)</p><button data-a='close'>Cerrar</button>`}
ov.addEventListener('change',e=>{const o=e.target.dataset.o;if(!o)return;const t=e.target,pl=OPT.lang;OPT[o]=t.type==='checkbox'?+t.checked:t.type==='range'?+t.value:(isNaN(+t.value)?t.value:+t.value);saveOpt();applyOpt();if(o==='lang'){render();menu('opts');if(OPT.lang==='en'){trNode(pn);trNode(ov)}}});
ACT.opt=()=>menu('opts');ACT.rmap=a=>{REMAP=a;menu('opts')};ACT.tests=()=>{$('tres').innerHTML=runTests().join('<br>')};ACT.cerr=()=>{const t=ERR.join(' | ');try{navigator.clipboard.writeText(t)}catch(e){}$('exb').value=t};
ACT.exp=()=>{const raw=localStorage.getItem(KEY)||'';$('exb').value=raw;try{navigator.clipboard.writeText(raw)}catch(e){}msg('Partida exportada (copiada y en el cuadro).')};
ACT.imp=async()=>{
 const raw=$('exb').value.trim();
 try{
  const data=JSON.parse(raw),player=data?.S;
  if(!player||!Object.hasOwn(CFG.classes,player.cls)||!Number.isSafeInteger(player.level)||player.level<1||player.level>70||
    !Array.isArray(player.inv)||!player.eq||typeof player.eq!=='object'||Array.isArray(player.eq)||
    !Array.isArray(player.tr)||!Number.isFinite(player.xp)||player.xp<0||
    (data.v!==undefined&&(!Number.isInteger(data.v)||data.v<0||data.v>SAVE_V)))throw Error('Formato de partida incompatible');
  if(window.__arpgLoot2Mode){
   const {verifyProgress}=await import('./game-v2/progression.mjs');
   const profile=verifyProgress(player.loot2);
   if(profile.cls!==(player.cls==='paladin'?'paladín':player.cls)||profile.level>player.level)throw Error('Perfil incompatible');
  }else if(player.loot2!==undefined)throw Error('Usá el modo Loot 2.0 para esa partida');
  const previous=localStorage.getItem(KEY);
  if(previous!==null)localStorage.setItem(KEY+'_before_import',previous);
  localStorage.setItem(KEY,raw);NOSAVE=1;location.reload();
 }catch(e){msg('Importación rechazada. Se conserva la partida actual.')}
};
addEventListener('keydown',e=>{if(!REMAP)return;e.preventDefault();e.stopImmediatePropagation();const k=e.key.length>1?(e.key==='Escape'?null:e.key):e.key.toLowerCase();if(k)OPT.keys[REMAP]=k;REMAP=null;saveOpt();applyKeys();menu('opts')},true);
// ---- Pausa al perder foco ----
document.addEventListener('visibilitychange',()=>{if(document.hidden&&C&&C.on&&!PAUSE&&!C.dead)menu('pause')});
// ---- Joystick táctil (arrastra con el dedo; reemplaza el toque para moverse) ----
cv.addEventListener('pointerdown',e=>{if(e.pointerType!=='touch'||!OPT.joy)return;e.stopImmediatePropagation();const r=cv.getBoundingClientRect();JS={x0:e.clientX,y0:e.clientY,x:e.clientX,y:e.clientY,id:e.pointerId,sx:(e.clientX-r.left)*W/r.width,sy:(e.clientY-r.top)*H/r.height};cv.setPointerCapture(e.pointerId)},true);
cv.addEventListener('pointermove',e=>{if(!JS||e.pointerId!==JS.id)return;e.stopImmediatePropagation();JS.x=e.clientX;JS.y=e.clientY;const dx=JS.x-JS.x0,dy=JS.y-JS.y0;K.d=dx>14;K.a=dx<-14;K.s=dy>14;K.w=dy<-14},true);
const jsEnd=e=>{if(!JS||e.pointerId!==JS.id)return;JS=null;K.d=K.a=K.s=K.w=false};cv.addEventListener('pointerup',jsEnd,true);cv.addEventListener('pointercancel',jsEnd,true);
// ---- Mando (Gamepad API): stick = mover, A/B/X/Y/RB/RT = habilidades 1-6, LB = esquiva, LT = poción, Start = pausa, Back = inventario ----
function gpPoll(){const gs=navigator.getGamepads?[...navigator.getGamepads()]:[],g=gs.find(x=>x);if(!g)return;const ax=g.axes[0]||0,ay=g.axes[1]||0,act=Math.abs(ax)>.35||Math.abs(ay)>.35;
 if(act||GPon){K.d=ax>.35;K.a=ax<-.35;K.s=ay>.35;K.w=ay<-.35;GPon=act}const B=g.buttons.map(b=>b.pressed),pp=i=>B[i]&&!GPprev[i];[0,1,2,3,5,7].forEach((b,i)=>{if(pp(b))cast(i)});if(pp(4))roll();if(pp(6))potion();if(pp(9))menu('pause');if(pp(8))showTab(PT==='inv'?'cmb':'inv');GPprev=B}
// ---- Idioma (traducción parcial de la interfaz) ----
const EN={'Mochila':'Backpack','Personaje':'Character','Inventario':'Inventory','Árbol':'Tree','Misiones':'Quests','Mapa':'Map','Campaña':'Campaign','Contratos':'Contracts','Logros':'Achievements','Gemas':'Gems','Alijo':'Stash','Vender':'Sell','Equipar':'Equip','Comprar':'Buy','Reforjar':'Reforge','Corromper':'Corrupt','Oro':'Gold','Materiales':'Materials','Dificultad':'Difficulty','Opciones':'Options','Cerrar':'Close','Continuar':'Continue','Nueva partida':'New game','Pausa':'Pause','Reanudar':'Resume','Mercader':'Merchant','Herrero':'Blacksmith','Habilidades':'Skills','Estadísticas':'Statistics','Nivel':'Level','Daño':'Damage','Vida':'Life','Armadura':'Armor','Aceptar':'Accept','Reclamar':'Claim','Mejorar':'Upgrade','Sin runa':'No rune','Pasivas':'Passives','Revivir':'Revive','Has muerto':'You died','Borrar partida':'Delete save','Reiniciar':'Reset'};
function trNode(n){if(OPT.lang!=='en'||!n)return;const w=document.createTreeWalker(n,NodeFilter.SHOW_TEXT);let t;while(t=w.nextNode()){const v=t.nodeValue;let o=v;for(const k in EN)if(o.includes(k))o=o.split(k).join(EN[k]);if(o!==v)t.nodeValue=o}}
const mo=new MutationObserver(ms=>{if(OPT.lang==='en')ms.forEach(m=>m.addedNodes.forEach(n=>trNode(n.nodeType===1?n:n.parentNode)))});mo.observe(pn,{childList:true,subtree:true});mo.observe(ov,{childList:true,subtree:true});
s3.addEventListener('load',()=>setTimeout(applyQ,0));
// ---- FPS, errores, joystick y mando en pantalla ----
const d11=draw;draw=function(){d11();if(!C)return;gpPoll();FPSn++;const t=performance.now();if(t-FPS0>500){FPSv=Math.round(FPSn*1000/(t-FPS0));FPSn=0;FPS0=t}
 cx.font='10px sans-serif';if(OPT.fps){cx.fillStyle='#4ade80';cx.fillText(FPSv+' FPS',W-60,H-24)}if(ERR.length){cx.fillStyle='#f87171';cx.fillText('⚠ '+ERR.length+' errores (Opciones)',W-130,H-8)}
 if(JS){const r=cv.getBoundingClientRect(),k=W/r.width,dx=Math.max(-40,Math.min(40,(JS.x-JS.x0)*k)),dy=Math.max(-40,Math.min(40,(JS.y-JS.y0)*k));cx.globalAlpha=.4;cx.fillStyle='#fff';cx.beginPath();cx.arc(JS.sx,JS.sy,40,0,6.283);cx.fill();cx.beginPath();cx.arc(JS.sx+dx,JS.sy+dy,18,0,6.283);cx.fill();cx.globalAlpha=1}};
// ---- Admin: probar enemigos, teletransporte y panel de balance ----
const ah1=adminHTML;adminHTML=function(){const vs=Object.keys(VAR).filter(k=>!['grunt','rusher','arq','brute'].includes(k)),zs=['town'];for(let a=0;a<5;a++)'fchlsrm'.split('').forEach(k=>zs.push(k+a));
 const row=L=>{const d=20*Math.pow(1.08,L-1),h=130*Math.pow(1.055,L-1),dd=+$('dif').value;return`<tr><td>${L}</td><td>${F(d)}</td><td>${F(h)}</td><td>${F(d*hpMult(dd)*BAL.mob[0])}</td><td>${F(h*dmgMult(dd)*BAL.mob[1])}</td></tr>`};
 return ah1().replace("<button data-a='close'>Cerrar</button>",`<label>Probar enemigos</label><select id='sv' style='width:auto'>${vs.map(v=>`<option>${v}</option>`).join('')}<option value='elite'>élite</option><option value='boss'>jefe</option></select> <input id='sc' type='number' value='5' min='1' max='50'> <button class='ib' data-a='spw'>Aparecer</button><button class='ib s' data-a='dummy'>Maniquí</button><button class='ib s' data-a='arena'>Todos los tipos</button><button class='ib s' data-a='killall'>Limpiar</button>
 <label>Teletransporte</label><select id='tp' style='width:auto'>${zs.map(z=>`<option>${z}</option>`).join('')}</select> <button class='ib' data-a='tp'>Ir</button>
 <label>Panel de balance (dificultad actual)</label><table><tr><th>Nv</th><th>DPS esp.</th><th>Vida esp.</th><th>Vida común</th><th>Golpe común</th></tr>${[1,10,20,30,40,50,60,70].map(row).join('')}</table><button data-a='close'>Cerrar</button>`)};
ACT.spw=()=>{const v=$('sv').value,n=+$('sc').value||1;for(let i=0;i<n;i++){const x=C.x+rf(-80,80),y=C.y+rf(-80,80);let e;if(v==='boss'){e=mk(x,y,1);e.name=BOSSES[ri(0,4)]}else if(v==='elite')e=mk(x,y,0,1);else e=mkT(x,y,v);E.push(e)}menu()};
ACT.dummy=()=>{const e=mkT(C.x+60,C.y,'golem');e.hp=e.max=1e15;e.dmg=0;E.push(e);menu()};
ACT.arena=()=>{Object.keys(VAR).filter(k=>!['grunt','rusher','arq','brute'].includes(k)).forEach((v,i)=>E.push(mkT(C.x+100+i*20,C.y-60+i*10,v)));menu()};
ACT.killall=()=>{E.forEach(e=>e.dead=1);E=[];menu()};
ACT.tp=()=>{if(!Q||!Q.zone)return msg('Solo en el mundo, no en una Fisura.');const z=$('tp').value;menu();loadZone(z,ZID)};
applyOpt();
/* ============ v14 (BLOQUE 2): SENSACIÓN DE COMBATE ============ */
let HS=0,PTC=[],DMGI=[],WARN=0,ZM=1,LT2=performance.now(),MT_=0;const ccol='#fbbf24';
SK.guerrero[3].ch=SK.cazador[2].ch=SK.arcanista[4].ch=1;   // habilidades canalizadas: mantén la tecla
// ---- Partículas y sonidos con barrido de frecuencia ----
function burst(x,y,n,c,sp,up){for(let i=0;i<n;i++){const a=Math.random()*6.28,s=(sp||60)*(.4+Math.random());PTC.push({x,y,z:up?4:8,vx:Math.cos(a)*s,vy:Math.sin(a)*s,vz:up?60+Math.random()*60:30+Math.random()*50,t:.5+Math.random()*.4,c})}}
const snd2=(f0,f1,d,t,v)=>{if(S.adm.mute)return;try{AC=AC||new(window.AudioContext||window.webkitAudioContext)();const o=AC.createOscillator(),g=AC.createGain(),n=AC.currentTime;o.type=t;o.frequency.setValueAtTime(f0,n);o.frequency.exponentialRampToValueAtTime(Math.max(20,f1),n+d);g.gain.setValueAtTime(v*OPT.vol,n);g.gain.exponentialRampToValueAtTime(.0001,n+d);o.connect(g);g.connect(AC.destination);o.start();o.stop(n+d)}catch(e){}};
const SFX={aoe:[160,40,.3],dash:[700,200,.15],fan:[1000,300,.12],proj:[800,250,.15],zone:[110,60,.4],buff:[300,700,.3],shield:[500,900,.3],heal:[520,880,.35]};   // un sonido por tipo de habilidad, timbre por clase
// ---- Música y ambiente procedurales por zona (escalas distintas por acto, cuevas con goteo, jefes más rápidos) ----
function musTick(){if(S.adm.mute||!C||!C.on||PAUSE||document.hidden)return;try{AC=AC||new(window.AudioContext||window.webkitAudioContext)();if(AC.state==='suspended')AC.resume()}catch(e){return}
 MT_++;const k=ZID==='town'?'t':ZID[0],a=+ZID[1]||0,mv=(OPT.mv??.5)*OPT.vol,sc={t:[0,2,4,7,9],f:[[0,3,5,7,10],[0,2,3,7,8],[0,3,5,6,10],[0,1,5,7,8],[0,1,4,6,7]][a],c:[0,3,7,10],m:[0,3,7,10],h:[0,2,5,7,9],s:[0,3,6],r:[0,2,3,7],l:[0,1,4,7]}[k]||[0,3,7];
 const note=(n,d,ty,v)=>{const o=AC.createOscillator(),g=AC.createGain(),t=AC.currentTime;o.type=ty;o.frequency.value=110*Math.pow(2,n/12);g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(v*mv,t+.08);g.gain.exponentialRampToValueAtTime(.0001,t+d);o.connect(g);g.connect(AC.destination);o.start(t);o.stop(t+d)};
 const fast=k==='l'||C.hp<C.max*.3;if(MT_%(fast?1:2)===0&&Math.random()<.65)note(sc[ri(0,sc.length-1)]+12*ri(0,2),1.1,k==='t'?'triangle':'sine',.07);
 if(MT_%16===1)note(sc[0]-12,4,'sine',.09);if('cms'.includes(k)&&Math.random()<.1)note(60+ri(0,5),.12,'sine',.06);if(k==='f'&&MT_%24===5)note(ri(30,40),2.5,'triangle',.02);if(k==='t'&&MT_%40===3)note(36,.3,'square',.03)}
setInterval(musTick,250);
// ---- Pausa de impacto, golpes, críticos, muertes ----
const st0=step;step=function(dt){if(HS>0){HS-=dt;return}st0(dt)};
const hu12=hurt;hurt=function(e,m){if(m!==1&&C.cb>0)m*=1+.05*C.cb;const n=FT.length;hu12(e,m);e.hf=.15;if(FT.length>n){if(FT[FT.length-1].c===ccol){HS=Math.max(HS,.05);burst(e.x,e.y,14,ccol,90);snd2(1200,900,.08,'square',.06)}else burst(e.x,e.y,5,'#fff',50)}if(m===1&&PL)PL.atk=.28};
const k6=kill;kill=function(e){k6(e);burst(e.x,e.y,e.boss?40:e.el?24:12,e.col||'#ef4444',e.boss?160:90);if(e.boss||e.el)HS=Math.max(HS,e.boss?.12:.07);snd2(220,80,.18,'sawtooth',.06)};
const shy=shoot;shoot=function(a,m,r,pr2){shy(a,m,r,pr2);if(m===1&&PL)PL.atk=.28};
const rl2=roll;roll=function(){rl2();if(PL)PL.atk=0;if(C)C.chn=null};
const o7=ouch;ouch=function(r){const h=C.hp;o7(r);if(C.hp<h){const n=nearest();if(n){const[p,q]=pr(n.x,n.y);DMGI.push({a:Math.atan2(q-H/2,p-W/2),t:.9})}}};   // flecha roja hacia quien te golpea
// ---- Habilidades: combos, 2 cargas en las habilidades 1 y 2, canalización y sonido propio ----
const c8=cast;cast=function(i){if(!C||!C.on)return c8(i);const k=SK[S.cls][i];if(!k)return c8(i);C.cg=C.cg||{};C.cr=C.cr||{};const hc2=i<2,cd0=C.cd[i];if(hc2&&C.cg[i]===undefined)C.cg[i]=2;if(hc2&&C.cd[i]>0&&C.cg[i]>0&&S.level>=UNLK[i])C.cd[i]=0;
 const w=C.cd[i]>0||S.level<UNLK[i];c8(i);if(w||!(C.cd[i]>0)){if(!w)return;if(hc2)C.cd[i]=cd0;return}
 if(hc2){C.cg[i]--;if(!(C.cr[i]>0))C.cr[i]=k.cd;if(C.cg[i]>0)C.cd[i]=Math.min(C.cd[i],.35)}
 burst(C.x,C.y,16,CL[S.cls].c,110,1);const sf=SFX[k.t]||SFX.aoe;snd2(sf[0],sf[1],sf[2],S.cls==='guerrero'?'sawtooth':S.cls==='cazador'?'square':'triangle',.07);if(PL)PL.atk=.4;if(k.ch&&K[String(i+1)])C.chn=i};
const z5=zoneTick;zoneTick=function(dt){z5(dt);if(C.cg)for(const i of [0,1])if(C.cg[i]<2&&C.cr[i]>0){C.cr[i]-=dt;if(C.cr[i]<=0){C.cg[i]++;C.cr[i]=C.cg[i]<2?SK[S.cls][i].cd:0}}
 if(C.chn!=null){const i=C.chn,k=SK[S.cls][i];if(!K[String(i+1)]||C.dead){C.chn=null;C.cd[i]=k.cd}else{C.ct=(C.ct||0)-dt;if(C.ct<=0){C.ct=.3;const c=COST[S.cls][i]/3;if(C.res<c)C.chn=null;else{C.res-=c;C.free=1;C.cd[i]=0;cast(i)}}}}};
// ---- Selección y prioridad de objetivo ----
function nearest(){if(!C||C.mnt)return null;if(C.lock&&!C.lock.dead&&Math.hypot(C.lock.x-C.x,C.lock.y-C.y)<500)return C.lock;let b=null,bd=1e9;const m=OPT.tp|0;for(const e of E)if(!e.dead){const d=Math.hypot(e.x-C.x,e.y-C.y);let s=d;if(d<300){if(m===1)s=e.hp/e.max*300+d*.1;else if(m===2)s=d-(e.boss?900:e.el?500:0)}if(s<bd){bd=s;b=e}}return b}
cv.addEventListener('pointerdown',e=>{if(!C||(e.pointerType==='touch'&&OPT.joy))return;const r=cv.getBoundingClientRect(),u=(e.clientX-r.left)*W/r.width-W/2,v=(e.clientY-r.top)*H/r.height-H/2,p=u/IA,q=v/IB,wx=C.x+(p+q)/2,wy=C.y+(q-p)/2;let b=null,bd=34;for(const en of E)if(!en.dead){const d=Math.hypot(en.x-wx,en.y-wy);if(d<bd){bd=d;b=en}}C.lock=b},true);
const oh0=optsHTML;optsHTML=function(){const s=(id,vals,cur)=>`<select data-o='${id}' style='width:auto'>${vals.map(([v,t])=>`<option value='${v}' ${String(cur)===String(v)?'selected':''}>${t}</option>`).join('')}</select>`;return oh0().replace('<label>Teclas',`<label>Volumen de música ${s('mv',[[0,'Apagada'],[.3,'Baja'],[.5,'Media'],[.8,'Alta']],OPT.mv??.5)}</label><label>Prioridad de objetivo ${s('tp',[[0,'Más cercano'],[1,'Menos vida'],[2,'Élites y jefes primero']],OPT.tp||0)}</label><label>Teclas`)};
// ---- Zoom (rueda, + y -) ----
function setZoom(z){ZM=Math.max(.7,Math.min(1.8,z));IA=.8*ZM;IB=.4*ZM;if(CAM){CAM.zoom=ZM;CAM.updateProjectionMatrix()}}
cv.addEventListener('wheel',e=>{e.preventDefault();setZoom(ZM*(e.deltaY<0?1.1:.9))},{passive:false});addEventListener('keydown',e=>{if(ov.style.display==='block'||e.target.tagName==='INPUT')return;if(e.key==='+'||e.key==='=')setZoom(ZM*1.1);if(e.key==='-')setZoom(ZM*.9)});
// ---- Animaciones 3D: caminar, ataque según arma, golpe recibido ----
function animate3(){if(!PL||!PL.g)return;const t=performance.now()/1000,dt=Math.min(.05,t-(PL.lt||t));PL.lt=t;const g=PL.g,mv=Math.hypot(C.x-(PL.ax||C.x),C.y-(PL.ay||C.y))>.3;PL.ax=C.x;PL.ay=C.y;
 g.rotation.z=mv?Math.sin(t*12)*.07:0;g.scale.y=1+(mv?Math.sin(t*24)*.03:Math.sin(t*2)*.012);
 if(PL.atk>0){PL.atk-=dt;const k=Math.sin(Math.max(0,PL.atk)/.4*Math.PI),w=(S.eq.arma&&S.eq.arma.wt)||'mandoble',f=C.fa||0;
  if(w==='mandoble'||w==='guadana'){g.rotation.y+=k*(w==='guadana'?1.3:.9);g.position.x+=Math.cos(f)*k*5;g.position.z+=Math.sin(f)*k*5}   // tajo
  else if(w==='daga'){g.position.x+=Math.cos(f)*k*10;g.position.z+=Math.sin(f)*k*10}   // estocada
  else if(w==='arco'){g.position.x-=Math.cos(f)*k*4;g.position.z-=Math.sin(f)*k*4}   // retroceso
  else g.position.y+=k*6}   // bastón: salto
 for(const[e,m]of EMp){if(e.hf>0){e.hf-=dt;m.scale.setScalar(1+e.hf*1.5)}else m.scale.setScalar(1);m.rotation.z=Math.sin(t*10+e.x)*.06}}
// ---- Capa 2D: partículas, números de daño por tipo, zonas, avisos, combo, objetivo fijado ----
const d12=draw;draw=function(){const ft=FT;FT=[];d12();FT=ft;if(!C)return;const now=performance.now(),dt=Math.min(.05,(now-LT2)/1000);LT2=now;if(C.cbt>0){C.cbt-=dt;if(C.cbt<=0)C.cb=0}
 for(const p of PTC){p.t-=dt;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;p.vz-=220*dt;const[a,b]=pr(p.x,p.y);cx.globalAlpha=Math.max(0,p.t*2);cx.fillStyle=p.c;cx.fillRect(a-2,b-p.z-2,4,4)}cx.globalAlpha=1;PTC=PTC.filter(p=>p.t>0&&p.z>-5);if(PTC.length>400)PTC.splice(0,PTC.length-400);
 for(const z of ZN){if(!z.t0)z.t0=z.t;const[a,b]=pr(z.x,z.y);cx.strokeStyle='#fb923c';cx.lineWidth=2;cx.globalAlpha=.6+.3*Math.sin(now/150);cx.beginPath();cx.ellipse(a,b,z.r*IA*1.414,z.r*IB*1.414,0,0,6.283);cx.stroke();cx.beginPath();cx.arc(a,b-6,6,-Math.PI/2,-Math.PI/2+6.283*Math.max(0,z.t)/z.t0);cx.stroke();cx.globalAlpha=1}
 if(C.lock&&!C.lock.dead){const[a,b]=pr(C.lock.x,C.lock.y);cx.strokeStyle='#fde047';cx.lineWidth=2;cx.beginPath();cx.ellipse(a,b,C.lock.r*1.6+4,C.lock.r*.8+2,0,0,6.283);cx.stroke()}
 for(const g of TG)if(!g.fx){const[a,b]=pr(g.x,g.y);cx.fillStyle='#fff';cx.font='bold 12px sans-serif';cx.fillText(g.t.toFixed(1),a-8,b);if(!g.w){g.w=1;if(g.dmg>0){WARN=1.2;snd2(300,180,.3,'sawtooth',.08)}}}
 if(WARN>0){WARN-=dt;cx.fillStyle='#ef4444';cx.font='bold 16px sans-serif';cx.fillText('⚠ ¡CUIDADO!',W/2-52,70)}
 for(const d of DMGI){d.t-=dt;cx.save();cx.translate(W/2,H/2);cx.rotate(d.a);cx.globalAlpha=Math.max(0,d.t);cx.fillStyle='#ef4444';cx.beginPath();cx.moveTo(78,0);cx.lineTo(64,-8);cx.lineTo(64,8);cx.fill();cx.restore()}DMGI=DMGI.filter(d=>d.t>0);
 for(const f of ft){const[a,b]=pr(f.x,f.y),big=f.c===ccol,pop=f.t>.65?1+(f.t-.65)*3:1;cx.font=(big?'bold ':'')+(big?18:f.c==='#f87171'?14:12)*pop+'px sans-serif';cx.fillStyle=f.c;cx.fillText(f.s,a-8,b-30-(.8-f.t)*30)}
 cx.font='bold 14px sans-serif';if(C.cb>1){cx.fillStyle='#fde047';cx.fillText('COMBO x'+C.cb,W/2-30,50)}cx.font='10px sans-serif';cx.fillStyle='#fff';if(C.cg)cx.fillText('⚡ cargas '+(C.cg[0]??2)+'/2 · '+(C.cg[1]??2)+'/2',74,H-94)};
/* ============ v15 (BLOQUE 3): OBJETOS Y BOTÍN ============ */
S.stn=S.stn||{off:0,def:0,uti:0,hab:0};S.qf=S.qf||0;S.sko=S.sko||[0];S.skin=S.skin||0;let CR=-1;
Object.assign(CFG.slots,{off:['Mano secundaria',0],rel:['Reliquia',0],tal:['Talismán',0]});   // 3 ranuras nuevas
CFG.weapons.martillo={n:'Martillo Colosal',d:[28,42],aps:.7,c:'guerrero',h2:1};CFG.classes.guerrero.w.push('martillo');   // arma a dos manos
// ---- Afijos: rangos [mín–máx] y nivel T1-T5 por calidad de tirada ----
function afInfo(it,a){if(a.gem||a.q===undefined)return'';const d=CFG.afx.find(x=>x.id===a.id);if(!d)return'';const R=CFG.rar[it.r],k=d.t==='f'?scale(it.il)*R.m:pcs(it.il)*R.m,f=d.t==='f'?F:x=>(+x.toFixed(1))+'%',t=a.q>=.9?1:a.q>=.75?2:a.q>=.55?3:a.q>=.35?4:5;return` [${f(d.r[0]*k)}–${f(d.r[1]*k)}] T${t}`}
const cd2=card;card=function(it,btn){const sv=it.af.map(a=>a.l);try{it.af.forEach(a=>{a.l+=afInfo(it,a)})}catch(e){}const h=cd2(it,(it.hid?`<div class='m'>❓ Afijo oculto (revélalo en el Taller)</div>`:'')+(btn||''));it.af.forEach((a,i)=>a.l=sv[i]);return h};
function rollAfFrom(it,pl,ex){const a=pl[ri(0,pl.length-1)],R=CFG.rar[it.r],q=ex?1:qband([.4,1]),v=a.r[0]+(a.r[1]-a.r[0])*q;return{id:a.id,l:a.l,v:a.t==='f'?Math.round(v*scale(it.il)*R.m):+(v*pcs(it.il)*R.m).toFixed(1),t:a.t,q}}
const rollAf=it=>rollAfFrom(it,CFG.afx.filter(x=>x.pri&&x.id!=='skill'&&!it.af.some(a=>a.id===x.id)));
// ---- Mano secundaria (escudo con bloqueo, carcaj, orbe, daga secundaria con doble empuñadura), malditos y afijos ocultos ----
const OFT=[['escudo','Escudo',[['block',8,14,'Bloqueo'],['armorpct',6,12,'% Armadura']]],['carcaj','Carcaj',[['crit',2,5,'Prob. Crítico'],['aspd',5,10,'Vel. de Ataque']]],['orbe','Orbe',[['cdr',4,8,'Reducc. Enfriamiento'],['dmg',6,12,'Daño']]],['daga2','Daga secundaria',[['dual',35,35,'Golpe extra (doble empuñadura)'],['aspd',4,8,'Vel. de Ataque']]]];
const CUR=[['hp',-15,'Maldición: -15% vida'],['ms',-10,'Maldición: -10% velocidad'],['dr',-8,'Maldición: recibes +8% daño'],['gf',-30,'Maldición: -30% oro']];
function makeCurse(it){const c=CUR[ri(0,3)];it.af.filter(a=>a.t==='p'&&a.q!==undefined).slice(0,2).forEach(a=>a.v=+(a.v*1.8).toFixed(1));it.af.push({id:c[0],l:c[2],v:c[1],t:'p'});it.cur=1;it.name+=' ☾'}
const g3=gen;gen=function(il,r,d){let it=g3(il,r,d),n=0;while((it.slot==='rel'||it.slot==='tal')&&n++<20)it=g3(il,r,d);
 if(it.slot==='off'&&!it.ot){const o=OFT[ri(0,3)],R=CFG.rar[it.r];it.ot=o[0];it.name=o[1]+' '+it.name.split(' ').slice(2).join(' ');for(const[id,lo,hi,l]of o[2]){const q=R.perfect?1:rf(.4,1);it.af.unshift({id,l,v:id==='dual'?35:+((lo+(hi-lo)*q)*pcs(il)*R.m).toFixed(1),t:'p',q})}}
 if(r>=3&&!it.hid&&Math.random()<.35)it.hid=rollAf(it);if(r>=2&&!it.cur&&Math.random()<.04)makeCurse(it);return it};
const eq2=equip;equip=function(i){const it=S.inv[i];if(it){const W2=S.eq.arma&&CFG.weapons[S.eq.arma.wt];if(it.slot==='off'){const ok=({guerrero:['escudo','daga2'],cazador:['carcaj','daga2'],arcanista:['orbe'],paladin:['escudo'],asesino:['daga2'],nigromante:['orbe'],monje:[]})[S.cls]||[];if(!ok.includes(it.ot))return msg('Tu clase no puede usar '+it.ot+'.');if(W2&&W2.h2)return msg('El arma a dos manos ocupa ambas manos.')}
 if(it.slot==='arma'&&CFG.weapons[it.wt].h2&&S.eq.off){S.inv.push(S.eq.off);delete S.eq.off}}eq2(i)};
const o8=ouch;ouch=function(r){if(C&&C.s.P.block&&!(C.inv>0)&&Math.random()*100<Math.min(60,C.s.P.block)){txt(C.x,C.y-14,'Bloqueo','#93c5fd');return}o8(r)};
const hu13=hurt;hurt=function(e,m){hu13(e,m);if(m===1&&C.s.P.dual&&!e.dead)hu13(e,.35)};   // doble empuñadura: golpe extra al 35%
// ---- Reliquias y talismanes (poderes propios), más únicos ----
const RT={rel:[['Reliquia del Rey Caído',{t:'kill',e:'summon',el:'void',w:'eco'}],['Corazón de Magma Eterno',{t:'hurt',e:'explosion',el:'fire',w:'amp'}],['Cráneo del Vacío',{t:'elite',e:'blackhole',el:'void',w:'normal'}],['Lágrima del Dragón',{t:'low',e:'heal',el:'blood',w:'normal'}],['Estandarte Carmesí',{t:'cast',e:'haste',el:'blood',w:'rapid'}],['Cetro del Viento',{t:'move',e:'barrage',el:'shock',w:'focus'}]],
 tal:[['Talismán de la Víbora',{t:'hit',e:'curse',el:'poison',w:'normal'}],['Talismán del Roble Antiguo',{t:'hurt',e:'shield',el:'ice',w:'normal'}],['Talismán de la Luna Fría',{t:'roll',e:'zone',el:'ice',w:'eco'}],['Talismán del Trueno',{t:'cast',e:'chain',el:'shock',w:'brave'}],['Talismán de las Sombras',{t:'roll',e:'blink',el:'void',w:'normal'}],['Talismán del Sol Naciente',{t:'kill',e:'siphon',el:'fire',w:'cursed'}]]};
function mkRT(kind,il){const it=gen(il,4,0),d=RT[kind][ri(0,5)];it.slot=kind;delete it.d;delete it.wt;delete it.armor;delete it.cl;it.name=d[0];it.ab=Object.assign({n:d[0],d:TRN.find(x=>x[0]===d[1].t)[1]+': '+EFN[d[1].e][1]+'. '+ELN[d[1].el]+(TWN[d[1].w]?' · '+TWN[d[1].w]:'')},d[1]);return it}
UNQ.push(['Amuleto del Cazador de Almas','amuleto',0,['ls',4],'Al matar un élite invocas un espíritu.',{t:'elite',e:'summon',el:'void',w:'normal'}],['Amuleto de la Tormenta Eterna','amuleto',0,['areadmg',40],'Cada 4 golpes encadenas rayos.',{t:'hit',e:'chain',el:'shock',w:'amp'}],
 ['Anillo del Eclipse','anillo',0,['kd',40],'Al lanzar una habilidad maldices a los enemigos.',{t:'cast',e:'curse',el:'void',w:'normal'}],['Anillo de la Aurora','anillo',0,['regen',30],'Con poca vida: curación y escudo.',{t:'low',e:'shield',el:'blood',w:'normal'}],
 ['Yelmo del Centinela','casco',0,['block',15],'Al recibir daño: onda de choque.',{t:'hurt',e:'knock',el:'ice',w:'normal'}],['Peto del Titán Dormido','pecho',0,['dr',12],'Al recibir daño: explosión de fuego.',{t:'hurt',e:'explosion',el:'fire',w:'brave'}],
 ['Guanteletes del Tejedor','guantes',0,['cdr',12],'Al lanzar: 7 proyectiles venenosos.',{t:'cast',e:'barrage',el:'poison',w:'eco'}],['Grebas del Viajero Eterno','botas',0,['ms',35],'Al recorrer distancia cae un meteoro.',{t:'move',e:'meteor',el:'fire',w:'rapid'}]);
const mu1=mkUnq;mkUnq=function(il){const it=mu1(il),d=UNQ.find(x=>x[0]===it.name);if(d&&d[5])it.ab=Object.assign({n:d[0],d:d[4]},d[5]);return it};
const lx5=lootX;lootX=function(s,il,p,t,g){const n=GD.length;lx5(s,il,p,t,g);if(OPT.lf>0)for(let i=GD.length-1;i>=n;i--){const it=GD[i].it;if(it.r<OPT.lf){S.gold+=worth(it);S.mats+=it.r+1;GD.splice(i,1)}}};   // filtro de botín: lo descartado se vende y desguaza solo
const lx6=lootX;lootX=function(s,il,p,t,g){if(Le()>=25&&Math.random()<(s==='jefe'||s==='gr'?.05:.003)){const it=mkRT(Math.random()<.5?'rel':'tal',il);S.st.i++;dropG([it]);LOG.unshift(`<span style='color:#dc143c'>✶ ${it.name}</span>`);$('clog').innerHTML='Botín: '+LOG.slice(0,6).join(' · ');snd(850,.3,'triangle',.07);return}lx6(s,il,p,t,g)};
const k7=kill;kill=function(e){k7(e);if(e.el||e.boss){if(Math.random()<(e.boss?.5:.04)){const t=['off','def','uti','hab'][ri(0,3)];S.stn[t]++;txt(C.x,C.y-44,'Piedra de afijo','#a78bfa')}if(Math.random()<(e.boss?1:.2)){S.qf++;txt(C.x,C.y-54,'Sello','#fde047')}}};
// ---- Taller (junto al Herrero): reforjar con bloqueo, cambiar afijo, revelar, corromper, piedras ----
function openCraft(i){CR=i;menu('craft')}function openCmp(i){CR=i;menu('cmp')}
function craftHTML(){const it=S.inv[CR];if(!it)return`<h2>Taller</h2><button data-a='close'>Cerrar</button>`;const nh=NEAR&&NEAR.id==='herrero',R=it.r+1,afs=it.af.map((a,j)=>a.gem||a.t===undefined?'':`<option value='${j}'>${a.l}</option>`).join('');
 return`<h2>🔨 Taller</h2>${nh?'':`<div class='m'>Acércate al Herrero del Refugio para trabajar este ítem.</div>`}${card(it,'')}<label>Afijo a bloquear (reforjar) o cambiar</label><select id='lk' style='width:auto'><option value='-1'>(ninguno)</option>${afs}</select>
 <div><button class='ib' data-a='crf:ref'>Reforjar (${5*R} mat., +5 si bloqueas)</button><button class='ib s' data-a='crf:chg'>Cambiar afijo (${8*R})</button><button class='ib s' data-a='crf:rev'>Revelar oculto (15)</button><button class='ib s' data-a='crf:cor'>Corromper (${10*R})</button></div>
 <label>Piedras de afijo — ofensiva ${S.stn.off} · defensiva ${S.stn.def} · utilidad ${S.stn.uti} · habilidad ${S.stn.hab}</label><div>${[['off','Ofensiva'],['def','Defensiva'],['uti','Utilidad'],['hab','Habilidad']].map(([k,n])=>`<button class='ib s sm' data-a='crf:st${k}'>${n}</button>`).join('')}</div><button data-a='close'>Cerrar</button>`}
ACT.crf=p=>{const it=S.inv[CR];if(!it)return;const li=+$('lk').value,R=it.r+1,need=c=>{if(!NEAR||NEAR.id!=='herrero'){msg('Solo junto al Herrero del Refugio.');return 0}if(S.mats<c){msg('Necesitas '+c+' materiales.');return 0}S.mats-=c;return 1};
 if(p==='ref'){if(!need(5*R+(li>=0?5:0)))return;let n;for(let t=0;t<120;t++){n=gen(it.il,it.r,0);if(n.slot===it.slot&&(!it.wt||n.wt===it.wt)&&(!it.ot||n.ot===it.ot))break}const L=li>=0?it.af[li]:null;if(L){n.af=n.af.filter(a=>a.id!==L.id);n.af.unshift(L)}it.af.filter(a=>a.gem).forEach(a=>n.af.push(a));n.sk=it.sk;n.ns=Math.max(n.ns||0,(it.sk||[]).length);S.inv[CR]=n}
 else if(p==='chg'){if(li<0||!it.af[li]||it.af[li].gem)return msg('Elige un afijo.');if(!need(8*R))return;const pr0=!!(CFG.afx.find(y=>y.id===it.af[li].id)||{}).pri,pl=CFG.afx.filter(x=>!!x.pri===pr0&&x.id!=='skill'&&!it.af.some(z=>z.id===x.id));if(pl.length)it.af[li]=rollAfFrom(it,pl)}
 else if(p==='rev'){if(!it.hid)return msg('No tiene afijo oculto.');if(!need(15))return;it.af.push(it.hid);delete it.hid}
 else if(p==='cor')return corrupt(CR);
 else if(p.startsWith('st')){const k=p.slice(2);if(!S.stn[k])return msg('No tienes esa piedra.');if(it.af.length>=9)return msg('Demasiados afijos.');S.stn[k]--;if(k==='hab')skAff(it,CFG.rar[it.r],it.il,it.cl||Object.keys(CFG.classes)[ri(0,2)],5);else it.af.push(rollAfFrom(it,CFG.afx.filter(x=>({off:['dmg','crit','critdmg','aspd','kd','areadmg'],def:['hp','armorpct','respct','dr','armor','res'],uti:['ms','gf','regen','lph','cdr','exp','ls']})[k].includes(x.id))))}
 render();menu('craft')};
// ---- Comparador a pantalla completa ----
function cmpHTML(){const it=S.inv[CR];if(!it)return`<button data-a='close'>Cerrar</button>`;const o=S.eq[it.slot],a=calc();let b=a;if(it.slot!=='arma'||CFG.classes[S.cls].w.includes(it.wt)){const old=S.eq[it.slot];S.eq[it.slot]=it;b=calc();if(old)S.eq[it.slot]=old;else delete S.eq[it.slot]}
 const dl=(n,x,y,f)=>`<div class='row'><span>${n}</span><b style='color:${y>=x?'#4ade80':'#f87171'}'>${f(x)} → ${f(y)}</b></div>`;
 return`<h2>⇄ Comparar</h2>${dl('DPS',a.dps,b.dps,F)}${dl('Vida',a.hp,b.hp,F)}${dl('Armadura',a.armor,b.armor,F)}${dl('Resistencias',a.res,b.res,F)}${dl('Crítico %',a.cc,b.cc,x=>x.toFixed(1))}<div style='display:grid;grid-template-columns:1fr 1fr;gap:6px'><div><b>Nuevo</b>${card(it,'')}</div><div><b>Equipado</b>${o?card(o,''):`<div class='m'>—</div>`}</div></div><button data-a='cmpeq'>Equipar</button><button class='s' data-a='close'>Cerrar</button>`}
ACT.cmpeq=()=>{menu();equip(CR);render()};
const m4=menu;menu=function(k){if(k==='craft'||k==='cmp'){PAUSE=C&&C.on?1:0;ov.style.display='block';ov.innerHTML="<div class='bx'>"+(k==='craft'?craftHTML():cmpHTML())+'</div>';return}m4(k)};
// ---- Apariencias del personaje y canje de sellos ----
const SKN=[['Clásico',0],['Carmesí',.5],['Medianoche',-.3],['Esmeralda',.3],['Dorado',.12]];
const mp0=mkPl;mkPl=function(c){const g=mp0(c),h=SKN[S.skin|0][1];if(h)g.traverse(o=>{if(o.isMesh&&o.material.color&&!o.material.transparent){o.material=o.material.clone();o.material.color.offsetHSL(h,0,0)}});return g};
const sh3=shopP;shopP=function(){sh3();$('shopl').insertAdjacentHTML('beforeend',`<div class='m' style='margin-top:8px'>Apariencias (3000 oro) · Sellos: ${S.qf}</div>`+SKN.map((s,i)=>`<button class='s sm' onclick="skin(${i})">${S.sko.includes(i)?(S.skin===i?'✓ ':''):'🔒 '}${s[0]}</button>`).join('')+`<button class='s sm' onclick='seals()'>Canjear 5 sellos → Legendario</button>`)};
function skin(i){if(!S.sko.includes(i)){if(S.gold<3000)return msg('Oro insuficiente.');S.gold-=3000;S.sko.push(i)}S.skin=i;if(PL)PL.cls=null;render();shopP()}
function seals(){if(S.qf<5)return msg('Necesitas 5 sellos.');S.qf-=5;S.inv.push(gen(Math.max(1,+$('ilvl').value||Le()),3,0));msg('Legendario canjeado: '+S.inv[S.inv.length-1].name);render();shopP()}
// ---- Opciones de botín ----
const oh1=optsHTML;optsHTML=function(){const s=(id,vals,cur)=>`<select data-o='${id}' style='width:auto'>${vals.map(([v,t])=>`<option value='${v}' ${String(cur)===String(v)?'selected':''}>${t}</option>`).join('')}</select>`;return oh1().replace('<label>Teclas',`<label>Filtro de botín (lo menor se vende solo) ${s('lf',[[0,'Todo'],[1,'Poco común o mejor'],[2,'Épico o mejor'],[3,'Legendario o mejor']],OPT.lf||0)}</label><label><input type='checkbox' data-o='ln' ${OPT.ln?'checked':''}> Mostrar nombre de todo el botín</label><label>Teclas`)};
/* ============ v16: SKINS CORREGIDAS, MASCOTAS NUEVAS Y BLOQUE 4 (4 CLASES, ASCENDENCIAS, PERFILES, MAESTRÍAS) ============ */
// ---- Skins: ahora el tono es ABSOLUTO (verde es verde), conservando brillo; no se tocan piel, metal ni brillos ----
SKN.length=0;SKN.push(['⚪ Clásico',null],['🔴 Carmesí',0],['🔵 Medianoche',.62],['🟢 Esmeralda',.38],['🟡 Dorado',.12]);
mkPl=function(c){const g=mp0(c),h=SKN[S.skin|0][1];if(h!==null&&h!==undefined)g.traverse(o=>{if(!o.isMesh||!o.material.color||o.material.transparent||o.material.emissive.getHex()>0||o.material.color.getHex()===0xfcd9b6)return;const hs={};o.material.color.getHSL(hs);if(hs.s<.25)return;o.material=o.material.clone();o.material.color.setHSL(h,Math.max(hs.s,.55),hs.l)});return g};
// ---- Mascotas: 3 modelos propios (lobo cachorro, búo, gólem de bolsillo) y espíritu para invocaciones ----
function petModel(a){const k=a.kind||'spirit';
 if(k==='lobo')return GR(P('b','#9ca3af',0,6,0,10,5,5),P('b','#d1d5db',6,8,0,5,4,4),P('b','#6b7280',9,7,0,3,2,3),P('k','#9ca3af',5,12,1.5,1,3,1),P('k','#9ca3af',5,12,-1.5,1,3,1),P('k','#9ca3af',-7,8,0,1,6,1),...[[3,2],[3,-2],[-3,2],[-3,-2]].map(([x,z])=>P('b','#6b7280',x,2,z,1.6,4,1.6)),EY(8,9,1.5,'#fde047'));
 if(k==='buho')return GR(P('s','#a16207',0,13,0,4,6,4),P('s','#ca8a04',2,19,0,3.5),P('k','#a16207',2,23,1.8,1,3,1),P('k','#a16207',2,23,-1.8,1,3,1),P('k','#f97316',6,19,0,1,3,1),P('b','#854d0e',0,13,6,3,.6,7),P('b','#854d0e',0,13,-6,3,.6,7),EY(5,20,1.4,'#fde047'),EY(5,20,-1.4,'#fde047'));
 if(k==='golem')return GR(P('b','#78716c',0,7,0,7,7,6),P('b','#a8a29e',1,15,0,4,4,4),P('b','#57534e',0,7,5,2,6,2),P('b','#57534e',0,7,-5,2,6,2),P('b','#22d3ee',3.6,8,0,.4,3,3,{emissive:'#22d3ee'}),EY(3,16,1.2,'#22d3ee'),EY(3,16,-1.2,'#22d3ee'));
 return GR(P('s','#c4b5fd',0,10,0,4,5,4,{transparent:true,opacity:.7,emissive:'#7c3aed'}),P('k','#c4b5fd',0,3,0,3,8,3,{transparent:true,opacity:.5}),EY(3,11,1.2,'#ffffff'))}
const sa0=setAl;setAl=function(){sa0();AL.forEach(a=>{if(a.pet&&!a.kind)a.kind=S.pet})};
// ---- 61-64: Paladín, Asesino, Nigromante y Monje ----
Object.assign(CFG.classes,{paladin:{n:'Paladín',main:'str',w:['maza'],skill:'Daño Sagrado'},asesino:{n:'Asesino',main:'dex',w:['daga','garras'],skill:'Daño Letal'},nigromante:{n:'Nigromante',main:'int',w:['baculo','guadana'],skill:'Daño Oscuro'},monje:{n:'Monje',main:'dex',w:['nudillos'],skill:'Daño de Ki'}});
Object.assign(CFG.weapons,{maza:{n:'Maza Sagrada',d:[12,20],aps:1,c:'paladin'},garras:{n:'Garras del Asesino',d:[8,13],aps:1.6,c:'asesino'},nudillos:{n:'Guantes de Monje',d:[7,12],aps:1.7,c:'monje'}});
Object.assign(CL,{paladin:{c:'#fbbf24',rg:50,pr:0},asesino:{c:'#7c3aed',rg:45,pr:0},nigromante:{c:'#22c55e',rg:180,pr:1},monje:{c:'#f97316',rg:50,pr:0}});
Object.assign(RES,{paladin:['Fe','#fbbf24'],asesino:['Combo','#a855f7'],nigromante:['Esencia','#22c55e'],monje:['Ki','#38bdf8']});
Object.assign(COST,{paladin:[15,25,25,30,35,60],asesino:[15,20,20,25,30,60],nigromante:[15,25,25,30,35,60],monje:[10,20,20,25,30,60]});
// fx = efecto extra de la biblioteca de habilidades de ítem (invocar, maldecir, empujar...)
SK.paladin=[{n:'Martillo Sagrado',cd:3,t:'proj',m:3,r:40},{n:'Escudo Reflectante',cd:8,t:'shield',dur:4},{n:'Consagración',cd:9,t:'zone',m:.8,r:90,dur:5,follow:1},{n:'Bendición',cd:14,t:'buff',dur:8,fx:'heal'},{n:'Juicio',cd:7,t:'aoe',m:4,r:70,at:1,slow:1},{n:'Ira Divina',cd:20,t:'aoe',m:7,r:150,fx:'knock'}];
SK.asesino=[{n:'Puñalada',cd:2,t:'dash',m:2.5,r:40,dist:60},{n:'Paso Sombrío',cd:6,t:'dash',m:1.5,r:50,dist:140,inv:.8},{n:'Lluvia de Dagas',cd:5,t:'fan',m:1,k:9},{n:'Veneno',cd:8,t:'zone',m:.6,r:60,dur:5,at:1,fx:'curse'},{n:'Humo',cd:14,t:'shield',dur:3,fx:'ward'},{n:'Ejecución',cd:18,t:'aoe',m:9,r:50,at:1}];
SK.nigromante=[{n:'Lanza de Hueso',cd:2.5,t:'proj',m:3.2,pierce:1},{n:'Explosión de Cadáver',cd:6,t:'aoe',m:4,r:90,at:1},{n:'Levantar Esqueletos',cd:12,t:'buff',dur:.1,fx:'summon'},{n:'Maldición',cd:10,t:'zone',m:.5,r:90,dur:6,at:1,fx:'curse'},{n:'Pacto de Sangre',cd:14,t:'heal',pct:.1,fx:'siphon'},{n:'Ejército de los Muertos',cd:25,t:'buff',dur:.1,fx:['summon','summon','summon']}];
SK.monje=[{n:'Ráfaga de Puños',cd:2,t:'fan',m:.9,k:5},{n:'Patada Giratoria',cd:6,t:'aoe',m:2.5,r:70,fx:'knock'},{n:'Palma de Onda',cd:4,t:'proj',m:3.5,pierce:1},{n:'Meditación',cd:16,t:'heal',pct:.3,fx:'ward'},{n:'Salto Dragón',cd:9,t:'dash',m:3,r:80,dist:160,inv:.5},{n:'Mil Manos',cd:20,t:'zone',m:1.1,r:80,dur:3,follow:1,fx:'haste'}];
PM.paladin=()=>GR(P('b','#2563eb',0,12,0,9,13,7),P('s','#fbbf24',0,19,7,4),P('s','#fbbf24',0,19,-7,4),P('s','#fcd9b6',0,24,0,4.5),P('s','#e5e7eb',0,26,0,5,3.5,5),P('c','#78350f',9,14,8,1.2,16,1.2),P('b','#9ca3af',9,23,8,5,4,4),P('b','#fbbf24',3,13,-9,2,11,9));
PM.asesino=()=>GR(P('k','#1f2937',0,10,0,5.5,20,5.5),P('k','#111827',0,23,0,5,8,5),P('s','#fcd9b6',0,21,0,3.8),P('b','#e5e7eb',8,12,7,1,12,1.4),P('b','#e5e7eb',8,12,-7,1,12,1.4),P('b','#7c3aed',-4,12,0,1,16,9,{emissive:'#4c1d95'}));
PM.nigromante=()=>GR(P('k','#3b0764',0,12,0,8,24,8),P('s','#e7e5e4',0,26,0,4),P('k','#1e1b4b',0,32,0,5.5,9,5.5),P('c','#44403c',7,15,8,1,30,1),P('s','#22c55e',7,31,8,3.5,3.5,3.5,{emissive:'#16a34a'}),P('s','#e7e5e4',7,36,8,2));
PM.monje=()=>GR(P('k','#ea580c',0,10,0,6.5,20,6.5),P('s','#fcd9b6',0,23,0,4.2),P('s','#fcd9b6',8,14,7,2.4),P('s','#fcd9b6',8,14,-7,2.4),P('b','#fde047',0,17,0,7,2,7));
$('cls').insertAdjacentHTML('beforeend',['paladin','asesino','nigromante','monje'].map(k=>`<option value='${k}'>${CFG.classes[k].n} (${CFG.classes[k].main.toUpperCase()})</option>`).join(''));
const c9=cast;cast=function(i){const k=C&&C.on&&SK[S.cls][i],w=!k||C.cd[i]>0||S.level<UNLK[i];c9(i);if(w||!(C.cd[i]>0)||!k.fx)return;for(const f of [].concat(k.fx))try{EF[f](1+.6*Math.log2(1+Le()/30),nearest()||{x:C.x,y:C.y})}catch(x){er('efecto '+f+': '+x.message)}};
const RGN={paladin:4,asesino:12,nigromante:3,monje:9},GEN={paladin:6,asesino:10,nigromante:4,monje:6};   // recurso propio por clase
const z6=zoneTick;zoneTick=function(dt){z6(dt);if(RGN[S.cls]!==undefined)C.res=Math.max(0,Math.min(100,C.res+(RGN[S.cls]-8)*dt))};
const hu14=hurt;hurt=function(e,m){hu14(e,m);if(m===1){if(GEN[S.cls])C.res=Math.min(100,C.res+GEN[S.cls]);if(S.eq.arma){const w=S.eq.arma.wt;S.wm[w]=(S.wm[w]||0)+1}}};
// ---- 65 ascendencias (Nv 50), 66 pasivas por jefe, 70 maestría de arma, 78-80 reputación, títulos y retratos, 67 perfiles ----
const ASC=[{n:'Vanguardia',d:'+25% vida, +20% armadura, +10% reducción de daño',af:[['hp',25],['armorpct',20],['dr',10]]},{n:'Verdugo',d:'+30% daño, +25% crítico, +20% a élites y jefes',af:[['dmg',30],['critdmg',25],['kd',20]]},{n:'Arcano',d:'+20% enfriamiento, +30% área, regeneración',af:[['cdr',20],['areadmg',30],['regen',20]]},{n:'Sombra',d:'+25% vel. de ataque, +20% movimiento, +10% bloqueo',af:[['aspd',25],['ms',20],['block',10]]}];
const BP=[['Rey Esqueleto','dmg',5],['Matriarca Araña','aspd',5],['Coloso de Magma','armorpct',6],['Señor del Vacío','cdr',5],['Dragón Ancestral','hp',8]],RANK=[[0,'Novato'],[100,'Aprendiz'],[1000,'Veterano'],[5000,'Maestro'],[20000,'Leyenda']],PORT={guerrero:'⚔️',cazador:'🏹',arcanista:'🔮',paladin:'🛡️',asesino:'🗡️',nigromante:'💀',monje:'👊'};
S.asc=S.asc??null;S.bp=S.bp||[];S.wm=S.wm||{};S.rep=S.rep||{};S.prf=S.prf||{};
const wmLv=wt=>Math.min(30,Math.floor(Math.sqrt((S.wm[wt]||0)/20)));
const ca6=calc;calc=function(){const af=[];if(S.asc!==null&&S.level>=50)ASC[S.asc].af.forEach(([id,v])=>af.push({id,v,t:'p'}));S.bp.forEach(i=>af.push({id:BP[i][1],v:BP[i][2],t:'p'}));const wt=S.eq.arma&&S.eq.arma.wt;if(wt&&wmLv(wt))af.push({id:'dmg',v:wmLv(wt),t:'p'});
 if(!af.length)return ca6();S.eq._a={slot:'pas',af,il:1,r:0};try{return ca6()}finally{delete S.eq._a}};
const k8=kill;kill=function(e){k8(e);S.rep[S.cls]=(S.rep[S.cls]||0)+1;if(S.cls==='nigromante')C.res=Math.min(100,C.res+12);if(e.boss){const i=BOSSES.indexOf(e.name);if(i>=0&&!S.bp.includes(i)){S.bp.push(i);msg('Pasiva de jefe: '+BP[i][0]+' (+'+BP[i][2]+'% '+BP[i][1]+')')}}};
pn.insertAdjacentHTML('beforeend',"<section data-tab='pj'><h2>🧬 Build y ascendencia</h2><div id='bld'></div></section>");
function renderBld(){const k=S.rep[S.cls]||0,rk=RANK.filter(r=>k>=r[0]).pop()[1];$('bld').innerHTML=`<div style='font-size:1.2em'>${PORT[S.cls]||''} <b>${CFG.classes[S.cls].n} ${rk}</b> <span class='m'>(${k} bajas con esta clase)</span></div>
 <label>Ascendencia (desde el nivel 50)</label>${S.level>=50?`<select onchange='setAsc(this.value)'><option value=''>—</option>${ASC.map((a,i)=>`<option value='${i}' ${S.asc===i?'selected':''}>${a.n}: ${a.d}</option>`).join('')}</select>`:`<div class='m'>🔒 Desde el nivel 50</div>`}
 <label>Pasivas de jefe: ${S.bp.map(i=>BP[i][0]+' +'+BP[i][2]+'% '+BP[i][1]).join(' · ')||'derrota a los jefes de cada acto'}</label>
 <label>Maestría de arma${S.eq.arma?': '+CFG.weapons[S.eq.arma.wt].n+' nv '+wmLv(S.eq.arma.wt)+'/30 (+'+wmLv(S.eq.arma.wt)+'% daño)':''}</label>
 <label>Perfiles de build (árbol, Paragon, pasivas, runas, ascendencia)</label>${[1,2,3].map(n=>`<div class='row'><span>Perfil ${n}${S.prf[S.cls+n]?' ✓':''}</span><span><button class='sm s' onclick='prfSave(${n})'>Guardar</button><button class='sm' onclick='prfLoad(${n})' ${S.prf[S.cls+n]?'':'disabled'}>Cargar</button></span></div>`).join('')}`}
function setAsc(v){S.asc=v===''?null:+v;render()}
function prfSave(n){S.prf[S.cls+n]=JSON.parse(JSON.stringify({tr:[...S.tr],pp:S.pp,ps:S.ps,rn:S.rn||{},asc:S.asc}));msg('Perfil '+n+' guardado.');render()}
function prfLoad(n){const stored=S.prf[S.cls+n];if(!stored)return;
 // Desacopla también Paragon, pasivas y runas antes de editar la build activa.
 const p=JSON.parse(JSON.stringify(stored));S.tr=validatedTree(p.tr);S.pp=p.pp;S.ps=p.ps;S.rn=p.rn;S.asc=p.asc;msg('Perfil '+n+' cargado.');render()}
const r7=render;render=function(){r7();renderBld()};
/* ============ v17 (BLOQUE 5): EXPLORACIÓN ============
   Nota Godot: todo lo balanceable está en tablas (CFG, SK, VAR, BIO, EF...). Admin → "Exportar datos" las vuelca a JSON. */
S.fg=S.fg||{};S.wp=S.wp||{};S.fl=S.fl||1;S.tod=S.tod??.25;let TRP=[],WPT=[],LVR=null,LT=null,WX={on:0,t:30},WP2=[];
ZK.d='Mazmorra';const zi0=zinfo;zinfo=function(z){if(z==='d0')return{n:'Mazmorra sin fin · piso '+S.fl,kind:'d',a:0,bio:BIO[Math.floor((S.fl-1)/5)%5],w:1600,h:1200};return zi0(z)};
// ---- 87 Mazmorra sin fin (pisos con palanca y portón, jefe cada 5), 90 trampas, 86 puntos de viaje, 94 jefe errante ----
const lz7=loadZone;loadZone=function(z,f){if(z==='d9'){S.fl=Math.max(1,S.fl-1);z='d0';f='d0'}else if(z==='d0'){S.fl=(f==='d0'||f==='d9')?S.fl+1:1;if(f==='d0')f='d9'}
 const I=zinfo(z);WPT=[];TRP=[];LVR=null;S.fg[z]={};if('fcrmlhs'.includes(z[0])&&z!=='town')WPT=[{x:rf(.3,.7)*I.w,y:rf(.3,.7)*I.h}];
 lz7(z,f);if('dr'.includes(z[0])&&z!=='town')for(let i=0;i<(z[0]==='d'?8:10);i++)TRP.push({x:rf(150,MW-150),y:rf(100,MH-100),t:rf(0,3)});
 if(z[0]==='f'&&Math.random()<.35){const e=mk(rf(300,MW-300),rf(300,MH-300),0,1);e.hp*=4;e.max=e.hp;e.rw=4;e.afx='Errante';e.name='Cazador errante';E.push(e);msg('Un jefe errante merodea por la zona...')}};
const k9=kill;kill=function(e){k9(e);if(ZID==='d0'&&(e.boss||e.el)&&Math.random()<.5)lootX('jefe',Math.max(1,+$('ilvl').value||1)+S.fl,null,0,'Mazmorra')};
const rb4=rebuild3;rebuild3=function(){rb4();if(R3)WPT.forEach(w=>{const g=GR(P('c','#78716c',0,6,0,5,12,5),P('o','#22d3ee',0,18,0,4,6,4,{emissive:'#06b6d4'}));g.position.set(w.x,0,w.y);SC.add(g);STAT.push(g)})};   // pilar con cristal
const z7=zoneTick;zoneTick=function(dt){z7(dt);S.tod=(S.tod+dt/480)%1;WX.t-=dt;if(WX.t<=0){WX.on=WX.on?0:(Math.random()<.6?1:0);WX.t=rf(40,100)}
 const f=S.fg[ZID]=S.fg[ZID]||{},cx0=Math.floor(C.x/100),cy0=Math.floor(C.y/100);for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)if(a*a+b*b<=5)f[(cx0+a)+','+(cy0+b)]=1;   // niebla de guerra
 for(const w of WPT)if(!S.wp[ZID]&&Math.hypot(w.x-C.x,w.y-C.y)<40){S.wp[ZID]=1;msg('Punto de viaje desbloqueado: '+zinfo(ZID).n);snd2(400,900,.3,'sine',.07)}
 for(const t of TRP){t.t=(t.t+dt)%3;if(t.t>2&&Math.hypot(t.x-C.x,t.y-C.y)<26&&!t.hit){t.hit=1;ouch(refHP()*dmgMult(+$('dif').value)*.03*(Q.dx||1))}if(t.t<2)t.hit=0}
 if(LVR&&!LVR.on&&Math.hypot(LVR.x-C.x,LVR.y-C.y)<34){LVR.on=1;OB=OB.filter(o=>!o.gate);rebuild3();msg('Palanca activada: el portón se abre.');snd2(200,400,.4,'square',.07)}};
// ---- 84/85 Mapa con niebla de guerra (minimapa y mapa completo) ----
function drawMap(g,x0,y0,w){const k=w/MW,h=MH*k,c=100*k,big=w>100,f=S.fg[ZID]||{};g.fillStyle=big?'#0b0b12':'rgba(11,11,18,.4)';g.fillRect(x0,y0,w,h);g.fillStyle=big?'#374151':'rgba(148,163,184,.5)';for(const key in f){const[a,b]=key.split(',');g.fillRect(x0+a*c,y0+b*c,c+.5,c+.5)}
 const seen=(x,y)=>f[Math.floor(x/100)+','+Math.floor(y/100)],dot=(x,y,col,s)=>{g.fillStyle=col;g.fillRect(x0+x*k-s/2,y0+y*k-s/2,s,s)},s1=big?8:4;
 ((Q&&Q.mk)||[]).forEach(m=>{if(!m.done&&seen(m.x,m.y))dot(m.x,m.y,m.c,s1)});DR.forEach(d=>{if(seen(d.x,d.y))dot(d.x,d.y,'#a78bfa',s1)});WPT.forEach(p=>{if(seen(p.x,p.y))dot(p.x,p.y,'#22d3ee',s1)});CH.forEach(c2=>{if(!c2.o&&seen(c2.x,c2.y))dot(c2.x,c2.y,'#eab308',s1-1)});NP.forEach(n=>dot(n.x,n.y,n.c,s1));
 if(Q&&Q.boss&&!Q.boss.dead&&seen(Q.boss.x,Q.boss.y))dot(Q.boss.x,Q.boss.y,'#c084fc',s1+1);dot(C.x,C.y,'#fff',s1+1)}
mapP=function(){const ids=['town',0,1,2,3,4].map(a=>a==='town'?a:'f'+a);ids.push('d0');Object.keys(S.wp).forEach(z=>{if(!ids.includes(z))ids.push(z)});
 $('mapl').innerHTML=`<canvas id='fm' width='320' height='${Math.round(320*MH/MW)}' style='width:100%;max-width:420px;border:1px solid var(--bd)'></canvas><div class='m'>Estás en: ${zinfo(ZID).n}. Puntos de viaje desbloqueados: ${Object.keys(S.wp).length}</div>`+ids.map(id=>`<button class='s' onclick="travel('${id}')">${zinfo(id).n}${S.wp[id]?' ⛯':''}</button>`).join('');drawMap($('fm').getContext('2d'),0,0,320)};
// ---- 82 día y noche (luces 3D + velo), 83 clima por acto (lluvia, ceniza, nieve, niebla, brasas) ----
const sy4=sync3;sync3=function(){if(R3&&SC){LT=LT||SC.children.filter(o=>o.isHemisphereLight||o.isDirectionalLight);const un=ZID!=='town'&&'cms'.includes(ZID[0]),n=un?0:1-(.5+.5*Math.sin(S.tod*6.283));LT.forEach(l=>{l.intensity=l.isHemisphereLight?.85-.5*n:.7-.55*n})}sy4()};
// ---- 99 Montura (tecla G, desde el nivel 20): +60% velocidad, sin ataques; el daño te desmonta ----
addEventListener('keydown',e=>{if(e.key==='g'&&C&&C.on&&!PAUSE&&e.target.tagName!=='INPUT'){if(S.level<20)return msg('La montura se desbloquea en el nivel 20.');C.mnt=!C.mnt;msg(C.mnt?'Montado: +60% velocidad, sin ataques.':'Desmontado.')}});
const o9=ouch;ouch=function(r){const h=C.hp;o9(r);if(C.hp<h&&C.mnt)C.mnt=false};
$('kb').insertAdjacentHTML('beforeend',"<button class='s sm' data-k='g'>🐎</button>");
const an3=animate3;animate3=function(){an3();if(!PL||!PL.g)return;if(!PL.horse||PL.horse.parent!==PL.g){PL.horse=GR(P('b','#78350f',0,10,0,22,10,9),P('b','#92400e',13,17,0,8,8,5),P('b','#451a03',16,22,0,3,3,3),...[[7,3.5],[7,-3.5],[-7,3.5],[-7,-3.5]].map(([x,z])=>P('b','#57534e',x,3,z,2.5,7,2.5)),P('b','#451a03',-12,13,0,6,3,2));PL.g.add(PL.horse)}PL.horse.visible=!!C.mnt;if(PL.g.children[0])PL.g.children[0].position.y=C.mnt?11:0};
const d13=draw;draw=function(){d13();if(!C)return;const un=ZID!=='town'&&'cms'.includes(ZID[0]),n=un?0:1-(.5+.5*Math.sin(S.tod*6.283)),wa=ZID==='town'?0:(+ZID[1]||0);
 if(WX.on&&!un){while(WP2.length<90)WP2.push({x:Math.random()*W,y:Math.random()*H});for(const p of WP2){if(wa===0){p.y+=9;p.x-=1.2;cx.fillStyle='rgba(147,197,253,.6)';cx.fillRect(p.x,p.y,1,7)}else if(wa===2){p.y+=1.2;p.x+=Math.sin(p.y/20);cx.fillStyle='rgba(255,255,255,.8)';cx.fillRect(p.x,p.y,2,2)}else if(wa===4){p.y-=1;p.x+=Math.sin(p.y/15)*.6;cx.fillStyle='rgba(251,146,60,.8)';cx.fillRect(p.x,p.y,2,2)}else{p.x+=2.2;p.y+=.5;cx.fillStyle=wa===1?'rgba(214,168,110,.5)':'rgba(200,200,220,.25)';cx.fillRect(p.x,p.y,wa===3?6:2,2)}if(p.y>H)p.y=0;if(p.y<0)p.y=H;if(p.x>W)p.x=0;if(p.x<0)p.x=W}}
 if(n>.05||(WX.on&&wa===0&&!un)){cx.fillStyle='rgba(8,12,40,'+(.38*n+(WX.on&&wa===0&&!un?.1:0))+')';cx.fillRect(0,0,W,H)}
 for(const t of TRP){const[p,q]=pr(t.x,t.y);cx.fillStyle=t.t>2?'rgba(239,68,68,.6)':'rgba(120,113,108,.4)';cx.beginPath();cx.ellipse(p,q,26*IA*1.414,26*IB*1.414,0,0,6.283);cx.fill()}
 if(LVR){const[p,q]=pr(LVR.x,LVR.y);cx.fillStyle=LVR.on?'#4ade80':'#fde047';cx.fillRect(p-3,q-16,6,16);cx.beginPath();cx.arc(p,q-16,5,0,6.283);cx.fill();cx.font='10px sans-serif';cx.fillText(LVR.on?'Abierto':'Palanca',p-18,q+8)}
 WPT.forEach(w=>{const[p,q]=pr(w.x,w.y);cx.fillStyle='#22d3ee';cx.font='10px sans-serif';cx.fillText('⛯ Punto de viaje'+(S.wp[ZID]?' ✓':''),p-36,q-30)});
 if(MW>W)drawMap(cx,W-78,8,70)};
// ---- Exportar datos para portar a Godot ----
function godotData(){return JSON.stringify({version:'0.17',notas:'Tablas de datos del prototipo web. Las funciones (EF, hooks) están descritas por nombre; la lógica está en el HTML.',classes:CFG.classes,weapons:CFG.weapons,rarities:CFG.rar,affixes:CFG.afx,slots:CFG.slots,skills:SK,costs:COST,resources:RES,unlockLevels:UNLK,enemies:VAR,biomes:BIO,sets:SETS,uniques:UNQ,passives:PAS,ascendancies:ASC,bossPassives:BP,achievements:ACH.map(a=>({id:a[0],name:a[1],gold:a[3]})),itemAbilities:{triggers:TRN,effects:EFN,elements:ELN,twists:TWN},runeBehaviors:BHV,gems:GEMS,campaign:CAMP,offhands:OFT,relics:RT,balance:{BAL,itemScale:CFG.itemScale,hpScale:CFG.hpScale,dmgScale:CFG.dmgScale,refDPS:'20*1.08^(min(L,70)-1)*1.071^par',refHP:'130*1.055^(min(L,70)-1)*1.035^par'},xp:{need:'100*1.12^(L-1); L>=70: *(1+0.05*par)'}},null,1)}
const ah2=adminHTML;adminHTML=function(){return ah2().replace("<button data-a='close'>Cerrar</button>",`<label>Datos para Godot (JSON)</label><textarea id='gdt' rows='3' style='width:100%'></textarea><button class='ib s sm' data-a='godot'>Exportar datos</button><button data-a='close'>Cerrar</button>`)};
ACT.godot=()=>{const t=godotData();$('gdt').value=t;try{navigator.clipboard.writeText(t)}catch(e){}msg('Datos exportados ('+Math.round(t.length/1024)+' KB), copiados al portapapeles.')};
/* ---- Correcciones tras las pruebas: poderes legendarios de las 4 clases nuevas y arma inicial garantizada ---- */
CFG.pow.paladin=CFG.pow.guerrero;CFG.pow.asesino=CFG.pow.cazador;CFG.pow.nigromante=CFG.pow.arcanista;CFG.pow.monje=CFG.pow.cazador;
function kit(){S.kit=S.kit||{};if(S.eq.arma||S.kit[S.cls])return;const W2=CFG.classes[S.cls].w;for(let t=0;t<3000;t++){const it=gen(1,0,0);if(it.slot==='arma'&&W2.includes(it.wt)){S.eq.arma=it;S.kit[S.cls]=1;return}}}
/* ============ v18: REBALANCEO DE OBJETOS (rendimientos decrecientes) Y MEJORAS ============
   Problema medido: un Ípico a nivel 30 daba 631% del DPS esperado, un Mítico millones de % (la sinergia se multiplicaba por pieza) y la mitigación llegaba a 93-97%.
   Solución: escalas logarítmicas para los % de ítems, topes suaves por estadística, multiplicador de rareza más moderado, defensas con tope y curva de referencia calibrada. */
const pcs=il=>1+.45*Math.log2(1+il/60),scs=il=>1+.5*Math.log2(1+il/30);   // escala de afijos % y de habilidades
[1,1.1,1.25,1.45,1.7,2.1].forEach((m,i)=>CFG.rar[i].m=m);   // antes 1 / 1.15 / 1.35 / 1.6 / 2.08 / 3.12 (el efecto era cuadrático: arma x atributo)
const SOFTC={dmg:250,critdmg:300,kd:150,areadmg:150,skill:120,aspd:150,gf:300,hp:200,armorpct:200,respct:200,exp:400},soft=(x,c)=>c*(1-Math.exp(-x/c));
const ca7=calc;calc=function(){const s=ca7(),af=[];for(const k in SOFTC){const x=s.P[k];if(x>0){const y=soft(x,SOFTC[k]);if(x-y>.5)af.push({id:k,v:y-x,t:'p'})}}
 for(let i=0;i<6;i++){const x=s.P['sk'+i];if(x>0){const y=soft(x,200);if(x-y>.5)af.push({id:'sk'+i,v:y-x,t:'p',cls:S.cls})}}
 const Lc=Math.min(Le(),70),big=Math.pow(1.035,Math.max(0,Le()-70))*Math.pow(1.5,gearT()),mk=CFG.classes[S.cls].main;   // el atributo que aporta el equipo tiene tope suave (1.5 x el atributo base del nivel)
 {const g=s.t[mk]-(5*Math.min(S.level,70)+15),c=1.5*(5*Lc+15)*big;if(g>0){const y=c*(1-Math.exp(-g/c));if(g-y>.5)af.push({id:mk,v:y-g,t:'f'})}}
 if(!af.length)return s;S.eq._s={slot:'pas',af,il:1,r:0};try{return ca7()}finally{delete S.eq._s}};   // segunda pasada con los excesos restados
GEMS[0][3]=2;GEMS[1][3]=2;GEMS[2][3]=6;GEMS[3][3]=6;GEMS[4][3]=.15;GEMS[5][3]=2.5;   // gemas: antes daban el doble o más
['lobo','buho','golem'].forEach(k=>PETS[k][1]=.2);['templ','arq','hech'].forEach(k=>COMP[k][1]=.45);BAL.mob[1]=.06;BAL.el[1]=.11;BAL.boss[1]=.13;
// ---- Curva de referencia calibrada contra el equipo real (tabla medida con la prueba de poder del admin) ----
const CORR_D=[[1,1],[30,1],[70,.75]],CORR_H=[[1,1],[30,1],[70,.75]];   // calibración medida: el equipo de la primera tanda cuesta pero alcanza
function interp(T,L){if(L>=T[T.length-1][0])return T[T.length-1][1];for(let i=1;i<T.length;i++)if(L<=T[i][0]){const a=T[i-1],b=T[i],f=(L-a[0])/(b[0]-a[0]);return a[1]*Math.pow(b[1]/a[1],f)}return T[0][1]}
function refDPS(){const L=Math.max(1,S.level),P=S.level>=70?S.par:0;return 20*Math.pow(1.08,Math.min(L,70)-1)*Math.pow(1.071,P)*interp(CORR_D,Math.min(L,70))}
function refHP(){const L=Math.max(1,S.level),P=S.level>=70?S.par:0;return 130*Math.pow(1.055,Math.min(L,70)-1)*Math.pow(1.035,P)*interp(CORR_H,Math.min(L,70))}
// ---- Prueba de poder (admin): equipa 7 piezas de cada rareza al iLvl actual y compara con lo esperado ----
function powerLab(){const sv=S.eq,il=Math.max(1,+$('ilvl').value||Le()),rows=[];for(let r=0;r<6;r++){const eq={},W2=CFG.classes[S.cls].w;for(let t=0;t<6000&&Object.keys(eq).length<7;t++){const it=gen(il,r,0);if(it.slot==='arma'){if(!W2.includes(it.wt)||eq.arma)continue;eq.arma=it}else if(['off','rel','tal'].includes(it.slot)||eq[it.slot])continue;else eq[it.slot]=it}
 S.eq=eq;const s=calc();S.eq=sv;rows.push(`<tr><td style='color:${CFG.rar[r].c}'>${CFG.rar[r].n}</td><td>${(s.dps/refDPS()*100).toFixed(0)}%</td><td>${(s.hp/refHP()*100).toFixed(0)}%</td><td>${((1-(1-s.aR)*(1-s.rR))*100).toFixed(0)}%</td></tr>`)}return rows.join('')}
const ah3=adminHTML;adminHTML=function(){return ah3().replace("<button data-a='close'>Cerrar</button>",`<label>Prueba de poder (equipo completo de cada rareza al iLvl actual; 100% = lo esperado)</label><button class='ib s sm' data-a='plab'>Medir</button><table id='plr'></table><button data-a='close'>Cerrar</button>`)};
ACT.plab=()=>{$('plr').innerHTML='<tr><th>Rareza</th><th>DPS</th><th>Vida</th><th>Mitig.</th></tr>'+powerLab()};
// ---- La clase ya no se cambia desde C (se bugeaba): se elige al empezar una partida nueva ----
$('cls').style.display='none';$('cls').previousElementSibling.style.display='none';$('cls').insertAdjacentHTML('afterend',"<div class='m'>Para cambiar de clase empieza una partida nueva desde el menú principal.</div>");
// ---- Compresión final: por encima de lo esperado, el poder total crece con exponente < 1 (cualquier combinación inesperada de bonos queda acotada) ----
const PW_D=.45,PW_H=.5;
const ca8=calc;calc=function(){const s=ca8();let n=0,tt=0;for(const k in S.eq){const it=S.eq[k];if(it&&it.il){n++;tt+=it.tr||0}}const T=n?tt/n:0,rd=s.dps/(refDPS()*Math.pow(2.25,T));if(rd>1){const f=Math.pow(rd,PW_D)/rd;s.dps*=f;s.dm*=f}const rh=s.hp/(refHP()*Math.pow(1.5,T));if(rh>1)s.hp*=Math.pow(rh,PW_H)/rh;return s};
// ---- Poder visible para el jugador + pruebas de regresión de balance ----
function pwr(r,t){const dv0=$('dif').value;$('dif').value=0;const sv=S.eq,il=Math.max(1,(t?0:+$('ilvl').value)||Le());let eq={};const W2=CFG.classes[S.cls].w;for(let t=0;t<6000&&Object.keys(eq).length<7;t++){const it=gen(il,r,0);if(it.slot==='arma'){if(!W2.includes(it.wt)||eq.arma)continue;eq.arma=it}else if(['off','rel','tal'].includes(it.slot)||eq[it.slot])continue;else eq[it.slot]=it}
 S.eq=eq;const s=calc();S.eq=sv;$('dif').value=dv0;return{d:s.dps/refDPS(),h:s.hp/refHP()}}
const avgP=(r,n=12,t)=>{let d=0,h=0;for(let i=0;i<n;i++){const p=pwr(r,t);d+=p.d;h+=p.h}return{d:d/n,h:h/n}};
TESTS.push(['Balance: equipo Épico entre 70% y 300% del DPS esperado',()=>{const p=avgP(2,12,1);return p.d>.7&&p.d<3}],['Balance: equipo Primordial por debajo de 14x el DPS esperado (incluye poderes)',()=>avgP(5,12,1).d<14],['Balance: vida del equipo Épico entre 50% y 400% de lo esperado',()=>{const p=avgP(2,12,1);return p.h>.5&&p.h<4}],['Balance: la sinergia mítica no se acumula por pieza',()=>{const a=avgP(4,8,1).d;return a<12}]);
const r8=render;render=function(){r8();const s=calc();$('sts').insertAdjacentHTML('beforeend',`<br>Poder frente a lo esperado para tu nivel: DPS <b>${(s.dps/refDPS()*100).toFixed(0)}%</b> · Vida <b>${(s.hp/refHP()*100).toFixed(0)}%</b>`)};
/* ============ v19: PROGRESI\u00d3N POR TORMENTO, MAPAS GRANDES, RACHA DE BAJAS, EVENTOS, \u00daNICOS SECRETOS Y DE CLASE ============ */
function gearT(){let n=0,t=0;for(const k in S.eq){const it=S.eq[k];if(it&&it.il){n++;t+=it.tr||0}}return n?t/n:0}   // tier de Tormento promedio del equipo
// ---- 1. Calidad de tirada por bandas (60% baja, 30% media-baja, 9% alta, 1% excelente) y poder por Tormento (x1.5 en lo plano por tier) ----
function qband(rg){const r=Math.random(),b=r<.6?rf(0,.2):r<.9?rf(.2,.5):r<.99?rf(.5,.8):rf(.8,1);return rg[0]+(rg[1]-rg[0])*b}
const g4=gen;gen=function(il,r,d){const it=g4(il,r,d),T=Math.max(0,(+$('dif').value||0)-3);if(it.d&&!it.wq){it.wq=1;const wq=.8+.45*qband([0,1]);it.d=it.d.map(v=>Math.round(v*wq))}
 it.tr=T;if(T>0){const f=Math.pow(1.5,T);if(it.d)it.d=it.d.map(v=>Math.round(v*f));if(it.armor)it.armor=Math.round(it.armor*f);it.af.forEach(a=>{if(a.t==='f'&&!a.gem)a.v=Math.round(a.v*f)})}return it};
BAL.mob[0]=2.2;BAL.el[0]=10;BAL.boss[0]=55;   // enemigos que aguantan la primera tanda de equipo: cuesta matarlos, pero se puede
// ---- 2. Mapas m\u00e1s grandes, obst\u00e1culos con ruido suave (bosques, pedregales, claros y caminos), m\u00e1s enemigos ----
const zi1=zinfo;zinfo=function(z){const I=zi1(z);if(I.kind==='f'){I.w=5200;I.h=3900}else if('crm'.includes(I.kind)){I.w=Math.round(I.w*1.4);I.h=Math.round(I.h*1.4)}else if(I.kind==='d'){I.w=2000;I.h=1500}return I};
let OBG={};function obGrid(){OBG={};for(const o of OB){const k=(o.x/160|0)+','+(o.y/160|0);(OBG[k]=OBG[k]||[]).push(o)}}
function near3(x,y){const cx0=x/160|0,cy0=y/160|0,r=[];for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){const l=OBG[(cx0+a)+','+(cy0+b)];if(l)for(const o of l)r.push(o)}return r}
function vn(x,y,s){const h=(a,b)=>{const n=Math.sin(a*127.1+b*311.7+s)*43758.5453;return n-Math.floor(n)},ix=Math.floor(x),iy=Math.floor(y),fx=x-ix,fy=y-iy,sx=fx*fx*(3-2*fx),sy2=fy*fy*(3-2*fy),a=h(ix,iy),b=h(ix+1,iy),c=h(ix,iy+1),d=h(ix+1,iy+1);return a+(b-a)*sx+(c-a)*sy2+(a-b-c+d)*sx*sy2}
function genObs(I){if('thi'.includes(I.kind))return;OB=OB.filter(o=>o.k===2||o.gate||o.fk);const un='cmsrd'.includes(I.kind),step=un?54:72,th=un?.5:.58,sd=Math.random()*1000;
 const keep=[...DR.map(d=>[d.x,d.y,95]),...WPT.map(w=>[w.x,w.y,80]),...CH.map(c=>[c.x,c.y,60]),...((Q&&Q.mk)||[]).map(m=>[m.x,m.y,90]),...NP.map(n=>[n.x,n.y,70]),[C.x,C.y,130],...(LVR?[[LVR.x,LVR.y,70]]:[])];
 const segs=DR.map(d=>[C.x,C.y,d.x,d.y]),dseg=(px,py,s)=>{const dx=s[2]-s[0],dy=s[3]-s[1],t=Math.max(0,Math.min(1,((px-s[0])*dx+(py-s[1])*dy)/(dx*dx+dy*dy||1)));return Math.hypot(px-(s[0]+t*dx),py-(s[1]+t*dy))},ens=E.filter(e=>e.ag===0);
 for(let x=step;x<MW-step&&OB.length<PERF.ob;x+=step)for(let y=step;y<MH-step&&OB.length<PERF.ob;y+=step){const px=x+rf(-step/2,step/2),py=y+rf(-step/2,step/2),n=vn(px/340,py/340,sd)*.65+vn(px/120,py/120,sd+9)*.35;if(n<th)continue;
  if(keep.some(k=>Math.hypot(px-k[0],py-k[1])<k[2])||segs.some(s2=>dseg(px,py,s2)<(un?34:42))||ens.some(e=>Math.hypot(px-e.x,py-e.y)<44))continue;OB.push({x:px,y:py,r:Math.min(36,11+(n-th)*120+rf(0,6)),k:vn(px/500,py/500,sd+3)>.5?0:1})}}
function extraCamps(I){const n=Math.round(({f:34,c:8,r:8,m:8,d:4,s:2}[I.kind]||0)*PERF.camps),B=I.bio;for(let i=0;i<n;i++){const x=rf(150,MW-150),y=rf(150,MH-150);if(Math.hypot(x-C.x,y-C.y)<320)continue;for(let j=ri(4,7);j>0;j--){const e=mkT(x+rf(-60,60),y+rf(-60,60),B.ros[ri(0,B.ros.length-1)]);e.ag=0;E.push(e)}if(i%6===0){const e=mk(x,y,0,1);e.ag=0;E.push(e)}}}
const rb5=rebuild3;rebuild3=function(){obGrid();rb5()};
// ---- 6. Eventos nuevos con objetivo y tiempo; 7. \u00fanicos secretos con mec\u00e1nica propia ----
EVT.push(['Oleadas',(x,y)=>{let w=0;const wave=()=>{if(!C||!C.on||w>=3)return;w++;for(let i=0;i<6;i++){const a=i*1.05;E.push(mkT(x+Math.cos(a)*140,y+Math.sin(a)*140,Q.bio.ros[ri(0,Q.bio.ros.length-1)]))}if(w<3)TM.push({t:8,f:wave});else TM.push({t:14,f:()=>{CH.push({x,y,o:0});rebuild3();msg('\u00a1Oleadas superadas! Cofre del evento.')}})};wave()}],
 ['Tormenta de rayos',(x,y)=>{for(let i=0;i<10;i++)TM.push({t:i+1,f:()=>{TG.push({x:C.x+rf(-90,90),y:C.y+rf(-90,90),r:46,t:1,dmg:refHP()*dmgMult(+$('dif').value)*.05})}});TM.push({t:12,f:()=>{S.gold+=goldFor(+ZID[1]||0,1);gemDrop(Math.min(10,1+Math.floor((+$('dif').value||0)*.6)));msg('Sobreviviste a la tormenta: oro y una gema.')}})}],
 ['Caravana asaltada',(x,y)=>{for(let i=0;i<12;i++)E.push(mkT(x+rf(-70,70),y+rf(-70,70),Q.bio.ros[ri(0,Q.bio.ros.length-1)]));CH.push({x,y,o:0});rebuild3();msg('Salvaste la carga: derrota a los asaltantes y abre el cofre.')}],
 ['Ritual prohibido',(x,y)=>{const e=mk(x,y,0,1);e.rw=3;e.hp*=2.5;e.max=e.hp;E.push(e);for(let i=0;i<8;i++)E.push(mkT(x+rf(-80,80),y+rf(-80,80),Q.bio.ros[ri(0,Q.bio.ros.length-1)]));ZN.push({x,y,r:90,m:.5,t:12,tk:0})}]);
const SEC=[['Gorak el Devorador',0,'ring'],['Madre Telara\u00f1a Ysilde',0,'summon'],['El Heraldo de Ceniza',1,'slam'],['Nashira la Ardiente',1,'ring'],['Skarn Rompehielos',2,'slam'],['La Dama Escarcha',2,'summon'],['Lord Malkeron',3,'ring'],['El Cantor Hueco',3,'summon'],['Vorthas el Antiguo',4,'slam'],['Zyra Coraz\u00f3n Negro',4,'ring']];
// ---- 8. \u00danicos de clase (estilo Diablo 3): solo caen y se equipan para su clase ----
const CUQ=[['guerrero','Martillo de los Antiguos','arma','hit5',1,{t:'hit',e:'explosion',el:'fire',w:'amp'}],['guerrero','Piel del Berserker','pecho','refl',20,{t:'hurt',e:'haste',el:'blood',w:'normal'}],['cazador','Arco del Rastreador','arma','upierce',1,{t:'cast',e:'barrage',el:'poison',w:'eco'}],['cazador','Capa de Sombras','pecho','ms',30,{t:'roll',e:'ward',el:'void',w:'normal'}],
 ['arcanista','B\u00e1culo del Archimago','arma','cdreset',20,{t:'cast',e:'meteor',el:'fire',w:'rapid'}],['arcanista','Corona de la Tormenta','casco','areadmg',40,{t:'hit',e:'chain',el:'shock',w:'normal'}],['paladin','Mazo de la Aurora','arma','kd',40,{t:'kill',e:'heal',el:'blood',w:'normal'}],['paladin','Yelmo del Cruzado','casco','block',20,{t:'hurt',e:'shield',el:'ice',w:'normal'}],
 ['asesino','Garras del Eclipse','arma','luck',10,{t:'roll',e:'blink',el:'void',w:'normal'}],['asesino','Capucha del Verdugo','casco','kd',30,{t:'elite',e:'curse',el:'poison',w:'normal'}],['nigromante','Guada\u00f1a del Cementerio','arma','ls',5,{t:'kill',e:'summon',el:'void',w:'eco'}],['nigromante','T\u00fanica del Osario','pecho','dr',12,{t:'hurt',e:'blackhole',el:'void',w:'brave'}],
 ['monje','Pu\u00f1os del Drag\u00f3n','arma','aspd',30,{t:'hit',e:'chain',el:'shock',w:'amp'}],['monje','T\u00fanica del Maestro','pecho','regen',30,{t:'low',e:'ward',el:'blood',w:'normal'}]];
function mkCU(il){const L=CUQ.filter(c=>c[0]===S.cls),d=L[ri(0,L.length-1)];let it;for(let t=0;t<3000;t++){it=gen(il,4,0);if(it.slot===d[2]&&(d[2]!=='arma'||CFG.classes[S.cls].w.includes(it.wt)))break}it.name=d[1];it.uq=1;it.cu=S.cls;it.af.push({id:d[3],l:'efecto \u00fanico',v:d[4],t:'p'});it.ab=Object.assign({n:d[1],d:'\u00danico de clase: '+TRN.find(x=>x[0]===d[5].t)[1]+', '+EFN[d[5].e][1]+'.'},d[5]);it.pw='Solo '+CFG.classes[S.cls].n;return it}
const lx7=lootX;lootX=function(s,il,p,t,g){if(Le()>=20&&Math.random()<(s==='jefe'||s==='gr'?.06:.005)){const it=mkCU(il);S.st.i++;dropG([it]);LOG.unshift(`<span style='color:#dc143c'>\u2605 ${it.name} (clase)</span>`);$('clog').innerHTML='Bot\u00edn: '+LOG.slice(0,6).join(' \u00b7 ');snd(950,.3,'triangle',.08);return}lx7(s,il,p,t,g)};
const eq3=equip;equip=function(i){const it=S.inv[i];if(it&&it.cu&&it.cu!==S.cls)return msg('Solo para '+CFG.classes[it.cu].n+'.');eq3(i)};
// ---- Entrada a zona: obst\u00e1culos nuevos, m\u00e1s campamentos y \u00fanicos secretos ----
const lz8=loadZone;loadZone=function(z,f){lz8(z,f);const zz=z==='d9'?'d0':z,I=zinfo(zz);if(zz!=='town'&&I.kind!=='t'){extraCamps(I);if(I.kind==='f'&&Math.random()<.45){const c=SEC.filter(x=>x[1]===(+zz[1]||0))[ri(0,1)];if(c){let x,y,n=0;do{x=rf(400,MW-400);y=rf(400,MH-400)}while(Math.hypot(x-C.x,y-C.y)<900&&n++<30);const e=mk(x,y,0,1);e.hp*=6;e.max=e.hp;e.sec=c[0];e.sab=c[2];e.afx='\u00danico';e.name=c[0];e.ag=0;E.push(e)}}genObs(I)}obGrid();rebuild3()};
const z8=zoneTick;zoneTick=function(dt){z8(dt);for(const e of E){if(!e.sec||e.dead)continue;const d=Math.hypot(e.x-C.x,e.y-C.y);if(!e.seen&&d<520){e.seen=1;msg('Una presencia poderosa acecha cerca...')}if(e.ag===0)continue;e.u=(e.u??4)-dt;if(e.u<=0){e.u=5;const a=Math.atan2(C.y-e.y,C.x-e.x);
  if(e.sab==='ring')for(let j=0;j<12;j++)EP.push({x:e.x,y:e.y,vx:Math.cos(j*.5236)*200,vy:Math.sin(j*.5236)*200,dmg:e.dmg*.8,life:2});else if(e.sab==='summon'){if(minN(e)<6)for(let j=0;j<3;j++)E.push(OWN(e,mkT(e.x+rf(-40,40),e.y+rf(-40,40),Q.bio.ros[ri(0,Q.bio.ros.length-1)])))}else for(let j=0;j<3;j++)TG.push({x:C.x+rf(-80,80),y:C.y+rf(-80,80),r:55,t:1.1,dmg:e.dmg*2})}}};
const k11=kill;kill=function(e){k11(e);if(e.sec){const il=Math.max(1,+$('ilvl').value||Le());for(let i=0;i<2;i++)lootX('jefe',il+4,null,0,e.sec);dropG([Math.random()<.5?mkCU(il):mkUnq(il)],{x:e.x,y:e.y});msg('\u00a1'+e.sec+' derrotado!')}};
// ---- 3. Racha de bajas: cuantas m\u00e1s bajas seguidas, m\u00e1s EXP (hasta x4); sin pausa de 7 s se pierde. Reemplaza los combos de habilidades ----
const k10=kill;kill=function(e){k10(e);C.ks=(C.ks||0)+1;C.kt=performance.now()+5000};
const d14=draw;draw=function(){d14();if(!C||!C.ks)return;if(performance.now()>C.kt){C.ks=0;return}cx.fillStyle='#fbbf24';cx.font='bold 13px sans-serif';cx.fillText('Racha '+C.ks+' \u00b7 EXP \u00d7'+(1+Math.min(3,C.ks/50)).toFixed(2),74,H-108)};
// ---- 4. El inventario se actualiza al abrir cualquier panel ----
const st2=showTab;showTab=function(t){if(t&&t!=='cmb')render();st2(t)};
/* ============ v20: SESI\u00d3N DE MAPAS, HUD ESTILO DIABLO, \u00c1RBOL GRANDE, ENEMIGOS Y AMBIENTE, FISURAS ============ */
// ---- 1. Los mapas se conservan durante toda la sesi\u00f3n (no se guardan en la partida): al volver encuentras el mismo mapa, lo explorado y lo ya hecho ----
const ZC={};const snapZ=()=>({OB,E,DR,NP,CH,WPT,TRP,LVR,MW,MH,mk:Q.mk,ev:Q.ev,boss:Q.boss,bio:Q.bio,hx:Q.hx,dx:Q.dx,zn:Q.zn});
const lz9=loadZone;loadZone=function(z,f){if(Q&&Q.zone&&ZID&&ZID!=='town'&&ZID[0]!=='d')ZC[ZID]=snapZ();const c=ZC[z];
 if(c&&z!=='town'&&z[0]!=='d'){({OB,E,DR,NP,CH,WPT,TRP,LVR,MW,MH}=c);Q.mk=c.mk;Q.ev=c.ev;Q.boss=c.boss;Q.bio=c.bio;Q.hx=c.hx;Q.dx=c.dx;Q.zn=c.zn;ZID=z;SH=null;PJ=[];EP=[];ZN=[];TG=[];S.vis[z]=1;
  const d0=DR.find(d=>d.to===f);let x=MW/2,y=MH-100;if(d0){const an=Math.atan2(MH/2-d0.y,MW/2-d0.x);x=d0.x+Math.cos(an)*60;y=d0.y+Math.sin(an)*60}C.x=x;C.y=y;C.dc=1.2;C.tgt=null;obGrid();rebuild3();setAl();cpEv('zone');msg(zinfo(z).n+' (ya explorado)');return}
 lz9(z,f)};
// ---- 4. Racha: el contador se renueva mientras sigues golpeando enemigos ----
const hu15=hurt;hurt=function(e,m){hu15(e,m);if(C.ks>0)C.kt=performance.now()+5000};
// ---- 3. Objetos incompatibles en rojo con \u2716 y comparaci\u00f3n de DPS en las tiendas ----
const OKO2={guerrero:['escudo','daga2'],cazador:['carcaj','daga2'],arcanista:['orbe'],paladin:['escudo'],asesino:['daga2'],nigromante:['orbe'],monje:[]};
function compat(it){const c=S.cls;if(it.cu&&it.cu!==c)return'Solo para '+CFG.classes[it.cu].n;if(it.slot==='arma'&&it.wt&&!CFG.classes[c].w.includes(it.wt))return'Tu clase no usa esta arma';if(it.slot==='off'&&!(OKO2[c]||[]).includes(it.ot))return'Tu clase no usa esta mano secundaria';if(it.il>Le()+5)return'Requiere nivel '+(it.il-5);return''}
const cd3=card;card=function(it,btn){const why=compat(it);let g='';if(!why&&SH&&SH.includes(it)){const v=gain(it);if(v!==null)g=`<div class='m' style='color:${v>=0?'#4ade80':'#f87171'}'>DPS ${v>=0?'\u25b2':'\u25bc'} ${Math.abs(v).toFixed(1)}% frente a lo equipado</div>`}
 let h=cd3(it,g+(why?`<div class='m' style='color:#f87171'>\u2716 ${why}</div>`:'')+(btn||''));if(why)h=h.replace(/<h3 style="color:#[0-9a-fA-F]{6}">/,'<h3 style="color:#ef4444">\u2716 ');return h};
// ---- 5. HUD: cristal de vida (izq.), barra de habilidades con experiencia (centro), cristal de recurso (der.); n\u00fameros opcionales o al pasar/mantener ----
const HOV={x:-9,y:-9,in:0,hold:0};
cv.addEventListener('pointermove',e=>{const r=cv.getBoundingClientRect();HOV.x=(e.clientX-r.left)*W/r.width;HOV.y=(e.clientY-r.top)*H/r.height;HOV.in=1});cv.addEventListener('pointerleave',()=>{HOV.in=0});
cv.addEventListener('pointerdown',e=>{const r=cv.getBoundingClientRect(),x=(e.clientX-r.left)*W/r.width,y=(e.clientY-r.top)*H/r.height;HOV.x=x;HOV.y=y;HOV.hold=1;if(y>H-44){const i=Math.floor((x-(W/2-99))/33);if(i>=0&&i<6&&x>W/2-99&&x<W/2+99){e.stopImmediatePropagation();cast(i)}}},true);
addEventListener('pointerup',()=>{HOV.hold=0});
if(!matchMedia('(pointer:coarse)').matches)$('sk').style.display='none';   // en el celular se conservan los botones grandes
const oh2=optsHTML;optsHTML=function(){return oh2().replace('<label>Teclas',`<label><input type='checkbox' data-o='nums' ${OPT.nums?'checked':''}> Mostrar n\u00fameros en vida, experiencia y recurso (si no, al pasar el mouse o mantener el dedo)</label><label>Teclas`)};
function hud3(){const rs=RES[S.cls],hpR=Math.max(0,C.hp/C.max),rr=Math.max(0,Math.min(1,(C.res||0)/100)),nd=S.level>=70?need(70)*(1+.05*S.par):need(S.level),xr=Math.min(1,S.xp/nd);
 const orb=(x,y,rad,fr,c1,c2)=>{cx.save();cx.beginPath();cx.arc(x,y,rad,0,6.283);cx.clip();cx.fillStyle='#0b0b12';cx.fillRect(x-rad,y-rad,rad*2,rad*2);const g=cx.createLinearGradient(0,y+rad,0,y-rad);g.addColorStop(0,c1);g.addColorStop(1,c2);cx.fillStyle=g;cx.fillRect(x-rad,y+rad-rad*2*fr,rad*2,rad*2*fr);cx.fillStyle='rgba(255,255,255,.18)';cx.beginPath();cx.ellipse(x-rad*.3,y-rad*.4,rad*.35,rad*.2,-.5,0,6.283);cx.fill();cx.restore();cx.strokeStyle='#a8a29e';cx.lineWidth=3;cx.beginPath();cx.arc(x,y,rad,0,6.283);cx.stroke()};
 orb(34,H-34,30,hpR,'#450a0a','#ef4444');orb(W-34,H-34,30,rr,'#0b0b12',rs[1]);
 const sx=W/2-99,sy=H-38;cx.fillStyle='#1f2937';cx.fillRect(sx,H-44,198,4);cx.fillStyle='#a78bfa';cx.fillRect(sx,H-44,198*xr,4);
 SK[S.cls].forEach((k,i)=>{const x=sx+i*33,lk=S.level<UNLK[i],cdm=Math.max(.1,k.cd),cdr=Math.min(1,Math.max(0,(C.cd[i]||0)/cdm));cx.fillStyle=lk?'#111827':'#1c1c26';cx.fillRect(x,sy,31,32);cx.strokeStyle=lk?'#374151':CL[S.cls].c;cx.lineWidth=1.5;cx.strokeRect(x,sy,31,32);
  cx.fillStyle=lk?'#4b5563':'#fff';cx.font='bold 15px sans-serif';cx.fillText(lk?'\ud83d\udd12':skIcon(k),x+(lk?7:(skIcon(k).length>1?6:10)),sy+22);if(cdr>0){cx.fillStyle='rgba(0,0,0,.6)';cx.fillRect(x,sy+32*(1-cdr),31,32*cdr)}
  cx.fillStyle='#fde047';cx.font='9px sans-serif';cx.fillText(String(KB['s'+(i+1)]||i+1).toUpperCase().slice(0,2),x+2,sy+9);if(!lk){cx.fillStyle=C.res>=COST[S.cls][i]?'#93c5fd':'#f87171';cx.fillText(COST[S.cls][i],x+19,sy+30)}});
 const inr=(x,y,w,h)=>HOV.x>=x&&HOV.x<=x+w&&HOV.y>=y&&HOV.y<=y+h&&(HOV.in||HOV.hold),show=r=>OPT.nums||r;cx.font='bold 10px sans-serif';cx.fillStyle='#fff';
 if(show(inr(4,H-64,60,60)))cx.fillText(F(Math.max(0,C.hp))+'/'+F(C.max),6,H-36);if(show(inr(W-64,H-64,60,60)))cx.fillText(Math.floor(C.res||0)+'/100',W-60,H-36);if(show(inr(sx,H-48,198,8)))cx.fillText((S.level>=70?'Paragon '+S.par+' \u00b7 ':'Nv '+S.level+' \u00b7 ')+F(S.xp)+'/'+F(nd),sx+30,H-47)}
const d15=draw;draw=function(){d15();if(!C)return;hud3()};
// ---- 6. \u00c1rbol de pasivas ampliado: ~380 nodos (carriles laterales, anillos exteriores y c\u00fasteres); se desplaza dentro del cuadro ----
(()=>{const T=TREE,ps=[{ms:3},{dr:1.5},{ls:.4},{regen:6},{gf:6},{exp:1.5},{cdr:1.5},{areadmg:3},{kd:3},{critdmg:5},{crit:.6},{aspd:1.5},{hp:2},{armorpct:3},{lph:3},{dmg:2.5}],add=(id,x,y,t,n,fx)=>{T[id]={id,x,y,t,n,fx,adj:[]}},lk=(a,b)=>{T[a].adj.push(b);T[b].adj.push(a)};
 ARMS.forEach((A,a)=>{const an=(a*60-90)*Math.PI/180,px=-Math.sin(an),py=Math.cos(an);
  for(let r=8;r<=16;r++){const id=`a${a}r${r}`,t=r%4===0?'n':'m';add(id,Math.cos(an)*r*44,Math.sin(an)*r*44,t,t==='n'?'Maestr\u00eda de '+A.n:'Nodo de '+A.n,t==='n'?{...ps[(a+r)%16],...ps[(a*2+r*3)%16]}:ps[(a*3+r)%16]);lk(id,`a${a}r${r-1}`)}
  for(const L of [-1,1,-2,2,-3,3])for(let r=[2,3,5][Math.abs(L)-1];r<=16;r++){const id=`l${a}_${L}_${r}`,t=r%5===0?'n':'m',o=L*26;add(id,Math.cos(an)*r*44+px*o,Math.sin(an)*r*44+py*o,t,t==='n'?'C\u00faster '+A.n:'Nodo lateral',t==='n'?{...ps[(a+r+L+4)%16],...ps[(r*2+a)%16]}:ps[(a+r*2+L+4)%16]);lk(id,Math.abs(L)===1?`a${a}r${r}`:`l${a}_${L-Math.sign(L)}_${r}`);if(r>[2,3,5][Math.abs(L)-1])lk(id,`l${a}_${L}_${r-1}`)}})})();
$('tree').style.cssText='height:62vh;overflow:hidden;border:1px solid var(--bd);border-radius:8px;touch-action:none';
// ---- 7. M\u00e1s enemigos (10 nuevos, con modelos derivados) y rosters m\u00e1s variados por bioma ----
function tintM(g,hex,amt){const c=new THREE.Color(hex);g.traverse(o=>{if(o.isMesh&&o.material.color&&!o.material.transparent&&o.material.emissive.getHex()===0){o.material=o.material.clone();o.material.color.lerp(c,amt)}});return g}
const NEWV={wolfdark:['Huargo',[1.4,1.2,1.7,1.1,'e','#44403c',0,0],'wolf','#1c1917',.7],archerS:['Esqueleto arquero',[.8,1,1,1,'k','#e7e5e4',0,1],'skeleton','#a8a29e',.2],wraith:['Espectro',[.9,1.2,1.3,1,'g','#a5b4fc',0,1],'ghost','#6366f1',.5],cultist:['Cultista',[.8,1.3,.9,1,'m','#7f1d1d',0,1],'mage','#7f1d1d',.7],
 knight:['Caballero ca\u00eddo',[3,1.5,.8,1.2,'c','#9ca3af',0,0],'ogre','#6b7280',.8],scorp:['Escorpi\u00f3n',[1,1.1,1.5,.9,'x','#b45309',0,0],'spider','#b45309',.8],treant:['Ent corrupto',[5,2,.35,1.8,'q','#166534',0,0],'golem','#166534',.8],ghoul:['G\u00fal',[1.2,1,1.6,1,'k','#65a30d',0,0],'skeleton','#4d7c0f',.7],
 lavaImp:['Diablillo de lava',[.7,1.4,1.5,.8,'i','#f97316',0,1],'imp','#f97316',.6],frostwolf:['Lobo de hielo',[.9,1,1.8,.9,'e','#bae6fd',0,0],'wolf','#bae6fd',.7]};
for(const k in NEWV){const[nm,v,base,col,amt]=NEWV[k];VAR[k]=v;EN3[k]=()=>tintM(EN3[base](),col,amt)}
BIO[0].ros=[...BIO[0].ros,'treant','wolfdark','cultist'];BIO[1].ros=[...BIO[1].ros,'scorp','ghoul','archerS'];BIO[2].ros=[...BIO[2].ros,'frostwolf','wraith','archerS'];BIO[3].ros=[...BIO[3].ros,'knight','cultist','ghoul'];BIO[4].ros=[...BIO[4].ros,'lavaImp','knight','wraith'];
ZR.c=[...ZR.c,'scorp','ghoul'];ZR.h=[...ZR.h,'wraith','cultist'];
// ---- 8. Ambiente: decorado por bioma con instancias (matas, hongos, cactus, huesos, cristales, l\u00e1pidas, grietas de lava...) ----
const DECOR=[[['k','#4ade80',[2,7,2],0,1.0],['s','#ef4444',[3,3,3],0,.25],['c','#78350f',[3,2,12],0,.15]],[['c','#65a30d',[2,12,2],0,.3],['b','#e7e5e4',[8,2,3],0,.35],['k','#d6a85c',[5,5,5],0,.5]],[['o','#bae6fd',[3,8,3],'#38bdf8',.5],['s','#f8fafc',[8,4,8],0,.7],['k','#93c5fd',[2,9,2],0,.4]],[['b','#78716c',[5,12,2],0,.35],['c','#a8a29e',[3,16,3],0,.2],['s','#4b5563',[5,4,5],0,.5]],[['k','#1f2937',[3,10,3],0,.5],['b','#ea580c',[14,.6,3],'#ea580c',.5],['o','#ef4444',[3,6,3],'#dc2626',.3]]];
function addDecor(bi){const D=new THREE.Object3D();for(const[g,c,sc,em,dn]of DECOR[bi]){const n=Math.min(PERF.dec,Math.round(dn*MW*MH/(300*300))),im=new THREE.InstancedMesh(G3[g],MT(c,em?{emissive:em}:undefined),n);
 for(let i=0;i<n;i++){const k=.7+Math.random()*.7;D.position.set(Math.random()*MW,sc[1]*k/2,Math.random()*MH);D.rotation.set(0,Math.random()*6.28,0);D.scale.set(sc[0]*k,sc[1]*k,sc[2]*k);D.updateMatrix();im.setMatrixAt(i,D.matrix)}SC.add(im);STAT.push(im)}}
const rb6=rebuild3;rebuild3=function(){rb6();if(R3&&Q&&Q.bio&&(Q.zone?'frl'.includes(ZID[0]):1)){const bi=BIO.indexOf(Q.bio);if(bi>=0&&!(Q.zone&&ZID==='town'))addDecor(bi)}};
// ---- 9. Fisuras mejoradas: mapa grande con obst\u00e1culos, bioma al azar y 2 modificadores (Veloces, Brutales, Resistentes, T\u00f3xica) ----
const mk2=mk;mk=function(x,y,b,el){const e=mk2(x,y,b,el),m=Q&&Q.mods;if(m){if(m.includes('Veloces'))e.sp*=1.35;if(m.includes('Brutales'))e.dmg*=1.3;if(m.includes('Resistentes')){e.hp*=1.3;e.max=e.hp}}return e};
const rq5=riftQ;riftQ=function(t){rq5(t);if(!Q||Q.zone||!C||!C.on)return;const MD=['Veloces','Brutales','Resistentes','T\u00f3xica'];Q.mods=[...new Set([MD[ri(0,3)],MD[ri(0,3)]])];Q.bio=BIO[ri(0,4)];MW=1800;MH=1400;C.x=900;C.y=1250;
 E.forEach(e=>{e.x=rf(150,1650);e.y=rf(60,500);if(Q.mods.includes('Veloces'))e.sp*=1.35;if(Q.mods.includes('Brutales'))e.dmg*=1.3;if(Q.mods.includes('Resistentes')){e.hp*=1.3;e.max=e.hp}});DR=[];NP=[];CH=[];WPT=[];TRP=[];LVR=null;genObs({kind:'f',bio:Q.bio});obGrid();rebuild3();msg('Fisura \u00b7 modificadores: '+Q.mods.join(' + '))};
const z9=zoneTick;zoneTick=function(dt){z9(dt);if(Q&&!Q.zone&&Q.mods&&Q.mods.includes('T\u00f3xica')){Q.tx=(Q.tx||0)-dt;if(Q.tx<=0){Q.tx=4;TG.push({x:C.x+rf(-100,100),y:C.y+rf(-100,100),r:50,t:1.3,dmg:refHP()*dmgMult(+$('dif').value)*.04})}}};
/* ============ v21: RESERVA DE HABILIDADES, BARRA EDITABLE, RUNAS ESTILO DIABLO 3 Y MEC\u00c1NICAS NUEVAS ============ */
// \u00c1rbol: separaci\u00f3n x1.7 entre nodos para que no se pisen
for(const id in TREE){TREE[id].x*=1.7;TREE[id].y*=1.7}
let ORB=[],BMR=[],TOT=[];S.bar=S.bar||{};S.rn2=S.rn2||{};const POOL={};
for(const c in SK){SK[c].forEach((k,i)=>{k.u=UNLK[i];k.c=COST[c][i];if(k.t==='proj'&&!k.r)k.r=6});POOL[c]=[...SK[c]]}
// ---- 6 habilidades nuevas por clase (42), con mec\u00e1nicas nuevas: orbitales, marca que detona, b\u00fameran, torreta, rayo en l\u00ednea, baliza de retorno, sobrecarga, t\u00f3tem, espiral, embestida, barrera estallante, contagio, tormenta ----
const POOLN={guerrero:[['Cuchillas Giratorias','orbit',12,25,8,0,{o3:3}],['Marca del Verdugo','mark',9,20,14,'fire'],['Carga del Toro','charge',8,25,20],['Rugido Colapsante','overload',16,30,28],['T\u00f3tem de Guerra','totem',18,30,36,0,{heal:1}],['Piel Explosiva','absorb',20,35,44]],
 cazador:[['B\u00fameran Cortante','boomer',5,15,5],['Torreta de Chispas','turret',16,30,12],['Rayo del Cazador','beam',7,25,20],['Baliza de Retroceso','recall',10,20,28],['Flechas Espirales','spiral',9,30,36,'poison'],['Plaga Contagiosa','contagio',14,30,44]],
 arcanista:[['Orbes Arcanos','orbit',12,25,6,'shock',{o3:4}],['Marca Arcana','mark',9,20,14,'shock'],['Rayo de Escarcha','beam',7,25,22,'ice'],['Torre de Man\u00e1','turret',16,30,30],['Salto Cu\u00e1ntico','recall',10,20,38],['Tormenta El\u00e9ctrica','storm',18,35,48,'shock']],
 paladin:[['Martillos Orbitales','orbit',12,25,7,0,{o3:3}],['Condena','mark',9,20,15,'fire'],['Cruzada Sagrada','charge',8,25,23],['Santuario','totem',18,30,31,0,{heal:1}],['Barrera Estallante','absorb',20,35,39],['Rayo Divino','beam',7,25,47]],
 asesino:[['Cuchillas Danzantes','boomer',5,15,6,'poison'],['Marca Mortal','mark',9,20,14,'poison'],['Trampa Torreta','turret',16,30,22],['Salto de Sombra','recall',10,20,30],['Danza de Dagas','spiral',9,30,38],['Veneno Contagioso','contagio',14,30,46]],
 nigromante:[['Calaveras Orbitales','orbit',12,25,6,'void',{o3:3}],['Maldici\u00f3n Detonante','mark',9,20,14,'void'],['Rayo Drenador','beam',7,25,22,'poison'],['Altar de Hueso','totem',18,30,30,0,{heal:1}],['Plaga de Almas','contagio',14,30,38],['Torre de Huesos','turret',16,30,46]],
 monje:[['Esferas de Ki','orbit',12,25,6,0,{o3:3}],['Palma Detonante','mark',9,20,14],['Embestida de Drag\u00f3n','charge',8,25,22],['Rayo Celestial','beam',7,25,30],['Mantra Colapsante','overload',16,30,38],['Tormenta de Ki','storm',18,35,46]]};
for(const c in POOLN)POOLN[c].forEach(([n,mx,cd,cost,u,el,ex])=>POOL[c].push({n,cd,t:'buff',dur:.1,mx,c:cost,u,el:el||0,r:1,...ex}));
const MXD={orbit:'orbes giran a tu alrededor y da\u00f1an a quien toquen',mark:'marca a un enemigo: detona a los 3 s o al morir',boomer:'lanza un b\u00fameran que va y vuelve golpeando dos veces',turret:'una torreta dispara 12 s en ese lugar',beam:'rayo en l\u00ednea que atraviesa a todos',recall:'1.\u00aa vez deja una baliza; 2.\u00aa regresas a ella con explosiones',overload:'gasta todo tu recurso en una explosi\u00f3n (m\u00e1s recurso = m\u00e1s da\u00f1o)',totem:'t\u00f3tem que da\u00f1a y cura a su alrededor 10 s',spiral:'14 proyectiles en espiral',charge:'embistes empujando y da\u00f1ando a lo que atraviesas',absorb:'escudo que explota al terminar',contagio:'los enemigos cercanos quedan contagiados: al morir contagian a otros con veneno',storm:'10 rayos caen sobre enemigos cercanos'},TYD={aoe:'golpe en \u00e1rea',dash:'salto/embestida con da\u00f1o',fan:'abanico de proyectiles',proj:'proyectil',zone:'zona persistente',buff:'mejora',shield:'escudo',heal:'curaci\u00f3n'};
const NFX={orbit:(p,t,k)=>ORB.push({t:6,n:k.o3||3,a:0,dm:.6*p,el:k.el}),mark:(p,t,k)=>{if(t&&t.hp)t.mk2={t:3,dm:6*p,el:k.el}},
 boomer:(p,t,k)=>{const a=aim(),g=Math.atan2(a[1],a[0]);BMR.push({id:Math.random(),x:C.x,y:C.y,vx:Math.cos(g)*340,vy:Math.sin(g)*340,t:.9,back:0,dm:2*p,el:k.el})},
 turret:(p)=>AL.push({pet:1,fixed:1,kind:'spirit',x:C.x,y:C.y,m:.9*p,c:'#fbbf24',t:0,life:12}),
 beam:(p,t,k)=>{const a=aim();for(const e of E)if(!e.dead){const dx=e.x-C.x,dy=e.y-C.y,l=dx*a[0]+dy*a[1],w=Math.abs(dx*a[1]-dy*a[0]);if(l>0&&l<320&&w<e.r+16){hurt(e,3.5*p);if(k.el)aplEl(e,k.el)}}for(let i=0;i<24;i++)PTC.push({x:C.x+a[0]*i*13,y:C.y+a[1]*i*13,z:10,vx:0,vy:0,vz:20,t:.4,c:'#fde047'})},
 recall:(p)=>{if(!C.bc){C.bc={x:C.x,y:C.y,t:8};burst(C.x,C.y,12,'#a78bfa',60,1)}else{boom(C.x,C.y,70,2*p);C.x=C.bc.x;C.y=C.bc.y;boom(C.x,C.y,70,2*p);C.bc=null}},
 overload:(p)=>{const r=C.res;C.res=0;boom(C.x,C.y,120,(1+r/12)*p)},totem:(p,t,k)=>TOT.push({x:C.x,y:C.y,t:10,tk:0,heal:k.heal,dm:.6*p,el:k.el}),
 spiral:(p,t,k)=>{for(let i=0;i<14;i++)TM.push({t:i*.12,f:()=>shoot(i*.55,1.1*p,0)})},
 charge:(p)=>{const a=aim();for(let i=1;i<=8;i++)TM.push({t:i*.04,f:()=>{C.x=cl(C.x+a[0]*24,12,MW-12);C.y=cl(C.y+a[1]*24,12,MH-12);for(const e of near(C.x,C.y,40)){hurt(e,1.1*p);e.x+=a[0]*14;e.y+=a[1]*14}}})},
 absorb:(p)=>{C.sh=C.max*.35;C.shT=6;TM.push({t:6,f:()=>boom(C.x,C.y,110,3*p)})},contagio:()=>{near(C.x,C.y,160).forEach(e=>e.cont=1)},
 storm:(p,t,k)=>{for(let i=0;i<10;i++)TM.push({t:i*.5,f:()=>{const e=near(C.x,C.y,300);if(e.length){const x=e[ri(0,e.length-1)];boom(x.x,x.y,45,2.2*p);if(k.el)aplEl(x,k.el)}}})}};
function allyTick(dt){for(const a of AL){if(!a.fixed){const dx=C.x-a.x,dy=C.y-a.y,d=Math.hypot(dx,dy);if(d>(a.pet?45:80)){const s2=Math.min(d,170*dt);a.x+=dx/d*s2;a.y+=dy/d*s2}}a.t-=dt;if(a.t<=0){let b=null,bd=a.fixed?260:150;for(const e of E)if(!e.dead){const q=Math.hypot(e.x-a.x,e.y-a.y);if(q<bd){bd=q;b=e}}if(b){a.t=a.fixed?.7:a.pet?1:1.1;hurt(b,a.m)}}}}
// ---- 5 runas por habilidad al estilo Diablo 3: cada una cambia la habilidad (elemento, efecto extra, forma) ----
const RLIB={aoe:[['Conmoci\u00f3n',{m:1.15},'knock',0,'empuja a los enemigos'],['\u00cdgneo',{m:1.1},0,'fire','quema a los afectados'],['Glacial',{},0,'ice','ralentiza y congela'],['Expansivo',{r:1.45,cost:1.15},0,0,'+45% de radio'],['Reflejo',{cd:1.1},'echo',0,'se repite sin coste']],
 dash:[['Estela',{},'zone',0,'deja una zona da\u00f1ina'],['Cuchilla',{m:1.5},0,'poison','+50% da\u00f1o y veneno'],['Fantasma',{inv:.8,cd:.8},0,0,'invulnerable y m\u00e1s r\u00e1pida'],['Impacto',{r:1.4,m:1.2},'knock',0,'onda al llegar'],['Doble',{},'echo',0,'se repite sin coste']],
 proj:[['Perforante',{pierce:1,m:1.1},0,0,'atraviesa enemigos'],['Explosivo',{r:5,m:1.2},0,'fire','explota y quema'],['Venenoso',{m:1.1},0,'poison','envenena'],['Rel\u00e1mpago',{},'chain',0,'salta entre enemigos'],['M\u00faltiple',{},'barrage',0,'lluvia de proyectiles']],
 zone:[['Duradera',{dur:1.8},0,0,'+80% de duraci\u00f3n'],['Voraz',{},'siphon',0,'te cura por enemigo'],['G\u00e9lida',{},0,'ice','ralentiza'],['Ardiente',{m:1.4},0,'fire','+40% da\u00f1o y quema'],['Atractiva',{},'pull',0,'atrae enemigos']],
 buff:[['Prolongada',{dur:1.8},0,0,'+80% de duraci\u00f3n'],['R\u00e1pida',{cd:.6},0,0,'-40% enfriamiento'],['Guardiana',{},'ward',0,'invulnerable un instante'],['Reparadora',{},'heal',0,'cura al lanzar'],['Furiosa',{},'haste',0,'sube da\u00f1o y velocidad']],
 mx:[['Potenciada',{pw:1.5},0,0,'+50% de potencia'],['Veloz',{cd:.6},0,0,'-40% enfriamiento'],['Elemental',{},0,'fire','a\u00f1ade fuego'],['Venenosa',{},0,'poison','a\u00f1ade veneno'],['Eco',{},'echo',0,'se repite sin coste']]};
const GRP={aoe:'aoe',dash:'dash',fan:'proj',proj:'proj',zone:'zone',buff:'buff',shield:'buff',heal:'buff'},runeOf=(k,j)=>(k.mx&&typeof RUNQ!=='undefined'&&RUNQ[k.n]?RUNQ[k.n]:RLIB[k.mx?'mx':GRP[k.t]])[j],rlv=(k,j)=>Math.min(70,k.u+4+j*6);
function curRune(i){const k=SK[S.cls][i],j=S.rn2[S.cls+':'+k.n];return j>=0&&S.level>=k.u&&S.level>=rlv(k,j)?j:-1}
function rmod(i){const j=curRune(i);return j<0?null:runeOf(SK[S.cls][i],j)[1]}
function runBeh(i,j){const k=SK[S.cls][i],r=runeOf(k,j),t=nearest()||{x:C.x,y:C.y};if(r[2]==='echo'){TM.push({t:.7,f:()=>{if(!C||!C.on)return;C.inEcho=1;C.cd[i]=0;C.free=1;cast(i);C.inEcho=0}});return}try{if(r[2])EF[r[2]](1+.6*Math.log2(1+Le()/30),t);if(r[3]&&t.hp)near(t.x,t.y,110).forEach(e=>aplEl(e,r[3]))}catch(x){}}
const c10=cast;cast=function(i){const k=C&&C.on&&SK[S.cls][i],w=!k||C.cd[i]>0||S.level<UNLK[i];c10(i);if(w||!(C.cd[i]>0)||!k.mx)return;const j=curRune(i),r=j>=0?runeOf(k,j):null;try{NFX[k.mx]((r&&r[1].pw||1)*(1+.6*Math.log2(1+Le()/30)),nearest()||{x:C.x,y:C.y},{...k,el:(r&&r[3])||k.el})}catch(x){er('habilidad '+k.n+': '+x.message)}};
// ---- Barra editable ----
function applyBar(){const c=S.cls,b=S.bar[c]||(S.bar[c]=POOL[c].slice(0,6).map(k=>k.n));SK[c]=b.map(n=>POOL[c].find(k=>k.n===n)||POOL[c][0]);COST[c]=SK[c].map(k=>k.c);SK[c].forEach((k,i)=>UNLK[i]=k.u)}
function setBar(i,n){const b=S.bar[S.cls],j=b.indexOf(n);if(j>=0&&j!==i)b[j]=b[i];b[i]=n;applyBar();if(C)C.cd=[0,0,0,0,0,0];save();render()}
function setRn2(n,j){S.rn2[S.cls+':'+n]=j;save();skP()}
function skP(){const P=POOL[S.cls],bar=SK[S.cls];$('skp').innerHTML=`<div class='m'>Barra de habilidades (teclas 1-6). Cada habilidad se desbloquea a su nivel.</div>`+bar.map((k,i)=>`<div class='row'><span>${i+1}</span><select onchange="setBar(${i},this.value)">${P.map(p=>`<option value="${p.n}" ${p.n===k.n?'selected':''} ${S.level<p.u?'disabled':''}>${p.n} (Nv ${p.u}${p.mx?' \u2605':''})</option>`).join('')}</select></div>`).join('')+`<div class='m' style='margin-top:8px'>Runas (5 por habilidad)</div>`+P.map(p=>{const cur=S.rn2[S.cls+':'+p.n]??-1;return`<div style='border-bottom:1px dashed var(--bd);padding:4px 0'><b>${p.n}</b> <span class='m'>Nv ${p.u} \u00b7 coste ${p.c} ${RES[S.cls][0]} \u00b7 ${MXD[p.mx]||TYD[p.t]}</span><div>${[0,1,2,3,4].map(j=>{const r=runeOf(p,j),at=Math.max(p.u,rlv(p,j)),ok=S.level>=at;return`<button class='sm ${cur===j?'':'s'}' ${ok?'':'disabled'} onclick="setRn2('${p.n}',${cur===j?-1:j})">${ok?r[0]:'\ud83d\udd12 Nv '+at}</button>`}).join('')}</div>${cur>=0?`<div class='m'>${runeOf(p,cur)[4]}</div>`:''}</div>`}).join('')}
// ---- Seguimiento de las mec\u00e1nicas nuevas ----
const z10=zoneTick;zoneTick=function(dt){z10(dt);const now=performance.now()/1000;
 for(const o of ORB){o.t-=dt;o.a+=dt*4;o.p=[];for(let i=0;i<o.n;i++){const an=o.a+i*6.283/o.n,x=C.x+Math.cos(an)*55,y=C.y+Math.sin(an)*55;o.p.push([x,y]);for(const e of E)if(!e.dead&&Math.hypot(e.x-x,e.y-y)<e.r+14&&(e.ob||0)<now){e.ob=now+.45;hurt(e,o.dm);if(o.el)aplEl(e,o.el)}}}ORB=ORB.filter(o=>o.t>0);
 for(const b of BMR){b.t-=dt;if(b.t<.5&&!b.back){b.back=1;const a=Math.atan2(C.y-b.y,C.x-b.x);b.vx=Math.cos(a)*340;b.vy=Math.sin(a)*340}b.x+=b.vx*dt;b.y+=b.vy*dt;for(const e of E)if(!e.dead&&Math.hypot(e.x-b.x,e.y-b.y)<e.r+14&&(e['bm'+b.id]||0)<now){e['bm'+b.id]=now+.4;hurt(e,b.dm);if(b.el)aplEl(e,b.el)}}BMR=BMR.filter(b=>b.t>0);
 for(const t of TOT){t.t-=dt;t.tk-=dt;if(t.tk<=0){t.tk=.5;if(t.heal&&Math.hypot(C.x-t.x,C.y-t.y)<95)C.hp=Math.min(C.max,C.hp+C.max*.03);for(const e of near(t.x,t.y,95)){hurt(e,t.dm);if(t.el)aplEl(e,t.el)}}}TOT=TOT.filter(t=>t.t>0);
 for(const e of E)if(e.mk2&&!e.dead){e.mk2.t-=dt;if(e.mk2.t<=0){boom(e.x,e.y,90,e.mk2.dm);delete e.mk2}}if(C.bc){C.bc.t-=dt;if(C.bc.t<=0)C.bc=null}};
const k12=kill;kill=function(e){k12(e);if(e.mk2){boom(e.x,e.y,90,e.mk2.dm);delete e.mk2}if(e.cont)near(e.x,e.y,150).forEach(x=>{if(!x.cont){x.cont=1;aplEl(x,'poison')}})};
const d16=draw;draw=function(){d16();if(!C)return;const dot=(x,y,c,r,z)=>{const[a,b]=pr(x,y);cx.fillStyle=c;cx.beginPath();cx.arc(a,b-(z||10),r,0,6.283);cx.fill()};
 ORB.forEach(o=>(o.p||[]).forEach(q=>dot(q[0],q[1],'#fbbf24',6)));BMR.forEach(b=>dot(b.x,b.y,'#e5e7eb',5));TOT.forEach(t=>{const[a,b]=pr(t.x,t.y);cx.strokeStyle=t.heal?'#4ade80':'#f97316';cx.lineWidth=2;cx.beginPath();cx.ellipse(a,b,95*IA*1.414,95*IB*1.414,0,0,6.283);cx.stroke();dot(t.x,t.y,t.heal?'#4ade80':'#f97316',6,16)});
 if(C.bc)dot(C.bc.x,C.bc.y,'#a78bfa',7,6);for(const e of E)if(e.mk2&&!e.dead)dot(e.x,e.y,'#ef4444',4,e.r*3+22)};
$('tree').addEventListener('scroll',()=>{S._ts=1});
applyBar();
/* ============ v22: ARRANQUE SEGURO, 3D OPCIONAL, RENDIMIENTO EN CELULAR, C\u00c1MARA DEL \u00c1RBOL, DESMANTELAR TODO ============ */
const COARSE=matchMedia('(pointer:coarse)').matches;
if(!localStorage.getItem('arpg-opt')&&COARSE){OPT.q=1;OPT.perf='lite'}
// ---- Rendimiento: ligero (celular) reduce obst\u00e1culos, campamentos y decorado ----
var PERF={ob:900,camps:1,dec:900};function applyPerf(){const lite=OPT.perf==='lite'||(OPT.perf===undefined&&COARSE);PERF.ob=lite?350:900;PERF.camps=lite?.5:1;PERF.dec=lite?200:900}
applyPerf();
const oh3=optsHTML;optsHTML=function(){const s2=(id,vals,cur)=>`<select data-o='${id}' style='width:auto'>${vals.map(([v,t])=>`<option value='${v}' ${String(cur)===String(v)?'selected':''}>${t}</option>`).join('')}</select>`;
 return oh3().replace('<label>Teclas',`<label>Rendimiento ${s2('perf',[['norm','Normal (PC)'],['lite','Ligero (celular)']],OPT.perf||(COARSE?'lite':'norm'))} <span class='m'>(afecta a los mapas nuevos)</span></label><label>Teclas`)};
ov.addEventListener('change',e=>{if(e.target.dataset.o==='perf')applyPerf()});
cv3.addEventListener('webglcontextlost',e=>{e.preventDefault();R3=null;window.__arpgSetRendererState('error')});
// ---- C\u00e1mara del \u00e1rbol: arrastrar para moverse, rueda/pellizco/botones para alejar y acercar ----
$('tree').insertAdjacentHTML('beforebegin',"<div id='tzb' style='margin:4px 0'><button class='sm s' onclick='treeZoom(1.3)'>\u2796 Alejar</button><button class='sm s' onclick='treeZoom(.77)'>\u2795 Acercar</button><button class='sm s' onclick='treeZoom(0)'>\u27f2 Centrar</button><span class='m'> Arrastra para moverte</span></div>");
function treeView(){const sv=$('tree').firstChild;if(sv&&sv.setAttribute){TV.r=($('tree').clientHeight||420)/($('tree').clientWidth||380);sv.setAttribute('viewBox',`${TV.cx-TV.w/2} ${TV.cy-TV.w*TV.r/2} ${TV.w} ${TV.w*TV.r}`)}}
function treeZoom(f){if(!f){TV.cx=0;TV.cy=0;TV.w=1500}else TV.w=Math.max(350,Math.min(3200,TV.w*f));treeView()}
(()=>{const T2=$('tree'),P=new Map();let d0=0;
 T2.addEventListener('pointerdown',e=>{P.set(e.pointerId,[e.clientX,e.clientY]);TV.drag=0;TV.m=0;if(P.size===2){const a=[...P.values()];d0=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1])}});
 T2.addEventListener('pointermove',e=>{if(!P.has(e.pointerId))return;const o=P.get(e.pointerId),k=TV.w/(T2.clientWidth||380);
  if(P.size===1){const dx=e.clientX-o[0],dy=e.clientY-o[1];TV.m+=Math.abs(dx)+Math.abs(dy);if(TV.m>8){TV.drag=1;TV.cx-=dx*k;TV.cy-=dy*k;treeView()}}
  else if(P.size===2){P.set(e.pointerId,[e.clientX,e.clientY]);const a=[...P.values()],d=Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]);if(d0>0&&d>0){TV.w=Math.max(350,Math.min(3200,TV.w*d0/d));treeView()}d0=d;TV.drag=1}
  P.set(e.pointerId,[e.clientX,e.clientY])});
 const up=e=>{P.delete(e.pointerId)};T2.addEventListener('pointerup',up);T2.addEventListener('pointercancel',up);T2.addEventListener('pointerleave',up);
 T2.addEventListener('wheel',e=>{e.preventDefault();treeZoom(e.deltaY>0?1.12:.9)},{passive:false})})();
const tn0=tapNode;tapNode=function(id){if(TV.drag){TV.drag=0;return}tn0(id)};
// ---- Desmantelar TODO con confirmaci\u00f3n ----
const m7=menu;menu=function(k){if(k==='conf'){PAUSE=C&&C.on?1:0;ov.style.display='block';ov.innerHTML=`<div class='bx'><h2>\u26a0 Desmantelar todo</h2><p>Se venderán y desguazarán <b>${S.inv.length}</b> ítems de la mochila (los equipados, las gemas y el alijo no se tocan). Recibirás oro y materiales. Esta acción no se puede deshacer.</p><button data-a='disall' style='background:#b91c1c'>Aceptar: desmantelar todo</button><button class='s' data-a='close'>Cancelar</button></div>`;return}m7(k)};
ACT.disall=()=>{const n=S.inv.length;sellBulk(5);menu();msg('Desmantelados '+n+' \u00edtems.')};
const rv2=renderInv;renderInv=function(){rv2();$('inv').insertAdjacentHTML('afterbegin',"<button class='sm' onclick=\"menu('conf')\" style='background:#7f1d1d;color:#fff'>\ud83d\uddd1 Desmantelar TODO</button>")};
// ---- Red de seguridad: un error en el 3D o en un fotograma ya no deja la pantalla negra; pasa a 2D y sigue ----
const rb7=rebuild3;rebuild3=function(){try{rb7()}catch(e){ERR.push('3D: '+e.message);R3=null;window.__arpgSetRendererState('error')}};
const sy5=sync3;sync3=function(){try{sy5()}catch(e){ERR.push('3D: '+e.message);R3=null;window.__arpgSetRendererState('error')}};
const dsf=draw;draw=function(){try{dsf()}catch(e){ERR.push('draw: '+e.message);if(R3){R3=null;window.__arpgSetRendererState('error')}}};
const stf=step;step=function(dt){try{stf(dt)}catch(e){ERR.push('step: '+e.message)}};
treeView();
/* ============ v23: JEFES POR FASES, ESCUDOS, INVOCADORES, L\u00cdDERES, BESTIARIO, HARDCORE Y M\u00c1S LOGROS ============ */
S.bst=S.bst||{};
const NAMEV={goblin:'Trasgo',wolf:'Lobo',archer:'Arquero',ogre:'Ogro',spider:'Ara\u00f1a',bat:'Murci\u00e9lago',skeleton:'Esqueleto',mage:'Mago',ghost:'Fantasma',golem:'G\u00f3lem',imp:'Diablillo',slime:'Baba'};for(const k in NEWV)NAMEV[k]=NEWV[k][0];
// ---- Enemigos con escudo (absorbe da\u00f1o antes de la vida), invocadores y l\u00edderes con aura ----
function mkT(x,y,ty){const e=mk0(x,y,0,0);tyMod(e,ty);if(Math.random()<.07)e.sh=e.max*.5;if(ty==='cultist'||ty==='ghost'&&Math.random()<.3||ty==='mage'&&Math.random()<.3)e.sm=1;return e}
const mk3=mk;mk=function(x,y,b,el){const e=mk3(x,y,b,el);if(el&&Math.random()<.35){e.afx='L\u00edder';e.lead=1}return e};
const hu16=hurt;hurt=function(e,m){const h0=e.hp,s0=e.sh||0;if(s0>0)e.hp+=s0;hu16(e,m);if(s0>0&&!e.dead){const v=e.hp;if(v>=h0){e.sh=v-h0;e.hp=h0}else e.sh=0;if(e.sh<=0)txt(e.x,e.y-e.r-10,'Escudo roto','#93c5fd')}};
const hu17=hurt;hurt=function(e,m){const h0=e.hp;hu17(e,m);const bk=Math.min(.1,Math.floor((S.bst[e.ty]||0)/25)*.01);if(bk>0&&!e.dead&&h0>e.hp){e.hp-=(h0-e.hp)*bk;if(e.hp<=0&&!e.dead)kill(e)}};   // bestiario: +1% de da\u00f1o por cada 25 bajas de ese tipo (m\u00e1x. +10%)
const k13=kill;kill=function(e){k13(e);const t=e.ty||(e.boss?'jefe':'otro');S.bst[t]=(S.bst[t]||0)+1};
const z11=zoneTick;zoneTick=function(dt){z11(dt);const R2=(Q&&Q.bio&&Q.bio.ros)||BIO[0].ros;for(const e of E){if(e.dead)continue;
 if(e.sm&&e.ag!==0&&E.length<700)summonTick(e,dt);
 if(e.lead){for(const x of E)if(!x.dead&&!x.ld&&x!==e&&Math.hypot(x.x-e.x,x.y-e.y)<170){x.ld=1;x.sp*=1.25;x.dmg*=1.2}}
 if(e.boss&&e.ag!==0){const r=e.hp/e.max,ph=r<.15?3:r<.4?2:r<.7?1:0;if((e.ph||0)<ph){e.ph=ph;msg('\u00a1'+(e.name||'El jefe')+' entra en la fase '+(ph+1)+'!');
  if(ph===1)for(let j=0;j<4;j++)E.push(OWN(e,mkT(e.x+rf(-60,60),e.y+rf(-60,60),R2[ri(0,R2.length-1)])));else if(ph===2){e.sp*=1.4;e.dmg*=1.25;e.u=0}else{for(let j=0;j<16;j++)EP.push({x:e.x,y:e.y,vx:Math.cos(j*.3927)*220,vy:Math.sin(j*.3927)*220,dmg:e.dmg,life:2.2});e.sh=e.max*.1}
  burst(e.x,e.y,40,'#c084fc',160);HS=Math.max(HS,.1)}}}};
const d17=draw;draw=function(){d17();if(!C)return;for(const e of E){if(e.dead||!(e.sh>0))continue;const[a,b]=pr(e.x,e.y);if(a<-20||a>W+20||b<-20||b>H+40)continue;cx.strokeStyle='rgba(147,197,253,.9)';cx.lineWidth=2;cx.beginPath();cx.ellipse(a,b-e.r,e.r*1.4,e.r*1.1,0,0,6.283);cx.stroke()}};
// ---- Bestiario (panel C) ----
pn.insertAdjacentHTML('beforeend',"<section data-tab='pj'><h2>\ud83d\udcd6 Bestiario</h2><div id='bst' class='m'></div></section>");
const r9=render;render=function(){r9();const rows=Object.keys(NAMEV).map(k=>{const n=S.bst[k]||0,b=Math.min(10,Math.floor(n/25));return`<div class='row'><span>${NAMEV[k]}</span><span>${n} bajas \u00b7 +${b}% da\u00f1o</span></div>`}).join('');$('bst').innerHTML='Cada 25 bajas de un tipo: +1% de da\u00f1o contra \u00e9l (m\u00e1x. +10%).'+rows};
// ---- Modo Hardcore (muerte permanente, +50% EXP) ----
function hardcoreEndScreen(){
 PAUSE=1;C.dead=1;
 if(document.getElementById('hardcore-end'))return;
 const dialog=document.createElement('dialog');dialog.id='hardcore-end';
 const title=document.createElement('h2');title.textContent='Fin de la partida Hardcore';
 const summary=document.createElement('p');summary.textContent='Nivel '+S.level+' · '+S.st.k+' bajas.';
 const button=document.createElement('button');button.textContent='Empezar una partida nueva';button.onclick=()=>ACT.hcend();
 dialog.append(title,summary,button);dialog.oncancel=e=>e.preventDefault();
 dialog.addEventListener('keydown',e=>e.stopPropagation());
 document.body.append(dialog);dialog.showModal();
}
const m8=menu;menu=function(k){
 if(S.hc&&(S.hcEnded||k==='dead')){
  if(!S.hcEnded){S.hcEnded=true;save()}
  hardcoreEndScreen();return;
 }
 m8(k);if(k==='main'){const b=ov.querySelector('.bx');if(b)b.insertAdjacentHTML('afterbegin',`<label style='display:block;margin:6px 0'><input type='checkbox' id='hcb'> Modo Hardcore para la partida nueva (muerte permanente, +50% EXP)</label>`)}};
ACT.hcend=()=>{NOSAVE=1;try{localStorage.removeItem(KEY)}catch(e){}location.reload()};
const nw0=ACT.new;ACT.new=c=>{try{localStorage.setItem((window.__arpgLoot2Mode?'arpg-hc-loot2':'arpg-hc'),$('hcb')&&$('hcb').checked?'1':'0')}catch(e){}nw0(c)};
const nc0=newc;newc=function(){nc0();try{const h=localStorage.getItem((window.__arpgLoot2Mode?'arpg-hc-loot2':'arpg-hc'));if(h!==null){S.hc=+h;localStorage.removeItem((window.__arpgLoot2Mode?'arpg-hc-loot2':'arpg-hc'))}}catch(e){}};
// ---- M\u00e1s logros (ahora 30) ----
ACH.push(['k50k','Genocida: 50 000 bajas',()=>S.st.k>=50000,50000],['l50','Nivel 50',()=>S.level>=50,5000],['par100','Paragon 100',()=>S.par>=100,20000],['gr10','Fisura Extrema tier 10',()=>S.grMax>10,10000],['gr25','Fisura Extrema tier 25',()=>S.grMax>25,30000],
 ['i100','Coleccionista: 100 \u00edtems hallados',()=>S.st.i>=100,500],['i1k','Acaparador: 1000 \u00edtems hallados',()=>S.st.i>=1000,5000],['gem8','Joyero: gema nivel 8',()=>Object.keys(S.gm).some(k=>+k.split(':')[1]>=8&&S.gm[k]>0),10000],['pet','Mascota adoptada',()=>!!S.pet,500],['comp','Compa\u00f1ero contratado',()=>!!S.comp,2000],
 ['skin','Tres apariencias',()=>(S.sko||[]).length>=3,3000],['bst','Bestiario: 26 tipos cazados',()=>Object.keys(NAMEV).filter(k=>(S.bst[k]||0)>0).length>=26,10000],['bp','Cinco jefes de acto derrotados',()=>S.bp.length>=5,10000],['wp','10 puntos de viaje',()=>Object.keys(S.wp||{}).length>=10,3000],
 ['t100','100 nodos del \u00e1rbol',()=>S.tr.size>=100,5000],['hc30','Hardcore: nivel 30',()=>!!S.hc&&S.level>=30,20000],['camp3','Tres campa\u00f1as completadas',()=>S.cp.filter(p=>p.s>=7).length>=3,10000],['ks','Racha de 150 bajas',()=>(C&&C.ks||0)>=150,5000]);
/* ============ v24: TORMENTOS x100, DIFICULTAD EN PAUSA, JOYERO, INTERIORES Y AMBIENTE DEL PUEBLO, ARMAS EN LAS MANOS (3D), GLOBOS DE VIDA, DUENDE DEL TESORO, SANTUARIOS ============ */
// ---- Tormentos: 100 niveles (antes 20) con m\u00e1s vida enemiga (x1.8 por nivel + 15% por tormento) ----
CFG.hpScale=1.8;const RMN=n=>{const m=[[100,'C'],[90,'XC'],[50,'L'],[40,'XL'],[10,'X'],[9,'IX'],[5,'V'],[4,'IV'],[1,'I']];let r='';for(const[v,l]of m)while(n>=v){r+=l;n-=v}return r};
DIFS.length=4;for(let t=1;t<=100;t++)DIFS.push('Tormento '+RMN(t));$('dif').innerHTML=DIFS.map((n,i)=>`<option value="${i}">${n}</option>`).join('');
function difHTML(){const d=+$('dif').value,sel=S._dsel??d,T=Math.max(0,sel-3),sw=Math.max(0,sel-3);
 return`<h2>\u2694 Cambiar Dificultad</h2><select onchange="S._dsel=+this.value;menu('dif')">${DIFS.map((n,i)=>`<option value="${i}" ${i===sel?'selected':''}>${n}${i===d?' (actual)':''}</option>`).join('')}</select>
 <div class='it' style='border-left-color:var(--ac)'><h3>${DIFS[sel]}</h3><div>Vida enemiga: <b>\u00d7${F(hpMult(sel))}</b> \u00b7 Da\u00f1o enemigo: <b>\u00d7${F(dmgMult(sel))}</b></div><div>EXP: <b>+${F(xpBonus(sel))}%</b> \u00b7 Oro: <b>+${T*30}%</b></div>
 <div>Prob. de rareza: Legendario <b>\u00d7${(1+.15*T).toFixed(2)}</b> \u00b7 M\u00edtico <b>\u00d7${(1+.25*T).toFixed(2)}</b>${sel<3?' (bloqueado hasta Maestro)':''} \u00b7 Primordial <b>\u00d7${(1+.4*T).toFixed(2)}</b>${sel<8?' (solo desde Tormento V o en Fisuras)':''}</div>
 <div>Los \u00edtems que caen aqu\u00ed tienen <b>\u00d7${F(Math.pow(1.5,T))}</b> de estad\u00edsticas planas.</div><div class='m'>Gemas: nivel ${Math.min(10,1+Math.floor(sel*.6))}+ \u00b7 Piedras de Fisura y bonos suben con el tormento.</div></div>
 <button data-a='dapply'>Aplicar</button><button class='s' data-a='close'>Cerrar</button>`}
ACT.dapply=()=>{if(C&&Q&&!Q.zone&&Q.txt&&Q.txt.indexOf('Extrema')>=0)return msg('No se puede cambiar la dificultad dentro de una Fisura Extrema.');const n=S._dsel??+$('dif').value;$('dif').value=n;S._dsel=undefined;menu();render();msg('Dificultad: '+DIFS[n])};
const m9=menu;menu=function(k){if(k==='dif'){PAUSE=C&&C.on?1:0;ov.style.display='block';ov.innerHTML="<div class='bx'>"+difHTML()+'</div>';return}m9(k);if(k==='pause'){const b=ov.querySelector('.bx');if(b)b.querySelector('h2').insertAdjacentHTML('afterend',`<button data-a='dif'>\u2694 Cambiar Dificultad (${DIFS[+$('dif').value]})</button>`)}};
ACT.dif=()=>{S._dsel=undefined;menu('dif')};
// ---- Joyero: poner y sacar gemas en cualquier \u00edtem (equipado o en la mochila), mejorar gemas 3\u21921 ----
pn.insertAdjacentHTML('beforeend',"<section data-tab='joy'><h2>\ud83d\udc8e Joyero</h2><div id='joyl'></div></section>");
const gemLabel=(g,l)=>GEMS.find(x=>x[0]===g)[1]+' nv'+l;
function jyRemove(k,i){const it=k[0]==='e'?S.eq[k.slice(1)]:S.inv[+k.slice(1)];if(!it||!it.sk||!it.sk[i])return;const c=100*it.sk[i].lv;if(S.gold<c)return msg('Necesitas '+F(c)+' oro.');const{g,lv}=it.sk[i],lb=gemLabel(g,lv),ai=it.af.findIndex(a=>a.gem&&a.l===lb);if(ai>=0)it.af.splice(ai,1);it.sk.splice(i,1);S.gold-=c;const key=g+':'+lv;S.gm[key]=(S.gm[key]||0)+1;msg('Gema retirada ('+F(c)+' oro).');render()}
function jySocket(k,key){const it=k[0]==='e'?S.eq[k.slice(1)]:S.inv[+k.slice(1)];if(!it||(it.ns||0)<=(it.sk||[]).length||!key||!(S.gm[key]>0))return;const[t,l]=key.split(':'),g=GEMS.find(x=>x[0]===t);S.gm[key]--;it.sk=it.sk||[];it.sk.push({g:t,lv:+l});it.af.push({id:g[2],l:gemLabel(t,l),v:+(g[3]*l).toFixed(1),t:'p',gem:1});msg('Engarzada: '+gemLabel(t,l));render()}
function renderJoy(){const ks=Object.keys(S.gm).filter(k=>S.gm[k]>0).sort(),opts=ks.map(k=>{const[t,l]=k.split(':');return`<option value="${k}">${gemLabel(t,l)} \u00d7${S.gm[k]}</option>`}).join(''),list=[...Object.entries(S.eq).filter(([s,it])=>it&&it.ns).map(([s,it])=>['e'+s,it,'Equipado']),...S.inv.map((it,i)=>['i'+i,it,'Mochila']).filter(x=>x[1].ns)];
 $('joyl').innerHTML=`<div class='m'>Gemas: ${ks.map(k=>{const[t,l]=k.split(':');return gemLabel(t,l)+' \u00d7'+S.gm[k]}).join(' \u00b7 ')||'ninguna'}. Retirar cuesta 100 oro \u00d7 nivel de la gema.</div>`+ks.map(k=>{const[t,l]=k.split(':');return S.gm[k]>=3&&l<10?`<button class='sm s' onclick="upg('${t}',${l})">Mejorar ${gemLabel(t,l)} (3\u21921)</button>`:''}).join('')+(list.length?list.map(([k,it,w])=>`<div class='it'><b>${w}:</b> ${it.name}<br>${Array.from({length:it.ns},(_,i)=>it.sk&&it.sk[i]?`<button class='sm' onclick="jyRemove('${k}',${i})">\u2716 ${gemLabel(it.sk[i].g,it.sk[i].lv)}</button>`:`<select id="js_${k}_${i}" style='width:auto'>${opts}</select><button class='sm' onclick="jySocket('${k}',document.getElementById('js_${k}_${i}').value)">Engarzar</button>`).join(' ')}</div>`).join(''):`<div class='m'>No tienes \u00edtems con ranuras.</div>`)}
// ---- Casas con modelo mejorado, interiores y mobiliario ----
function houseModel(r){const g=GR(P('b','#78716c',0,r*.2,0,r*2,r*.4,r*1.7),P('b','#d6c7a1',0,r*.8,0,r*1.85,r*1,r*1.55),P('b','#78350f',0,r*.8,r*.78,r*1.9,r*.14,r*.12),P('b','#78350f',r*.92,r*.8,0,r*.12,r*1,r*1.6),P('b','#78350f',0,r*1.35,0,r*1.9,r*.12,r*1.6));
 const rf=P('q','#7f1d1d',0,r*1.85,0,r*1.6,r*.9,r*1.4);rf.rotation.y=Math.PI/4;const rf2=P('q','#991b1b',0,r*2.3,0,r*1.1,r*.6,r*.95);rf2.rotation.y=Math.PI/4;g.add(rf,rf2,P('b','#451a03',r*.95,r*.55,0,.8,r*.8,r*.45),P('b','#78350f',r*1.0,r*.55,0,.5,r*.9,r*.55),P('b','#fde047',r*.95,r*.95,r*.55,.6,r*.3,r*.3,{emissive:'#fde047'}),P('b','#fde047',r*.95,r*.95,-r*.55,.6,r*.3,r*.3,{emissive:'#fde047'}),P('b','#44403c',-r*.5,r*2,-r*.3,r*.3,r*1,r*.3),P('b','#92400e',r*1.15,r*.1,0,r*.4,r*.2,r*.6),P('s','#fbbf24',r*1.1,r*.95,r*.3,1.2,1.2,1.2,{emissive:'#f59e0b'}),P('s','#d1d5db',-r*.5,r*2.7,-r*.3,r*.22,r*.22,r*.22,{transparent:true,opacity:.5}));return g}
const FM={table:r=>GR(P('b','#92400e',0,14,0,r*1.7,3,r),P('b','#78350f',-r*.7,7,-r*.35,3,14,3),P('b','#78350f',r*.7,7,-r*.35,3,14,3),P('b','#78350f',-r*.7,7,r*.35,3,14,3),P('b','#78350f',r*.7,7,r*.35,3,14,3)),bench:r=>GR(P('b','#a16207',0,8,0,r*1.8,2.5,7),P('b','#78350f',-r*.7,4,0,3,8,6),P('b','#78350f',r*.7,4,0,3,8,6)),
 shelf:r=>GR(P('b','#78350f',0,20,0,r*1.6,40,7),...[10,20,30].map((y,i)=>P('b',['#dc2626','#2563eb','#16a34a'][i],0,y,0,r*1.3,6,5))),counter:r=>GR(P('b','#92400e',0,10,0,r*1.8,20,r*.8),P('b','#fde68a',0,20.5,0,r*1.9,1.5,r*.9)),
 forge:r=>GR(P('b','#57534e',0,9,0,r*1.6,18,r*1.4),P('b','#ea580c',0,18.5,0,r*1.2,2,r,{emissive:'#ea580c'}),P('b','#44403c',0,30,-r*.5,r*.8,24,6)),anvil:r=>GR(P('b','#374151',0,5,0,10,10,6),P('b','#4b5563',0,11,0,16,3,7)),
 rack:r=>GR(P('b','#78350f',0,14,0,r*1.6,3,3),P('b','#78350f',0,26,0,r*1.6,3,3),...[-.5,0,.5].map(f=>P('b','#d1d5db',r*f,20,0,1.4,22,1.4))),barrel:r=>GR(P('c','#92400e',0,r*.9,0,r,r*1.8,r),P('c','#44403c',0,r*.5,0,r*1.05,1.5,r*1.05),P('c','#44403c',0,r*1.4,0,r*1.05,1.5,r*1.05)),
 crate:r=>GR(P('b','#a16207',0,r*.7,0,r*1.4,r*1.4,r*1.4),P('b','#78350f',0,r*.7,0,r*1.5,2,r*1.5)),fire:r=>GR(P('b','#57534e',0,14,0,r*1.6,28,r*1.2),P('b','#1f2937',3,8,0,r*1.1,12,r*.9),P('k','#f97316',3,10,0,5,12,5,{emissive:'#ea580c'}),P('b','#44403c',0,32,-2,r*1.2,10,r*.6)),
 board:r=>GR(P('c','#78350f',-r*.6,12,0,1.3,24,1.3),P('c','#78350f',r*.6,12,0,1.3,24,1.3),P('b','#a16207',0,20,0,r*1.6,16,2.5),P('b','#fde68a',-4,20,1.5,6,8,.4),P('b','#fde68a',5,21,1.5,6,8,.4)),altar:r=>GR(P('b','#e5e7eb',0,8,0,r*1.6,16,r*.8),P('b','#fbbf24',0,17,0,r*1.7,2,r*.9),P('s','#fde047',0,24,0,3,3,3,{emissive:'#fde047'})),
 candle:r=>GR(P('c','#fef3c7',0,6,0,2,12,2),P('s','#fde047',0,13,0,2,2.6,2,{emissive:'#fbbf24'})),pillar:r=>GR(P('c','#d6d3d1',0,22,0,r*.8,44,r*.8),P('b','#a8a29e',0,45,0,r*1.2,4,r*1.2),P('b','#a8a29e',0,2,0,r*1.2,4,r*1.2)),rug:r=>GR(P('b','#991b1b',0,.6,0,120,.8,80),P('b','#fbbf24',0,.9,0,112,.4,72)),
 fountain:r=>GR(P('c','#9ca3af',0,4,0,r,8,r),P('c','#38bdf8',0,7,0,r*.8,3,r*.8,{emissive:'#0284c7',transparent:true,opacity:.85}),P('c','#d1d5db',0,14,0,4,16,4),P('s','#bae6fd',0,24,0,4,4,4,{emissive:'#38bdf8'})),well:r=>GR(P('c','#78716c',0,6,0,r*.8,12,r*.8),P('c','#0c4a6e',0,12.2,0,r*.6,.5,r*.6),P('c','#78350f',-r*.7,20,0,1.5,24,1.5),P('c','#78350f',r*.7,20,0,1.5,24,1.5),P('q','#7f1d1d',0,36,0,r*1.2,10,r*1.2)),
 lamp:r=>GR(P('c','#44403c',0,18,0,1.4,36,1.4),P('s','#fde68a',0,38,0,4,4.5,4,{emissive:'#fbbf24'}),P('b','#44403c',0,42,0,6,1.5,6)),banner:r=>GR(P('c','#78350f',0,20,0,1.2,40,1.2),P('b',['#dc2626','#2563eb','#16a34a','#a855f7'][(r|0)%4],3,32,0,6,14,.8)),
 tree:r=>GR(P('c','#5b3a1a',0,r*.7,0,r*.2,r*1.4,r*.2),P('k','#166534',0,r*1.9,0,r,r*1.5,r),P('k','#15803d',0,r*2.8,0,r*.7,r*1.2,r*.7)),hay:r=>GR(P('c','#d97706',0,r*.6,0,r,r*1.2,r))};
function addFurn(o){const g=(FM[o.fk]||FM.crate)(o.r||10);g.position.set(o.x,0,o.y);g.rotation.y=o.rot||0;return g}
const INT=[['Herrer\u00eda',[['forge',130,110,34],['anvil',260,120,16],['rack',380,90,24],['rack',520,90,24],['barrel',650,120,14],['table',620,330,26],['crate',90,400,16]],{id:'herrero',n:'Herrero',x:400,y:230,pn:'inv',c:'#f97316'}],
 ['Tienda del Mercader',[['shelf',120,90,30],['shelf',260,90,30],['shelf',400,90,30],['counter',520,230,40],['crate',640,110,16],['barrel',100,380,14],['rug',380,330,0]],{id:'mercader',n:'Mercader',x:560,y:170,pn:'shop',c:'#facc15'}],
 ['Gremio de Aventureros',[['table',300,230,44],['bench',250,290,20],['bench',350,290,20],['fire',120,100,28],['board',560,90,20],['shelf',650,200,26],['rug',380,360,0]],{id:'tablon',n:'Tabl\u00f3n de Misiones',x:560,y:140,pn:'avn',c:'#38bdf8'}],
 ['Templo de la Aurora',[['altar',380,110,30],['candle',300,130,8],['candle',460,130,8],['bench',260,290,22],['bench',500,290,22],['pillar',120,120,16],['pillar',640,120,16],['rug',380,300,0]],{id:'mapa',n:'Gu\u00eda de Caminos',x:380,y:210,pn:'map',c:'#a78bfa'}]];
const TOWNF=[['fountain',550,400,30],['well',340,520,22],['lamp',430,330,4],['lamp',670,330,4],['lamp',430,480,4],['lamp',670,480,4],['lamp',250,330,4],['lamp',860,330,4],['bench',470,440,16],['bench',630,440,16],['barrel',150,300,12],['barrel',170,310,12],['crate',250,250,12],['hay',900,400,14],['hay',920,420,12],['banner',262,168,1],['banner',562,138,2],['banner',882,168,3],['banner',612,548,0]];
for(let i=0;i<16;i++)TOWNF.push(['tree',i<8?[60,250,450,650,850,1040,1000,100][i]:1040,i<8?40:80+(i-8)*90,14+i%3*3]);
const zi2=zinfo;zinfo=function(z){if(z[0]==='i'&&z!=='inv')return{n:INT[+z[1]][0],kind:'i',a:0,bio:TB,w:760,h:520};return zi2(z)};
const lz10=loadZone;loadZone=function(z,f){lz10(z,f);if(z==='town'){OB=OB.filter(o=>o.k===2);TOWNF.forEach(t=>OB.push({fk:t[0],x:t[1],y:t[2],r:t[3],k:3}));obGrid();rebuild3()}if(z==='i3')Q.ev=[{x:380,y:140,t:3,nm:'Altar sagrado',c:'#c084fc',done:0}]};
function addDecorSet(set){const D=new THREE.Object3D();for(const[g,c,sc,em,dn]of set){const n=Math.min(PERF.dec,Math.round(dn*MW*MH/(300*300))),im=new THREE.InstancedMesh(G3[g],MT(c,em?{emissive:em}:undefined),n);im.frustumCulled=false;for(let i=0;i<n;i++){const k=.7+Math.random()*.7;D.position.set(Math.random()*MW,sc[1]*k/2,Math.random()*MH);D.rotation.set(0,Math.random()*6.28,0);D.scale.set(sc[0]*k,sc[1]*k,sc[2]*k);D.updateMatrix();im.setMatrixAt(i,D.matrix)}SC.add(im);STAT.push(im)}}
const rb8=rebuild3;rebuild3=function(){rb8();if(!R3||!Q||!Q.zone)return;const add=m=>{SC.add(m);STAT.push(m)};
 if(ZID==='town')addDecorSet([['k','#4ade80',[2,6,2],0,1.4],['s','#fde047',[2,2,2],0,.3],['s','#f472b6',[2,2,2],0,.25],['s','#a78bfa',[2,2,2],0,.15]]);
 if(ZID[0]==='i'){PL.light.visible=true;SC.background=new THREE.Color('#2a1a10');SC.fog=new THREE.Fog('#2a1a10',900,2400);const fl=new THREE.Mesh(new THREE.PlaneGeometry(MW,MH),new THREE.MeshLambertMaterial({map:gtex('#7c4a1e','#5b3a14',50)}));fl.userData.ownedFloor=true;fl.rotation.x=-Math.PI/2;fl.position.set(MW/2,.5,MH/2);add(fl);
  add(P('b','#78350f',MW/2,28,-4,MW+16,56,8));add(P('b','#78350f',-4,28,MH/2,8,56,MH+16));add(P('b','#57534e',MW/2,5,MH+4,MW+16,10,8));add(P('b','#57534e',MW+4,5,MH/2,8,10,MH+16));
  for(let i=1;i<4;i++)add(P('b','#fde047',MW*i/4,40,-.5,10,16,1,{emissive:'#fde047'}))}};
// ---- Armas y mano secundaria visibles en 3D seg\u00fan lo equipado (espada, hacha, martillo, maza, daga, garras, pu\u00f1os, arco, b\u00e1culo, guada\u00f1a, varita; escudo, carcaj, orbe, segunda daga) ----
Object.assign(CFG.weapons,{hacha:{n:'Hacha de Guerra',d:[16,24],aps:.95,c:'guerrero'},varita:{n:'Varita Arcana',d:[9,15],aps:1.3,c:'arcanista'}});['guerrero','paladin'].forEach(c=>CFG.classes[c].w.push('hacha'));['arcanista','nigromante'].forEach(c=>CFG.classes[c].w.push('varita'));
function wmod(w){const sw=()=>GR(P('b','#e5e7eb',0,13,0,1.4,22,3),P('b','#fbbf24',0,2.5,0,1.2,1.6,7),P('c','#78350f',0,-1,0,1.1,5,1.1),P('s','#fbbf24',0,-3.5,0,1.6)),dg=()=>GR(P('b','#e5e7eb',0,6,0,1,9,2),P('b','#fbbf24',0,1.2,0,1,1.2,4),P('c','#78350f',0,-1,0,.9,3.5,.9));
 return({mandoble:sw,daga:dg,garras:()=>GR(...[-2,0,2].map(z=>P('k','#e5e7eb',0,6,z,.7,8,.7))),
  hacha:()=>GR(P('c','#78350f',0,10,0,1.1,22,1.1),P('b','#9ca3af',2.5,19,0,6,8,1.8),P('k','#d1d5db',5.5,19,0,3,4,1.2)),martillo:()=>GR(P('c','#78350f',0,12,0,1.2,26,1.2),P('b','#6b7280',0,26,0,9,7,7),P('b','#d1d5db',0,26,0,10,3,8)),
  maza:()=>GR(P('c','#78350f',0,5,0,1,12,1),P('s','#9ca3af',0,13,0,4),...[0,1.57,3.14,4.71].map(a=>P('k','#d1d5db',Math.cos(a)*4.4,13,Math.sin(a)*4.4,1,2.4,1))),nudillos:()=>GR(P('s','#fcd9b6',0,0,0,2.6),P('k','#9ca3af',1.6,.6,0,.6,2,.6)),
  arco:()=>GR(P('t','#92400e',0,12,0,9,9,9),P('b','#e5e7eb',0,12,0,.2,17,.2)),baculo:()=>GR(P('c','#78350f',0,14,0,1,32,1),P('s','#60a5fa',0,31,0,3.5,3.5,3.5,{emissive:'#3b82f6'})),
  guadana:()=>GR(P('c','#44403c',0,14,0,1,32,1),P('b','#d1d5db',4,31,0,9,2,1),P('k','#d1d5db',8.5,29.5,0,1.6,4,1)),varita:()=>GR(P('c','#78350f',0,4,0,.7,10,.7),P('s','#a78bfa',0,10,0,1.6,1.6,1.6,{emissive:'#7c3aed'}))})[w]()}
function addWeapons(g){const w=S.eq.arma,o=S.eq.off;if(w){const m=wmod(w.wt),two=['martillo','baculo','guadana','arco'].includes(w.wt);m.position.set(4,9.5,two?0:7.6);if(w.wt==='arco'){m.position.set(5,10,-7.6);m.rotation.z=0}else if(w.wt==='nudillos'){m.rotation.z=0;const m2=wmod('nudillos');m2.position.set(4,9.5,-7.6);g.add(m2)}else m.rotation.z=-.9;g.add(m)}
 if(o){const m=({escudo:()=>GR(P('b','#1d4ed8',0,0,0,2,11,9),P('b','#fbbf24',1.2,0,0,.8,3,3)),carcaj:()=>GR(P('b','#78350f',0,0,0,2.5,11,3),...[-1,0,1].map(z=>P('c','#e5e7eb',0,6.5,z,.3,3,.3))),orbe:()=>GR(P('s','#38bdf8',0,0,0,3.4,3.4,3.4,{emissive:'#0ea5e9'})),daga2:()=>wmod('daga')})[o.ot];if(m){const mm=m();if(o.ot==='escudo')mm.position.set(3.5,13,-8.8);else if(o.ot==='carcaj'){mm.position.set(-4,17,3);mm.rotation.z=.4}else if(o.ot==='orbe')mm.position.set(7,17,-8);else{mm.position.set(4,9.5,-7.6);mm.rotation.z=-.9}g.add(mm)}}}
const mp2=mkPl;mkPl=function(c){const g=mp2(c);if(c===S.cls)addWeapons(g);return g};
const sy6=sync3;sync3=function(){if(PL&&R3){const sig=(S.eq.arma?S.eq.arma.wt:'-')+(S.eq.off?S.eq.off.ot:'-')+S.skin;if(PL.sig!==sig){PL.sig=sig;PL.cls=null}}sy6()};
// ---- Personajes con mejor modelo (piernas, brazos, manos, botas, pelo y rasgos propios); las armas se a\u00f1aden aparte ----
const bodyM=(cl,ac,hair,sk,lg)=>{sk=sk||'#fcd9b6';lg=lg||'#374151';return GR(P('b',lg,0,3.5,2.6,3.4,7,3.4),P('b',lg,0,3.5,-2.6,3.4,7,3.4),P('b','#1f2937',1,.8,2.6,4.2,1.6,3.8),P('b','#1f2937',1,.8,-2.6,4.2,1.6,3.8),P('b',cl,0,13,0,7.5,12,9),P('b',ac,0,8,0,8,2,9.4),P('b',cl,0,15.5,6.6,3,9,3),P('b',cl,0,15.5,-6.6,3,9,3),P('s',sk,3,10,7.6,2),P('s',sk,3,10,-7.6,2),P('s',sk,0,24,0,4.4),P('s',hair,-.8,25.2,0,4.6,3.6,4.6),EY(4,24.5,1.6,'#111827'),EY(4,24.5,-1.6,'#111827'))};
PM.guerrero=()=>GR(bodyM('#b91c1c','#6b7280','#78350f'),P('s','#9ca3af',0,19.5,7,3.2),P('s','#9ca3af',0,19.5,-7,3.2),P('s','#6b7280',0,26,0,5,3.2,5),P('b','#dc2626',-2,27.5,0,1.2,3,.8));
PM.cazador=()=>GR(bodyM('#15803d','#78350f','#78350f'),P('k','#14532d',-1,26,0,5.2,7,5.2),P('b','#166534',-5,14,0,.8,12,8));
PM.arcanista=()=>GR(bodyM('#1d4ed8','#fbbf24','#e5e7eb'),P('k','#1e3a8a',0,6,0,9,14,9),P('k','#6d28d9',0,31,0,5.5,9,5.5));
PM.paladin=()=>GR(bodyM('#2563eb','#fbbf24','#fde68a'),P('s','#fbbf24',0,19.5,7,3.4),P('s','#fbbf24',0,19.5,-7,3.4),P('s','#e5e7eb',0,25.5,0,5,3.4,5),P('b','#fbbf24',-4,13,0,.8,14,7));
PM.asesino=()=>GR(bodyM('#1f2937','#7c3aed','#111827','#fcd9b6','#111827'),P('k','#111827',-1,26,0,5,7,5),P('b','#7c3aed',2.5,23.5,0,1,2,5,{emissive:'#4c1d95'}));
PM.nigromante=()=>GR(bodyM('#3b0764','#44403c','#e7e5e4'),P('k','#1e1b4b',0,7,0,8.5,16,8.5),P('k','#1e1b4b',-1,26.5,0,5.5,8,5.5),P('s','#e7e5e4',3,10,6,1.8));
PM.monje=()=>GR(bodyM('#ea580c','#fde047','#451a03','#fcd9b6','#9a3412'),P('b','#fde047',0,26.5,0,5,1.6,5),P('b','#fcd9b6',0,15.5,6.6,3,9,3),P('b','#fcd9b6',0,15.5,-6.6,3,9,3));
// ---- Diablo 3: globos de vida, duende del tesoro y santuarios con mejora temporal ----
let GL=[];function setBuff(n,af){C.sb={n,af,t:90};C.s=calc();msg(n+': 90 s')}
const ca9=calc;calc=function(){const b=typeof C!=='undefined'&&C&&C.sb&&C.sb.t>0?C.sb.af:null;if(b){S.eq._b={slot:'pas',af:b,il:1,r:0};try{return ca9()}finally{delete S.eq._b}}return ca9()};
EVT.push(['Santuario de Fortuna',()=>setBuff('Fortuna: +80% oro, +30% EXP',[{id:'gf',v:80,t:'p'},{id:'exp',v:30,t:'p'}])],['Santuario de Frenes\u00ed',()=>setBuff('Frenes\u00ed: +30% vel. de ataque y +25% movimiento',[{id:'aspd',v:30,t:'p'},{id:'ms',v:25,t:'p'}])],['Santuario Poderoso',()=>setBuff('Poder: +40% da\u00f1o y +20% enfriamiento',[{id:'dmg',v:40,t:'p'},{id:'cdr',v:20,t:'p'}])],['Santuario Bendito',()=>setBuff('Bendici\u00f3n: regeneraci\u00f3n y +15% reducci\u00f3n de da\u00f1o',[{id:'regen',v:40,t:'f'},{id:'dr',v:15,t:'p'}])]);
VAR.goblinT=[.4,0,1.9,.9,'c','#fbbf24',0,0];EN3.goblinT=()=>tintM(EN3.goblin(),'#fbbf24',.9);NAMEV.goblinT='Duende del tesoro';
const lz11=loadZone;loadZone=function(z,f){lz11(z,f);if(z[0]==='f'&&Math.random()<.18){const e=mkT(C.x+rf(-300,300),C.y-260,'goblinT');e.hp=e.max=refDPS()*BAL.mob[0]*5;e.gob=1;e.flee=1;E.push(e);msg('Se oye el tintineo de oro... \u00a1un duende del tesoro!')}};
const k14=kill;kill=function(e){k14(e);const n=e.boss?4:e.el?2:Math.random()<.12?1:0;for(let i=0;i<n;i++)GL.push({x:e.x+rf(-24,24),y:e.y+rf(-24,24),t:14});
 if(e.gob){const il=Math.max(1,+$('ilvl').value||Le());for(let i=0;i<5;i++)lootX('jefe',il,null,0,'Duende');S.gold+=goldFor(+ZID[1]||0,3);gemDrop(Math.min(10,1+Math.floor((+$('dif').value||0)*.6)));burst(e.x,e.y,50,'#fbbf24',180);msg('\u00a1Duende derrotado! Lluvia de tesoros.')}};
const z12=zoneTick;zoneTick=function(dt){z12(dt);if(!S.adm.il)$('ilvl').value=Le();for(let i=GL.length-1;i>=0;i--){const g=GL[i];g.t-=dt;if(g.t<=0){GL.splice(i,1);continue}if(Math.hypot(g.x-C.x,g.y-C.y)<38){if(C.hp<C.max){const hb=.2+(lgOn('blood')?lgS().have.blood*.001:0);C.hp=Math.min(C.max,C.hp+C.max*hb);txt(C.x,C.y-30,'+'+Math.round(hb*100)+'% vida','#f87171');snd(700,.1,'sine',.05);GL.splice(i,1)}}}
 if(C.sb){C.sb.t-=dt;if(C.sb.t<=0){C.sb=null;C.s=calc();msg('La mejora del santuario termin\u00f3.')}}};
const d18=draw;draw=function(){d18();if(!C)return;for(const g of GL){const[a,b]=pr(g.x,g.y);cx.fillStyle='rgba(239,68,68,.35)';cx.beginPath();cx.arc(a,b-8,9,0,6.283);cx.fill();cx.fillStyle='#ef4444';cx.beginPath();cx.arc(a,b-8,5,0,6.283);cx.fill()}
 if(C.sb){cx.fillStyle='#c084fc';cx.font='bold 10px sans-serif';cx.fillText('\u2728 '+C.sb.n+' ('+Math.ceil(C.sb.t)+' s)',74,H-122)}};
const r10=render;render=function(){r10();renderJoy()};
/* ============ v26: AUDITORÍA ============ */
// Presupuesto de daño de las habilidades de ítem: antes un solo proc daba de 5 a 80 golpes normales y con 4-7 ítems el daño real era 8-50 veces el DPS calculado
var NOVAP=.15,PROCK=.22,DMGE=['explosion','chain','ring','blink','zone','blackhole','meteor','barrage','siphon','knock','summon'];
const er=m=>{if(ERR.length<200)ERR.push(m)};
// Sin afijos repetidos: la mano secundaria y las bonificaciones de habilidad duplicaban afijos del mismo tipo en un ítem
const g26=gen;gen=function(il,r,d){const it=g26(il,r,d),seen=new Map(),out=[];
 for(const a of it.af){if(a.gem||a.t===undefined||a.hid||a.v<0||a.l==='efecto único'){out.push(a);continue}
  if(!seen.has(a.id)){seen.set(a.id,a);out.push(a);continue}
  if(/^(sk|kc)\d/.test(a.id)){const f=seen.get(a.id);f.v=+(f.v+a.v).toFixed(1);continue}
  const used=new Set(it.af.map(q=>q.id).concat(out.map(q=>q.id))),c=CFG.afx.filter(x=>x.id!=='skill'&&!used.has(x.id)&&(!x.wOnly||it.slot==='arma'));
  if(c.length){const n=rollAfFrom(it,c);seen.set(n.id,n);out.push(n)}}
 it.af=out;return it};
TESTS.push(['Sin afijos repetidos en un ítem',()=>{for(let r=0;r<6;r++)for(let i=0;i<120;i++){const q=new Set();for(const a of gen(70,r,0).af){if(a.gem||a.t===undefined||a.hid||a.v<0||a.l==='efecto único')continue;if(q.has(a.id))return false;q.add(a.id)}}return true}]);
// El DPS mostrado incluye el valor esperado de los poderes al golpear (nova, disparo crítico, onda de huesos, doble empuñadura)
const ca10=calc;calc=function(){const s=ca10();const P2=s.P,ad=1+(P2.areadmg||0)/100;let ex=0;if(P2.nova)ex+=NOVAP*4*ad;if(P2.critshot)ex+=s.cc/100*2.5;if(P2.hit5)ex+=.2*1.5*ad;if(P2.dual)ex+=.35;s.dpsx=ex;s.dps*=1+ex;return s};
/* ============ v27: AFIJOS DE \u00c9LITE, ORBES DE VIDA Y PILONES DE FISURA (estilo Diablo) ============ */
let PZN=[],GLB=[];
const AFE={tele:'Teletransportador',vamp:'Vamp\u00edrico',refl:'Reflejo',cong:'Congelado',fund:'Fundido',prisn:'Prisionero',orbi:'Orbital',plag:'Plagado'},AFK=Object.keys(AFE);
// Cada \u00e9lite recibe 1-3 afijos nuevos (m\u00e1s a mayor dificultad) adem\u00e1s de Veloz/Blindado/Furioso/L\u00edder
function afeInit(e){e.afs=[];if(!e.el||e.boss)return;const d=+$('dif').value,n=Math.min(3,1+(Math.random()<.45?1:0)+(d>=6?1:0)),p=AFK.slice();for(let i=0;i<n;i++)e.afs.push(p.splice(ri(0,p.length-1),1)[0]);e.afx=[e.afx].concat(e.afs.map(k=>AFE[k])).filter(Boolean).join(' \u00b7 ')}
function afeTick(dt){const px=C.x,py=C.y;
 for(const e of E){if(e.dead||!e.el||e.boss)continue;if(e.afs===undefined)afeInit(e);if(!e.afs.length)continue;const d=Math.hypot(e.x-px,e.y-py);if(d>650)continue;
  for(const k of e.afs){
   if(k==='tele'){e.tt=(e.tt??2+Math.random()*3)-dt;if(e.tt<=0&&d>120){e.tt=5+Math.random()*3;burst(e.x,e.y,12,'#a78bfa',90);const a=Math.random()*6.28;e.x=px+Math.cos(a)*80;e.y=py+Math.sin(a)*80;burst(e.x,e.y,12,'#a78bfa',90)}}
   else if(k==='vamp'){if(d<150){e.hp=Math.min(e.max,e.hp+e.max*.03*dt);if(Math.random()<dt*8)burst(e.x,e.y,1,'#ef4444',25,1)}}
   else if(k==='cong'){e.ct=(e.ct??3)-dt;if(e.ct<=0&&d<420){e.ct=6;const a0=Math.random()*6.28;for(let j=0;j<10;j++){const a=a0+j*.628;EP.push({x:e.x,y:e.y,vx:Math.cos(a)*140,vy:Math.sin(a)*140,dmg:e.dmg*.55,life:2.2})}burst(e.x,e.y,10,'#7dd3fc',80)}}
   else if(k==='prisn'){e.pt=(e.pt??4)-dt;if(e.pt<=0&&d<300){e.pt=9;TG.push({x:px,y:py,r:34,t:.6,fx:1});TM.push({t:.6,f:()=>{if(!e.dead&&C&&C.on){C.rootT=1.4;txt(C.x,C.y-30,'\u00a1Atrapado!','#fbbf24');burst(C.x,C.y,14,'#fbbf24',60)}}})}}
   else if(k==='orbi'){e.oa=(e.oa||0)+dt*2.3;e.ob=(e.ob||0)-dt;for(let j=0;j<2;j++){const a=e.oa+j*3.1416,ox=e.x+Math.cos(a)*(e.r+28),oy=e.y+Math.sin(a)*(e.r+28);if(Math.random()<.6)burst(ox,oy,1,'#c4b5fd',8,1);if(e.ob<=0&&Math.hypot(ox-px,oy-py)<12){e.ob=.8;ouch(e.dmg*.45)}}}
   else if(k==='plag'){e.pl=(e.pl??1)-dt;if(e.pl<=0){e.pl=2.6;PZN.push({x:e.x,y:e.y,r:46,t:6,tk:0,dmg:e.dmg*.3})}}}}
 for(const z of PZN){z.t-=dt;z.tk-=dt;if(Math.random()<dt*5)burst(z.x+rf(-z.r,z.r)*.8,z.y+rf(-z.r,z.r)*.8,1,'#84cc16',10,1);if(Math.hypot(z.x-px,z.y-py)<z.r&&z.tk<=0){z.tk=.5;ouch(z.dmg)}}PZN=PZN.filter(z=>z.t>0);
 // Orbes de vida: curan el 15% de la vida m\u00e1xima y se acercan al jugador
 for(const g of GLB){g.t-=dt;const dx=px-g.x,dy=py-g.y,d=Math.hypot(dx,dy)||1;if(d<110){g.x+=dx/d*260*dt;g.y+=dy/d*260*dt}g.f=(g.f||0)-dt;if(g.f<=0){g.f=.12;burst(g.x,g.y,1,'#ef4444',14,1)}g.f2=(g.f2||0)-dt;if(g.f2<=0){g.f2=.5;TG.push({x:g.x,y:g.y,r:12,t:.3,fx:1})}if(d<16){g.t=0;const h=C.max*(.15+(lgOn('blood')?lgS().have.blood*.001:0));C.hp=Math.min(C.max,C.hp+h);txt(C.x,C.y-26,'+'+F(h),'#4ade80');burst(C.x,C.y,10,'#ef4444',70)}}GLB=GLB.filter(g=>g.t>0)}
function afeDeath(e){const n=e.afs.length,a=(typeof ZID==='string'&&+ZID[1])||0;S.gold+=Math.round(goldFor(a,.01*n));if(Math.random()<.18*n)lootX('normal',ilv(a),null,0,'\u00c9lite');
 if(e.afs.includes('fund')){const x=e.x,y=e.y,dm=e.dmg*2.2;[0,.3,.6,.9].forEach(t=>TM.push({t,f:()=>TG.push({x,y,r:90,t:.3,fx:1})}));TM.push({t:1.2,f:()=>{burst(x,y,26,'#fb923c',140);if(C&&C.on&&Math.hypot(C.x-x,C.y-y)<101)ouch(dm)}});txt(x,y-20,'\u00a1Fundido!','#fb923c')}}
const k27=kill;kill=function(e){k27(e);try{if(e.afs&&e.afs.length)afeDeath(e);}catch(x){er('muerte: '+x.message)}};
const hu27=hurt;hurt=function(e,m){const h0=e.hp;hu27(e,m);if(e.afs&&e.afs.indexOf('refl')>=0&&C&&C.on&&h0>e.hp){const now=performance.now();if(!(e.rfT>now-400)){e.rfT=now;ouch(Math.min((h0-e.hp)*.03,e.dmg*2));if(!e.rfS){e.rfS=1;txt(e.x,e.y-e.r-20,'\u00a1Reflejo!','#f472b6')}}}};
const st27=step;step=function(dt){const x0=C&&C.x,y0=C&&C.y;st27(dt);if(C&&C.on){try{afeTick(dt)}catch(x){er('afijos: '+x.message)}if(C.rootT>0){C.rootT-=dt;C.x=x0;C.y=y0}}};
const lz27=loadZone;loadZone=function(z,f){PZN=[];GLB=[];lz27(z,f)};
// ---- Pilones de Fisura: aparecen al avanzar (normal: cada 28%, extrema: cada 140 s) y dan un bonificador de 30 s ----
const PYL=[['Pil\u00f3n de Poder','#f97316',()=>setBuff('Pil\u00f3n de Poder: +60% da\u00f1o',[{id:'dmg',v:60,t:'p'}])],['Pil\u00f3n de Velocidad','#38bdf8',()=>setBuff('Pil\u00f3n de Velocidad: +40% ataque y movimiento',[{id:'aspd',v:40,t:'p'},{id:'ms',v:40,t:'p'}])],['Pil\u00f3n de Canalizaci\u00f3n','#a78bfa',()=>setBuff('Pil\u00f3n de Canalizaci\u00f3n: +60% enfriamiento',[{id:'cdr',v:60,t:'p'}])],['Pil\u00f3n Escudo','#fde047',()=>{C.sh=C.max*.8;setBuff('Pil\u00f3n Escudo: escudo y +15% reducci\u00f3n',[{id:'dr',v:15,t:'p'}])}],['Pil\u00f3n Conductor','#22d3ee',()=>{setBuff('Pil\u00f3n Conductor: rayos y +10% da\u00f1o',[{id:'dmg',v:10,t:'p'}]);for(let i=1;i<=25;i++)TM.push({t:i,f:()=>{if(C&&C.on)try{EF.chain(1.6,nearest()||{x:C.x,y:C.y})}catch(x){}}})}]];
function pylonTick(o,dt){if(!C||!C.on)return;o.py=o.py||[];o.pyN=o.pyN||0;const ext=/Extrema/.test(o.txt||''),due=ext?(900-o.t>=(o.pyN+1)*140&&o.pyN<6):(o.p>=(o.pyN+1)*28&&o.pyN<3&&!o.g);
 if(due){o.pyN++;const k=ri(0,PYL.length-1);o.py.push({x:cl(C.x+rf(-170,170),50,MW-50),y:cl(C.y+rf(-170,170),50,MH-50),k,f:0});msg('\u00a1Aparece un '+PYL[k][0]+'! T\u00f3calo para activarlo.')}
 for(const p of o.py){if(p.d)continue;p.f-=dt;if(p.f<=0){p.f=.3;TG.push({x:p.x,y:p.y,r:26,t:.35,fx:1});burst(p.x,p.y,3,PYL[p.k][1],30,1)}if(Math.hypot(p.x-C.x,p.y-C.y)<26){p.d=1;PYL[p.k][2]();if(C.sb)C.sb.t=p.k===4?26:30;msg(PYL[p.k][0]+' activado.');burst(p.x,p.y,30,PYL[p.k][1],120)}}}
const rq27=runQ;runQ=function(o){if(/Fisura/.test(o.txt||'')&&!o.zone){const t0=o.tick;o.tick=function(dt){t0(dt);try{pylonTick(o,dt)}catch(x){er('pil\u00f3n: '+x.message)}}}rq27(o)};
TESTS.push(['\u00c9lites con afijos nuevos',()=>{const e=mk(0,0,0,1);e.afs=undefined;afeInit(e);return e.afs.length>=1&&e.afs.every(k=>AFE[k])&&e.afx.indexOf(AFE[e.afs[0]])>=0}]);
/* ============ v28: FRAGMENTOS DE SANGRE, 21 HABILIDADES NUEVAS (15 POR CLASE) ============ */
// ---- Fragmentos de sangre: los sueltan \u00e9lites y jefes; Kadala los acepta para apuestas con Legendario garantizado ----
const BSC={arma:75,anillo:50,amuleto:100},bsCost=sl=>BSC[sl]||25;
const k28=kill;kill=function(e){k28(e);try{let n=0;if(e.boss)n=ri(8,12);else if(e.el)n=ri(1,2)+(e.afs?e.afs.length:0);if(n){S.bs=(S.bs|0)+n;txt(e.x,e.y-34,'+'+n+' \ud83e\ude78','#f87171')}}catch(x){er('fragmentos: '+x.message)}};
const sh28=shopP;shopP=function(){sh28();$('shopl').insertAdjacentHTML('beforeend',`<div class='m' style='margin-top:8px'>\ud83e\ude78 Fragmentos de sangre: ${S.bs|0} (los sueltan \u00e9lites y jefes). Apuesta con fragmentos: \u00edtem Legendario o mejor garantizado.</div>`+['arma','casco','pecho','guantes','botas','anillo','amuleto'].map(q=>`<button class='s sm' onclick="gambleS('${q}')">\ud83e\ude78 ${q} (${bsCost(q)})</button>`).join(''))};
function gambleS(sl){const c=bsCost(sl);if((S.bs|0)<c)return msg('Fragmentos insuficientes.');if(S.inv.length>=60)return msg('Mochila llena.');const il=Math.max(1,+$('ilvl').value||Le()),w=weights(+$('dif').value,'jefe'),t3=w[3]+w[4]+w[5];let it;
 for(let t=0;t<300;t++){const x=Math.random()*t3,r=!t3||x<w[3]?3:x<w[3]+w[4]?4:5;it=gen(il,r,0);if(it.slot===sl)break}
 it.name+=' (Kadala)';S.bs-=c;S.inv.push(it);LOG.unshift(`<span style='color:${CFG.rar[it.r].c}'>${it.name} (${CFG.rar[it.r].n})</span>`);showTab('cmb');render()}
// ---- Habilidades nuevas: 3 por clase (nivel 52, 60 y 66). Las runas gen\u00e9ricas de mec\u00e1nica (5) ya aplican a todas ----
['barrage','chain','ring','meteor','summon','blink','blackhole'].forEach(q=>{NFX['e_'+q]=(p,t,k)=>{const g=t&&t.hp?t:(nearest()||{x:C.x+30,y:C.y});EF[q](p*({barrage:1,summon:1})[q]||p*.5,g);if(k&&k.el&&g.hp)aplEl(g,k.el)}});
Object.assign(NFX,{
 pulse:(p,t,k)=>{[0,.3,.6].forEach((d,i)=>TM.push({t:d,f:()=>{const r=60+i*35;boom(C.x,C.y,r,.8*p);if(k.el)near(C.x,C.y,r).forEach(e=>aplEl(e,k.el))}}))},
 leap:(p)=>{const t=nearest(),a=t?Math.atan2(t.y-C.y,t.x-C.x):0,d=t?Math.min(260,Math.hypot(t.x-C.x,t.y-C.y)):120;for(let i=1;i<=6;i++)TM.push({t:i*.05,f:()=>{C.x=cl(C.x+Math.cos(a)*d/6,12,MW-12);C.y=cl(C.y+Math.sin(a)*d/6,12,MH-12)}});TM.push({t:.34,f:()=>{boom(C.x,C.y,100,1.8*p);near(C.x,C.y,100).forEach(e=>{e.x+=(e.x-C.x)*.25;e.y+=(e.y-C.y)*.25})}})},
 rain:(p,t,k)=>{const c=nearest()||{x:C.x,y:C.y};for(let i=0;i<14;i++)TM.push({t:i*.14,f:()=>{const x=c.x+rf(-120,120),y=c.y+rf(-120,120);boom(x,y,42,.7*p);if(k.el){const e=near(x,y,42)[0];if(e)aplEl(e,k.el)}}})},
 drain:(p,t,k)=>{const l=near(C.x,C.y,190).slice(0,5);l.forEach(e=>{hurt(e,1*p);if(k.el)aplEl(e,k.el);C.hp=Math.min(C.max,C.hp+C.max*.04)});if(l.length)txt(C.x,C.y-26,'Drenaje','#4ade80')},
 blades:(p,t,k)=>{for(let i=0;i<8;i++)TM.push({t:i*.2,f:()=>{boom(C.x,C.y,75,.45*p);if(k.el)near(C.x,C.y,75).forEach(e=>aplEl(e,k.el))}})},
 frostnova:(p)=>{boom(C.x,C.y,170,1*p);near(C.x,C.y,170).forEach(e=>aplEl(e,'ice'))}});
const NEWSK={guerrero:[['Salto Demoledor','leap',10,25,52,0],['Lluvia de Acero','e_barrage',12,30,60,0],['Onda S\u00edsmica','pulse',10,25,66,0]],
 cazador:[['Tormenta de Flechas','rain',12,30,52,0],['Disparo Rel\u00e1mpago','e_chain',6,20,60,0],['Anillo de Saetas','e_ring',8,25,66,0]],
 arcanista:[['Meteoro','e_meteor',14,35,52,'fire'],['Prisi\u00f3n Glacial','frostnova',12,30,60,'ice'],['Cadena de Rayos','e_chain',6,20,66,0]],
 paladin:[['Juicio Divino','pulse',10,30,52,0],['Convocar \u00c1ngel','e_summon',20,35,60,0],['Anillo Sagrado','e_ring',8,25,66,0]],
 asesino:[['Torbellino de Cuchillas','blades',10,25,52,'poison'],['Paso Fantasma','e_blink',8,20,60,0],['Tormenta de Dagas','rain',12,30,66,'poison']],
 nigromante:[['Drenaje Vital','drain',9,25,52,'void'],['Agujero Negro','e_blackhole',16,35,60,'void'],['Invocar Esqueletos','e_summon',20,35,66,0]],
 monje:[['Pulso de Ki','pulse',10,25,52,0],['Torbellino Celestial','blades',10,30,60,0],['Meteoro Celestial','e_meteor',14,35,66,0]]};
for(const c in NEWSK)NEWSK[c].forEach(([n,mx,cd,cost,u,el])=>POOL[c].push({n,cd,t:'buff',dur:.1,mx,c:cost,u,el,r:1}));
Object.assign(MXD,{leap:'saltas sobre el enemigo y destrozas el suelo (empuja)',e_barrage:'lluvia de proyectiles sobre el objetivo',pulse:'3 pulsos expansivos alrededor tuyo',rain:'14 impactos aleatorios sobre el objetivo',e_chain:'rayo que salta entre varios enemigos',e_ring:'anillo de proyectiles a tu alrededor',e_meteor:'un meteoro cae sobre el objetivo',frostnova:'nova helada: da\u00f1a y congela',e_summon:'invocas aliados que pelean un rato',blades:'cuchillas giran a tu alrededor 1,6 s',e_blink:'parpadeas con explosiones',drain:'drena a 5 enemigos y te cura',e_blackhole:'agujero negro que atrae y da\u00f1a'});
TESTS.push(['Nombres de habilidad únicos por clase',()=>Object.keys(POOL).every(c=>new Set(POOL[c].map(k=>k.n)).size===POOL[c].length)]);
TESTS.push(['Habilidades: 20 por clase (19 + 1 definitiva)',()=>Object.keys(POOL).every(c=>POOL[c].length===20&&POOL[c].every(k=>k.t!=='buff'||!k.mx||typeof NFX[k.mx]==='function'))]);
/* ============ v29: ZONAS SIEMPRE RECORRIBLES ============ */
// Verifica con un mapa de celdas que puertas, NPC, cofres, campamentos y enemigos sean alcanzables desde el punto de entrada; si algo queda encerrado, abre un pasillo m\u00ednimo
function reachAudit(fix){const ST=16,W=Math.ceil(MW/ST)+1,H=Math.ceil(MH/ST)+1;let changed=0,bad=[];
 for(let it=0;it<7;it++){
  const bl=new Uint8Array(W*H);
  for(const o of OB){const r=o.r+11,x0=Math.max(0,Math.floor((o.x-r)/ST)),x1=Math.min(W-1,Math.ceil((o.x+r)/ST)),y0=Math.max(0,Math.floor((o.y-r)/ST)),y1=Math.min(H-1,Math.ceil((o.y+r)/ST));for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++)if(Math.hypot(x*ST-o.x,y*ST-o.y)<r)bl[y*W+x]=1}
  for(let x=0;x<W;x++){bl[x]=1;bl[(H-1)*W+x]=1}for(let y=0;y<H;y++){bl[y*W]=1;bl[y*W+W-1]=1}
  let sx=Math.max(1,Math.min(W-2,Math.round(C.x/ST))),sy=Math.max(1,Math.min(H-2,Math.round(C.y/ST)));
  if(bl[sy*W+sx]){let f=0;for(let r=1;r<20&&!f;r++)for(let dy=-r;dy<=r&&!f;dy++)for(let dx=-r;dx<=r;dx++){const x=sx+dx,y=sy+dy;if(x>0&&y>0&&x<W-1&&y<H-1&&!bl[y*W+x]){sx=x;sy=y;f=1;break}}if(f&&fix){C.x=sx*ST;C.y=sy*ST}}
  const seen=new Uint8Array(W*H),q=new Int32Array(W*H);let qh=0,qt=0;q[qt++]=sy*W+sx;seen[sy*W+sx]=1;
  while(qh<qt){const c=q[qh++],cx=c%W,cy=(c/W|0);for(let d=0;d<4;d++){const nx=cx+(d===0)-(d===1),ny=cy+(d===2)-(d===3);if(nx<0||ny<0||nx>=W||ny>=H)continue;const k=ny*W+nx;if(seen[k]||bl[k])continue;seen[k]=1;q[qt++]=k}}
  const reach=(x,y,t)=>{const r=Math.ceil(t/ST),cx=Math.round(x/ST),cy=Math.round(y/ST);for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++){const a=cx+dx,b=cy+dy;if(a<0||b<0||a>=W||b>=H)continue;if(seen[b*W+a]&&Math.hypot(a*ST-x,b*ST-y)<=t)return 1}return 0};
  const T=[];DR.forEach(d=>T.push([d.x,d.y,30,'puerta '+d.to]));NP.forEach(n=>T.push([n.x,n.y,32,'NPC '+n.id]));CH.forEach(c=>T.push([c.x,c.y,30,'cofre']));((Q&&Q.mk)||[]).forEach(m=>T.push([m.x,m.y,40,'campamento']));E.forEach(e=>{if(!e.dead)T.push([e.x,e.y,40,'enemigo'])});(typeof VT!=='undefined'?VT:[]).forEach(v=>{if(!v.d)T.push([v.x,v.y,34,'cripta'])});
  bad=T.filter(t=>!reach(t[0],t[1],t[2]));
  if(!bad.length||!fix)return{bad,changed};
  let n=0;for(const t of bad){if(n++>60)break;let bd=1e18,bx=0,by=0;for(let i=0;i<qt;i+=2){const c=q[i],x=(c%W)*ST,y=((c/W)|0)*ST,d=(x-t[0])**2+(y-t[1])**2;if(d<bd){bd=d;bx=x;by=y}}
   const ax=t[0],ay=t[1],dx=bx-ax,dy=by-ay,L2=dx*dx+dy*dy||1,b0=OB.length;
   OB=OB.filter(o=>{if(o.k===2||o.gate)return true;const u=Math.max(0,Math.min(1,((o.x-ax)*dx+(o.y-ay)*dy)/L2));return Math.hypot(o.x-(ax+dx*u),o.y-(ay+dy*u))>=o.r+14});changed+=b0-OB.length}}
 return{bad,changed}}
const lz29=loadZone;loadZone=function(z,f){lz29(z,f);RIV=null;if(Q)Q.rv=null;if(z[0]==='i')return;try{if(z[0]==='f')riverGen(z);const r=reachAudit(true);if(r.changed||z[0]==='f'){obGrid();rebuild3()}}catch(x){er('alcanzable: '+x.message)}};
/* ============ v25: PUERTAS Y PUEBLO COHERENTES, INTERIORES CON VIDA, MODELOS ORG\u00c1NICOS ============ */
// ---- Los NPC viven dentro de sus casas: Herrer\u00eda (herrero y armero), Tienda (mercader y joyero), Gremio (tabl\u00f3n y cocinero), Templo (gu\u00eda y sacerdote) ----
INT[0][2]=[INT[0][2],{id:'armero',n:'Armero',x:250,y:330,pn:'npc',c:'#94a3b8'}];INT[1][2]=[INT[1][2],{id:'joyero',n:'Joyero',x:260,y:200,pn:'joy',c:'#22d3ee'}];INT[2][2]=[INT[2][2],{id:'cocinero',n:'Cocinero',x:200,y:200,pn:'npc',c:'#fb923c'}];INT[3][2]=[INT[3][2],{id:'sacerdote',n:'Sacerdote',x:470,y:210,pn:'npc',c:'#f8fafc'}];
INT[0][1].push(['table',200,330,22],['barrel',560,340,12],['crate',90,330,14]);INT[1][1].push(['lamp',60,60,4],['lamp',700,60,4],['crate',560,110,14]);INT[2][1].push(['bench',430,350,20],['barrel',650,360,14],['banner',380,70,2],['lamp',60,60,4]);INT[3][1].push(['lamp',60,60,4],['lamp',700,60,4],['banner',200,70,1],['banner',560,70,3]);
TUT[2]='Entra a una casa del pueblo (Herrer\u00eda, Tienda, Gremio o Templo) y habla con su NPC (E)';
pn.insertAdjacentHTML('beforeend',"<section data-tab='npc'><h2 id='npct'></h2><div id='npcl'></div></section>");
const price=()=>Math.round(300*(1+Le()/10));
const NPCM={armero:['Armero',[['Afilar arma','+15% da\u00f1o durante 90 s',()=>setBuff('Arma afilada: +15% da\u00f1o',[{id:'dmg',v:15,t:'p'}]),1],['Templar armadura','+15% armadura y +10% reducci\u00f3n de da\u00f1o, 90 s',()=>setBuff('Armadura templada',[{id:'armorpct',v:15,t:'p'},{id:'dr',v:10,t:'p'}]),1]]],
 cocinero:['Cocinero',[['Estofado de la casa','+25% vida m\u00e1xima y regeneraci\u00f3n, 90 s',()=>setBuff('Estofado: +25% vida',[{id:'hp',v:25,t:'p'},{id:'regen',v:30,t:'f'}]),1],['Asado de jabal\u00ed','+25% da\u00f1o cr\u00edtico y +10% da\u00f1o, 90 s',()=>setBuff('Asado: +25% cr\u00edtico',[{id:'critdmg',v:25,t:'p'},{id:'dmg',v:10,t:'p'}]),1],['T\u00e9 de hierbas','+20% enfriamiento y +15% movimiento, 90 s',()=>setBuff('T\u00e9: +20% enfriamiento',[{id:'cdr',v:20,t:'p'},{id:'ms',v:15,t:'p'}]),1]]],
 sacerdote:['Sacerdote',[['Bendici\u00f3n menor','Gratis: te cura del todo y +10% reducci\u00f3n de da\u00f1o, 90 s',()=>{C.hp=C.max;setBuff('Bendici\u00f3n menor',[{id:'dr',v:10,t:'p'}])},0],['Bendici\u00f3n mayor','+30% EXP y +20% oro, 120 s',()=>{setBuff('Bendici\u00f3n mayor',[{id:'exp',v:30,t:'p'},{id:'gf',v:20,t:'p'}]);C.sb.t=120},1]]]};
function renderNpc(){const m=NPCM[NEAR&&NEAR.id];if(!m){$('npct').textContent='\u2014';$('npcl').innerHTML='';return}$('npct').textContent=m[0];$('npcl').innerHTML=`<div class='m'>Oro: ${F(S.gold)}</div>`+m[1].map((x,i)=>`<div class='row'><span><b>${x[0]}</b><br><span class='m'>${x[1]}${x[3]?' \u00b7 '+F(price())+' oro':''}</span></span><button class='sm' onclick="npcBuy(${i})">Obtener</button></div>`).join('')}
function npcBuy(i){const x=NPCM[NEAR.id][1][i];if(x[3]){if(S.gold<price())return msg('Oro insuficiente.');S.gold-=price()}x[2]();renderNpc();render()}
const st3=showTab;showTab=function(t){st3(t);if(t==='npc')renderNpc()};
// ---- Modelos org\u00e1nicos: elipsoides, cilindros c\u00f3nicos y extremidades articuladas (adi\u00f3s a las cajas) ----
const BL=(x,y,z,a,b,c2,col,o)=>P('s',col,x,y,z,a,b,c2,o),eye=(x,y,z,c)=>BL(x,y,z,1.1,1.1,1.1,c||'#ef4444',{emissive:c||'#ef4444'});
function LB(a,b,r,col,o){const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L=Math.hypot(dx,dy,dz)||1,m=new THREE.Mesh(G3.c,MT(col,o));m.position.set((a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2);m.scale.set(r,L,r);m.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),new THREE.Vector3(dx/L,dy/L,dz/L));return m}
function hum(o){const s=o.skin||'#fcd9b6',cl=o.cloth,lg=o.legs||'#374151',bt=o.boots||'#1f2937',g=new THREE.Group(),add=(...a)=>a.forEach(m=>g.add(m));
 for(const z of[1,-1])add(LB([0,9,2.4*z],[1,5,2.6*z],2,lg),LB([1,5,2.6*z],[1.6,1.4,2.8*z],1.6,lg),BL(2.4,1,2.8*z,3.2,1.4,2,bt),LB([0,18.6,5.4*z],[1,14,7*z],1.7,cl),LB([1,14,7*z],[3,10.8,7.4*z],1.45,o.bare?s:cl),BL(3.2,10.2,7.5*z,1.9,1.9,1.9,s));
 add(BL(0,9.5,0,4.6,2.8,4.8,lg),P('u',cl,0,14.5,0,5.3,10,4.5),BL(0,19,0,5.2,2.2,4.8,cl),LB([0,19.5,0],[0,22,0],1.4,s),BL(0,24.6,0,3.9,4.3,3.7,s),BL(3.4,24,0,1,.8,.8,s),BL(3,25,1.4,.55,.55,.55,'#111827'),BL(3,25,-1.4,.55,.55,.55,'#111827'));
 if(o.hair)add(BL(-.8,25.9,0,4,3.3,3.9,o.hair));if(o.belt)add(P('c',o.belt,0,9.8,0,4.9,1.4,4.9));return g}
const X=(m,...a)=>{a.forEach(x=>m.add(x));return m};
PM.guerrero=()=>X(hum({cloth:'#b91c1c',legs:'#44403c',hair:'#78350f',belt:'#78350f'}),BL(0,19.6,6.3,3.4,2.6,3.4,'#9ca3af'),BL(0,19.6,-6.3,3.4,2.6,3.4,'#9ca3af'),P('u','#9ca3af',0,15,0,5.7,6,4.9),BL(0,26,0,4.5,3,4.4,'#6b7280'),P('k','#dc2626',-1,29.5,0,1.2,4,.8),P('b','#7f1d1d',-4.8,14,0,.7,14,8));
PM.cazador=()=>X(hum({cloth:'#15803d',hair:'#78350f',belt:'#78350f'}),P('k','#14532d',-.8,27.5,0,5.2,7,5.2),P('b','#166534',-4.8,14,0,.7,13,8),BL(0,19.8,0,4,1.5,4,'#a16207'));
PM.arcanista=()=>X(hum({cloth:'#1d4ed8',legs:'#1e3a8a',hair:'#e5e7eb',boots:'#1e3a8a'}),P('k','#1e40af',0,6,0,8.5,14,8.5),P('k','#6d28d9',0,32,0,5.2,9,5.2),P('c','#5b21b6',0,28.2,0,6.6,.8,6.6),BL(2.6,21,0,2,3.4,2.6,'#e5e7eb'));
PM.paladin=()=>X(hum({cloth:'#2563eb',hair:'#fde68a',belt:'#fbbf24'}),BL(0,19.6,6.3,3.6,2.8,3.6,'#fbbf24'),BL(0,19.6,-6.3,3.6,2.8,3.6,'#fbbf24'),P('u','#e5e7eb',0,15,0,5.8,6,5),BL(0,26,0,4.5,3,4.4,'#e5e7eb'),P('b','#1d4ed8',3.8,9,0,.5,10,6),P('b','#fbbf24',-4.8,14,0,.6,14,8),(m=>{m.rotation.x=Math.PI/2;return m})(P('t','#fde047',0,32,0,3.5,3.5,3.5,{emissive:'#fbbf24'})));
PM.asesino=()=>X(hum({cloth:'#1f2937',legs:'#111827',hair:'#111827',boots:'#111827'}),P('k','#111827',-.8,27.5,0,5,7,5),BL(3,23.6,0,1.3,1.9,3.4,'#111827'),BL(0,19.6,0,4.2,1.4,4.2,'#7c3aed',{emissive:'#4c1d95'}),P('c','#4c1d95',0,9.8,0,4.9,1.3,4.9));
PM.nigromante=()=>X(hum({cloth:'#3b0764',legs:'#1e1b4b',hair:'#e7e5e4'}),P('k','#1e1b4b',0,7,0,8.4,15,8.4),P('k','#1e1b4b',-.8,27.5,0,5.2,8,5.2),BL(3.8,10,0,1.8,1.8,1.5,'#e7e5e4'),BL(0,19.6,6.3,2.8,2.8,2.8,'#e7e5e4'),BL(0,19.6,-6.3,2.8,2.8,2.8,'#e7e5e4'),eye(3.4,24.8,1.4,'#22c55e'),eye(3.4,24.8,-1.4,'#22c55e'));
PM.monje=()=>X(hum({cloth:'#ea580c',legs:'#9a3412',bare:true,belt:'#fde047'}),P('c','#fde047',0,26.8,0,4.1,1.2,4.1),LB([1,14,7],[3,10.8,7.4],1.7,'#fef3c7'),LB([1,14,-7],[3,10.8,-7.4],1.7,'#fef3c7'),P('b','#c2410c',3.6,9,0,.5,9,5));
EN3.goblin=()=>{const g=GR(BL(0,10,0,6,7,5.5,'#65a30d'),BL(1,19.5,0,5.4,5,5,'#84cc16'),P('k','#84cc16',0,22.5,6.4,1.5,7,1.2),P('k','#84cc16',0,22.5,-6.4,1.5,7,1.2),eye(5,20.5,2.2),eye(5,20.5,-2.2),BL(5.4,18.3,0,1.4,1,3,'#fef3c7'),P('b','#78350f',2,7.4,0,5,3,6));for(const z of[1,-1])g.add(LB([0,12,5.2*z],[2,9,7*z],1.5,'#65a30d'),LB([0,5,2.2*z],[1,.8,2.4*z],1.6,'#4d7c0f'),BL(1.8,.7,2.6*z,2.6,1.2,1.8,'#3f6212'));g.add(LB([3,9.5,7],[8,18,9],1,'#78350f'),BL(8.6,19.2,9.2,2.6,2.6,2.6,'#92400e'));return g};
EN3.wolf=()=>{const g=GR(BL(0,10,0,11,6.5,6,'#78716c'),BL(7,11,0,6,6,5.5,'#78716c'),BL(13,12.5,0,5,4.3,4.3,'#a8a29e'),BL(17.8,11.5,0,3.8,2.4,2.4,'#57534e'),BL(21,11.8,0,1,.9,.9,'#111827'),P('k','#78716c',12,17,2.4,1.3,4,1),P('k','#78716c',12,17,-2.4,1.3,4,1),eye(15.5,14,2.2,'#fde047'),eye(15.5,14,-2.2,'#fde047'),LB([-9,11,0],[-17,15,0],1.6,'#78716c'),LB([-17,15,0],[-20,19,0],1,'#a8a29e'));for(const[x,z]of[[6,3],[6,-3],[-6,3],[-6,-3]])g.add(LB([x,8,z],[x+1,4,z],2,'#57534e'),LB([x+1,4,z],[x+1.5,.8,z],1.5,'#57534e'),BL(x+2.4,.8,z,2.2,1,1.6,'#44403c'));return g};
EN3.archer=()=>X(hum({cloth:'#a8a29e',legs:'#57534e',hair:'#44403c'}),P('k','#78716c',-.8,27,0,5,6,5),P('t','#92400e',8,13,-7,9,9,9),BL(0,19.8,0,4,1.4,4,'#44403c'));
EN3.ogre=()=>{const g=GR(BL(0,13,0,10,11,9.5,'#a16207'),BL(3,28,0,5.2,4.8,4.8,'#ca8a04'),BL(0,10,0,10.4,5,9.9,'#92400e'),eye(7.4,29.5,2.2,'#fde047'),eye(7.4,29.5,-2.2,'#fde047'),P('k','#fef3c7',7.5,25,2.6,.8,3,.8),P('k','#fef3c7',7.5,25,-2.6,.8,3,.8));for(const z of[1,-1])g.add(LB([0,22,9*z],[2,15,12*z],3.2,'#a16207'),BL(3,12.5,12.4*z,3.6,3.6,3.6,'#ca8a04'),LB([0,5,4*z],[1,.8,4.2*z],3.4,'#92400e'),BL(2.6,.8,4.4*z,4.4,1.6,3.2,'#713f12'));g.add(LB([3,12,12],[7,26,15],1.6,'#44403c'),BL(7.6,27.6,15.2,4.4,4.4,4.4,'#57534e'));return g};
EN3.spider=()=>{const g=GR(BL(0,7,0,5.5,4,5.5,'#292524'),BL(-8,8,0,8,6.5,7,'#1c1917'),BL(6,7,0,3.5,3.2,3.4,'#292524'),eye(9,8,1.4),eye(9,8,-1.4),eye(9.4,6.5,.7),eye(9.4,6.5,-.7));for(let i=0;i<4;i++)for(const z of[1,-1]){const x=3-i*3.2;g.add(LB([x,7,2*z],[x+i*.8-1,15,6*z],.8,'#1c1917'),LB([x+i*.8-1,15,6*z],[x+(i-1.5)*4,.8,12*z],.7,'#292524'))}return g};
EN3.bat=()=>{const g=GR(BL(0,16,0,3.8,5,3.8,'#4c1d95'),BL(2.5,21,0,3.2,3,3,'#5b21b6'),P('k','#4c1d95',2,24,1.8,.9,3.6,.8),P('k','#4c1d95',2,24,-1.8,.9,3.6,.8),eye(5,21.6,1.4,'#fde047'),eye(5,21.6,-1.4,'#fde047'));for(const z of[1,-1])g.add(LB([0,18,2*z],[-1,24,9*z],.9,'#4c1d95'),LB([-1,24,9*z],[-3,20,19*z],.8,'#4c1d95'),BL(-2,18.5,9.5*z,3,.5,8.5,'#6d28d9'),BL(-3,16.5,6*z,3.5,.4,5,'#7c3aed'));return g};
EN3.skeleton=()=>{const g=GR(LB([0,9,0],[0,20,0],.9,'#d6d3d1'),BL(0,24,0,4.2,4.4,3.9,'#f5f5f4'),BL(2.6,21.5,0,2.6,1.2,2.2,'#e7e5e4'),eye(3.4,25,1.5,'#ef4444'),eye(3.4,25,-1.5,'#ef4444'),BL(0,8,0,4,2,3.6,'#d6d3d1'));for(let i=0;i<4;i++)g.add(BL(0,13+i*2.2,0,3.8-.3*i,.7,3.4-.2*i,'#e7e5e4'));for(const z of[1,-1])g.add(LB([0,19,4.4*z],[1,14,6.4*z],.9,'#e7e5e4'),LB([1,14,6.4*z],[3,10.8,7*z],.8,'#e7e5e4'),LB([0,8,2*z],[1,4.4,2.4*z],1.1,'#e7e5e4'),LB([1,4.4,2.4*z],[1.4,.8,2.6*z],1,'#e7e5e4'),BL(2.2,.8,2.8*z,2.4,1,1.5,'#d6d3d1'));g.add(LB([3,10.8,7],[9,16,9],.7,'#9ca3af'),BL(9.6,16.6,9.2,1.4,1.4,1.4,'#6b7280'));return g};
EN3.mage=()=>X(hum({cloth:'#4338ca',legs:'#312e81',hair:'#e5e7eb'}),P('k','#4338ca',0,6,0,8.5,14,8.5),P('k','#312e81',0,32,0,5,9,5),P('c','#1e1b4b',0,28.2,0,6.4,.8,6.4),LB([5,9,7],[8,32,7],.8,'#78350f'),BL(8.2,33,7,3.2,3.2,3.2,'#a5b4fc',{emissive:'#6366f1'}));
EN3.ghost=()=>{const g=GR(BL(0,19,0,7,8,6.5,'#bae6fd',{transparent:true,opacity:.7}),BL(0,12,0,7.4,6,6.8,'#bae6fd',{transparent:true,opacity:.6}),BL(0,6,0,6,5,5.5,'#bae6fd',{transparent:true,opacity:.5}),BL(.6,1.5,0,4.5,3,4,'#bae6fd',{transparent:true,opacity:.4}),BL(5.5,20,2.6,1.7,2.4,1.1,'#0f172a'),BL(5.5,20,-2.6,1.7,2.4,1.1,'#0f172a'));for(const z of[1,-1])g.add(LB([0,19,6.5*z],[3,13,9*z],1.4,'#bae6fd',{transparent:true,opacity:.6}));return g};
EN3.golem=()=>{const g=GR(P('d','#78716c',0,15,0,8.4,9.5,7),P('d','#a8a29e',2,28,0,4.8,4.4,4.6),BL(5,29,2,1,1,1,'#22d3ee',{emissive:'#22d3ee'}),BL(5,29,-2,1,1,1,'#22d3ee',{emissive:'#22d3ee'}),BL(6.8,15,0,1.2,3.6,3.6,'#22d3ee',{emissive:'#22d3ee'}),P('d','#6b7280',0,23,0,6,3,5.4));for(const z of[1,-1])g.add(P('d','#6b7280',0,23,9*z,4,3.6,3.6),LB([0,22,9*z],[2,14,12*z],3.4,'#78716c'),P('d','#57534e',3,10.5,12.5*z,4.4,4.4,4.4),LB([0,6,4.4*z],[1,1,4.6*z],3.6,'#6b7280'),P('d','#57534e',2,1.5,4.8*z,4.6,2.4,3.4));return g};
EN3.imp=()=>{const g=GR(BL(0,9,0,4.5,6,4,'#dc2626'),BL(1.5,17,0,4.2,4,3.8,'#ef4444'),P('k','#fde047',1.5,22.5,2.8,.9,4.2,.9),P('k','#fde047',1.5,22.5,-2.8,.9,4.2,.9),eye(5,17.8,1.8,'#fde047'),eye(5,17.8,-1.8,'#fde047'),LB([-3,6,0],[-8,3,0],.9,'#dc2626'),LB([-8,3,0],[-11,8,0],.8,'#dc2626'),P('k','#7f1d1d',-11.5,9,0,1.8,3,1));for(const z of[1,-1])g.add(LB([0,11,3.6*z],[1,8,5.4*z],1.1,'#dc2626'),LB([0,4,1.8*z],[1,.8,2*z],1.2,'#b91c1c'),LB([-1,12,2*z],[-4,17,9*z],.7,'#7f1d1d'),BL(-3.5,14,7*z,2.5,.4,5,'#991b1b'));return g};
EN3.slime=()=>GR(BL(0,6,0,10,7.5,10,'#22c55e',{transparent:true,opacity:.78}),BL(0,5.5,0,3.6,3.2,3.6,'#14532d'),BL(6.5,9,3,1.9,1.9,1.9,'#f8fafc'),BL(6.5,9,-3,1.9,1.9,1.9,'#f8fafc'),BL(7.9,9,3,.9,.9,.9,'#111827'),BL(7.9,9,-3,.9,.9,.9,'#111827'),BL(-3,10.5,-4,1.6,1,1.2,'#bbf7d0',{transparent:true,opacity:.7}));
EN3.grunt=EN3.goblin;EN3.rusher=EN3.wolf;EN3.arq=EN3.archer;EN3.brute=EN3.ogre;
/* ============ v29b: NPC CON MODELO, MOBILIARIO 2D CON \u00cdCONOS, TEXTO AJUSTADO ============ */
function fitTxt(t,x,y,mw){let f=11;cx.font=f+'px sans-serif';while(f>8&&cx.measureText(t).width>mw){f--;cx.font=f+'px sans-serif'}if(cx.measureText(t).width>mw){while(t.length>8&&cx.measureText(t+'\u2026').width>mw)t=t.slice(0,-1);t+='\u2026'}cx.fillText(t,x,y);cx.font='11px sans-serif'}
const FKE={forge:'\ud83d\udd25',anvil:'\u2692\ufe0f',rack:'\u2694\ufe0f',barrel:'\ud83d\udee2\ufe0f',table:'\ud83c\udf7d\ufe0f',crate:'\ud83d\udce6',shelf:'\ud83d\udcda',counter:'\ud83d\udcb0',fire:'\ud83d\udd25',board:'\ud83d\udcdc',bench:'\ud83e\ude91',altar:'\u26ea',candle:'\ud83d\udd6f\ufe0f',pillar:'\ud83c\udfdb\ufe0f',lamp:'\ud83c\udfee',banner:'\ud83d\udea9',hay:'\ud83c\udf3e',fountain:'\u26f2',well:'\ud83e\udea3'};
const dob29=drawOb;drawOb=function(o,B){const[p,q]=pr(o.x,o.y);
 if(o.fk==='rug'){cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='#7f1d1d';cx.globalAlpha=.55;cx.beginPath();cx.ellipse(p,q,56,28,0,0,6.283);cx.fill();cx.restore();return}
 const e=FKE[o.fk];if(!e)return dob29(o,B);const sz=Math.max(16,o.r*1.7+10);cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='rgba(0,0,0,.3)';cx.beginPath();cx.ellipse(p,q,Math.max(6,o.r),Math.max(3,o.r*.5),0,0,6.283);cx.fill();cx.font=sz+'px sans-serif';cx.textAlign='center';cx.textBaseline='bottom';cx.fillText(e,p,q+sz*.15);cx.restore()};
// NPC sin modelo propio: ahora tienen figura humana con su oficio (antes eran una esfera morada)
const an29=addNpc;addNpc=function(n){const M={
 mapa:()=>X(hum({cloth:'#6d28d9',legs:'#4c1d95',hair:'#e5e7eb'}),P('k','#5b21b6',-.8,27.5,0,5.2,7,5.2),P('b','#fde68a',9,12,8,.6,9,7)),
 joyero:()=>X(hum({cloth:'#0e7490',legs:'#164e63',hair:'#44403c',belt:'#fbbf24'}),BL(6,12,7,2,2,2,'#22d3ee',{emissive:'#06b6d4'}),BL(0,19.6,0,4.4,1.6,4.4,'#fbbf24')),
 armero:()=>X(hum({cloth:'#78716c',legs:'#44403c',hair:'#292524',belt:'#78350f'}),P('u','#a16207',2.4,13,0,4.6,7,5),LB([3,11,7],[9,19,9],.9,'#78350f'),BL(9.6,20,9.2,2.6,2.2,2.2,'#9ca3af')),
 cocinero:()=>X(hum({cloth:'#f8fafc',legs:'#475569',hair:'#78350f',belt:'#e5e7eb'}),P('c','#f8fafc',0,29.5,0,3.6,4.6,3.6),BL(0,31.6,0,4.2,2,4.2,'#f8fafc'),BL(8,10.5,0,3.4,2.2,3.4,'#44403c')),
 sacerdote:()=>X(hum({cloth:'#f1f5f9',legs:'#e2e8f0',hair:'#e5e7eb',boots:'#a16207'}),P('k','#f8fafc',0,6,0,8.4,14,8.4),P('b','#fbbf24',3.9,12,0,.5,14,3),LB([6,2,-8],[6,30,-8],.7,'#a16207'),BL(6,31,-8,2,2,2,'#fde047',{emissive:'#f59e0b'}))};
 if(!M[n.id])return an29(n);const g=M[n.id]();g.position.set(n.x,0,n.y);g.rotation.y=-Math.atan2(MH/2-n.y,MW/2-n.x);return g};
const NPE={herrero:'\u2692\ufe0f',mercader:'\ud83d\uded2',tablon:'\ud83d\udcdc',mapa:'\ud83d\uddfa\ufe0f',joyero:'\ud83d\udc8e',armero:'\ud83d\udee1\ufe0f',cocinero:'\ud83c\udf72',sacerdote:'\u271d\ufe0f'};
const lz29b=loadZone;loadZone=function(z,f){lz29b(z,f);NP.forEach(n=>{const e=NPE[n.id];if(e&&n.n.indexOf(e)!==0)n.n=e+' '+n.n})};
/* ============ v29c: \u00cdCONOS DE HABILIDAD Y C\u00d3DICE ============ */
function skIcon(k){const n=k.n.toLowerCase(),by=[[/meteor/,'\u2604\ufe0f'],[/rayo|rel.mpago|trueno/,'\u26a1'],[/flecha|saeta|arco|disparo/,'\ud83c\udff9'],[/escudo|barrera|muro/,'\ud83d\udee1\ufe0f'],[/curar|sanar|recuper|bendic|luz|divin|juicio|ngel/,'\u2728'],[/grito|rugido|furia|llamada/,'\ud83d\udce3'],[/torbellino|giro|cuchilla|patada/,'\ud83c\udf2a\ufe0f'],[/salto|carga|embest|paso|parpadeo|rodar/,'\ud83d\udca8'],[/trampa|baliza/,'\ud83e\udea4'],[/invoc|convoc|esqueleto|t.tem|torreta/,'\ud83d\udc80'],[/drenaje|sif.n|vital|sangre/,'\ud83e\ude78'],[/agujero|vac.o|sombr/,'\ud83d\udd73\ufe0f'],[/nova|pulso|onda|s.smic|golpe/,'\ud83d\udca5'],[/fuego|bola|llama/,'\ud83d\udd25'],[/hielo|glacial|escarcha/,'\u2744\ufe0f'],[/daga|lanza|pu.al/,'\ud83d\udde1\ufe0f'],[/pu.o|ki\b|palma/,'\ud83d\udc4a'],[/veneno|plaga|peste/,'\u2620\ufe0f']];
 for(const[r,e]of by)if(r.test(n))return e;return({fire:'\ud83d\udd25',ice:'\u2744\ufe0f',poison:'\u2620\ufe0f',void:'\ud83c\udf00'})[k.el]||k.n[0]}
const AFD={tele:'aparece de golpe a tu lado cada 5-8 s',vamp:'se cura mientras est\u00e1s cerca (menos de 150)',refl:'te devuelve parte del da\u00f1o que le haces',cong:'lanza un anillo de 10 proyectiles cada 6 s',fund:'al morir explota tras un aviso de 1,2 s',prisn:'te inmoviliza 1,4 s (con aviso previo)',orbi:'dos orbes giran a su alrededor y queman al tocarlos',plag:'deja charcos de veneno de 6 s'};
$('kb').insertAdjacentHTML('beforeend',"<button class='s sm' onclick=\"showTab('cod')\">\ud83d\udcd6</button>");
pn.insertAdjacentHTML('beforeend',"<section data-tab='cod'><h2>\ud83d\udcd6 C\u00f3dice</h2><div id='codl'></div></section>");
function renderCod(){$('codl').innerHTML=`<b>\u00c9lites</b><div class='m'>Llevan un afijo base (Veloz, Blindado, Furioso, L\u00edder) y de 1 a 3 afijos nuevos. M\u00e1s afijos = m\u00e1s oro, m\u00e1s chance de bot\u00edn y m\u00e1s fragmentos.</div>`+Object.keys(AFE).map(k=>`<div class='row'><span><b>${AFE[k]}</b><br><span class='m'>${AFD[k]}</span></span></div>`).join('')+
 `<b>Globos de vida \ud83d\udd34</b><div class='m'>Los sueltan \u00e9lites (2), jefes (4) y enemigos comunes (12%). Curan el 20% de tu vida m\u00e1xima (m\u00e1s con la Piedra de Sangre) y duran 14 s. Para recoger uno, camina sobre \u00e9l.</div>
 <b>Fragmentos de sangre \ud83e\ude78</b><div class='m'>Los sueltan \u00e9lites (1-2, m\u00e1s uno por afijo) y jefes (8-12). Kadala los acepta: \u00edtem Legendario o mejor garantizado. Tienes ${S.bs|0}.</div>
 <b>Pilones de Fisura</b><div class='m'>Aparecen durante la Fisura (normal: cada 28%, extrema: cada 140 s). Cam\u00ednalos para activarlos, duran unos 30 s.</div>`+PYL.map(q=>`<div class='row'><span style='color:${q[1]}'><b>${q[0]}</b></span></div>`).join('')+
 `<b>Valor Nefalem</b><div class='m'>Cada \u00e9lite o jefe que derrotas suma una carga (m\u00e1x. 5, dura 2 min): +8% EXP, +8% oro y m\u00e1s chance de bot\u00edn Legendario o mejor por carga. Se pierde al morir.</div><b>Gemas legendarias \ud83d\udc8e</b><div class='m'>Caen al completar Fisuras. Se equipan en 3 ranuras (niveles 20, 40 y 60) y se mejoran con oro en el Joyero hasta rango 100.</div><b>Habilidades</b><div class='m'>Cada clase tiene 20 habilidades (las \u00faltimas se desbloquean entre los niveles 52 y 68) y una definitiva de nivel 70 con enfriamiento de 90 s. Se asignan a la barra desde la pesta\u00f1a Personaje.</div>
 <b>Pueblo</b><div class='m'>\u2692\ufe0f Herrer\u00eda: herrero y armero (mejoras temporales). \ud83d\uded2 Tienda: mercader y joyero. \ud83d\udcdc Gremio: misiones y cocinero (comidas). \u271d\ufe0f Templo: gu\u00eda de caminos y sacerdote (bendiciones).</div>`}
const st4=showTab;showTab=function(t){st4(t);if(t==='cod')renderCod()};
/* ============ v30: VALOR NEFALEM, GEMAS LEGENDARIAS Y MODELOS 3D DE PILONES Y ORBES ============ */
// ---- Valor Nefalem: cada \u00e9lite o jefe suma 1 carga (m\u00e1x. 5, dura 2 min): +8% EXP, +8% oro y mejor chance de rarezas altas por carga ----
var NV={n:0,t:0};const nvTxt=()=>(NV.n?' \u00b7 Valor \u00d7'+NV.n:'')+(S.key?' \u00b7 \ud83d\udddd\ufe0f'+S.key:'');
const k30=kill;kill=function(e){k30(e);try{if(e.el||e.boss){NV.n=Math.min(5,NV.n+1);NV.t=120;C.s=calc()}}catch(x){er('valor: '+x.message)}};
const st30=step;step=function(dt){st30(dt);if(NV.n&&C){if(C.dead)NV.n=0;else if((NV.t-=dt)<=0)NV.n=0;if(!NV.n){try{C.s=calc()}catch(x){}msg('Valor Nefalem terminado.')}}};
const w30=weights;weights=function(d,src){const w=w30(d,src);if(NV.n)for(let i=3;i<w.length;i++)w[i]*=1+.06*NV.n;return w};
const ca30=calc;calc=function(){if(NV.n){S.eq._nv={slot:'pas',af:[{id:'exp',v:8*NV.n,t:'p'},{id:'gf',v:8*NV.n,t:'p'}],il:1,r:0};try{return ca30()}finally{delete S.eq._nv}}return ca30()};
// ---- Gemas legendarias: 3 ranuras (niveles 20/40/60), rango m\u00e1x. 100, se obtienen en Fisuras y se mejoran con oro en el Joyero ----
const LGS=[['bane','Azote de los Poderosos','#ef4444',r=>[{id:'kd',v:8+.6*r,t:'p'}],r=>'+'+(8+.6*r).toFixed(0)+'% da\u00f1o a \u00e9lites y jefes'],
 ['vigor','Vigor Indomable','#3b82f6',r=>[{id:'hp',v:5+.25*r,t:'p'},{id:'dr',v:.05*r,t:'p'}],r=>'+'+(5+.25*r).toFixed(0)+'% vida y +'+(.05*r).toFixed(1)+'% reducci\u00f3n de da\u00f1o'],
 ['storm','Furia Tormentosa','#fde047',r=>[{id:'aspd',v:6+.3*r,t:'p'},{id:'critdmg',v:10+.8*r,t:'p'}],r=>'+'+(6+.3*r).toFixed(0)+'% vel. de ataque y +'+(10+.8*r).toFixed(0)+'% da\u00f1o cr\u00edtico'],
 ['blood','Piedra de Sangre','#dc2626',r=>[{id:'ls',v:.5+.01*r,t:'p'}],r=>'+'+(.5+.01*r).toFixed(1)+'% robo de vida; los orbes de vida curan +'+(r*.1).toFixed(0)+'%'],
 ['gold','Fortuna Dorada','#eab308',r=>[{id:'gf',v:10+.8*r,t:'p'},{id:'exp',v:5+.3*r,t:'p'}],r=>'+'+(10+.8*r).toFixed(0)+'% oro y +'+(5+.3*r).toFixed(0)+'% EXP']];
const LG=id=>LGS.find(g=>g[0]===id),LGU=[20,40,60];
function lgS(){const L=S.lg=S.lg||{};L.have=L.have||{};if(!Array.isArray(L.eq)||L.eq.length!==3)L.eq=[null,null,null];return L}
const lgOn=id=>{const L=lgS();return L.eq.some((q,i)=>q===id&&S.level>=LGU[i])};
const ca31=calc;calc=function(){const L=lgS(),af=[];L.eq.forEach((id,i)=>{if(id&&S.level>=LGU[i]&&L.have[id])af.push(...LG(id)[3](L.have[id]))});if(af.length){S.eq._lg={slot:'pas',af,il:1,r:0};try{return ca31()}finally{delete S.eq._lg}}return ca31()};
function lgGrant(n,all){const L=lgS(),id=LGS[ri(0,LGS.length-1)][0];if(!L.have[id]){L.have[id]=1;msg('\u00a1Gema legendaria: '+LG(id)[1]+'!')}else{L.have[id]=Math.min(100,L.have[id]+n);msg(LG(id)[1]+' sube a rango '+L.have[id]+'.')}C.s=calc()}
const e30=end;end=function(w){try{if(w&&Q&&/Fisura/.test(Q.txt||'')){if(/Extrema/.test(Q.txt))lgGrant(Math.max(1,Math.ceil((+S.grT||1)/10)));else if(Math.random()<.3)lgGrant(1)}}catch(x){er('gema legendaria: '+x.message)}e30(w)};
const lgCost=r=>Math.round(2000*(1+r/5)*maeD('j'));
function lgEquip(i,id){const L=lgS();if(S.level<LGU[i])return msg('Esta ranura se abre en el nivel '+LGU[i]+'.');if(id){const j=L.eq.indexOf(id);if(j>=0)L.eq[j]=null}L.eq[i]=id;C.s=calc();render()}
function lgUp(id){const L=lgS(),r=L.have[id],c=lgCost(r);if(r>=100)return msg('Rango m\u00e1ximo.');if(S.gold<c)return msg('Necesitas '+F(c)+' oro.');S.gold-=c;L.have[id]=r+1;C.s=calc();render()}
const rj30=renderJoy;renderJoy=function(){rj30();const L=lgS(),ids=Object.keys(L.have);$('joyl').insertAdjacentHTML('beforeend',`<hr><b>Gemas legendarias</b><div class='m'>Caen al completar Fisuras: la normal da una con 30% de chance; la Extrema siempre, y sube el rango de las que ya tienes seg\u00fan el tier. Rango m\u00e1x. 100.</div><div class='m'>Ranuras: `+L.eq.map((id,i)=>S.level<LGU[i]?'\ud83d\udd12 nv'+LGU[i]:(id?LG(id)[1]+` <button class='sm s' onclick='lgEquip(${i},null)'>\u2716</button>`:'vac\u00eda')).join(' \u00b7 ')+'</div>'+(ids.map(id=>{const g=LG(id),r=L.have[id];return`<div class='row'><span style='color:${g[2]}'><b>${g[1]}</b> rango ${r}<br><span class='m'>${g[4](r)}</span></span><span>`+[0,1,2].map(i=>`<button class='sm' onclick="lgEquip(${i},'${id}')">${i+1}</button>`).join('')+` <button class='sm s' onclick="lgUp('${id}')">\u2b06 ${F(lgCost(r))}</button></span></div>`}).join('')||"<div class='m'>A\u00fan no tienes gemas legendarias.</div>"))};
// ---- Modelos 3D reales para orbes de vida, pilones de Fisura y charcos de veneno ----
const FXM=new Map();
function fx3(){if(!R3||!SC)return;const live=new Set(),t=performance.now()/1000;
 for(const g of GLB){live.add(g);let m=FXM.get(g);if(!m){m=GR(P('s','#ef4444',0,0,0,5,5,5,{emissive:'#dc2626'}),P('s','#fecaca',0,0,0,2.2,2.2,2.2,{emissive:'#ffffff'}));SC.add(m);FXM.set(g,m)}m.position.set(g.x,10+Math.sin(t*4+g.x)*2,g.y)}
 for(const p of(Q&&Q.py)||[]){if(p.d)continue;live.add(p);let m=FXM.get(p);if(!m){const c=PYL[p.k][1],rg=P('t',c,0,3,0,15,15,15,{emissive:c});rg.rotation.x=Math.PI/2;m=GR(P('c','#44403c',0,4,0,11,8,11),P('o',c,0,28,0,7,13,7,{emissive:c}),rg);SC.add(m);FXM.set(p,m)}m.position.set(p.x,0,p.y);m.children[1].rotation.y=t*1.5;m.children[1].position.y=28+Math.sin(t*2.5)*2}
 for(const z of PZN){live.add(z);let m=FXM.get(z);if(!m){m=GR(P('c','#65a30d',0,.6,0,z.r,.6,z.r,{transparent:true,opacity:.5}));SC.add(m);FXM.set(z,m)}m.position.set(z.x,0,z.y)}
 for(const[k,m]of FXM)if(!live.has(k)){SC.remove(m);FXM.delete(k)}}
const an30=animate3;animate3=function(){an30();try{fx3()}catch(x){er('fx3: '+x.message)}};
TESTS.push(['Valor Nefalem y gemas legendarias',()=>{const L=lgS(),old=JSON.stringify(L),lv=S.level,nv=NV.n;S.level=Math.max(S.level,60);L.have.bane=50;L.eq=['bane',null,null];const a=calc().P.kd||0;L.eq=[null,null,null];const b=calc().P.kd||0;NV.n=3;const e1=calc().P.exp||0;NV.n=0;const e0=calc().P.exp||0;S.lg=JSON.parse(old);S.level=lv;NV.n=nv;return a-b>25&&e1-e0>15}]);
/* ============ v31: ZOOM CON DOS DEDOS, HABILIDADES DEFINITIVAS Y DESAF\u00cdOS DIARIOS/SEMANALES ============ */
// ---- Zoom con dos dedos (celular) ----
let PD=0;const pd2=e=>Math.hypot(e.touches[0].clientX-e.touches[1].clientX,e.touches[0].clientY-e.touches[1].clientY);
cv.addEventListener('touchstart',e=>{if(e.touches.length===2)PD=pd2(e)},{passive:true});
cv.addEventListener('touchmove',e=>{if(e.touches.length===2&&PD){e.preventDefault();const d=pd2(e);setZoom(ZM*d/PD);PD=d}},{passive:false});
cv.addEventListener('touchend',e=>{if(e.touches.length<2)PD=0},{passive:true});
// ---- Habilidades definitivas: una por clase (nivel 70, enfriamiento 90 s) ----
const ca32=calc;calc=function(){if(typeof C!=='undefined'&&C&&C.ub&&C.ub.t>0){S.eq._ub={slot:'pas',af:C.ub.af,il:1,r:0};try{return ca32()}finally{delete S.eq._ub}}return ca32()};
function ultBuff(n,af,t){C.ub={n,af,t};C.s=calc();msg(n+': '+t+' s')}
const st32=step;step=function(dt){st32(dt);if(C&&C.ub&&C.ub.t>0&&(C.ub.t-=dt)<=0){C.ub=null;try{C.s=calc()}catch(x){}msg('Definitiva terminada.')}};
const ULT={
 titan:(p,t,k)=>{ultBuff('Ira de los Titanes',[{id:'dmg',v:100,t:'p'},{id:'aspd',v:50,t:'p'}],10);NFX.pulse(p*2.5,t,k)},
 deadly:(p)=>{ultBuff('Lluvia Mortal',[{id:'critdmg',v:40,t:'p'},{id:'dmg',v:20,t:'p'}],8);for(let i=0;i<30;i++)TM.push({t:i*.1,f:()=>{const c=nearest()||{x:C.x,y:C.y};boom(c.x+rf(-150,150),c.y+rf(-150,150),46,1.2*p)}})},
 cata:(p,t,k)=>{for(let i=0;i<5;i++)TM.push({t:i*.6,f:()=>{const c=nearest()||{x:C.x+60,y:C.y};EF.meteor(p*.9,{x:c.x+rf(-110,110),y:c.y+rf(-110,110),hp:1})}});NFX.frostnova(p*2,t,k)},
 holy:(p,t,k)=>{C.hp=Math.min(C.max,C.hp+C.max*.4);C.sh=C.max*.5;C.shT=10;ultBuff('C\u00f3lera Divina',[{id:'dmg',v:50,t:'p'},{id:'dr',v:15,t:'p'}],10);NFX.pulse(p*2,t,k)},
 shadow:(p)=>{ultBuff('Danza de Sombras',[{id:'aspd',v:50,t:'p'},{id:'ms',v:40,t:'p'}],10);for(let i=0;i<40;i++)TM.push({t:i*.25,f:()=>boom(C.x,C.y,75,.8*p)})},
 plague:(p)=>{near(C.x,C.y,320).forEach(e=>{hurt(e,6*p);aplEl(e,'poison')});C.hp=Math.min(C.max,C.hp+C.max*.25);EF.summon(p*.5,nearest()||{x:C.x,y:C.y})},
 thousand:(p,t,k)=>{ultBuff('Mil Pu\u00f1os',[{id:'aspd',v:100,t:'p'},{id:'dmg',v:50,t:'p'}],12);NFX.blades(p*2.5,t,k)}};
for(const q in ULT)NFX['ult_'+q]=ULT[q];
const NEWUL={guerrero:['Ira de los Titanes','titan',0],cazador:['Lluvia Mortal','deadly',0],arcanista:['Cataclismo','cata','fire'],paladin:['C\u00f3lera Divina','holy',0],asesino:['Danza de Sombras','shadow','poison'],nigromante:['Plaga de Muerte','plague','void'],monje:['Mil Pu\u00f1os','thousand',0]};
for(const c in NEWUL){const[n,m,el]=NEWUL[c];POOL[c].push({n,cd:90,t:'buff',dur:.1,mx:'ult_'+m,c:40,u:70,el,r:1})}
Object.assign(MXD,{ult_titan:'DEFINITIVA: +100% da\u00f1o y +50% vel. de ataque 10 s, con pulsos',ult_deadly:'DEFINITIVA: 30 impactos y +40% da\u00f1o cr\u00edtico 8 s',ult_cata:'DEFINITIVA: 5 meteoros y nova helada',ult_holy:'DEFINITIVA: cura 40%, escudo y +50% da\u00f1o 10 s',ult_shadow:'DEFINITIVA: +50% ataque y +40% movimiento, cuchillas 10 s',ult_plague:'DEFINITIVA: peste en 320 de radio, cura 25% e invoca',ult_thousand:'DEFINITIVA: +100% vel. de ataque y +50% da\u00f1o 12 s con cuchillas'});
// ---- Desaf\u00edos diarios (3) y semanales (3): se renuevan a medianoche UTC y cada lunes ----
const dkey=()=>new Date().toISOString().slice(0,10),wkey=()=>Math.floor((Date.now()-345600000)/604800000);
let DKT=0,DKV='',WKV=0;
function dcS(){const now=Date.now();if(now-DKT>5000){DKT=now;DKV=dkey();WKV=wkey()}const D=S.dc=S.dc||{};if(D.dk!==DKV){D.dk=DKV;D.pd={k:0,e:0,r:0,b:0};D.cd={}}if(D.wk!==WKV){D.wk=WKV;D.pw={k:0,e:0,r:0,b:0};D.cw={}}return D}
const DCH=[['d1','Derrota 150 enemigos','k',150,'d',()=>{S.gold+=goldFor(3,1.2);S.bs=(S.bs|0)+5}],['d2','Derrota 6 \u00e9lites','e',6,'d',()=>{S.gold+=goldFor(3,1.5);S.bs=(S.bs|0)+10}],['d3','Completa 1 Fisura','r',1,'d',()=>{S.gold+=goldFor(3,2);S.bs=(S.bs|0)+15}],
 ['w1','Derrota 600 enemigos','k',600,'w',()=>{S.bs=(S.bs|0)+40;lgGrant(2)}],['w2','Derrota 3 jefes','b',3,'w',()=>{S.bs=(S.bs|0)+60;lootX('jefe',ilv(4)+4,null,0,'Semanal')}],['w3','Completa 3 Fisuras','r',3,'w',()=>{S.bs=(S.bs|0)+50;lgGrant(3)}]];
function dcAdd(t,n){const D=dcS();D.pd[t]+=n;D.pw[t]+=n;for(const c of DCH){const pr=(c[4]==='d'?D.pd:D.pw)[c[2]],cl=c[4]==='d'?D.cd:D.cw;if(pr>=c[3]&&!cl[c[0]]&&!cl[c[0]+'n']){cl[c[0]+'n']=1;msg('\u00a1Desaf\u00edo completado: '+c[1]+'! Recl\u00e1malo en el C\u00f3dice.')}}}
const k32=kill;kill=function(e){k32(e);try{dcAdd('k',1);if(e.el)dcAdd('e',1);if(e.boss)dcAdd('b',1)}catch(x){er('desaf\u00edos: '+x.message)}};
const e32=end;end=function(w){try{if(w&&Q&&/Fisura/.test(Q.txt||''))dcAdd('r',1)}catch(x){er('desaf\u00edos: '+x.message)}e32(w)};
function dcClaim(id){const D=dcS(),c=DCH.find(x=>x[0]===id),cl=c[4]==='d'?D.cd:D.cw;if(cl[id]||(c[4]==='d'?D.pd:D.pw)[c[2]]<c[3])return;cl[id]=1;c[5]();render();if(PT==='cod')renderCod();msg('Recompensa reclamada.')}
function dcHtml(){const D=dcS(),row=c=>{const pr=(c[4]==='d'?D.pd:D.pw)[c[2]],cl=c[4]==='d'?D.cd:D.cw,ok=pr>=c[3];return`<div class='row'><span>${c[1]}<br><span class='m'>${Math.min(pr,c[3])}/${c[3]}</span></span>`+(cl[c[0]]?`<span class='m'>\u2714 Reclamado</span>`:`<button class='sm' ${ok?'':'disabled'} onclick="dcClaim('${c[0]}')">Reclamar</button>`)+'</div>'};return`<b>\ud83d\udcc5 Desaf\u00edos diarios</b>`+DCH.filter(c=>c[4]==='d').map(row).join('')+`<b>\ud83d\uddd3\ufe0f Desaf\u00edos semanales</b>`+DCH.filter(c=>c[4]==='w').map(row).join('')+`<div class='m'>Dan oro, fragmentos de sangre, gemas legendarias y bot\u00edn. Los diarios se renuevan cada d\u00eda y los semanales cada lunes (hora UTC).</div><hr>`}
const rc31=renderCod;renderCod=function(){rc31();$('codl').insertAdjacentHTML('afterbegin',dcHtml())};
TESTS.push(['Una definitiva por clase y desaf\u00edos funcionan',()=>{if(!Object.keys(POOL).every(c=>POOL[c].length===20&&POOL[c].some(k=>k.cd===90&&typeof NFX[k.mx]==='function')))return false;const old=JSON.stringify(S.dc||null),bs=S.bs|0,g=S.gold;S.dc=null;dcAdd('k',150);const ok=dcS().pd.k===150;dcClaim('d1');const r=(S.bs|0)===bs+5;S.dc=JSON.parse(old);S.bs=bs;S.gold=g;return ok&&r}]);
/* ============ v32: T\u00cdTULOS, LIBRO DE HISTORIA, M\u00c1S LOGROS, COFRES CON ACERTIJO, MINI-JEFES Y PASIVAS DE CLASE ============ */
// ---- Contadores nuevos: \u00e9lites, jefes, Fisuras, pilones, p\u00e1ginas ----
const cnt=(k,n)=>{S.st[k]=(S.st[k]|0)+(n||1)};
PYL.forEach(q=>{const f=q[2];q[2]=()=>{cnt('p');f()}});
// ---- Libro de historia: 15 p\u00e1ginas (4% por \u00e9lite, 25% por jefe, 20% por mini-jefe); cada 5 dan +1% da\u00f1o y +1% EXP ----
const LORE=[['El Refugio','Antes fue un fuerte. Hoy es lo \u00fanico que no cay\u00f3 cuando las puertas se abrieron.'],['El primer cruzado','Los Cinco Actos se llaman as\u00ed porque cinco ej\u00e9rcitos intentaron cerrar las puertas. Ninguno volvi\u00f3.'],['Susurros en el bosque','Los \u00e1rboles del Bosque Maldito escuchan. Quien duerme entre ellos despierta repitiendo palabras que no conoce.'],['Cenizas del desierto','Bajo la arena hay una ciudad entera. Los gules no la saquean: la custodian.'],['La cumbre helada','El fr\u00edo no mata a los que suben, los conserva. Las cumbres est\u00e1n llenas de gente que sigue esperando.'],['La ciudadela','Un rey dej\u00f3 abierta una sola puerta para sus enemigos. Eso lo cambi\u00f3 todo.'],['El abismo','No tiene fondo, pero s\u00ed tiene pasos. Alguien est\u00e1 subiendo.'],['Diario del herrero','Forjo lo que me piden, pero cada espada que sale de aqu\u00ed vuelve con m\u00e1s sangre de la que se llev\u00f3.'],['Carta del gremio','Los contratos se multiplican. Ya no sabemos si trabajamos para el pueblo o para lo que lo acecha.'],['Los \u00e9lites','Nadie nace \u00e9lite. Algo les ofrece un trato y ellos aceptan siempre.'],['Los pilones','Fueron torres de vigilancia. Ahora devuelven el poder a quien las toca.'],['La sangre cristalizada','Los fragmentos de sangre son recuerdos. Kadala los cambia por suerte.'],['La gema primera','La primera gema legendaria no se forj\u00f3: cay\u00f3 de un cielo que ya no existe.'],['El \u00faltimo alquimista','Sab\u00eda hacer oro. Prefiri\u00f3 hacer pociones. Las deudas no se pagan con pociones.'],['Fin del libro','Si lees esto, ya eres parte de la historia. Sigue adelante.']];
function loreDrop(){S.lore=S.lore||{};const f=LORE.map((_,i)=>i).filter(i=>!S.lore[i]);if(!f.length)return;const i=f[ri(0,f.length-1)];S.lore[i]=1;cnt('l');msg('\ud83d\udcdc P\u00e1gina del libro: '+LORE[i][0]);C.s=calc()}
// ---- T\u00edtulos: se desbloquean solos; el equipado da un bonus peque\u00f1o ----
const lgMax=()=>Math.max(0,...Object.values(lgS().have));
const TIT=[['nov','Novato',()=>1,[]],['elite','Cazador de \u00c9lites',()=>S.st.e>=50,[{id:'kd',v:3,t:'p'}]],['jefes','Mata-Jefes',()=>S.st.b>=10,[{id:'dmg',v:2,t:'p'}]],['fis','Maestro de Fisuras',()=>S.st.r>=10,[{id:'exp',v:3,t:'p'}]],['lore','Cronista',()=>S.st.l>=10,[{id:'gf',v:5,t:'p'}]],['pil','Se\u00f1or de los Pilones',()=>S.st.p>=20,[{id:'ms',v:3,t:'p'}]],['inm','Inmortal',()=>S.st.d===0&&S.level>=30,[{id:'hp',v:3,t:'p'}]],['leg','Leyenda',()=>S.par>=50,[{id:'dmg',v:3,t:'p'}]],['aca','Acaparador',()=>S.st.i>=1000,[{id:'gf',v:5,t:'p'}]],['par','Paragon',()=>S.par>=1,[{id:'exp',v:2,t:'p'}]],['mat','Gran Matador',()=>S.st.k>=10000,[{id:'dmg',v:2,t:'p'}]],['gem','Portador de Gemas',()=>lgMax()>=50,[{id:'critdmg',v:5,t:'p'}]]];
function tiS(){const T=S.ti=S.ti||{};T.cur=T.cur||'nov';return T}
function setTitle(id){tiS().cur=id;C.s=calc();render();if(PT==='cod')renderCod()}
// ---- Pasivas de clase: siempre activas, escalan con el nivel (40% a nivel 1, 100% a nivel 70) ----
const CP={guerrero:['Voluntad de Hierro',[['armorpct',15],['dr',5],['hp',8]]],cazador:['Ojo del Halc\u00f3n',[['crit',6],['critdmg',20],['aspd',8]]],arcanista:['Mente Arcana',[['cdr',12],['areadmg',15],['dmg',8]]],paladin:['Fe Inquebrantable',[['hp',12],['dr',6],['ls',1]]],asesino:['Sombra Letal',[['critdmg',30],['aspd',10],['ms',10]]],nigromante:['Pacto Oscuro',[['ls',2.5],['dmg',12],['kd',10]]],monje:['Equilibrio Interior',[['aspd',12],['ms',12],['dr',4]]]};
const cpAf=()=>{const c=CP[S.cls];if(!c)return[];const k=.4+.6*Math.min(1,S.level/70);return c[1].map(([id,v])=>({id,v:+(v*k).toFixed(2),t:'p'}))};
const ca33=calc;calc=function(){const af=cpAf();try{const T=tiS(),t=TIT.find(x=>x[0]===T.cur);if(t&&t[3].length&&t[1]&&t[2]())af.push(...t[3].filter(a=>a.id!=='dmg'&&a.id!=='hp'))}catch(x){}
 const n=Object.keys(S.lore||{}).length,b=Math.floor(n/5);if(b)af.push({id:'exp',v:b,t:'p'});
 if(!af.length)return ca33();S.eq._x={slot:'pas',af,il:1,r:0};try{return ca33()}finally{delete S.eq._x}};
// ---- Logros nuevos (+16) ----
ACH.push(['e50','Cazador de \u00e9lites: 50',()=>S.st.e>=50,2000],['e500','Azote de los \u00e9lites: 500',()=>S.st.e>=500,15000],['b10','Mata-jefes: 10',()=>S.st.b>=10,5000],['b50','Verdugo: 50 jefes',()=>S.st.b>=50,25000],['r10','Fisuras: 10 completadas',()=>S.st.r>=10,10000],['r50','Fisuras: 50 completadas',()=>S.st.r>=50,50000],['p10','Pilones: 10 activados',()=>S.st.p>=10,3000],['p50','Pilones: 50 activados',()=>S.st.p>=50,15000],['lo5','Libro: 5 p\u00e1ginas',()=>S.st.l>=5,3000],['lo15','Libro completo',()=>S.st.l>=15,40000],['lg1','Primera gema legendaria',()=>lgMax()>=1,5000],['lg50','Gema legendaria rango 50',()=>lgMax()>=50,30000],['lg100','Gema legendaria al m\u00e1ximo',()=>lgMax()>=100,100000],['bs500','Ahorrador: 500 fragmentos',()=>(S.bs|0)>=500,10000],['l60','Nivel 60',()=>S.level>=60,5000],['par500','Paragon 500',()=>S.par>=500,80000]);
// ---- Cofre con acertijo: acierta y ganas bot\u00edn; falla y te emboscan ----
const RID=[['Cuanto m\u00e1s me quitas, m\u00e1s grande soy. \u00bfQu\u00e9 soy?','Un agujero',['Una sombra','Una deuda']],['Tengo ciudades sin casas, monta\u00f1as sin \u00e1rboles y agua sin peces.','Un mapa',['Un sue\u00f1o','Un cuadro']],['Vuelo sin alas y lloro sin ojos.','Una nube',['Un ave','Un fantasma']],['Siempre est\u00e1 delante de ti, pero no se puede ver.','El futuro',['El aire','Un muro']],['Tiene dientes y no muerde.','Un peine',['Una sierra vieja','Un lobo de piedra']],['Cuanto m\u00e1s hay, menos ves.','La oscuridad',['La niebla de oro','El humo de vela']],['Se rompe sin tocarlo.','Una promesa',['Un espejo','Un huevo']],['Si me nombras, desaparezco.','El silencio',['El eco','El trueno']],['Tiene cuello pero no cabeza.','Una botella',['Una camisa','Una torre']],['Sube y baja, pero no se mueve.','Una escalera',['Una marea','Una balanza']],['Corre sin piernas.','Un r\u00edo',['El viento','Una sombra']],['Tiene manos y no puede aplaudir.','Un reloj',['Una estatua','Un guante']]];
var RD=null;
function riddle(){const r=RID[ri(0,RID.length-1)],o=[r[1],...r[2]].map((t,i)=>[t,i===0]).sort(()=>Math.random()-.5);RD={o};PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>\ud83d\udddd\ufe0f Cofre con acertijo</h2><p>"+r[0]+"</p>"+o.map((x,i)=>`<button class='s' data-a='rd${i}'>${x[0]}</button>`).join('')+"</div>"}
[0,1,2].forEach(i=>{ACT['rd'+i]=()=>{const ok=RD&&RD.o[i][1],a=+ZID[1]||0;menu();if(ok){S.gold+=goldFor(a,.6);for(let j=0;j<2;j++)lootX('jefe',ilv(a)+2,null,0,'Acertijo');S.bs=(S.bs|0)+3;msg('\u00a1Correcto! El cofre se abre.')}else{msg('\u00a1Incorrecto! Te tienden una emboscada.');for(let j=0;j<6;j++)E.push(mkT(C.x+rf(-90,90),C.y+rf(-90,90),Q.bio.ros[ri(0,Q.bio.ros.length-1)]))}RD=null}});
EVT.push(['Cofre con acertijo',()=>riddle()]);
// ---- Mini-jefes: 1 por campo y por cueva (nombre propio, 3 afijos, 4 veces la vida, bot\u00edn triple) ----
const MJN=['Gorrash','Vexa','Thalor','Mugrak','Sylra','Dromm','Kaelith','Urzog'],MJS=[' el Devorador',' la Sangrienta',' el Implacable',' Ojo de Plaga',' el Despiadado'];
function miniBoss(){const k=ZID[0];if('fcrm'.indexOf(k)<0)return;const n=k==='f'?2:1;for(let j=0;j<n;j++){const pool=E.filter(e=>!e.dead&&!e.boss&&Math.hypot(e.x-C.x,e.y-C.y)>500);if(!pool.length)return;const b=pool[ri(0,pool.length-1)],e=mk(b.x+30,b.y+30,0,1);e.afs=undefined;afeInit(e);while(e.afs.length<3){const q=AFK[ri(0,AFK.length-1)];if(!e.afs.includes(q))e.afs.push(q)}
  const nm=MJN[ri(0,MJN.length-1)]+MJS[ri(0,MJS.length-1)];e.hp*=4;e.max=e.hp;e.dmg*=1.4;e.r*=1.3;e.rw=3;e.mini=1;e.afx=nm+' \u00b7 '+e.afs.map(q=>AFE[q]).join(' \u00b7 ');e.ag=0;E.push(e)}}
const lz33=loadZone;loadZone=function(z,f){lz33(z,f);try{if(!MBC[z]){MBC[z]=1;miniBoss()}if('fcrm'.indexOf(z[0])>=0){const r=reachAudit(true);if(r.changed){obGrid();rebuild3()}}}catch(x){er('mini-jefe: '+x.message)}};
const k33=kill;kill=function(e){k33(e);try{if(e.el)cnt('e');if(e.boss)cnt('b');if(e.mini){S.bs=(S.bs|0)+6;msg('\u00a1Mini-jefe derrotado!')}if(Math.random()<(e.boss?.25:e.mini?.2:e.el?.04:.001))loreDrop()}catch(x){er('registro: '+x.message)}};
const e33=end;end=function(w){try{if(w&&Q&&/Fisura/.test(Q.txt||''))cnt('r')}catch(x){}e33(w)};
// ---- C\u00f3dice: pasiva de clase, t\u00edtulos y libro de historia ----
const rc33=renderCod;renderCod=function(){rc33();const T=tiS(),cp=CP[S.cls],lo=S.lore||{},n=Object.keys(lo).length;
 $('codl').insertAdjacentHTML('beforeend',`<hr><b>Pasiva de clase</b><div class='m'>${cp?cp[0]+': '+cpAf().map(a=>'+'+a.v+'% '+(LBL[a.id]||a.id)).join(', ')+' (escala con tu nivel)':''}</div>
 <b>T\u00edtulos</b><div class='m'>Se desbloquean solos al cumplir objetivos. El equipado da un bonus peque\u00f1o.</div><div class='row'><span><select onchange="setTitle(this.value)">${TIT.map(t=>t[2]()?`<option value='${t[0]}' ${T.cur===t[0]?'selected':''}>${t[1]}${t[3].length?' ('+t[3].map(a=>'+'+a.v+'% '+(LBL[a.id]||a.id)).join(', ')+')':''}</option>`:'').join('')}</select></span></div><div class='m'>Bloqueados: ${TIT.filter(t=>!t[2]()).map(t=>t[1]).join(', ')||'ninguno'}</div>
 <b>\ud83d\udcdc Libro de historia (${n}/15)</b><div class='m'>Cada 5 p\u00e1ginas: +1% da\u00f1o y +1% EXP (ahora +${Math.floor(n/5)}%). Las sueltan \u00e9lites, jefes y mini-jefes.</div>`+LORE.map((p,i)=>lo[i]?`<div class='row'><span><b>${p[0]}</b><br><span class='m'>${p[1]}</span></span></div>`:`<div class='row'><span class='m'>\ud83d\udd12 P\u00e1gina ${i+1}: ???</span></div>`).join('')+`<b>Mini-jefes</b><div class='m'>En cada campo hay 2 y en cada cueva 1: llevan nombre propio, 3 afijos y mucha vida. Dan bot\u00edn triple, 6 fragmentos de sangre y p\u00e1ginas del libro.</div><b>Cofres con acertijo</b><div class='m'>Aparecen entre los eventos del mundo: acierta para ganar bot\u00edn; si fallas, te emboscan.</div>`)};
TESTS.push(['T\u00edtulos, libro, acertijos y pasivas de clase',()=>Object.keys(CFG.classes).every(c=>CP[c])&&LORE.length===15&&RID.every(r=>r.length===3&&r[2].length===2)&&TIT.length>=13&&AFK.length===8]);
/* ============ v33: TECLAS REMAPEABLES, ELIXIRES, ESTRELLAS, SALAS SECRETAS Y TEMPORADAS ============ */
// ---- Teclas: movimiento (4) y habilidades 1-6 ahora se pueden cambiar en Opciones ----
Object.assign(KB,{s1:'1',s2:'2',s3:'3',s4:'4',s5:'5',s6:'6',mu:'w',ml:'a',md:'s',mr:'d'});
Object.assign(KNAME,{mu:'Mover arriba',ml:'Mover izquierda',md:'Mover abajo',mr:'Mover derecha',s1:'Habilidad 1',s2:'Habilidad 2',s3:'Habilidad 3',s4:'Habilidad 4',s5:'Habilidad 5',s6:'Habilidad 6'});
var MVT={},MVD={};
const ak33=applyKeys;applyKeys=function(){ak33();const A=['s1','s2','s3','s4','s5','s6','mu','ml','md','mr'];for(const a of A)KB[a]=OPT.keys[a]||({s1:'1',s2:'2',s3:'3',s4:'4',s5:'5',s6:'6',mu:'w',ml:'a',md:'s',mr:'d'})[a];
 MVT={};MVD={};[['mu','w'],['ml','a'],['md','s'],['mr','d']].forEach(([a,c])=>{if(KB[a]!==c){MVT[KB[a]]=c;MVD[c]=1}})};
const mv=k=>MVT[k]||(MVD[k]?'_'+k:k);
applyKeys();
// ---- Elixires: 4 tipos, 60 s, solo uno activo; se compran en el pueblo y caen de los \u00e9lites (6%) ----
const ELI=[['pow','Elixir de Poder','#f97316',[{id:'dmg',v:25,t:'p'}],'+25% da\u00f1o'],['iron','Elixir de Hierro','#94a3b8',[{id:'armorpct',v:20,t:'p'},{id:'dr',v:8,t:'p'}],'+20% armadura y +8% reducci\u00f3n de da\u00f1o'],['spd','Elixir de Presteza','#38bdf8',[{id:'aspd',v:20,t:'p'},{id:'ms',v:20,t:'p'}],'+20% ataque y movimiento'],['foc','Elixir de Foco','#a78bfa',[{id:'cdr',v:25,t:'p'}],'+25% enfriamiento']];
const eliS=()=>{const E2=S.eli=S.eli||{};ELI.forEach(e=>E2[e[0]]=E2[e[0]]|0);return E2},eliCost=()=>Math.round(300*(1+Le()/20)),inTown=()=>ZID==='town'||ZID[0]==='i';
function eliUse(id){const E2=eliS(),e=ELI.find(x=>x[0]===id);if(!E2[id])return msg('No tienes ese elixir.');E2[id]--;C.eb={n:e[1],af:e[3],t:60};C.s=calc();msg(e[1]+': 60 s');renderEli();render()}
function eliBuy(id){if(!inTown())return msg('Los elixires se compran en el pueblo.');if(S.gold<eliCost())return msg('Oro insuficiente.');S.gold-=eliCost();eliS()[id]++;renderEli();render()}
function renderEli(){const E2=eliS();$('elil').innerHTML=`<div class='m'>Oro: ${F(S.gold)} \u00b7 ${C.eb&&C.eb.t>0?'Activo: '+C.eb.n+' ('+Math.ceil(C.eb.t)+' s)':'Ning\u00fan elixir activo'}</div>`+ELI.map(e=>`<div class='row'><span style='color:${e[2]}'><b>${e[1]}</b> \u00d7${E2[e[0]]}<br><span class='m'>${e[4]} \u00b7 60 s</span></span><span><button class='sm' onclick="eliUse('${e[0]}')">Usar</button> <button class='sm s' onclick="eliBuy('${e[0]}')">Comprar ${F(eliCost())}</button></span></div>`).join('')+`<div class='m'>Compra solo en el pueblo. Los \u00e9lites sueltan elixires a veces.</div>`}
// ---- Mejora de estrellas: hasta 5 \u2605 por pieza equipada (se mejora con el Armero), cuesta oro y fragmentos de sangre ----
const strCost=st=>[Math.round(2500*(st+1)**2*(1+S.level/20)*maeD('h')),15*(st+1)],strKind=k=>/arma|off|escudo|carcaj|orbe|daga/i.test(k)?'w':/anillo|amuleto|rel|tal/i.test(k)?'j':/casco|pecho|guante|bota|pantal|cint|hombr|brazal/i.test(k)?'d':'x';
function starAf(){const af=[];for(const k in S.eq){if(k[0]==='_')continue;const it=S.eq[k],st=it&&it.st|0;if(!st)continue;const g=strKind(k);if(g==='w'){}else if(g==='d')af.push({id:'armorpct',v:2*st,t:'p'});else if(g==='j')af.push({id:'critdmg',v:3*st,t:'p'});else af.push({id:'exp',v:st,t:'p'})}return af}
function strUp(k){const it=S.eq[k];if(!it)return;const st=it.st|0,c=strCost(st);if(st>=5)return;if(S.gold<c[0]||(S.bs|0)<c[1])return msg('Necesitas '+F(c[0])+' oro y '+c[1]+' fragmentos.');S.gold-=c[0];S.bs-=c[1];it.st=st+1;C.s=calc();renderStr();render()}
function renderStr(){const ks=Object.keys(S.eq).filter(k=>k[0]!=='_'&&S.eq[k]);$('strl').innerHTML=`<div class='m'>Oro: ${F(S.gold)} \u00b7 Fragmentos: ${S.bs|0}. Por \u2605: armas +3% de da\u00f1o, armaduras +1,2% de vida y +2% de armadura, joyas +1% de da\u00f1o y +3% de da\u00f1o cr\u00edtico.</div>`+(ks.map(k=>{const it=S.eq[k],st=it.st|0,c=strCost(st);return`<div class='row'><span style='color:${CFG.rar[it.r].c}'>${it.name}<br><span class='m'>${'\u2605'.repeat(st)}${'\u2606'.repeat(5-st)}</span></span>`+(st>=5?`<span class='m'>M\u00c1X</span>`:`<button class='sm' onclick="strUp('${k}')">\u2b06 ${F(c[0])} + ${c[1]}\ud83e\ude78</button>`)+'</div>'}).join('')||`<div class='m'>No llevas piezas equipadas.</div>`)}
NPCM.armero[1].push(['Mejorar estrellas \u2605','Sube hasta 5 estrellas tus piezas equipadas',()=>showTab('str'),0]);
$('kb').insertAdjacentHTML('beforeend',"<button class='s sm' onclick=\"showTab('eli')\">\u2697\ufe0f</button>");
pn.insertAdjacentHTML('beforeend',"<section data-tab='eli'><h2>\u2697\ufe0f Elixires</h2><div id='elil'></div></section><section data-tab='str'><h2>\u2605 Mejora de estrellas</h2><div id='strl'></div></section>");
const st5=showTab;showTab=function(t){st5(t);if(t==='eli')renderEli();if(t==='str')renderStr()};
const ca34=calc;calc=function(){const af=starAf();if(C&&C.eb&&C.eb.t>0)af.push(...C.eb.af);if(!af.length)return ca34();S.eq._y={slot:'pas',af,il:1,r:0};try{return ca34()}finally{delete S.eq._y}};
const st34=step;step=function(dt){st34(dt);if(C&&C.eb&&C.eb.t>0&&(C.eb.t-=dt)<=0){C.eb=null;try{C.s=calc()}catch(x){}msg('Elixir terminado.')}};
// ---- Salas secretas: evento nuevo con 3 cofres ----
EVT.push(['Sala secreta',(x,y)=>{for(let i=0;i<3;i++)CH.push({x:x+Math.cos(i*2.09)*36,y:y+Math.sin(i*2.09)*36,o:0});rebuild3();msg('\u00a1Sala secreta! Hay tres cofres.');if(Math.random()<.5)loreDrop()}]);
// ---- Temporadas mensuales con ranking local: puntos por jugar, 10 niveles de recompensa y mejores marcas ----
const SEAS=['Peste','Fuego','Hielo','Sombra','Tormenta','Sangre','Oro','Bosque','Ceniza','Cumbre','Ruina','Abismo'],SPT=[50,120,220,350,520,740,1000,1350,1750,2250],seaTier=p=>SPT.filter(x=>p>=x).length;
function seaS(){dcS();const id=DKV.slice(0,7),Z=S.sea=S.sea||{id,pts:0,cl:{},hist:[]};Z.hist=Z.hist||[];Z.cl=Z.cl||{};if(Z.id!==id){if(Z.pts>0)Z.hist.unshift({id:Z.id,pts:Math.floor(Z.pts),t:seaTier(Z.pts)});Z.hist=Z.hist.slice(0,6);Z.id=id;Z.pts=0;Z.cl={}}return Z}
const seaMax=()=>{const Z=seaS();return Math.max(seaTier(Z.pts),...Z.hist.map(h=>h.t),0)};
function seaAdd(n){const Z=seaS(),t0=seaTier(Z.pts);Z.pts+=n;if(seaTier(Z.pts)>t0)msg('\u00a1Temporada: nivel '+seaTier(Z.pts)+'! Recl\u00e1malo en el C\u00f3dice.')}
const SR=[['Oro',()=>{S.gold+=goldFor(3,3)}],['10 fragmentos',()=>{S.bs=(S.bs|0)+10}],['2 Elixires de Poder',()=>{eliS().pow+=2}],['Gema legendaria +1',()=>lgGrant(1)],['30 fragmentos',()=>{S.bs=(S.bs|0)+30}],['\u00cdtem legendario',()=>lootX('jefe',ilv(4)+4,null,0,'Temporada')],['Gema legendaria +2',()=>lgGrant(2)],['60 fragmentos',()=>{S.bs=(S.bs|0)+60}],['2 \u00edtems de jefe',()=>{lootX('jefe',ilv(4)+4,null,0,'Temporada');lootX('jefe',ilv(4)+4,null,0,'Temporada')}],['T\u00edtulo Campe\u00f3n + 100 fragmentos',()=>{S.bs=(S.bs|0)+100}]];
function seaClaim(i){const Z=seaS();if(seaTier(Z.pts)<=i||Z.cl[i])return;Z.cl[i]=1;SR[i][1]();render();if(PT==='cod')renderCod();msg('Recompensa de temporada reclamada.')}
TIT.push(['sea','Campe\u00f3n de Temporada',()=>seaMax()>=10,[{id:'dmg',v:4,t:'p'}]]);
const k34=kill;kill=function(e){k34(e);try{seaAdd(e.boss?10:e.mini?8:e.el?2:.04);if(e.el&&Math.random()<.06){const E2=eliS(),q=ELI[ri(0,3)];E2[q[0]]++;msg('Elixir: '+q[1])}}catch(x){er('temporada: '+x.message)}};
const e34=end;end=function(w){try{if(w&&Q&&/Fisura/.test(Q.txt||''))seaAdd(/Extrema/.test(Q.txt)?30+(+S.grT|0):20)}catch(x){}e34(w)};
PYL.forEach(q=>{const f=q[2];q[2]=()=>{seaAdd(2);f()}});
const rc34=renderCod;renderCod=function(){rc34();const Z=seaS(),t=seaTier(Z.pts),mi=new Date().getUTCMonth();
 $('codl').insertAdjacentHTML('afterbegin',`<b>\ud83c\udfc6 Temporada ${Z.id} \u00b7 ${SEAS[mi]}</b><div class='m'>Puntos: ${Math.floor(Z.pts)} \u00b7 Nivel ${t}/10${t<10?' \u00b7 siguiente a '+SPT[t]+' pts':''}. Suman matar enemigos, \u00e9lites, jefes, mini-jefes, Fisuras y pilones.</div>`+SR.map((r,i)=>`<div class='row'><span>Nivel ${i+1}: ${r[0]}</span>`+(Z.cl[i]?`<span class='m'>\u2714</span>`:`<button class='sm' ${t>i?'':'disabled'} onclick="seaClaim(${i})">Reclamar</button>`)+'</div>').join('')+`<div class='m'><b>Mejores marcas</b> \u00b7 Fisura: tier ${S.grMax|0} \u00b7 Nivel ${S.level} \u00b7 Paragon ${S.par|0} \u00b7 Bajas: ${F(S.st.k|0)}${Z.hist.length?' \u00b7 Temporadas anteriores: '+Z.hist.map(h=>h.id+' (nivel '+h.t+')').join(', '):''}</div><hr>`);
 $('codl').insertAdjacentHTML('beforeend',`<hr><b>Elixires \u2697\ufe0f</b><div class='m'>Bot\u00f3n \u2697\ufe0f: 4 elixires de 60 s (poder, hierro, presteza, foco). <b>Estrellas \u2605</b>: habla con el Armero. <b>Teclas</b>: Opciones permite cambiar movimiento y habilidades 1-6. <b>Salas secretas</b>: evento con 3 cofres.</div>`)};
TESTS.push(['Elixires, estrellas, temporadas y teclas',()=>{const g=S.gold,bs=S.bs,old=JSON.stringify([S.eli,S.sea,S.eq.arma&&S.eq.arma.st]);S.gold=1e9;S.bs=999;eliS().pow=1;const d0=calc().P.dmg||0;eliUse('pow');const a=C.eb&&C.eb.t>0&&(calc().P.dmg||0)>d0+20;C.eb=null;const w=S.eq.arma;let b=true;if(w){const d0=calc().dps;strUp('arma');b=w.st===1&&calc().dps>d0;w.st=0}seaS().pts=0;seaAdd(60);const c=seaTier(seaS().pts)===1;S.sea=JSON.parse(old)[1];S.gold=g;S.bs=bs;C.s=calc();return a&&b&&c&&KB.s1==='1'&&typeof mv==='function'}]);
/* ============ v34: 20 HABILIDADES POR CLASE, RUNAS \u00daNICAS POR HABILIDAD Y MISIONES SECUNDARIAS CON DECISIONES ============ */
// ---- 4 habilidades m\u00e1s por clase (niveles 54, 57, 63 y 68) ----
const NEW4={guerrero:[['Estampida','leap',11,30,54,0],['Aullido S\u00edsmico','pulse',9,25,57,0],['Tormenta de Acero','blades',12,30,63,0],['Lanzas Rotas','e_ring',8,25,68,0]],
 cazador:[['Salva del Cazador','e_barrage',10,30,54,0],['Flecha Trueno','e_chain',6,22,57,0],['Trampa Abisal','e_blackhole',16,35,63,'void'],['Aguacero Letal','rain',12,30,68,0]],
 arcanista:[['Lluvia Estelar','rain',12,30,54,'fire'],['Anillo Arcano','e_ring',8,25,57,0],['Cometa Glacial','e_meteor',14,35,63,'ice'],['V\u00f3rtice del Caos','e_blackhole',16,35,68,'void']],
 paladin:[['Martillo Divino','leap',11,30,54,0],['Pilar de Luz','e_barrage',10,30,57,0],['C\u00edrculo Sagrado','pulse',9,25,63,0],['Legi\u00f3n Celestial','e_summon',20,35,68,0]],
 asesino:[['Salto Mortal','leap',10,25,54,'poison'],['Nube T\u00f3xica','pulse',9,25,57,'poison'],['Sombra Gemela','e_summon',20,35,63,0],['Mil Cortes','blades',10,28,68,0]],
 nigromante:[['Horda de Huesos','e_summon',20,35,54,0],['Maldici\u00f3n Abisal','drain',9,25,57,'void'],['Nova Necr\u00f3tica','pulse',9,25,63,'void'],['Pozo de Almas','e_blackhole',16,35,68,'void']],
 monje:[['Pu\u00f1o del Trueno','e_chain',6,22,54,0],['Patada Rel\u00e1mpago','leap',10,25,57,0],['Oleada de Ki','pulse',9,25,63,0],['Lluvia de Pu\u00f1os','rain',12,28,68,0]]};
for(const c in NEW4)NEW4[c].forEach(([n,mx,cd,cost,u,el])=>POOL[c].push({n,cd,t:'buff',dur:.1,mx,c:cost,u,el,r:1}));
// ---- Runas \u00fanicas: cada habilidad de mec\u00e1nica recibe 5 runas distintas elegidas de un cat\u00e1logo de 18 seg\u00fan su nombre ----
const RTP=[['Potenciada',{pw:1.5},0,0,'+50% de potencia'],['Veloz',{cd:.6},0,0,'-40% enfriamiento'],['Reverberante',{},'echo',0,'se repite sin coste'],['\u00cdgnea',{pw:1.15},0,'fire','+15% de potencia y quema'],['Venenosa',{pw:1.1},0,'poison','+10% de potencia y envenena'],['G\u00e9lida',{},0,'ice','ralentiza y congela'],['Abisal',{pw:1.2},0,'void','+20% de potencia, da\u00f1o del vac\u00edo'],['Encadenada',{},'chain',0,'el efecto salta entre enemigos'],['Torrencial',{},'barrage',0,'lluvia de proyectiles extra'],['Verdugo',{},'siphon',0,'te cura por cada enemigo'],['Atrayente',{},'pull',0,'atrae a los enemigos'],['Impactante',{pw:1.1},'knock',0,'onda que empuja'],['Ardua',{pw:1.8,cd:1.25},0,0,'+80% de potencia, +25% de enfriamiento'],['Ligera',{pw:.8,cd:.45},0,0,'-20% de potencia, -55% de enfriamiento'],['Anillada',{},'ring',0,'lanza un anillo de proyectiles'],['Convocadora',{},'summon',0,'invoca un aliado'],['Explosiva',{},'explosion',0,'explota al lanzarse'],['Zonal',{},'zone',0,'deja una zona da\u00f1ina']];
var RUNQ={};
(function(){const ok=RTP.filter(t=>!t[2]||t[2]==='echo'||EF[t[2]]);
 for(const c in POOL)for(const k of POOL[c]){if(!k.mx)continue;let x=[...k.n].reduce((a,ch)=>(a*31+ch.charCodeAt(0))>>>0,7);const idx=ok.map((_,i)=>i);for(let i=idx.length-1;i>0;i--){x=(x*1103515245+12345)>>>0;const j=x%(i+1);[idx[i],idx[j]]=[idx[j],idx[i]]}
  const w=k.n.split(' ').filter(q=>q.length>3)[0]||k.n;RUNQ[k.n]=idx.slice(0,5).map(i=>{const t=ok[i];return[t[0]+' de '+w,t[1],t[2],t[3],t[4]]})}})();
// ---- Misiones secundarias con decisiones: Posadero del Gremio. Cada decisi\u00f3n suma Honor o Astucia y da una recompensa distinta ----
const SQ=[
 ['mercader','El mercader asustado','Un mercader jura que unos huargos le robaron la carga. Te mira con ojos de miedo.',[['Ayudarlo gratis','Recuperas su carga. Te regala un elixir y su gratitud.',()=>{eliS().iron++},'h'],['Cobrarle por la escolta','Te paga bien, aunque con mala cara.',()=>{S.gold+=goldFor(3,2)},'a']]],
 ['carta','La carta sin remitente','Encuentras una carta sellada con un mapa dibujado a mano.',[['Entregarla al Gremio','El Gremio te agradece con fragmentos de sangre.',()=>{S.bs=(S.bs|0)+8},'h'],['Venderla al joyero','El joyero paga muy bien por los secretos.',()=>{S.gold+=goldFor(3,3)},'a']]],
 ['centinela','El centinela dormido','Un guardia duerme en su puesto. A su lado, un llavero brilla.',[['Despertarlo','Te lo agradece y comparte su racci\u00f3n: un elixir.',()=>{eliS().foc++},'h'],['Tomar las llaves','Las llaves abr\u00edan un cofre viejo: una p\u00e1gina del libro.',()=>{loreDrop();S.bs=(S.bs|0)+3},'a']]],
 ['apuesta','La apuesta del posadero','El posadero te propone apostar una parte de tu oro a los dados.',[['Apostar 20% del oro','Los dados deciden...',()=>{const g=Math.round(S.gold*.2);if(Math.random()<.5){S.gold+=g;msg('\u00a1Ganaste '+F(g)+' de oro!')}else{S.gold-=g;msg('Perdiste '+F(g)+' de oro.')}},'a'],['Rechazar con cortes\u00eda','El posadero respeta tu cabeza fr\u00eda y te invita una bebida: un elixir.',()=>{eliS().spd++},'h']]],
 ['amuleto','El ni\u00f1o y el amuleto','Un ni\u00f1o perdi\u00f3 el amuleto de su madre en el bosque. Tu encuentras uno id\u00e9ntico.',[['Devolv\u00e9rselo','Su madre llora de alegr\u00eda y te da todo lo que tiene en la bolsa.',()=>{S.gold+=goldFor(3,1);S.bs=(S.bs|0)+5},'h'],['Quedartelo y venderlo','Es una buena pieza. Nadie se entera.',()=>{S.gold+=goldFor(3,3.5)},'a']]],
 ['prisionero','El prisionero','Un prisionero encadenado jura que es inocente y suplica que lo liberes.',[['Liberarlo','Huye agradecido y te deja un elixir de su alijo.',()=>{eliS().pow++;S.bs=(S.bs|0)+4},'h'],['Entregarlo al Gremio','El Gremio paga la recompensa por su captura.',()=>{S.gold+=goldFor(3,2.5)},'a']]],
 ['herrero','El herrero en deuda','El herrero debe dinero a un usurero y te pide que le prestes oro.',[['Pagarle la deuda','Te lo agradecer\u00e1 siempre: obtienes una gema legendaria.',()=>{S.gold=Math.max(0,S.gold-goldFor(3,3));lgGrant(1)},'h'],['Exigirle intereses','Te devuelve el pr\u00e9stamo con intereses.',()=>{S.gold+=goldFor(3,2)},'a']]],
 ['deseo','El \u00faltimo deseo','Un anciano moribundo pide que le lleves un mensaje a su hijo en el Refugio.',[['Cumplir su deseo','El hijo se emociona. Te entrega una reliquia: un \u00edtem legendario.',()=>{lootX('jefe',ilv(4)+4,null,0,'Deseo')},'h'],['Ignorarlo y seguir','No pasa nada. El anciano te mira alej\u00e1ndote.',()=>{},'a']]]];
const kaS=()=>{const K=S.ka=S.ka||{h:0,a:0};return K},sqS=()=>S.sq=S.sq||{};
var SQN=null;
function sqStart(i){const q=SQ[i];if(sqS()[q[0]]!=null)return msg('Ya resolviste esta misi\u00f3n.');SQN=i;PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>"+q[1]+"</h2><p>"+q[2]+"</p>"+q[3].map((c,j)=>`<button class='s' data-a='sq${j}'>${c[0]}</button>`).join('')+"<button data-a='close'>Dejarlo para despu\u00e9s</button></div>"}
[0,1].forEach(j=>{ACT['sq'+j]=()=>{const q=SQ[SQN];if(!q)return;const c=q[3][j];menu();sqS()[q[0]]=j;kaS()[c[3]]++;c[2]();msg(c[1]);SQN=null;C.s=calc();render()}});
NPCM.posadero=['Posadero',[['Misiones secundarias','8 decisiones que suman Honor o Astucia',()=>showTab('sq'),0]]];
INT[2][2]=[].concat(INT[2][2],{id:'posadero',n:'Posadero',x:600,y:300,pn:'npc',c:'#fbbf24'});NPE.posadero='\ud83c\udf7a';
const an35=addNpc;addNpc=function(n){if(n.id!=='posadero')return an35(n);const g=X(hum({cloth:'#92400e',legs:'#44403c',hair:'#451a03',belt:'#fef3c7'}),P('u','#fef3c7',2.4,13,0,4.7,6,5.2),BL(8,10,7,2.6,3,2.6,'#fbbf24',{emissive:'#b45309'}));g.position.set(n.x,0,n.y);g.rotation.y=-Math.atan2(MH/2-n.y,MW/2-n.x);return g};
pn.insertAdjacentHTML('beforeend',"<section data-tab='sq'><h2>\ud83c\udf7a Misiones secundarias</h2><div id='sql'></div></section>");
function renderSq(){const K=kaS(),d=sqS();$('sql').innerHTML=`<div class='m'>Honor ${K.h} \u00b7 Astucia ${K.a} (con 4 de cualquiera desbloqueas un t\u00edtulo). Resueltas: ${Object.keys(d).length}/${SQ.length}</div>`+SQ.map((q,i)=>d[q[0]]!=null?`<div class='row'><span><b>${q[1]}</b><br><span class='m'>\u2714 ${q[3][d[q[0]]][0]}</span></span></div>`:`<div class='row'><span><b>${q[1]}</b><br><span class='m'>${q[2]}</span></span><button class='sm' onclick="sqStart(${i})">Hablar</button></div>`).join('')}
const st6=showTab;showTab=function(t){st6(t);if(t==='sq')renderSq()};
TIT.push(['hon','Honorable',()=>kaS().h>=4,[{id:'hp',v:3,t:'p'}]],['ast','Astuto',()=>kaS().a>=4,[{id:'gf',v:4,t:'p'}]]);
TESTS.push(['Runas \u00fanicas por habilidad y misiones secundarias',()=>{const ks=[];for(const c in POOL)POOL[c].forEach(k=>{if(k.mx)ks.push(k)});const sig=new Set(ks.map(k=>RUNQ[k.n].map(r=>r[0]).join('|')));return ks.length>=90&&sig.size===ks.length&&ks.every(k=>RUNQ[k.n].length===5&&new Set(RUNQ[k.n].map(r=>r[0])).size===5)&&SQ.length===8&&SQ.every(q=>q[3].length===2)}]);
/* ============ v35: INVOCADORES CON L\u00cdMITE, CRIPTAS SELLADAS CON LLAVE ============ */
// ---- Invocadores: cada uno mantiene hasta 3 esbirros. Cuando uno muere, empieza una cuenta oculta de 15 s para reponerlo. Los esbirros no invocan y dan EXP y oro normales ----
const OWN=(e,m)=>{m.own=e;m.mi=1;m.sm=0;return m};
const minN=e=>{let n=0;for(const x of E)if(x.own===e&&!x.dead)n++;return n};
function summonTick(e,dt){if(Math.hypot(e.x-C.x,e.y-C.y)>800)return;if(!e.sl)e.sl=[{m:null,t:0},{m:null,t:2},{m:null,t:4}];
 const R2=(Q&&Q.bio&&Q.bio.ros)||BIO[0].ros;
 for(const s of e.sl){if(s.m&&s.m.dead){s.m=null;s.t=15}
  if(!s.m&&(s.t-=dt)<=0){s.m=OWN(e,mkT(e.x+rf(-40,40),e.y+rf(-40,40),R2[ri(0,R2.length-1)]));E.push(s.m);s.t=0}}}
// ---- Criptas selladas (#88): en cuevas, minas y ruinas hay un Guardi\u00e1n de la llave y una cripta. El guardi\u00e1n suelta la llave; la cripta da 4 cofres ----
var VT=[];S.key=S.key|0;
function vaultSpawn(){VT=[];const k=ZID[0];if('cmr'.indexOf(k)<0||Math.random()>.7)return;
 const pool=E.filter(e=>!e.dead&&!e.boss&&!e.mi&&Math.hypot(e.x-C.x,e.y-C.y)>450);if(pool.length<2)return;
 const a=pool[ri(0,pool.length-1)],b=pool[ri(0,pool.length-1)],w=mk(a.x+30,a.y+20,0,1);w.afs=undefined;afeInit(w);while(w.afs.length<2){const q=AFK[ri(0,AFK.length-1)];if(!w.afs.includes(q))w.afs.push(q)}
 w.hp*=3;w.max=w.hp;w.dmg*=1.25;w.r*=1.2;w.kw=1;w.rw=1;w.afx='Guardi\u00e1n de la llave \u00b7 '+w.afs.map(q=>AFE[q]).join(' \u00b7 ');E.push(w);VT.push({x:b.x-40,y:b.y-40,d:0,f:0,m:0})}
const lz35=loadZone;loadZone=function(z,f){VT=[];lz35(z,f);try{if(VTC[z]!==undefined)VT=VTC[z];else{vaultSpawn();VTC[z]=VT}if(VT.length){const r=reachAudit(true);if(r.changed){obGrid();rebuild3()}}}catch(x){er('cripta: '+x.message)}};
const k35=kill;kill=function(e){k35(e);try{if(e.kw){S.key=(S.key|0)+1;msg('\u00a1Obtienes la llave de la cripta! Busca la cripta sellada.');txt(e.x,e.y-40,'\ud83d\udddd\ufe0f Llave','#fde047')}}catch(x){er('llave: '+x.message)}};
const st35=step;step=function(dt){st35(dt);if(!C||!C.on||!VT.length)return;try{for(const v of VT){if(v.d)continue;v.f-=dt;if(v.f<=0){v.f=.35;TG.push({x:v.x,y:v.y,r:22,t:.4,fx:1});burst(v.x,v.y,2,'#fde047',24,1)}
 if(Math.hypot(v.x-C.x,v.y-C.y)<36){if(S.key>0){S.key--;v.d=1;for(let i=0;i<4;i++)CH.push({x:v.x+Math.cos(i*1.57+.8)*40,y:v.y+Math.sin(i*1.57+.8)*40,o:0});rebuild3();S.bs=(S.bs|0)+5;if(Math.random()<.5)loreDrop();if(Math.random()<.15)lgGrant(1);msg('\u00a1La cripta se abre! Cuatro cofres.');burst(v.x,v.y,30,'#fde047',120)}else if((v.m-=dt)<=0){v.m=4;msg('La cripta est\u00e1 sellada. Un guardi\u00e1n de este mapa lleva la llave.')}}}}catch(x){er('cripta: '+x.message)}};
// modelo 3D de la cripta
const fx35=fx3;fx3=function(){fx35();if(!R3||!SC)return;const live=new Set();for(const v of VT){if(v.d)continue;live.add(v);let m=FXM.get(v);if(!m){const rg=P('t','#fde047',0,3,0,17,17,17,{emissive:'#fbbf24'});rg.rotation.x=Math.PI/2;m=GR(P('b','#57534e',0,10,0,18,20,18),P('b','#78350f',0,10,10,10,16,2),P('s','#fde047',0,22,0,4,4,4,{emissive:'#fbbf24'}),rg);SC.add(m);FXM.set(v,m)}m.position.set(v.x,0,v.y)}
 for(const[k,m]of FXM)if(k&&k.m!==undefined&&k.f!==undefined&&k.d!==undefined&&!live.has(k)){SC.remove(m);FXM.delete(k)}};
TESTS.push(['Invocadores con l\u00edmite de esbirros',()=>{const e=mkT(0,0,'cultist');e.sm=1;e.ag=undefined;const px=C.x,py=C.y;C.x=e.x;C.y=e.y;const E0=E.slice();E.length=0;E.push(e);for(let t=0;t<2000;t++){summonTick(e,.05);for(const x of E)if(x.dead)x.dead=1}const n=E.filter(x=>x.own===e&&!x.dead).length;const ok=n===3&&E.every(x=>x===e||x.sm===0);E.length=0;E0.forEach(x=>E.push(x));C.x=px;C.y=py;return ok}]);
/* ============ v36: 14 \u00daNICOS NUEVOS, CINEM\u00c1TICAS DE ACTO Y PESCA ============ */
// ---- 14 \u00fanicos nuevos (de 17 a 31) con habilidad propia ----
UNQ.push(['Martillo del Juicio Final','arma','martillo',['areadmg',60],'Cada 4 golpes cae un meteoro sobre el objetivo.',{t:'hit',e:'meteor',el:'fire',w:'normal'}],
 ['Hacha del Verdugo','arma','hacha',['kd',50],'Al derrotar a un \u00e9lite, explosi\u00f3n devastadora.',{t:'elite',e:'explosion',el:'blood',w:'amp'}],
 ['B\u00e1culo de la Tormenta','arma','baculo',['cdr',20],'Al lanzar una habilidad encadenas rayos.',{t:'cast',e:'chain',el:'shock',w:'normal'}],
 ['Varita del Hielo Eterno','arma','varita',['critdmg',60],'Al recibir da\u00f1o lanzas un anillo helado.',{t:'hurt',e:'ring',el:'ice',w:'normal'}],
 ['Dagas Gemelas de la Sombra','arma','daga',['aspd',30],'Cada 4 golpes parpadeas hacia el objetivo.',{t:'hit',e:'blink',el:'void',w:'normal'}],
 ['Garras del Depredador','arma','garras',['critdmg',70],'Al matar drenas la vida de los enemigos cercanos.',{t:'kill',e:'siphon',el:'blood',w:'normal'}],
 ['Nudillos del Drag\u00f3n','arma','nudillos',['dmg',40],'Al esquivar lanzas una explosi\u00f3n de fuego.',{t:'roll',e:'explosion',el:'fire',w:'amp'}],
 ['Maza del Amanecer','arma','maza',['hp',25],'Al recibir da\u00f1o te vuelves invulnerable un instante.',{t:'hurt',e:'ward',el:'shock',w:'normal'}],
 ['Yelmo del Vig\u00eda','casco',0,['dr',12],'Mientras te mueves una zona sagrada te protege.',{t:'move',e:'zone',el:'shock',w:'normal'}],
 ['Coraza del G\u00f3lem','pecho',0,['armorpct',40],'Al recibir da\u00f1o empujas a los enemigos.',{t:'hurt',e:'knock',el:'fire',w:'normal'}],
 ['Guantes del Tormento','guantes',0,['critdmg',50],'Cada 4 golpes lanzas una lluvia de proyectiles.',{t:'hit',e:'barrage',el:'poison',w:'normal'}],
 ['Botas del Cazador de Sombras','botas',0,['ms',30],'Al esquivar parpadeas.',{t:'roll',e:'blink',el:'void',w:'normal'}],
 ['Anillo del Vac\u00edo Hambriento','anillo',0,['ls',3],'Al derrotar enemigos abres un agujero negro.',{t:'kill',e:'blackhole',el:'void',w:'normal'}],
 ['Amuleto del F\u00e9nix','amuleto',0,['regen',40],'Con poca vida te curas y te proteges.',{t:'low',e:'heal',el:'fire',w:'normal'}]);
// ---- Cinem\u00e1ticas: pr\u00f3logo y una introducci\u00f3n por acto, una sola vez ----
const CIN={p:['Pr\u00f3logo \u00b7 El Refugio','El mundo se parti\u00f3 hace mucho. Lo \u00fanico que no cay\u00f3 fue un viejo fuerte, y a su alrededor se juntaron los que no tienen adonde ir. Ahora las puertas se abren otra vez, y alguien tiene que cruzarlas.'],
 0:['Acto I \u00b7 El Bosque Maldito','Los \u00e1rboles escuchan. Dicen que el bosque no siempre fue as\u00ed: que una promesa rota lo oscureci\u00f3 todo. Si quieres respuestas, tendr\u00e1s que atravesar sus senderos.'],
 1:['Acto II \u00b7 El Desierto de Ceniza','Aqu\u00ed hubo una ciudad. Ahora solo quedan dunas, huesos y un viento que susurra nombres. Lo que duerme bajo la arena prefiere que lo dejen dormir.'],
 2:['Acto III \u00b7 Las Cumbres Heladas','El fr\u00edo no mata a quien sube: lo conserva. Las cumbres est\u00e1n llenas de gente que sigue esperando, y algo en lo alto los est\u00e1 despertando.'],
 3:['Acto IV \u00b7 La Ciudadela Ca\u00edda','Un rey dej\u00f3 abierta una sola puerta para sus enemigos. Las murallas todav\u00eda recuerdan por qu\u00e9, y los que las habitan tambi\u00e9n.'],
 4:['Acto V \u00b7 El Abismo Infernal','No tiene fondo, pero s\u00ed pasos. Alguien est\u00e1 subiendo, y no viene solo. Lo que decidas aqu\u00ed cerrar\u00e1 las puertas o las abrir\u00e1 para siempre.']};
function cinematic(k){const c=CIN[k];if(!c)return;PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>"+c[0]+"</h2><p style='font-style:italic;line-height:1.5'>"+c[1]+"</p><button class='s' data-a='close'>Continuar</button></div>"}
function tryCin(k,z,n){setTimeout(()=>{if(ZID!==z||!C||!C.on)return;if(PAUSE){if(n>0)tryCin(k,z,n-1);return}cinematic(k)},n===6?900:1500)}
const lz36=loadZone;loadZone=function(z,f){if(!S.cin){S.cin={};for(const k in(S.vis||{}))if(S.vis[k]&&k.length===2)S.cin[k[1]]=1;if(S.level>2)S.cin.p=1}
 lz36(z,f);try{if(z==='town'){NP.push({id:'pescador',n:'\ud83c\udfa3 Pescador',x:455,y:445,pn:'npc',c:'#38bdf8'});if(!S.cin.p){S.cin.p=1;tryCin('p','town',6)}}else if(z[0]==='f'&&!S.cin[z[1]]){S.cin[z[1]]=1;tryCin(z[1],z,6)}}catch(x){er('cinem\u00e1tica: '+x.message)}};
// ---- Pesca: el Pescador del Refugio (junto a la fuente). Hay que tirar justo cuando pica. 6 especies para la colecci\u00f3n ----
const FISH=[['Sardina',46,'#94a3b8',()=>{S.gold+=goldFor(2,.3);return'unas monedas'}],['Trucha',28,'#38bdf8',()=>{S.gold+=goldFor(2,.8);return'algo de oro'}],['Carpa dorada',14,'#fbbf24',()=>{const q=ELI[ri(0,3)];eliS()[q[0]]++;return'un '+q[1]}],['Bota vieja',6,'#78716c',()=>'nada, pero tiene gracia'],['Pez Luna',4.5,'#c7d2fe',()=>{S.bs=(S.bs|0)+3;const l=Math.random()<.3;if(l)loreDrop();return'3 fragmentos'+(l?' y una p\u00e1gina del libro':'')}],['Pez de Sangre',1.5,'#ef4444',()=>{S.bs=(S.bs|0)+10;lgGrant(1);return'10 fragmentos y una gema legendaria'}]];
var FSN=0;
const fsh=()=>S.fsh=S.fsh||{};
function fishStart(){const id=++FSN;PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx' data-fs='"+id+"'><h2>\ud83c\udfa3 Pesca</h2><p>Lanzas el anzuelo... espera la picada.</p><button data-a='close'>Dejar de pescar</button></div>";
 setTimeout(()=>{if(!document.querySelector("[data-fs='"+id+"']"))return;ov.innerHTML="<div class='bx' data-fs='"+id+"' data-bite='1'><h2>\ud83c\udfa3 \u00a1Pica!</h2><p>\u00a1Tira ahora!</p><button class='s' data-a='fishpull'>\u00a1TIRAR!</button></div>";
  setTimeout(()=>{if(document.querySelector("[data-fs='"+id+"'][data-bite]"))ov.innerHTML="<div class='bx' data-fs='"+id+"'><h2>Se escap\u00f3</h2><p>Tiraste tarde.</p><button class='s' data-a='fishagain'>Otra vez</button><button data-a='close'>Cerrar</button></div>"},1300)},1200+Math.random()*2200)}
ACT.fishpull=()=>{if(!document.querySelector('[data-bite]'))return;let r=Math.random()*100,f=FISH[0];for(const q of FISH){if(r<q[1]){f=q;break}r-=q[1]}const t=f[3]();fsh()[f[0]]=(fsh()[f[0]]|0)+1;fst()[f[0]]=(fst()[f[0]]|0)+1;cnt('f');ov.innerHTML="<div class='bx' data-fs='x'><h2 style='color:"+f[2]+"'>\ud83d\udc1f "+f[0]+"</h2><p>Obtienes "+t+".</p><p class='m'>Especies: "+FISH.filter(q=>fsh()[q[0]]).length+"/6 \u00b7 peces pescados: "+(S.st.f|0)+"</p><button class='s' data-a='fishagain'>Otra vez</button><button data-a='close'>Cerrar</button></div>";render()};
ACT.fishagain=()=>fishStart();
NPCM.pescador=['Pescador',[['Pescar','Lanza el anzuelo y tira cuando pique',()=>fishStart(),0],['Mis peces','Especies pescadas: sardina, trucha, carpa dorada, bota vieja, pez luna y pez de sangre',()=>{const f=fsh();msg('Peces: '+FISH.map(q=>q[0]+' '+(f[q[0]]|0)).join(' \u00b7 '))},0]]];
NPE.pescador='\ud83c\udfa3';
const an36=addNpc;addNpc=function(n){if(n.id!=='pescador')return an36(n);const g=X(hum({cloth:'#0e7490',legs:'#475569',hair:'#78350f'}),P('c','#fde68a',0,28.4,0,6.2,.8,6.2),P('k','#fde68a',0,31,0,4,4,4),LB([5,10,8],[16,24,10],.5,'#78350f'),LB([16,24,10],[16,8,14],.15,'#e5e7eb'));g.position.set(n.x,0,n.y);g.rotation.y=-Math.atan2(MH/2-n.y,MW/2-n.x);return g};
TIT.push(['pes','Maestro Pescador',()=>FISH.every(q=>fsh()[q[0]]),[{id:'gf',v:6,t:'p'}]]);
ACH.push(['pez10','Pescador: 10 peces',()=>S.st.f>=10,2000],['pez50','Pescador: 50 peces',()=>S.st.f>=50,10000],['pez6','Colecci\u00f3n de peces completa',()=>FISH.every(q=>fsh()[q[0]]),20000]);
const rc36=renderCod;renderCod=function(){rc36();$('codl').insertAdjacentHTML('beforeend',`<hr><b>\ud83c\udfa3 Pesca</b><div class='m'>El Pescador est\u00e1 junto a la fuente del Refugio. Tira justo cuando pica. Peces: ${FISH.map(q=>q[0]+' '+(fsh()[q[0]]|0)).join(' \u00b7 ')}. Con las 6 especies obtienes el t\u00edtulo Maestro Pescador.</div><b>\ud83d\udddd\ufe0f Criptas</b><div class='m'>En cuevas, minas y ruinas: un Guardi\u00e1n de la llave suelta la llave y la cripta sellada da 4 cofres.</div>`)};
TESTS.push(['\u00danicos nuevos v\u00e1lidos y pesca',()=>{if(UNQ.length<31)return false;if(new Set(UNQ.map(d=>d[0])).size!==UNQ.length)return false;for(const d of UNQ){if(d[5]&&(!TRN.some(x=>x[0]===d[5].t)||!EF[d[5].e]||!(d[5].w in TWN)||!ELN[d[5].el]))return false}return FISH.reduce((a,b)=>a+b[1],0)===100&&Object.keys(CIN).length===6}]);
/* ============ v37: COCINA CON PECES (RECETAS DEL COCINERO) ============ */
// Los peces pescados quedan en stock y el Cocinero los convierte en comidas de 2-3 min (se suman a los elixires; solo una comida activa)
const fst=()=>S.fst=S.fst||{};
const FOOD=[['sopa','Sopa de sardinas','Sardina',3,[{id:'hp',v:10,t:'p'},{id:'regen',v:30,t:'f'}],120,'+10% vida y regeneraci\u00f3n'],['trucha','Trucha asada','Trucha',2,[{id:'dmg',v:20,t:'p'}],120,'+20% da\u00f1o'],['carpa','Carpa al horno','Carpa dorada',1,[{id:'exp',v:30,t:'p'},{id:'gf',v:30,t:'p'}],180,'+30% EXP y oro'],['luna','Guiso lunar','Pez Luna',1,[{id:'cdr',v:25,t:'p'},{id:'ms',v:15,t:'p'}],180,'+25% enfriamiento y +15% movimiento'],['sangre','Banquete de sangre','Pez de Sangre',1,[{id:'dmg',v:50,t:'p'},{id:'aspd',v:20,t:'p'}],120,'+50% da\u00f1o y +20% velocidad de ataque']];
function cook(id){const f=FOOD.find(x=>x[0]===id),have=fst()[f[2]]|0;if(have<f[3])return msg('Necesitas '+f[3]+' '+f[2]+' (tienes '+have+'). P\u00e9scalos con el Pescador.');fst()[f[2]]-=f[3];C.fb={n:f[1],af:f[4],t:f[5]};C.s=calc();msg(f[1]+': '+f[6]+' ('+f[5]+' s)');if(PT==='npc')renderNpc();render()}
NPCM.cocinero[1].push(...FOOD.map(f=>[f[1]+' \ud83c\udf7d\ufe0f',f[3]+' '+f[2]+' \u2192 '+f[6]+', '+f[5]+' s',()=>cook(f[0]),0]));
const ca37=calc;calc=function(){if(C&&C.fb&&C.fb.t>0){S.eq._fb={slot:'pas',af:C.fb.af,il:1,r:0};try{return ca37()}finally{delete S.eq._fb}}return ca37()};
const st37=step;step=function(dt){st37(dt);if(C&&C.fb&&C.fb.t>0&&(C.fb.t-=dt)<=0){C.fb=null;try{C.s=calc()}catch(x){}msg('La comida dej\u00f3 de hacer efecto.')}};
const rc37=renderCod;renderCod=function(){rc37();const f=fst();$('codl').insertAdjacentHTML('beforeend',`<b>\ud83c\udf72 Cocina</b><div class='m'>Stock de peces: ${FISH.map(q=>q[0]+' '+(f[q[0]]|0)).join(' \u00b7 ')}. Cocinero (Gremio): sopa (3 sardinas), trucha asada (2), carpa al horno, guiso lunar y banquete de sangre.${C&&C.fb&&C.fb.t>0?' Activa: '+C.fb.n+' ('+Math.ceil(C.fb.t)+' s)':''}</div>`)};
TESTS.push(['Cocina con peces',()=>{const old=JSON.stringify(S.fst||{});S.fst={Sardina:3};const d0=calc().P.hp||0;cook('sopa');const ok=C.fb&&C.fb.t>0&&(calc().P.hp||0)>d0&&S.fst.Sardina===0;C.fb=null;S.fst=JSON.parse(old);C.s=calc();return ok&&FOOD.every(f=>FISH.some(q=>q[0]===f[2]))}]);
/* ============ v38: EVOLUCI\u00d3N DE MASCOTAS Y COMPA\u00d1EROS (4 etapas) ============ */
// Cada baja suma experiencia a tu mascota y a tu compa\u00f1ero (\u00e9lite +5, jefe +25). Evolucionan a las 300, 2000 y 10000 de XP: m\u00e1s da\u00f1o, m\u00e1s tama\u00f1o y bonus pasivos para ti
const PEV={lobo:[['Cachorro','Lobo Joven','Lobo Alfa','Lobo Ancestral'],[['aspd',[0,4,8,14]],['critdmg',[0,10,20,35]]]],buho:[['Polluelo','B\u00faho Joven','B\u00faho Sabio','B\u00faho Ancestral'],[['exp',[0,3,6,10]],['gf',[0,5,10,18]]]],golem:[['G\u00f3lem de bolsillo','G\u00f3lem Rocoso','G\u00f3lem de Cantera','G\u00f3lem Ancestral'],[['dr',[0,2,4,7]],['hp',[0,4,8,14]]]],
 templ:[['Templario Aprendiz','Templario Veterano','Templario Campe\u00f3n','Templario Leyenda'],[['hp',[0,3,6,10]],['armorpct',[0,5,10,18]]]],arq:[['Arquera Aprendiz','Arquera Veterana','Arquera Campeona','Arquera Leyenda'],[['crit',[0,2,4,7]],['aspd',[0,3,6,10]]]],hech:[['Hechicera Aprendiz','Hechicera Veterana','Hechicera Campeona','Hechicera Leyenda'],[['cdr',[0,3,6,10]],['areadmg',[0,5,10,18]]]]};
const PXP=[0,300,2000,10000],PMUL=[1,1.6,2.4,3.5],pxS=()=>S.pxp=S.pxp||{};
const pstage=id=>{const x=pxS()[id]|0;let r=0;PXP.forEach((t,i)=>{if(x>=t)r=i});return r};
const petAf=()=>{const af=[];for(const id of[S.pet,S.comp]){if(!id||!PEV[id])continue;const st=pstage(id);PEV[id][1].forEach(([k,a])=>{if(a[st])af.push({id:k,v:a[st],t:'p'})})}return af};
const sa38=setAl;setAl=function(){sa38();for(const a of AL){const id=a.pet?S.pet:S.comp;if(id&&PEV[id]){a.st=pstage(id);a.m*=PMUL[a.st]}}};
const pm38=petModel;petModel=function(a){const g=pm38(a);if(a&&a.st)g.scale.setScalar(1+.25*a.st);return g};
const ca38=calc;calc=function(){const af=petAf();if(!af.length)return ca38();S.eq._pt={slot:'pas',af,il:1,r:0};try{return ca38()}finally{delete S.eq._pt}};
const k38=kill;kill=function(e){k38(e);try{const g=e.boss?25:e.el?5:1;let ev=0;for(const id of[S.pet,S.comp]){if(!id||!PEV[id])continue;const a=pstage(id);pxS()[id]=(pxS()[id]|0)+g;const b=pstage(id);if(b>a){ev=1;msg('\u00a1'+PEV[id][0][a]+' evoluciona a '+PEV[id][0][b]+'!')}}if(ev){setAl();C.s=calc()}}catch(x){er('evoluci\u00f3n: '+x.message)}};
const pTxt=id=>{if(!id||!PEV[id])return'\u2014';const st=pstage(id),x=pxS()[id]|0;return PEV[id][0][st]+' (etapa '+(st+1)+'/4) \u00b7 '+(st<3?x+'/'+PXP[st+1]+' XP':'m\u00e1xima')+(st?' \u00b7 '+PEV[id][1].map(([k,a])=>'+'+a[st]+'% '+(LBL[k]||k)).join(', '):'')};
const rc38=renderCod;renderCod=function(){rc38();$('codl').insertAdjacentHTML('beforeend',`<b>\ud83d\udc3e Mascota y compa\u00f1ero</b><div class='m'>Mascota: ${pTxt(S.pet)}<br>Compa\u00f1ero: ${pTxt(S.comp)}<br>Ganan XP con cada baja (\u00e9lite +5, jefe +25) y evolucionan a las 300, 2000 y 10000 de XP: m\u00e1s da\u00f1o, m\u00e1s tama\u00f1o (mascota) y bonus pasivos para ti. El progreso se guarda por mascota.</div>`)};
ACH.push(['pet2','Mascota evolucionada',()=>[S.pet,S.comp].some(id=>id&&pstage(id)>=1),3000],['pet4','Mascota ancestral',()=>Object.keys(PEV).some(id=>pstage(id)>=3),30000]);
TESTS.push(['Evoluci\u00f3n de mascotas y compa\u00f1eros',()=>{const sp=S.pet,sc=S.comp,old=JSON.stringify(S.pxp||{});S.pet='lobo';S.comp='templ';S.pxp={lobo:299,templ:0};setAl();const m0=AL[0].m;const e=mk(0,0,0,0);e.hp=1;kill(e);const ok=pstage('lobo')===1&&AL[0].m>m0*1.5&&(calc().P.aspd||0)>=4;S.pxp={lobo:9999};setAl();const e2=mk(0,0,0,1);kill(e2);const ok2=pstage('lobo')===3;S.pet=sp;S.comp=sc;S.pxp=JSON.parse(old);setAl();C.s=calc();return ok&&ok2&&Object.keys(PEV).every(id=>PEV[id][0].length===4&&PEV[id][1].length===2)}]);
/* ============ v39: RENACER (PRESTIGIO) Y ESTAD\u00cdSTICAS ============ */
// Renacer: con Paragon 100 (+25 por cada renacimiento previo) reinicias tu Paragon y sus puntos, y ganas un bonus permanente acumulable (m\u00e1x. 20): +4% da\u00f1o, +4% vida, +6% EXP y +6% oro. Conservas nivel, equipo, gemas y t\u00edtulos
const rbN=()=>Math.min(20,S.rb|0),rbReq=()=>100+25*(S.rb|0);
const ca39=calc;calc=function(){const n=rbN();if(!n)return ca39();S.eq._rb={slot:'pas',af:[{id:'exp',v:6*n,t:'p'},{id:'gf',v:6*n,t:'p'}],il:1,r:0};try{return ca39()}finally{delete S.eq._rb}};
function rbAsk(){if(S.level<70||S.par<rbReq())return msg('Necesitas nivel 70 y Paragon '+rbReq()+'.');PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>\ud83d\udd25 Renacer</h2><p>Tu Paragon ("+S.par+") y sus puntos se reiniciar\u00e1n. A cambio ganas un bonus permanente: +3% da\u00f1o y +3% vida (multiplicativos), +6% EXP y +6% oro, m\u00e1s 100 fragmentos de sangre y 2 rangos de gema legendaria.</p><p class='m'>Conservas tu nivel, equipo, inventario, gemas, t\u00edtulos y progreso. Renacimientos: "+(S.rb|0)+" \u2192 "+((S.rb|0)+1)+" (m\u00e1x. 20).</p><button class='s' data-a='rbgo'>Renacer</button><button data-a='close'>Cancelar</button></div>"}
ACT.rbgo=()=>{menu();if(S.level<70||S.par<rbReq()||(S.rb|0)>=20)return;S.par=0;trimTree();S.pp={};S.xp=0;S.rb=(S.rb|0)+1;S.bs=(S.bs|0)+100;lgGrant(2);seaAdd(100);C.s=calc();C.max=C.s.hp;C.hp=C.max;msg('\u00a1Has renacido! ('+S.rb+') Bonus permanente: +'+3*rbN()+'% da\u00f1o y vida, +'+6*rbN()+'% EXP y oro.');txt(C.x,C.y-34,'\ud83d\udd25 Renacer','#fb923c');render()};
TIT.push(['rb1','Renacido',()=>S.rb>=1,[{id:'dmg',v:2,t:'p'}]],['rb5','F\u00e9nix',()=>S.rb>=5,[{id:'hp',v:4,t:'p'}]],['rb10','Eterno',()=>S.rb>=10,[{id:'exp',v:6,t:'p'}]]);
ACH.push(['rb1','Primer renacimiento',()=>S.rb>=1,20000],['rb5','Cinco renacimientos',()=>S.rb>=5,100000],['rb20','Renacimiento m\u00e1ximo',()=>S.rb>=20,500000]);
// ---- Estad\u00edsticas: tiempo jugado y mayor golpe ----
const st39=step;step=function(dt){st39(dt);if(C&&C.on&&!PAUSE&&dt>0&&dt<1)S.st.tp=(S.st.tp||0)+dt};
const hu39=hurt;hurt=function(e,m){const h0=e.hp;hu39(e,m);const d=h0-e.hp;if(d>(S.st.mh||0))S.st.mh=d};
const fmtT=t=>{t=Math.floor(t||0);return Math.floor(t/3600)+' h '+String(Math.floor(t%3600/60)).padStart(2,'0')+' min'};
const rc39=renderCod;renderCod=function(){rc39();const n=rbN(),ok=S.level>=70&&S.par>=rbReq()&&n<20,t=S.st;
 $('codl').insertAdjacentHTML('beforeend',`<hr><b>\ud83d\udd25 Renacer</b><div class='m'>Renacimientos: ${n}/20 \u00b7 bonus actual: +${3*n}% da\u00f1o y vida (multiplicativos), +${6*n}% EXP y oro. Requisito para el siguiente: nivel 70 y Paragon ${rbReq()} (tienes ${S.level>=70?S.par:0}). Reinicia tu Paragon a cambio de un bonus permanente.</div><div class='row'><span></span><button class='sm' ${ok?'':'disabled'} onclick='rbAsk()'>Renacer</button></div>
 <b>\ud83d\udcca Estad\u00edsticas</b><div class='m'>Tiempo jugado: ${fmtT(t.tp)} \u00b7 Bajas: ${F(t.k|0)} \u00b7 \u00c9lites: ${F(t.e|0)} \u00b7 Jefes: ${F(t.b|0)} \u00b7 Fisuras: ${F(t.r|0)} \u00b7 Pilones: ${F(t.p|0)} \u00b7 Peces: ${F(t.f|0)} \u00b7 P\u00e1ginas: ${t.l|0}/15 \u00b7 Muertes: ${F(t.d|0)} \u00b7 \u00cdtems: ${F(t.i|0)} \u00b7 Mayor golpe: ${F(t.mh|0)}</div>`)};
TESTS.push(['Renacer y estad\u00edsticas',()=>{
 const sv={par:S.par,pp:S.pp,xp:S.xp,rb:S.rb,bs:S.bs,lg:JSON.stringify(S.lg||null),level:S.level,tr:S.tr};
 const wasNoSave=NOSAVE;
 try{
  NOSAVE=1;S.level=70;S.par=130;S.pp={dmg:5};S.rb=0;S.tr=new Set();
  const d0=calc().dps;ACT.rbgo();
  const ok=S.par===0&&S.rb===1&&Object.keys(S.pp).length===0&&calc().dps>d0*1.02&&(S.bs|0)>=sv.bs+100;
  S.par=124;return ok&&rbReq()===125&&S.par<rbReq();
 }finally{
  Object.assign(S,sv,{lg:JSON.parse(sv.lg)||undefined});NOSAVE=wasNoSave;C.s=calc();
 }
}]);
/* ============ v40: JOYAS DEL \u00c1RBOL PASIVO Y CREACI\u00d3N DE PERSONAJE PERSONALIZADA ============ */
// ---- Joyas del \u00e1rbol: 8 engarces en nodos notables repartidos por todo el \u00e1rbol. Cada joya da 2-3 bonus mientras su engarce est\u00e9 asignado ----
const SOCK=(()=>{const ns=Object.values(TREE).filter(n=>n.t==='n').sort((a,b)=>Math.atan2(a.y,a.x)-Math.atan2(b.y,b.x));return Array.from({length:8},(_,i)=>ns[Math.floor((i+.5)*ns.length/8)].id)})();
SOCK.forEach(id=>TREE[id].sock=1);
const JWP=[['dmg',2,5],['critdmg',6,14],['aspd',2,5],['areadmg',3,8],['cdr',1,3],['ms',2,5],['gf',4,10],['exp',3,7],['hp',2,5],['armorpct',3,8],['dr',1,2],['regen',5,15,'f']];
const JWT=[['Rub\u00ed','#ef4444',[0,1,2,3],2],['Zafiro','#3b82f6',[4,5,6,7],2],['Esmeralda','#22c55e',[8,9,10,11],2],['\u00d3nix','#a855f7',[0,1,2,3,4,5,6,7,8,9,10,11],3]],JWA=['Tosca','Pulida','Brillante','Perfecta','Antigua'];
const jwS=()=>{S.jw=S.jw||[];S.jwe=S.jwe||{};S.jwn=S.jwn||0;return S},jwFind=id=>jwS().jw.find(j=>j.id===id);
function jwGen(){const t=JWT[ri(0,JWT.length-1)],pool=t[2].slice(),af=[],k=1+Math.min(Le(),160)/160;for(let i=0;i<t[3];i++){const p=JWP[pool.splice(ri(0,pool.length-1),1)[0]];af.push({id:p[0],v:+((p[1]+Math.random()*(p[2]-p[1]))*k).toFixed(p[3]==='f'?0:1),t:p[3]||'p'})}return{id:++jwS().jwn,n:t[0]+' '+JWA[ri(0,JWA.length-1)],c:t[1],af}}
function jwDrop(){if(jwS().jw.length>=40)return;const j=jwGen();S.jw.push(j);msg('\ud83d\udc8e Joya: '+j.n+' ('+j.af.map(a=>'+'+a.v+(a.t==='f'?' ':'% ')+(LBL[a.id]||a.id)).join(', ')+')')}
const jwAf=()=>{const af=[];if(!S.jwe)return af;for(const id in S.jwe){if(!TREE[id]||!on(id))continue;const j=jwFind(S.jwe[id]);if(j)af.push(...j.af)}return af};
const ca40=calc;calc=function(){const af=jwAf(),n=(S.cc&&S.cc.pts)||{};for(const k of['str','dex','int','vit'])if(n[k])af.push({id:k,v:4*n[k],t:'f'});if(!af.length)return ca40();S.eq._jw={slot:'pas',af,il:1,r:0};try{return ca40()}finally{delete S.eq._jw}};
function jwSet(node,jid){jwS();for(const k in S.jwe)if(S.jwe[k]===jid)delete S.jwe[k];if(jid==null)delete S.jwe[node];else S.jwe[node]=jid;C.s=calc();render()}
function jwDel(jid){jwS();if(Object.values(S.jwe).includes(jid))return msg('Quita la joya del engarce primero.');S.jw=S.jw.filter(j=>j.id!==jid);S.gold+=goldFor(2,.5);render()}
const jwTxt=j=>j.af.map(a=>'+'+a.v+(a.t==='f'?' ':'% ')+(LBL[a.id]||a.id)).join(', ');
function jwPanel(id){jwS();const al=on(id),cur=S.jwe[id]?jwFind(S.jwe[id]):null;let h=`<div style='margin-top:6px;border-top:1px solid var(--bd);padding-top:6px'><b>\ud83d\udc8e Engarce de joya</b> \u00b7 ${al?'activo':'asigna el nodo para usarlo'}`;
 if(cur)h+=`<div style='color:${cur.c}'>${cur.n}: ${jwTxt(cur)} <button class='sm s' onclick="jwSet('${id}',null)">Quitar</button></div>`;
 const free=S.jw.filter(j=>!Object.values(S.jwe).includes(j.id));
 h+=free.length?free.map(j=>`<div class='row'><span style='color:${j.c}'>${j.n}<br><span class='m'>${jwTxt(j)}</span></span><span><button class='sm' onclick="jwSet('${id}',${j.id})">Engarzar</button> <button class='sm s' onclick="jwDel(${j.id})">\ud83d\uddd1</button></span></div>`).join(''):`<div class='m'>No tienes joyas libres. Las sueltan \u00e9lites, jefes, mini-jefes y Fisuras; el Joyero las vende.</div>`;return h+'</div>'}
const rt40=renderTree;renderTree=function(){rt40();const sv=$('tree').querySelector('svg');if(sv){let x='';for(const id of SOCK){const n=TREE[id],jid=jwS().jwe[id],j=jid!=null?jwFind(jid):null;x+=`<g pointer-events='none'><circle cx='${n.x}' cy='${n.y}' r='17' fill='none' stroke='${on(id)?'#38bdf8':'#64748b'}' stroke-width='3' stroke-dasharray='${on(id)?'0':'4 3'}'/><polygon points='${n.x},${n.y-9} ${n.x+7},${n.y} ${n.x},${n.y+9} ${n.x-7},${n.y}' fill='${j?j.c:'none'}' stroke='#e2e8f0' stroke-width='1.5'/></g>`}sv.insertAdjacentHTML('beforeend',x)}
 const n=TREE[S.sel];if(n&&n.sock)$('tinfo').insertAdjacentHTML('beforeend',jwPanel(S.sel));if(!n)$('tinfo').insertAdjacentHTML('beforeend',`<div class='m'>\ud83d\udc8e ${jwS().jw.length} joyas en la bolsa \u00b7 8 engarces (rombos azules) en nodos notables.</div>`)};
const k40=kill;kill=function(e){k40(e);try{const p=e.boss?.2:e.mini?.15:e.el?.03:0;if(p&&Math.random()<p)jwDrop()}catch(x){er('joya: '+x.message)}};
const e40=end;end=function(w){try{if(w&&Q&&/Fisura/.test(Q.txt||'')&&(/Extrema/.test(Q.txt)||Math.random()<.3))jwDrop()}catch(x){er('joya: '+x.message)}e40(w)};
const jwCost=()=>Math.round(4000*(1+Le()/20)*maeD('j'));
function jwBuy(){if(S.gold<jwCost())return msg('Necesitas '+F(jwCost())+' oro.');S.gold-=jwCost();jwDrop();render()}
const rj40=renderJoy;renderJoy=function(){rj40();$('joyl').insertAdjacentHTML('beforeend',`<hr><b>\ud83d\udc8e Joyas del \u00e1rbol</b><div class='m'>Tienes ${jwS().jw.length}/40. Se engarzan en el \u00e1rbol pasivo (tecla T) en los nodos con rombo. <button class='sm' onclick='jwBuy()'>Comprar joya aleatoria ${F(jwCost())}</button></div>`)};
// ---- Creaci\u00f3n de personaje: clase, colores de ropa, pelo y piel, y 10 puntos de estad\u00edstica (+4 por punto) ----
const CCP={cloth:['#b91c1c','#15803d','#1d4ed8','#6d28d9','#1f2937','#ea580c','#0e7490','#f1f5f9','#a16207','#be185d'],hair:['#111827','#451a03','#78350f','#a16207','#fde68a','#e5e7eb','#b91c1c','#7c3aed','#15803d','#0ea5e9'],skin:['#fcd9b6','#f3c29b','#d9a679','#b5835a','#8d5a3b','#5c3a24']};
const CDEF={guerrero:{c:['#b91c1c','#7f1d1d'],h:['#78350f']},cazador:{c:['#15803d','#14532d','#166534'],h:['#78350f']},arcanista:{c:['#1d4ed8','#1e40af'],h:['#e5e7eb']},paladin:{c:['#2563eb','#1d4ed8'],h:['#fde68a']},asesino:{c:['#1f2937'],h:['#111827']},nigromante:{c:['#3b0764'],h:['#e7e5e4']},monje:{c:['#ea580c','#c2410c'],h:[]}};
const CLN={guerrero:'Guerrero',cazador:'Cazador',arcanista:'Arcanista',paladin:'Palad\u00edn',asesino:'Asesino',nigromante:'Nigromante',monje:'Monje'},STN={str:'Fuerza',dex:'Destreza',int:'Inteligencia',vit:'Vitalidad'};
var CCX=null;
const ccLeft=()=>10-Object.values(CCX.pts).reduce((a,b)=>a+b,0);
function ccHtml(){const sw=(k,a)=>`<div style='display:flex;flex-wrap:wrap'>`+CCP[k].map((c,i)=>`<button data-a='${a}:${i}' style='display:inline-block;background:${c};width:30px;min-width:30px;height:30px;padding:0;margin:2px;border-radius:50%;border:${CCX[k]===c?'3px solid #fbbf24':'1px solid #64748b'}'></button>`).join('')+'</div>';
 return`<div class='bx'><input type='checkbox' id='hcb' ${CCX.hc?'checked':''} style='display:none'><h2>Crea tu ${CLN[CCX.cls]}</h2><div style='display:flex;gap:10px;align-items:center;margin:6px 0'><div style='width:54px;height:54px;border-radius:12px;background:${CCX.cloth};position:relative;border:2px solid #e2e8f0'><div style='position:absolute;left:14px;top:-6px;width:26px;height:26px;border-radius:50%;background:${CCX.skin}'><div style='position:absolute;left:-1px;top:-3px;width:28px;height:13px;border-radius:14px 14px 4px 4px;background:${CCX.hair}'></div></div></div><span class='m'>Vista previa</span></div>
 <div><b>Ropa</b>${sw('cloth','ccc')}</div><div><b>Pelo</b>${sw('hair','cch')}</div><div><b>Piel</b>${sw('skin','ccs')}</div>
 <div style='margin-top:6px'><b>Estad\u00edsticas</b> \u00b7 puntos libres: <b>${ccLeft()}</b> <span class='m'>(+4 por punto)</span></div>`+['str','dex','int','vit'].map(k=>`<div class='row'><span>${STN[k]}${CFG.classes[CCX.cls].main===k?' \u2605':''}: <b>${CCX.pts[k]}</b></span><span style='display:flex;gap:6px'><button class='s sm' style='display:inline-block;width:44px;margin:0' data-a='ccp:${k}-'>\u2212</button><button class='sm' style='display:inline-block;width:44px;margin:0' data-a='ccp:${k}+'>+</button></span></div>`).join('')+`<button data-a='ccgo'>\u25b6 Comenzar aventura</button><button class='s' data-a='main'>Volver</button></div>`}
function ccShow(){ov.style.display='block';ov.innerHTML=ccHtml()}
const nw40=ACT.new;ACT.new=function(c){CCX={cls:c,cloth:CCP.cloth[0],hair:CCP.hair[2],skin:CCP.skin[0],pts:{str:0,dex:0,int:0,vit:0},hc:!!($('hcb')&&$('hcb').checked)};const m=CFG.classes[c].main;CCX.pts[m]=0;ccShow()};
ACT.ccc=i=>{if(!CCX)return;CCX.cloth=CCP.cloth[+i];ccShow()};ACT.cch=i=>{if(!CCX)return;CCX.hair=CCP.hair[+i];ccShow()};ACT.ccs=i=>{if(!CCX)return;CCX.skin=CCP.skin[+i];ccShow()};
ACT.ccp=p=>{if(!CCX)return;const k=p.slice(0,-1),d=p.slice(-1)==='+'?1:-1;if(d>0&&ccLeft()<=0)return;if(d<0&&CCX.pts[k]<=0)return;CCX.pts[k]+=d;ccShow()};
ACT.ccgo=()=>{try{localStorage.setItem((window.__arpgLoot2Mode?'arpg-cc-loot2':'arpg-cc'),JSON.stringify({cloth:CCX.cloth,hair:CCX.hair,skin:CCX.skin,pts:CCX.pts}))}catch(e){}nw40(CCX.cls)};
const nc41=newc;newc=function(){nc41();try{const cc=localStorage.getItem((window.__arpgLoot2Mode?'arpg-cc-loot2':'arpg-cc'));if(cc){S.cc=JSON.parse(cc);localStorage.removeItem((window.__arpgLoot2Mode?'arpg-cc-loot2':'arpg-cc'))}}catch(e){}};
// aplicar los colores al modelo 3D del jugador (se puede cambiar luego en el C\u00f3dice \u2192 Apariencia)
function recolorPl(){const g=PL&&PL.g;if(!g||!S.cc||typeof g.traverse!=='function')return;const key=S.cls+'|'+S.cc.cloth+'|'+S.cc.hair+'|'+S.cc.skin;if(PL.ck===key&&PL.rcg===g)return;PL.ck=key;PL.rcg=g;const d=CDEF[S.cls]||{c:[],h:[]},hx=c=>parseInt(c.slice(1),16),cl=new THREE.Color(S.cc.cloth),cl2=new THREE.Color(S.cc.cloth).multiplyScalar(.72),hr=new THREE.Color(S.cc.hair),sk=new THREE.Color(S.cc.skin);
 g.traverse(m=>{if(!m.isMesh||!m.material||!m.material.color)return;const h=m.material.color.getHex();let c=null;if(h===hx('#fcd9b6')||h===hx('#d9a679'))c=sk;else if(d.c.some((q,i)=>hx(q)===h))c=d.c.findIndex(q=>hx(q)===h)===0?cl:cl2;else if(d.h.some(q=>hx(q)===h))c=hr;if(c){m.material=m.material.clone();m.material.color.copy(c)}})}
const an41=animate3;animate3=function(){an41();try{recolorPl()}catch(x){er('colores: '+x.message)}};
function ccSet(k,i){S.cc=S.cc||{cloth:CCP.cloth[0],hair:CCP.hair[2],skin:CCP.skin[0],pts:{}};S.cc[k]=CCP[k][i];if(PL)PL.ck=null;render();if(PT==='cod')renderCod()}
const rc40=renderCod;renderCod=function(){rc40();const cc=S.cc||{},sw=(k)=>CCP[k].map((c,i)=>`<button class='sm' onclick="ccSet('${k}',${i})" style='display:inline-block;background:${c};width:26px;min-width:26px;height:26px;padding:0;margin:2px;border-radius:50%;border:${cc[k]===c?'3px solid #fbbf24':'1px solid #64748b'}'></button>`).join('');
 const n=cc.pts||{},tot=Object.values(n).reduce((a,b)=>a+b,0);$('codl').insertAdjacentHTML('beforeend',`<hr><b>\ud83c\udfa8 Apariencia</b><div class='m'>Ropa:<div style='display:flex;flex-wrap:wrap'>${sw('cloth')}</div>Pelo:<div style='display:flex;flex-wrap:wrap'>${sw('hair')}</div>Piel:<div style='display:flex;flex-wrap:wrap'>${sw('skin')}</div></div><div class='m'>Las Apariencias de la tienda (tintes) reemplazan el color de la ropa; el pelo y la piel se conservan.</div>${tot?`<div class='m'>Puntos iniciales: ${['str','dex','int','vit'].filter(k=>n[k]).map(k=>STN[k]+' +'+4*n[k]).join(', ')}</div>`:''}<b>\ud83d\udc8e Joyas del \u00e1rbol</b><div class='m'>${jwS().jw.length} en la bolsa, ${Object.keys(S.jwe).length} engarzadas. Se usan en el \u00e1rbol pasivo (T).</div>`)};
TESTS.push(['Joyas del \u00e1rbol y personalizaci\u00f3n',()=>{if(new Set(SOCK).size!==8)return false;const sv=JSON.stringify([S.jw,S.jwe,S.jwn,[...S.tr]]),sc=S.cc;S.jw=[];S.jwe={};const j={id:99,n:'t',c:'#fff',af:[{id:'dmg',v:20,t:'p'}]};S.jw.push(j);const nd=SOCK[0],tr0=new Set(S.tr);S.tr.delete(nd);S.jwe[nd]=99;const a=calc().P.dmg||0;S.tr.add(nd);const b=calc().P.dmg||0;S.cc={pts:{str:2}};const t1=calc();S.cc=sc;const d=JSON.parse(sv);S.jw=d[0];S.jwe=d[1];S.jwn=d[2];S.tr=new Set(d[3]);C.s=calc();return b-a>=15&&JWT.every(t=>t[2].every(i=>JWP[i]))&&Number.isFinite(t1.dps)}]);
/* ============ v41: R\u00cdOS Y PUENTES EN LOS CAMPOS ============ */
// Cada campo tiene un r\u00edo ondulado (vertical u horizontal) con 2 puentes. El agua bloquea el paso; los enemigos del otro lado usan los puentes para llegar a ti.
var RIV=null;
const rvC=(r,a)=>r.c0+Math.sin(a/280+r.ph)*90;
var RVC={},MBC={},VTC={};
function riverGen(z){RIV=null;if(MW<3000||!Q)return;if(RVC[z]&&OB.some(o=>o.wt)){RIV=RVC[z];Q.rv=RIV;return}const hz=Math.random()<.4,A=hz?MW:MH,Cm=hz?MH:MW;let best=null,bs=1e9;
 for(let t=0;t<14;t++){const r={hz,c0:Cm*(.35+Math.random()*.3),ph:Math.random()*6.28};let bad=0;for(const e of E){const a=hz?e.x:e.y,c=hz?e.y:e.x;if(Math.abs(c-rvC(r,a))<70)bad++}for(const m of(Q.mk||[])){const a=hz?m.x:m.y,c=hz?m.y:m.x;if(Math.abs(c-rvC(r,a))<90)bad+=3}const sp=Math.abs((hz?C.y:C.x)-rvC(r,hz?C.x:C.y));if(sp<160)bad+=50;if(bad<bs){bs=bad;best=r}}
 const r=best;r.br=[A*(.2+Math.random()*.25),A*(.58+Math.random()*.25)];r.n=0;
 const near=(x,y,d)=>DR.some(o=>Math.hypot(o.x-x,o.y-y)<d)||NP.some(o=>Math.hypot(o.x-x,o.y-y)<d)||CH.some(o=>Math.hypot(o.x-x,o.y-y)<d)||(typeof WPT!=='undefined'&&WPT&&WPT.some&&WPT.some(o=>Math.hypot(o.x-x,o.y-y)<d));
 OB=OB.filter(o=>{if(o.k===2||o.gate||o.fk)return true;const a=hz?o.x:o.y,c=hz?o.y:o.x;return Math.abs(c-rvC(r,a))>o.r+60});
 for(let a=0;a<=A;a+=26){if(r.br.some(b=>Math.abs(a-b)<62))continue;const c=rvC(r,a),x=hz?a:c,y=hz?c:a;if(near(x,y,70))continue;OB.push({x,y,r:17,k:0,wt:1});r.n++}
 r.br.forEach(b=>{const c=rvC(r,b);OB.push({x:hz?b:c,y:hz?c:b,r:0,k:0,br:1,hz})});
 for(const e of E){const a=hz?e.x:e.y,c=hz?e.y:e.x,d=c-rvC(r,a);if(Math.abs(d)<48){const nc=rvC(r,a)+(d<0?-1:1)*72;if(hz)e.y=nc;else e.x=nc}}
 RIV=r;RVC[z]=r;Q.rv=r}
const rvSide=(r,x,y)=>Math.sign((r.hz?y:x)-rvC(r,r.hz?x:y))||1;
// enemigos del otro lado: caminan hacia el puente m\u00e1s cercano
const st41=step;step=function(dt){st41(dt);if(!RIV||!C||!C.on||!Q||Q.rv!==RIV)return;try{const r=RIV,cs=rvSide(r,C.x,C.y);for(const e of E){if(e.dead||!(e.sp>0)||e.boss&&e.ph)continue;const dd=Math.hypot(e.x-C.x,e.y-C.y);if(rvSide(r,e.x,e.y)===cs){e.rvs=0;continue}if(!(dd<450||(e.rvs&&dd<1500)))continue;e.rvs=1;
  let bx=0,by=0,bd=1e9;for(const b of r.br){const px=r.hz?b:rvC(r,b),py=r.hz?rvC(r,b):b,d=Math.hypot(px-e.x,py-e.y);if(d<bd){bd=d;bx=px;by=py}}
  if(bd>34){const k=e.sp*dt*1.6/bd;e.x+=(bx-e.x)*k;e.y+=(by-e.y)*k}}}catch(x){er('r\u00edo: '+x.message)}};
// dibujo 2D del agua y los puentes
const dob41=drawOb;drawOb=function(o,B){if(o.wt){const[p,q]=pr(o.x,o.y);cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='#2a6fa8';cx.globalAlpha=.9;cx.beginPath();cx.ellipse(p,q,o.r*1.25,o.r*.7,0,0,6.283);cx.fill();cx.restore();return}
 if(o.br){const[p,q]=pr(o.x,o.y);cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='#92400e';cx.strokeStyle='#451a03';cx.beginPath();cx.rect(p-38,q-11,76,22);cx.fill();cx.stroke();cx.restore();return}
 dob41(o,B)};
// el agua y los puentes no generan rocas 3D; se dibujan como mallas propias
const ao41=addOb;addOb=function(o,B,un){if(o.wt||o.br)return GR();return ao41(o,B,un)};
const fx41=fx3;fx3=function(){fx41();if(!R3||!SC)return;const r=Q&&Q.rv,live=new Set();if(r){live.add(r);if(!FXM.has(r)){const g=GR(),A=r.hz?MW:MH;for(let a=0;a<=A;a+=60){const c=rvC(r,a),c2=rvC(r,a+60),ang=Math.atan2(c2-c,60),w=P('b','#2f7bb8',0,.7,0,70,1.2,100,{transparent:true,opacity:.88});w.position.set(r.hz?a+30:c,.7,r.hz?c:a+30);w.rotation.y=r.hz?-ang:ang;g.add(w)}
  for(const b of r.br){const c=rvC(r,b),x=r.hz?b:c,y=r.hz?c:b,pl=P('b','#92400e',x,3,y,r.hz?46:140,3,r.hz?140:46);g.add(pl);for(const sd of[-1,1])g.add(P('b','#451a03',r.hz?x:x+sd*68,8,r.hz?y+sd*68:y,r.hz?46:4,8,r.hz?4:46))}SC.add(g);FXM.set(r,g)}}
 for(const[k,m]of FXM)if(k&&k.br&&k.c0!==undefined&&!live.has(k)){SC.remove(m);FXM.delete(k)}};
TESTS.push(['R\u00edos y puentes',()=>{const A=rvC({c0:1000,ph:0},0),B=rvC({c0:1000,ph:1.5708},0);return Math.abs(A-1000)<1&&B>1080&&typeof riverGen==='function'}]);
/* ============ v42: ARCHIPI\u00c9LAGO: VIAJE EN BARCO, ISLAS PARA EXPLORAR Y MISIONES ALEATORIAS ============ */
// El Muelle (esquina inferior derecha del Refugio) lleva a un mar de 5200x3800 con 6 islas. Cada isla es un mapa explorable con su propia misi\u00f3n aleatoria; en el mar hay misiones de navegaci\u00f3n
ZK.w='Archipi\u00e9lago';
const SEABIO={n:'Archipi\u00e9lago',bg:'#0a2f55',gr:'#0e4a7a',ob:['#6b6f76','#454b55'],tint:'#9ec9ee',ros:['ghost','bat','slime']};
const ISN=['Isla Calavera','Isla del Faro','Isla Brumosa','Isla de las Sirenas','Isla del Coral','Isla Volc\u00e1n','Isla Perdida','Isla del N\u00e1ufrago','Isla Tortuga','Isla Esmeralda'];
const SQT={kill:'Exterminio: derrota 15 enemigos',chest:'Tesoro enterrado: encuentra el cofre del n\u00e1ufrago',rescue:'Rescate: encuentra a 3 n\u00e1ufragos',beast:'La bestia de la isla: derr\u00f3tala'};
var SEA=null,SEAGO=0;
function seaLayout(){const Z=S.sea2=S.sea2||{seed:(Math.random()*1e9)|0,isl:{},mis:null};Z.isl=Z.isl||{};let x=Z.seed>>>0;const R=()=>{x=(Math.imul(x,1664525)+1013904223)>>>0;return x/4294967296},nm=ISN.slice().sort(()=>R()-.5),isl=[];
 for(let t=0;t<800&&isl.length<6;t++){const r=170+R()*90,px=1000+R()*3700,py=420+R()*2960;if(Math.hypot(px-420,py-1900)>800&&isl.every(q=>Math.hypot(q.x-px,q.y-py)>q.r+r+420)){const a=R()*6.283;isl.push({i:isl.length,x:px,y:py,r,a,b:Math.floor(R()*5),n:nm[isl.length],q:['kill','chest','rescue','beast'][Math.floor(R()*4)],dx:px+Math.cos(a)*(r+75),dy:py+Math.sin(a)*(r+75)})}}
 isl.forEach(q=>q.done=!!(Z.isl[q.i]&&Z.isl[q.i].done));return isl}
function seaMission(){const Z=S.sea2,t=ri(0,3);if(Z.mis&&Z.mis.t&&Z.mis.tgt!==undefined&&!SEA[Z.mis.tgt])Z.mis=null;if(Z.mis)return;const g=ri(0,SEA.length-1);Z.mis=[{t:'carta',tgt:g,txt:'Entrega una carta en '+SEA[g].n},{t:'monstruos',n:0,need:10,txt:'Derrota 10 criaturas marinas'},{t:'explorar',vis:[],need:3,txt:'Visita 3 islas distintas'},{t:'contrabando',tgt:g,left:300,txt:'Llega a '+SEA[g].n+' antes de que se acabe el tiempo'}][t]}
function seaReward(m,t,once){const Z=S.sea2;dcS();if(Z.dk!==DKV){Z.dk=DKV;Z.n=0}const full=once||(Z.n|0)<6;if(!once)Z.n=(Z.n|0)+1;const k=full?1:.25;S.gold+=Math.round(goldFor(2,m)*k);S.bs=(S.bs|0)+Math.round(5*m*k);if(full){if(Math.random()<.2)loreDrop();if(Math.random()<.15)jwDrop();if(Math.random()<.08)lgGrant(1);if(Math.random()<.3)eliS()[ELI[ri(0,3)][0]]++}seaAdd(full?10:3);cnt('s');msg('\u2693 '+t+': \u00a1recompensa!'+(full?'':' (l\u00edmite diario de recompensas completas: quedan solo 25%)'));C.s=calc()}
function seaVisit(i){const Z=S.sea2,m=Z.mis;if(!m)return;if(m.t==='carta'&&m.tgt===i||m.t==='contrabando'&&m.tgt===i&&m.left>0){seaReward(m.t==='carta'?1:1.6,m.t==='carta'?'Carta entregada':'Contrabando entregado');Z.mis=null}else if(m.t==='explorar'&&!m.vis.includes(i)){m.vis.push(i);if(m.vis.length>=m.need){seaReward(1.2,'Exploraci\u00f3n completa');Z.mis=null}}}
const seaTxt=()=>{const m=S.sea2&&S.sea2.mis;if(!m)return'';return m.txt+(m.t==='monstruos'?' ('+m.n+'/'+m.need+')':m.t==='explorar'?' ('+m.vis.length+'/'+m.need+')':m.t==='contrabando'?' \u00b7 '+Math.max(0,Math.ceil(m.left))+' s':'')};
function startSea(from){SEA=seaLayout();runQ({zone:1,hx:1.5,dx:1.2,txt:'Mar',mk:[],bio:SEABIO,zn:'Archipi\u00e9lago',sea:1,spawn(){seaBuild(from)},tick(dt){seaTick(dt)},kill(e){seaKill(e)},hud(){seaHud()}})}
function seaMonster(init){let e=null;for(let t=0;t<12&&!e;t++){const a=Math.random()*6.283,d=init?rf(500,1500):rf(520,720),x=cl(C.x+Math.cos(a)*d,60,MW-60),y=cl(C.y+Math.sin(a)*d,60,MH-60);if(SEA.some(q=>Math.hypot(q.x-x,q.y-y)<q.r+40)||OB.some(o=>Math.hypot(o.x-x,o.y-y)<o.r+30))continue;
  if(Math.random()<.05){e=mkT(x,y,'ogre');e.el=1;e.afs=undefined;afeInit(e);e.hp*=3;e.max=e.hp;e.r*=1.3;e.afx='Kraken \u00b7 '+(e.afs||[]).map(q=>AFE[q]).join(' \u00b7 ')}else{e=mkT(x,y,SEABIO.ros[ri(0,SEABIO.ros.length-1)]);if(Math.random()<.1){e.el=1;e.afs=undefined;afeInit(e)}}e.sea=1}if(e)E.push(e)}
function seaBuild(from){ZID='w0';SH=null;MW=5200;MH=3800;OB=[];E=[];PJ=[];EP=[];ZN=[];TG=[];DR=[];NP=[];CH=[];WPT=[];TRP=[];LVR=null;VT=[];RIV=null;Q.bio=SEABIO;Q.mk=[];Q.boss=null;Q.sea=1;Q.isle=undefined;Q.zn='Archipi\u00e9lago';Q.st=0;
 SEA.forEach(q=>{OB.push({x:q.x,y:q.y,r:q.r,k:0,isl:1,i:q.i});DR.push({x:q.dx,y:q.dy,to:'w'+(q.i+1),l:(q.done?'\u2714 ':'\ud83c\udfdd\ufe0f ')+q.n})});DR.push({x:300,y:1900,to:'town',l:'\ud83c\udfe0 Refugio'});
 for(let i=0;i<34;i++){const x=rf(300,4900),y=rf(100,3700),r=rf(18,34);if(DR.some(d=>Math.hypot(d.x-x,d.y-y)<170)||SEA.some(q=>Math.hypot(q.x-x,q.y-y)<q.r+r+70))continue;OB.push({x,y,r,k:i%2})}
 const f=from>=0?SEA[from]:null;C.x=f?f.dx+Math.cos(f.a)*95:480;C.y=f?f.dy+Math.sin(f.a)*95:1900;C.dc=1.5;C.tgt=null;C.boat=1;
 for(let i=0;i<7;i++)seaMonster(true);seaMission();obGrid();rebuild3();C.s=calc();msg(f?'Vuelves al barco.':'\u26f5 Zarpas hacia el archipi\u00e9lago.')}
function dockAsk(d){PAUSE=1;ov.style.display='block';if(d.to==='town'){ov.innerHTML="<div class='bx'><h2>\ud83c\udfe0 Puerto del Refugio</h2><p>\u00bfVolver al Refugio?</p><button data-a='sea0'>Volver</button><button class='s' data-a='close'>Seguir navegando</button></div>";return}
 const i=+d.to.slice(1)-1,q=SEA[i];ov.innerHTML="<div class='bx'><h2>\ud83c\udfdd\ufe0f "+q.n+"</h2><p>"+(q.done?'Ya exploraste esta isla. Puedes volver a visitarla.':'Misi\u00f3n: '+SQT[q.q])+"</p><button data-a='sea1:"+i+"'>Desembarcar</button><button class='s' data-a='close'>Seguir navegando</button></div>"}
function seaTick(dt){C.dc-=dt;C.pc=Math.max(0,(C.pc||0)-dt);NEAR=null;if(C.dc<=0)for(const d of DR)if(Math.hypot(d.x-C.x,d.y-C.y)<34){C.dc=5;dockAsk(d);break}
 if((Q.st-=dt)<=0){Q.st=5;if(E.filter(e=>!e.dead).length<9)seaMonster(false)}
 const m=S.sea2&&S.sea2.mis;if(m&&m.t==='contrabando'&&(m.left-=dt)<=0){S.sea2.mis=null;seaMission();msg('Se acab\u00f3 el tiempo. Nueva misi\u00f3n: '+seaTxt())}}
function seaKill(e){if(e.el)lootX('jefe',ilv(2),null,0);else if(Math.random()<.12)lootX('normal',ilv(2),null,0);const m=S.sea2&&S.sea2.mis;if(e.sea&&m&&m.t==='monstruos'&&++m.n>=m.need){seaReward(1,'Criaturas marinas derrotadas');S.sea2.mis=null;seaMission()}}
function hudTxt(extra){cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(`${Q.zn} \u00b7 Nv ${S.level>=70?'70+P'+S.par:S.level} \u00b7 ${F(S.gold)} oro${nvTxt()}`,74,H-52);if(extra){cx.fillStyle='#fde047';fitTxt(extra,8,62,W-130)}}
function seaHud(){cx.save();cx.translate(-CX,-CY);for(const d of DR){cx.fillStyle='#fde04788';cx.fillRect(d.x-14,d.y-14,28,28);cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(d.l,d.x-34,d.y-20)}cx.restore();hudTxt(seaTxt())}
// ---- Islas explorables ----
function startIsle(i){SEA=SEA||seaLayout();const I=SEA[i];runQ({zone:1,hx:1+.25*I.b,dx:1+.1*I.b,txt:'Isla',mk:[],bio:BIO[I.b],zn:I.n,isle:i,spawn(){isleBuild(i)},tick(dt){isleTick(dt)},kill(e){isleKill(e)},hud(){isleHud()}})}
function isleBuild(i){const I=SEA[i],B=BIO[I.b];ZID='w'+I.b;SH=null;MW=2800;MH=2000;OB=[];E=[];PJ=[];EP=[];ZN=[];TG=[];DR=[];NP=[];CH=[];WPT=[];TRP=[];LVR=null;VT=[];RIV=null;Q.bio=B;Q.mk=[];Q.boss=null;Q.sea=0;Q.isle=i;Q.zn=I.n;C.boat=0;
 DR.push({x:90,y:1000,to:'w0',l:'\u26f5 Barco'});for(let k=0;k<55;k++){const x=rf(300,2700),y=rf(80,1920);if(Math.hypot(x-200,y-1000)<240)continue;OB.push({x,y,r:rf(14,28),k:k%2})}
 const ros=B.ros.concat(['crab','pirate','siren']);for(let c=0;c<7;c++){const cx0=rf(750,2600),cy0=rf(150,1850);for(let j=0;j<4;j++)E.push(mkT(cx0+rf(-60,60),cy0+rf(-60,60),ros[ri(0,ros.length-1)]))}
 for(let c=0;c<3;c++)CH.push({x:rf(600,2600),y:rf(150,1850),o:0});
 const iq=Q.iq=I.done?null:{t:I.q,n:0,ok:0};
 if(iq){if(I.q==='chest'){const p={x:rf(1300,2500),y:rf(250,1750)};iq.p=p;iq.h={x:p.x+rf(-110,110),y:p.y+rf(-110,110)};CH.push({x:p.x,y:p.y,o:0,tr:1})}else if(I.q==='rescue'){iq.s=[0,1,2].map(()=>({x:rf(900,2600),y:rf(250,1750),ok:0}))}
  else if(I.q==='beast'){const e=mkT(rf(1800,2600),rf(300,1700),B.ros[0]);e.el=1;e.afs=undefined;afeInit(e);while(e.afs.length<3){const q=AFK[ri(0,AFK.length-1)];if(!e.afs.includes(q))e.afs.push(q)}e.hp*=5;e.max=e.hp;e.dmg*=1.3;e.r*=1.4;e.beast=1;e.afx='Bestia de '+I.n+' \u00b7 '+e.afs.map(q=>AFE[q]).join(' \u00b7 ');E.push(e)}}
 C.x=210;C.y=1000;C.dc=1.5;C.tgt=null;obGrid();try{reachAudit(true)}catch(x){}obGrid();rebuild3();C.s=calc();msg(I.done?I.n:I.n+' \u00b7 '+SQT[I.q])}
function isleDone(){const I=SEA[Q.isle];if(I.done)return;I.done=1;S.sea2.isl[I.i]={done:1};Q.iq=null;seaReward(1.5,'Isla '+I.n+' explorada',true);seaVisit(I.i)}
function isleTick(dt){C.dc-=dt;C.pc=Math.max(0,(C.pc||0)-dt);NEAR=null;const a=+ZID[1]||0;
 if(C.dc<=0)for(const d of DR)if(Math.hypot(d.x-C.x,d.y-C.y)<30){C.dc=5;PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>\u26f5 Barco</h2><p>\u00bfVolver al barco?</p><button data-a='sea2'>Zarpar</button><button class='s' data-a='close'>Seguir explorando</button></div>";break}
 for(const c of CH)if(!c.o&&Math.hypot(c.x-C.x,c.y-C.y)<26){c.o=1;const n=c.tr?3:ri(1,2);for(let i=n;i>0;i--)lootX('jefe',ilv(a)+2,null,0,'Cof');S.gold+=goldFor(a,c.tr?1:.3);msg(c.tr?'\u00a1Encuentras el cofre del n\u00e1ufrago!':'\u00a1Cofre abierto!');if(c.tr&&Q.iq&&Q.iq.t==='chest')isleDone()}
 const iq=Q.iq;if(iq){Q.mt=(Q.mt||0)-dt;if(iq.t==='chest'&&Q.mt<=0){Q.mt=.6;TG.push({x:iq.h.x,y:iq.h.y,r:260,t:.65,fx:1})}
  if(iq.t==='rescue'){if(Q.mt<=0){Q.mt=.5;iq.s.forEach(s=>{if(!s.ok){TG.push({x:s.x,y:s.y,r:26,t:.55,fx:1});burst(s.x,s.y,2,'#fde047',26,1)}})}iq.s.forEach(s=>{if(!s.ok&&Math.hypot(s.x-C.x,s.y-C.y)<38){s.ok=1;iq.n++;msg('\u00a1N\u00e1ufrago rescatado! ('+iq.n+'/3)');if(iq.n>=3)isleDone()}})}
  if(iq.t==='kill'&&iq.n>=15)isleDone()}}
function isleKill(e){const a=+ZID[1]||0;if(e.el)lootX('jefe',ilv(a),null,0);else if(Math.random()<.1)lootX('normal',ilv(a),null,0);const iq=Q.iq;if(iq&&iq.t==='kill'){iq.n++}if(iq&&iq.t==='beast'&&e.beast){msg('\u00a1Bestia derrotada!');isleDone()}}
function isleHud(){cx.save();cx.translate(-CX,-CY);for(const d of DR){cx.fillStyle='#fde04788';cx.fillRect(d.x-14,d.y-14,28,28);cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(d.l,d.x-24,d.y-20)}for(const c of CH){cx.fillStyle=c.o?'#57534e':'#eab308';cx.fillRect(c.x-10,c.y-8,20,16)}const iq=Q.iq;if(iq&&iq.t==='rescue')iq.s.forEach(s=>{if(!s.ok){cx.fillStyle='#fde047';cx.fillRect(s.x-8,s.y-8,16,16)}});cx.restore();
 const iq2=Q.iq;let t='';if(iq2){t=SQT[iq2.t];if(iq2.t==='kill')t+=' ('+iq2.n+'/15)';else if(iq2.t==='rescue')t+=' ('+iq2.n+'/3)';else if(iq2.t==='chest'){const d=Math.round(Math.hypot(iq2.h.x-C.x,iq2.h.y-C.y));t+=' \u00b7 zona de b\u00fasqueda a '+d+' m'}}else t='Isla explorada';hudTxt(t)}
ACT.sea0=()=>{menu();startWorld('town');C.x=830;C.y=690;C.boat=0};
ACT.sea1=i=>{menu();SEAGO=0;seaVisit(+i);startIsle(+i)};
ACT.sea2=()=>{menu();startSea(Q.isle)};
const lz42=loadZone;loadZone=function(z,f){if(z==='w0'){if(!SEAGO){SEAGO=1;setTimeout(()=>{SEAGO=0;startSea(-1)},0)}return}if(Q&&(Q.sea||Q.isle!==undefined)){startWorld(z);return}if(C)C.boat=0;lz42(z,f);if(z==='town'){try{DR.push({x:850,y:742,to:'w0',l:'\u26f5 Muelle'});const r=reachAudit(true);if(r.changed)obGrid();rebuild3()}catch(x){er('muelle: '+x.message)}}};
const sw42=startWorld;startWorld=function(z){if(C)C.boat=0;sw42(z)};
// barco: +60% de velocidad, casco 3D bajo el jugador, islas 3D y dibujo 2D
const ca42=calc;calc=function(){if(!(C&&C.boat))return ca42();S.eq._bt={slot:'pas',af:[{id:'ms',v:60,t:'p'}],il:1,r:0};try{return ca42()}finally{delete S.eq._bt}};
const dob42=drawOb;drawOb=function(o,B){if(o.isl){const[p,q]=pr(o.x,o.y);cx.save();cx.setTransform(1,0,0,1,0,0);cx.fillStyle='#e7d3a1';cx.beginPath();cx.ellipse(p,q,o.r*1.3,o.r*.75,0,0,6.283);cx.fill();cx.fillStyle='#3f8f4a';cx.beginPath();cx.ellipse(p,q,o.r*.95,o.r*.55,0,0,6.283);cx.fill();cx.font='36px sans-serif';cx.textAlign='center';cx.fillText('\ud83c\udf34',p-12,q+8);cx.restore();return}dob42(o,B)};
const ao42=addOb;addOb=function(o,B,un){if(o.isl)return GR();return ao42(o,B,un)};
const fx42=fx3;fx3=function(){fx42();if(!R3||!SC)return;const live=new Set();if(Q&&Q.sea&&SEA)for(const q of SEA){live.add(q);if(!FXM.has(q)){const g=GR(P('c','#e7d3a1',q.x,2,q.y,q.r,5,q.r),P('c','#c4a76b',q.x,5,q.y,q.r*.92,3,q.r*.92),P('s','#3f8f4a',q.x,10,q.y,q.r*.75,22,q.r*.75),P('b','#92400e',q.dx,3,q.dy,34,3,12));for(let k=0;k<6;k++){const a=k*1.047+.3,rr=q.r*.45,x=q.x+Math.cos(a)*rr,y=q.y+Math.sin(a)*rr;g.add(P('c','#78350f',x,16,y,2.2,26,2.2),P('k','#16a34a',x,34,y,12,16,12))}SC.add(g);FXM.set(q,g)}}
 for(const[k,m]of FXM)if(k&&k.q!==undefined&&k.b!==undefined&&k.dx!==undefined&&!live.has(k)){SC.remove(m);FXM.delete(k)}};
const an42=animate3;animate3=function(){an42();try{if(!PL||!PL.g)return;if(PL.boatFor!==PL.g){PL.boatFor=PL.g;PL.boat=GR(P('b','#92400e',0,2,0,36,5,17),P('b','#b45309',16,4,0,10,4,10),P('c','#fde68a',0,18,0,1.4,30,1.4),P('b','#f8fafc',6,20,0,.8,16,14));PL.g.add(PL.boat)}PL.boat.visible=!!C.boat}catch(x){er('barco: '+x.message)}};
ACH.push(['isla1','Primera isla explorada',()=>S.st.s>=1,5000],['isla6','Archipi\u00e9lago completo',()=>SEA&&SEA.length&&SEA.every(q=>q.done)&&S.st.s>=6,50000]);
const rc42=renderCod;renderCod=function(){rc42();const Z=S.sea2;$('codl').insertAdjacentHTML('beforeend',`<hr><b>\u26f5 Archipi\u00e9lago</b><div class='m'>Toma el Muelle (esquina inferior derecha del Refugio). Navegas con +60% de velocidad, desembarcas en 6 islas y en cada una hay una misi\u00f3n aleatoria: exterminio, tesoro enterrado, rescate de n\u00e1ufragos o una bestia. En el mar hay misiones de navegaci\u00f3n y criaturas marinas. Islas exploradas: ${Z?Object.keys(Z.isl||{}).length:0}/6.${Z&&Z.mis?' Misi\u00f3n actual: '+seaTxt():''}</div>`)};
TESTS.push(['Archipi\u00e9lago: islas coherentes y misiones',()=>{const sv=S.sea2;S.sea2={seed:12345,isl:{},mis:null};const a=seaLayout();S.sea2.seed=12345;const b=seaLayout();const same=JSON.stringify(a.map(q=>[q.x|0,q.y|0,q.q]))===JSON.stringify(b.map(q=>[q.x|0,q.y|0,q.q]));const sp=a.every((q,i)=>a.every((w,j)=>i===j||Math.hypot(q.x-w.x,q.y-w.y)>q.r+w.r+300))&&a.every(q=>q.dx>0&&q.dx<5200&&q.dy>0&&q.dy<3800);S.sea2=sv;return a.length===6&&same&&sp}]);
/* ============ v43: EQUILIBRIO DEL METAPROGRESO ============ */
// El da\u00f1o % aditivo est\u00e1 muy comprimido (20 renacimientos = +80% nominal pero solo +7% de DPS real). Renacer, estrellas, libro de historia y t\u00edtulos ahora multiplican el DPS y la vida al final del c\u00e1lculo.
// Valores m\u00e1ximos: renacer x1,6 (da\u00f1o y vida), estrellas armas +15% / joyas +10% da\u00f1o / armaduras +24% vida, libro +3% da\u00f1o, t\u00edtulo hasta +4%.
const ca43=calc;calc=function(){const s=ca43();let md=1,mh=1;const n=rbN();md+=.03*n;mh+=.03*n;
 for(const k in S.eq){if(k[0]==='_')continue;const it=S.eq[k],st=it&&it.st|0;if(!st)continue;const g=strKind(k);if(g==='w')md+=.03*st;else if(g==='j')md+=.01*st;else if(g==='d')mh+=.012*st}
 md+=Math.floor(Object.keys(S.lore||{}).length/5)/100;
 try{const T=tiS(),t=TIT.find(x=>x[0]===T.cur);if(t&&t[2]())for(const a of t[3]){if(a.id==='dmg')md+=a.v/100;else if(a.id==='hp')mh+=a.v/100}}catch(x){}
 s.dm*=md;s.dps*=md;s.hp*=mh;s.mmd=md;s.mmh=mh;return s};
/* ============ v44: REVISI\u00d3N DE COMPATIBILIDAD ============ */
// La montura (G) y el barco no se acumulan: al navegar te desmontas
const st44=step;step=function(dt){if(C&&C.boat&&C.mnt)C.mnt=false;st44(dt)};
/* ============ v44b: REINO DE LOS DUENDES, 4 ENEMIGOS NUEVOS Y MAESTR\u00cdA DE ARTESANOS ============ */
document.head.insertAdjacentHTML('beforeend',"<style>button:disabled{opacity:.4}</style>");
// ---- 4 tipos de enemigo nuevos (cangrejo, pirata esqueleto, sirena, medusa) con modelo 3D propio ----
Object.assign(VAR,{crab:[1.6,.9,.8,1.1,'x','#dc2626',0,0],pirate:[1.1,1.2,1,1,'c','#a8a29e',0,0],siren:[.9,1.1,1.1,1,'g','#34d399',VAR.archer[6],VAR.archer[7]],jelly:[.8,.7,.6,1,'s','#a78bfa',0,0]});
EN3.crab=()=>{const g=GR(BL(0,6,0,9,4.5,7,'#dc2626'),BL(6,10,2.5,1.6,1.6,1.6,'#fde047',{emissive:'#f59e0b'}),BL(6,10,-2.5,1.6,1.6,1.6,'#fde047',{emissive:'#f59e0b'}));for(const z of[1,-1]){g.add(LB([5,7,3*z],[8,10,2.5*z],.7,'#b91c1c'),LB([5,6,6*z],[12,7,10*z],1.5,'#b91c1c'),BL(13.5,8,11.5*z,3.6,2.6,2.2,'#ef4444'));for(let i=0;i<3;i++)g.add(LB([i*2.6-2,5,5*z],[i*3-3,3,10*z],.9,'#991b1b'),LB([i*3-3,3,10*z],[i*3.4-4,.4,13*z],.8,'#991b1b'))}return g};
EN3.pirate=()=>X(hum({cloth:'#7f1d1d',legs:'#1c1917',hair:'#1c1917',skin:'#d6d3d1',boots:'#0c0a09'}),P('c','#111827',0,28,0,5.6,.9,5.6),P('k','#111827',0,30.5,0,4.2,4,4.2),BL(2,25,0,3,1.2,4.4,'#111827'),LB([3,10.5,7.4],[9,18,10],.6,'#9ca3af'),BL(9.6,18.6,10.2,1.4,1.4,1.4,'#fbbf24'));
EN3.siren=()=>X(hum({cloth:'#0f766e',legs:'#14b8a6',hair:'#34d399',skin:'#a7f3d0'}),P('k','#14b8a6',0,5,0,7.5,12,7.5),P('k','#0d9488',-8,4,0,2,10,6),eye(3.4,24.8,1.4,'#34d399'),eye(3.4,24.8,-1.4,'#34d399'));
EN3.jelly=()=>{const g=GR(BL(0,16,0,8.5,6,8.5,'#a78bfa',{transparent:true,opacity:.62}),BL(0,15,0,3.4,2.6,3.4,'#7c3aed',{emissive:'#6d28d9'}));for(let i=0;i<7;i++){const a=i*.9,x=Math.cos(a)*4.5,z=Math.sin(a)*4.5;g.add(LB([x,12,z],[x*1.3,5,z*1.3],.7,'#c4b5fd',{transparent:true,opacity:.7}),LB([x*1.3,5,z*1.3],[x*1.1,1,z*1.1],.5,'#c4b5fd',{transparent:true,opacity:.6}))}return g};
SEABIO.ros=['ghost','bat','slime','crab','jelly','siren','pirate'];
// ---- Reino de los Duendes (estilo Diablo 3): el duende del tesoro suelta un portal el 30% de las veces. 90 s para abrir cofres y cazar duendes ----
var GP=[],GRET=null;
const lz44=loadZone;loadZone=function(z,f){GP=[];lz44(z,f)};
const sw44=startWorld;startWorld=function(z){GP=[];sw44(z)};
const kg44=kill;kill=function(e){kg44(e);try{if(e.gob&&Q&&Q.zone&&Q.gr===undefined&&Math.random()<.3){GP.push({x:e.x,y:e.y,t:60,f:0,c:0});msg('\u00a1El duende abre un portal dorado! (60 s)')}}catch(x){er('portal: '+x.message)}};
const stg=step;step=function(dt){stg(dt);if(!GP.length||!C||!C.on)return;try{for(const p of GP){p.t-=dt;p.c-=dt;p.f-=dt;if(p.f<=0){p.f=.3;TG.push({x:p.x,y:p.y,r:30,t:.35,fx:1});burst(p.x,p.y,3,'#fde047',40,1)}if(p.c<=0&&Math.hypot(p.x-C.x,p.y-C.y)<30){p.c=15;PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>\ud83c\udf1f Portal del Reino de los Duendes</h2><p>Dentro hay cofres y duendes cargados de oro. Tendr\u00e1s 90 segundos.</p><button data-a='gr0'>Entrar</button><button class='s' data-a='close'>Ahora no</button></div>"}}GP=GP.filter(p=>p.t>0)}catch(x){er('portal: '+x.message)}};
const GBIO={n:'Reino de los Duendes',bg:'#3b2a05',gr:'#a16207',ob:['#facc15','#ca8a04'],tint:'#fde047',ros:['goblinT']};
function startGoblin(){GRET=ZID;const a=+ZID[1]||0;runQ({zone:1,hx:1+.25*a,dx:1,txt:'Reino',mk:[],bio:GBIO,zn:'Reino de los Duendes',gr:1,gt:90,go:0,ga:a,spawn(){goblinBuild(a)},tick(dt){goblinTick(dt)},kill(e){goblinKill(e)},hud(){goblinHud()}})}
function goblinBuild(a){ZID='w'+Math.min(4,a);SH=null;MW=2200;MH=1600;OB=[];E=[];PJ=[];EP=[];ZN=[];TG=[];DR=[];NP=[];CH=[];WPT=[];TRP=[];LVR=null;VT=[];RIV=null;Q.bio=GBIO;Q.mk=[];Q.boss=null;Q.zn='Reino de los Duendes';C.boat=0;
 DR.push({x:90,y:800,to:'w0',l:'\ud83c\udf1f Salir'});for(let k=0;k<26;k++){const x=rf(300,2100),y=rf(80,1520);if(Math.hypot(x-220,y-800)<200)continue;OB.push({x,y,r:rf(14,26),k:k%2})}
 for(let i=0;i<28;i++)CH.push({x:rf(350,2100),y:rf(90,1500),o:0,gd:1});
 for(let i=0;i<14;i++){const e=mkT(rf(500,2100),rf(90,1500),'goblinT');e.hp*=.5;e.max=e.hp;e.sp*=1.6;e.dmg=0;e.gb=1;E.push(e)}
 C.x=220;C.y=800;C.dc=1.5;C.tgt=null;obGrid();try{reachAudit(true)}catch(x){}obGrid();rebuild3();C.s=calc();msg('\u00a1Reino de los Duendes! 90 s: abre cofres y atrapa duendes.')}
function goblinEnd(){const Qn=Q.go,a=Q.ga;if(Qn>=20){S.bs=(S.bs|0)+10;for(let i=0;i<2;i++)lootX('jefe',ilv(a)+3,null,0,'Reino');msg('\u00a1Bot\u00edn extra por '+Qn+' cofres!')}PAUSE=1;ov.style.display='block';ov.innerHTML="<div class='bx'><h2>\ud83c\udf1f Reino de los Duendes</h2><p>El portal se cierra. Cofres abiertos: "+Qn+"/28.</p><button data-a='gr1'>Volver</button></div>"}
function goblinTick(dt){C.dc-=dt;C.pc=Math.max(0,(C.pc||0)-dt);NEAR=null;const a=Q.ga;
 for(const c of CH)if(!c.o&&Math.hypot(c.x-C.x,c.y-C.y)<26){c.o=1;Q.go++;S.gold+=Math.round(goldFor(a,.15));if(Math.random()<.5)lootX('normal',ilv(a)+1,null,0,'Cof');if(Math.random()<.05)jwDrop();burst(c.x,c.y,10,'#fde047',60)}
 for(const e of E)if(e.gb&&!e.dead){const d=Math.hypot(e.x-C.x,e.y-C.y)||1;if(d<380){e.x=cl(e.x+(e.x-C.x)/d*e.sp*dt*1.3,40,MW-40);e.y=cl(e.y+(e.y-C.y)/d*e.sp*dt*1.3,40,MH-40)}}
 if(C.dc<=0)for(const d of DR)if(Math.hypot(d.x-C.x,d.y-C.y)<30){C.dc=5;Q.gt=0}
 if(Q.gt>0&&(Q.gt-=dt)<=0){Q.gt=-1;goblinEnd()}}
function goblinKill(e){const a=Q.ga;if(e.gb){S.gold+=Math.round(goldFor(a,.4));if(Math.random()<.6)lootX('normal',ilv(a)+2,null,0,'Duende');if(Math.random()<.04)lgGrant(1)}}
function goblinHud(){cx.save();cx.translate(-CX,-CY);for(const d of DR){cx.fillStyle='#fde04788';cx.fillRect(d.x-14,d.y-14,28,28);cx.fillStyle='#fff';cx.font='11px sans-serif';cx.fillText(d.l,d.x-24,d.y-20)}for(const c of CH){cx.fillStyle=c.o?'#57534e':'#facc15';cx.fillRect(c.x-9,c.y-7,18,14)}cx.restore();hudTxt('\u23f1 '+Math.max(0,Math.ceil(Q.gt))+' s \u00b7 cofres '+Q.go+'/28 \u00b7 duendes '+E.filter(e=>e.gb&&!e.dead).length)}
ACT.gr0=()=>{menu();GP=[];startGoblin()};
ACT.gr1=()=>{menu();startWorld(GRET||'town')};
ACH.push(['gr1','Reino de los Duendes visitado',()=>S.st.g>=1,5000],['gr20','Reino: 20 cofres en una visita',()=>S.st.gm>=20,20000]);
const goEnd0=goblinEnd;goblinEnd=function(){S.st.g=(S.st.g|0)+1;S.st.gm=Math.max(S.st.gm|0,Q.go);goEnd0()};
// ---- Maestr\u00eda de artesanos (Diablo 3: entrenar al herrero y al joyero): hasta nivel 10, -5% de costo por nivel en estrellas, gemas legendarias y joyas ----
const maeD=k=>1-.05*((S.mae&&S.mae[k])|0);
const maeCost=n=>[Math.round(20000*(n+1)**1.6),10*(n+1)];
function maeUp(k){S.mae=S.mae||{h:0,j:0};const n=S.mae[k]|0;if(n>=10)return msg('Maestr\u00eda m\u00e1xima.');const c=maeCost(n);if(S.gold<c[0]||(S.bs|0)<c[1])return msg('Necesitas '+F(c[0])+' oro y '+c[1]+' fragmentos.');S.gold-=c[0];S.bs-=c[1];S.mae[k]=n+1;msg((k==='h'?'Herrero':'Joyero')+' nivel '+(n+1)+': -'+5*(n+1)+'% de costos.');maeRefresh();if(PT==='npc')renderNpc();render()}
const MAEI=NPCM.armero[1].length;NPCM.armero[1].push(['Maestr\u00eda del Herrero','',()=>maeUp('h'),0]);
function maeRefresh(){const n=(S.mae&&S.mae.h)|0,c=maeCost(n);const e=NPCM.armero[1][MAEI];e[0]='Maestr\u00eda del Herrero (nivel '+n+'/10)';e[1]=n>=10?'M\u00e1ximo: -50% de costo en estrellas':'Nivel '+(n+1)+': -'+5*(n+1)+'% de costo en estrellas \u00b7 '+F(c[0])+' oro + '+c[1]+' \ud83e\ude78'}
maeRefresh();
const rj44=renderJoy;renderJoy=function(){rj44();const n=(S.mae&&S.mae.j)|0,c=maeCost(n);$('joyl').insertAdjacentHTML('beforeend',`<hr><b>\ud83d\udee0\ufe0f Maestr\u00eda del Joyero</b> nivel ${n}/10 <div class='m'>-5% de costo por nivel en gemas legendarias y joyas del \u00e1rbol (ahora -${5*n}%). ${n<10?'<button class="sm" onclick="maeUp(\'j\')">Subir a '+(n+1)+' \u00b7 '+F(c[0])+' oro + '+c[1]+' \ud83e\ude78</button>':'M\u00e1ximo.'}</div>`)};
const rc44b=renderCod;renderCod=function(){rc44b();$('codl').insertAdjacentHTML('beforeend',`<b>\ud83c\udf1f Reino de los Duendes</b><div class='m'>El duende del tesoro suelta un portal dorado el 30% de las veces (dura 60 s). Dentro: 28 cofres y 14 duendes durante 90 s; con 20 cofres o m\u00e1s hay bot\u00edn extra. Visitas: ${S.st.g|0} \u00b7 mejor: ${S.st.gm|0} cofres.</div><b>\ud83d\udee0\ufe0f Maestr\u00eda de artesanos</b><div class='m'>Herrero (Armero): nivel ${(S.mae&&S.mae.h)|0}/10, -${5*((S.mae&&S.mae.h)|0)}% en estrellas. Joyero: nivel ${(S.mae&&S.mae.j)|0}/10, -${5*((S.mae&&S.mae.j)|0)}% en gemas legendarias y joyas.</div>`)};
TESTS.push(['Enemigos nuevos, Reino de los Duendes y maestr\u00eda',()=>{for(const t of['crab','pirate','siren','jelly']){const e=mkT(0,0,t);if(!(e.hp>0)||!EN3[t])return false}const sv=S.mae;S.mae={h:10,j:0};const c0=strCost(0)[0];S.mae={h:0,j:0};const c1=strCost(0)[0];S.mae=sv;return c0<c1*.55&&typeof startGoblin==='function'}]);
// ---- C\u00f3dice en secciones plegables (cada <b> de nivel superior abre una secci\u00f3n); recuerda cu\u00e1les dejaste abiertas ----
var CODOPEN=new Set(['\ud83d\udcc5 Desaf\u00edos diarios']);
const rc44=renderCod;renderCod=function(){rc44();try{const root=$('codl'),nodes=[...root.childNodes];root.innerHTML='';
 const bar=document.createElement('div');bar.style.cssText='display:flex;gap:6px;margin:4px 0';bar.innerHTML="<button class='sm s' id='codA'>Abrir todo</button><button class='sm s' id='codC'>Cerrar todo</button>";root.appendChild(bar);
 let det=null,n=0;const all=[];
 for(const nd of nodes){if(nd.nodeType===1&&nd.tagName==='B'){const dt=document.createElement('details'),sm=document.createElement('summary');det=dt;sm.textContent=nd.textContent;sm.style.cssText='font-weight:700;cursor:pointer;padding:7px 0;border-bottom:1px solid var(--bd,#ddd)';dt.appendChild(sm);if(CODOPEN.has(nd.textContent))dt.open=true;dt.addEventListener('toggle',()=>{dt.open?CODOPEN.add(sm.textContent):CODOPEN.delete(sm.textContent)});root.appendChild(dt);all.push(dt);n++}
  else if(nd.nodeType===1&&nd.tagName==='HR')continue;else if(det)det.appendChild(nd);else root.appendChild(nd)}
 $('codA').onclick=()=>all.forEach(d=>d.open=true);$('codC').onclick=()=>all.forEach(d=>d.open=false)}catch(e){er('c\u00f3dice: '+e.message)}};
TESTS.push(['C\u00f3dice en secciones plegables sin perder contenido',()=>{const t0=renderCod;showTab('cod');const d=document.querySelectorAll('#codl details').length;return d>=15&&document.getElementById('codA')!==null}]);
load();newc();applyBar();render();startWorld('town');menu('main');try{localStorage.removeItem('arpg-boot')}catch(e){}window.__ready=1;
