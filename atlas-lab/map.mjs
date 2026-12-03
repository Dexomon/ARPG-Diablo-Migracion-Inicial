import {edgeKey,edgeState} from './model.mjs';

const palette=['#dda773','#88c99a','#a09ee5','#e1c874','#cb91ae','#91b8a8','#82b8da','#d4aa91','#b9bd8a'];
const symbols={'raíz':'✧',menor:'•',notable:'◆','especialización':'▲',engarce:'○','maestría':'✶',clave:'⬡'};
const ink={bloqueado:'#536460',disponible:'#a5b8a4',asignado:'#eec27c',planificado:'#e0a7bd',ruta:'#acf6de'};
const dashes={bloqueado:[1,4],disponible:[4,3],asignado:[],planificado:[9,3,2,3],ruta:[]};
export function layout(atlas,index){
  const cols=Math.ceil(Math.sqrt(atlas.regions.length));
  const authored=atlas.nodes.some(n=>index.metadata?.[n.id]?.effect);
  const pitch=Math.max(authored?640:0,Math.ceil(Math.sqrt(Math.max(...atlas.regions.map(r=>r.nodeIds.length))))*58+110);
  const points=new Map(), regions=[];
  atlas.regions.forEach((r,i)=>{
    const x=(i%cols)*pitch+(Math.floor(i/cols)%2)*pitch*.13,y=Math.floor(i/cols)*pitch;
    const nodes=r.nodeIds.map(id=>index.nodes.get(id)).sort((a,b)=>Number(!!b.root)-Number(!!a.root)||a.id.localeCompare(b.id,'en',{numeric:true}));
    const color=palette[i%palette.length];
    regions.push({x,y:y-pitch*(authored?.48:.42),label:nodes[0].discipline,color});
    const position=(node,radius,angle)=>points.set(node.id,{id:node.id,node,x:x+radius*Math.cos(angle),y:y+radius*Math.sin(angle),color});
    if(authored&&nodes.every(n=>index.metadata[n.id])){
      const groups=Map.groupBy(nodes.filter(n=>!n.root),n=>index.metadata[n.id].branch);
      for(const root of nodes.filter(n=>n.root))position(root,0,0);
      [...groups.values()].forEach((group,k)=>{
        const angle=-Math.PI/2+k*2*Math.PI/groups.size;
        // La secuencia se toma de la topología: recorrido por la rama partiendo
        // del primer ID, sin convertir el layout en autoridad de reglas.
        const members=new Map(group.map(n=>[n.id,n])),visited=new Set(),ordered=[];
        function visit(id){
          if(visited.has(id))return;
          visited.add(id);ordered.push(members.get(id));
          for(const next of index.adjacent.get(id).filter(n=>members.has(n)).sort((a,b)=>a.localeCompare(b,'en',{numeric:true})))visit(next);
        }
        for(const n of group)visit(n.id);
        ordered.forEach((node,j)=>position(node,48+23*j,angle));
      });
    }else nodes.forEach((node,j)=>position(node,23*Math.sqrt(j),j*2.399963));
  });
  const all=[...points.values()];
  const left=Math.min(...all.map(p=>p.x))-65,top=Math.min(...regions.map(r=>r.y))-24;
  const right=Math.max(...all.map(p=>p.x))+65,bottom=Math.max(...all.map(p=>p.y))+50;
  return {points,regions,left,top,right,bottom,edges:atlas.edges.map(([a,b])=>[points.get(a),points.get(b),edgeKey(a,b)])};
}
export function zoomAt(c,x,y,factor){
  const z=Math.max(c.min,Math.min(5,c.z*factor));
  c.x+=x*(1/c.z-1/z);c.y+=y*(1/c.z-1/z);c.z=z;
}
export class AtlasMap {
  constructor(canvas,mini,onSelect){
    this.canvas=canvas;this.mini=mini;this.onSelect=onSelect;
    this.camera={x:0,y:0,z:1,min:.03};this.pointers=new Map();
    new ResizeObserver(()=>this.request()).observe(canvas);
    const local=e=>{const b=canvas.getBoundingClientRect();return {x:e.clientX-b.left-b.width/2,y:e.clientY-b.top-b.height/2};};
    canvas.onwheel=e=>{e.preventDefault();const p=local(e);this.zoom(Math.exp(-Math.sign(e.deltaY)*Math.min(.35,Math.abs(e.deltaY)*.003)),p);};
    canvas.onpointerdown=e=>{
      if(e.button!==0)return;
      canvas.setPointerCapture(e.pointerId);
      const p=local(e);this.pointers.set(e.pointerId,p);
      if(this.pointers.size===1){this.start=p;this.drag=false;}else this.drag=true;
    };
    canvas.onpointermove=e=>{
      if(!this.pointers.has(e.pointerId))return;
      const p=local(e),old=this.pointers.get(e.pointerId),c=this.camera;
      const other=[...this.pointers].find(([id])=>id!==e.pointerId)?.[1];
      if(other){
        const distance=v=>Math.max(1,Math.hypot(v.x-other.x,v.y-other.y));
        const mid={x:(old.x+other.x)/2,y:(old.y+other.y)/2};
        zoomAt(c,mid.x,mid.y,distance(p)/distance(old));
        c.x+=(old.x-p.x)/(2*c.z);c.y+=(old.y-p.y)/(2*c.z);
      }else{
        if(Math.hypot(p.x-this.start.x,p.y-this.start.y)>4)this.drag=true;
        c.x+=(old.x-p.x)/c.z;c.y+=(old.y-p.y)/c.z;
      }
      this.pointers.set(e.pointerId,p);this.request();
    };
    canvas.onpointerup=e=>{
      if(!this.pointers.delete(e.pointerId)||this.drag||!this.data)return;
      const p=local(e),c=this.camera;let nearest=null,best=18;
      for(const n of this.data.points.values()){
        if(!this.layer.matches.has(n.id))continue;
        const d=Math.hypot((n.x-c.x)*c.z-p.x,(n.y-c.y)*c.z-p.y);
        if(d<best){nearest=n;best=d;}
      }
      if(nearest)this.onSelect(nearest.id,false);
    };
    canvas.onpointercancel=canvas.onlostpointercapture=e=>{this.pointers.delete(e.pointerId);this.drag=true;};
    canvas.onkeydown=e=>{
      const dirs={ArrowLeft:[-1,0],ArrowRight:[1,0],ArrowUp:[0,-1],ArrowDown:[0,1]};
      if(dirs[e.key]){e.preventDefault();const [dx,dy]=dirs[e.key];this.camera.x+=dx*48/this.camera.z;this.camera.y+=dy*48/this.camera.z;this.request();}
      if(['+','=','-'].includes(e.key)){e.preventDefault();this.zoom(e.key==='-'?.8:1.25);}
    };
    mini.onclick=e=>{
      if(!this.overview)return;
      const b=mini.getBoundingClientRect(),{scale,ox,oy}=this.overview;
      this.camera.x=(e.clientX-b.left-ox)/scale;this.camera.y=(e.clientY-b.top-oy)/scale;this.request();
    };
  }
  zoom(factor,p={x:0,y:0}){zoomAt(this.camera,p.x,p.y,factor);this.request();}
  center(id){const p=this.data.points.get(id);Object.assign(this.camera,{x:p.x,y:p.y,z:1.35});this.request();}
  fit(){
    const d=this.data;
    const z=Math.min(this.canvas.clientWidth/(d.right-d.left),this.canvas.clientHeight/(d.bottom-d.top))*.98;
    Object.assign(this.camera,{x:(d.left+d.right)/2,y:(d.top+d.bottom)/2,z,min:Math.min(.03,z)});this.request();
  }
  request(){if(!this.frame)this.frame=requestAnimationFrame(()=>{this.frame=0;if(this.data&&this.layer)this.draw();});}
  context(canvas){
    const w=canvas.clientWidth,h=canvas.clientHeight,r=Math.min(devicePixelRatio,2);
    if(canvas.width!==Math.round(w*r)||canvas.height!==Math.round(h*r)){canvas.width=Math.round(w*r);canvas.height=Math.round(h*r);}
    const ctx=canvas.getContext('2d');ctx.setTransform(r,0,0,r,0,0);ctx.clearRect(0,0,w,h);return ctx;
  }
  draw(){
    const ctx=this.context(this.canvas),w=this.canvas.clientWidth,h=this.canvas.clientHeight,c=this.camera,d=this.data,l=this.layer;
    const x=p=>(p.x-c.x)*c.z+w/2,y=p=>(p.y-c.y)*c.z+h/2;
    for(const r of d.regions){
      ctx.fillStyle=r.color;ctx.font='small-caps '+Math.max(10,Math.min(22,17*c.z))+'px Georgia';ctx.textAlign='center';
      ctx.fillText(r.label,x(r),y(r));
    }
    for(const [a,b,key] of d.edges){
      const ax=x(a),ay=y(a),bx=x(b),by=y(b);
      if(Math.max(ax,bx)<0||Math.min(ax,bx)>w||Math.max(ay,by)<0||Math.min(ay,by)>h)continue;
      const base=edgeState(a.id,b.id,l.statuses,l.routes,key);
      const style=base!=='ruta' && l.plannedRoutes.has(key)?'planificado':base;
      ctx.strokeStyle=ink[style];ctx.lineWidth=style==='ruta'?2.5:1;ctx.setLineDash(c.z<.45&&style==='bloqueado'?[]:dashes[style]);
      ctx.globalAlpha=l.matches.has(a.id)&&l.matches.has(b.id)?(style==='bloqueado'?.48:1):.12;
      ctx.beginPath();ctx.moveTo(ax,ay);ctx.lineTo(bx,by);ctx.stroke();
    }
    ctx.setLineDash([]);let visible=0;
    for(const p of d.points.values()){
      const px=x(p),py=y(p);if(px< -12||px>w+12||py< -12||py>h+12)continue;
      visible++;const sel=p.id===l.selected,active=l.statuses.active.has(p.id),goal=l.statuses.planned.has(p.id);
      ctx.globalAlpha=l.matches.has(p.id)?1:.2;
      const size=Math.max(2.2,Math.min(p.node.root?17:12,(p.node.root?13:9)*c.z));
      ctx.beginPath();ctx.arc(px,py,size,0,Math.PI*2);ctx.fillStyle=active?'#57462f':'#192327';ctx.fill();
      ctx.strokeStyle=p.color;ctx.lineWidth=active?2:1;ctx.stroke();
      if(sel||goal){ctx.beginPath();ctx.arc(px,py,size+4,0,Math.PI*2);ctx.setLineDash(goal?[3,2]:[]);ctx.strokeStyle=sel?'#fff0c8':ink.planificado;ctx.stroke();ctx.setLineDash([]);}
      if(size>=5){ctx.fillStyle=p.color;ctx.font=Math.round(size*1.6)+'px Georgia';ctx.textAlign='center';ctx.fillText(symbols[p.node.kind],px,py+size*.52);}
      if(sel&&c.z>=.6){ctx.fillStyle='#fff1d5';ctx.font='13px Georgia';ctx.fillText(p.node.label,px,py+size+20);}
    }
    ctx.globalAlpha=1;this.canvas.dataset.visible=visible;
    this.drawMini(w,h);
  }
  drawMini(w,h){
    const mini=this.mini,ctx=this.context(mini),d=this.data,c=this.camera;
    const scale=Math.min(mini.clientWidth/(d.right-d.left),mini.clientHeight/(d.bottom-d.top));
    const ox=(mini.clientWidth-(d.right+d.left)*scale)/2,oy=(mini.clientHeight-(d.bottom+d.top)*scale)/2;
    this.overview={scale,ox,oy};
    if(this.miniData!==d || this.miniWidth!==mini.width || this.miniHeight!==mini.height){
      this.miniData=d;this.miniWidth=mini.width;this.miniHeight=mini.height;
      this.backdrop=document.createElement('canvas');
      this.backdrop.width=mini.width;this.backdrop.height=mini.height;
      const bg=this.backdrop.getContext('2d');
      bg.scale(mini.width/mini.clientWidth,mini.height/mini.clientHeight);
      for(const p of d.points.values()){bg.fillStyle=p.color;bg.fillRect(ox+p.x*scale,oy+p.y*scale,1.5,1.5);}
    }
    ctx.drawImage(this.backdrop,0,0,mini.clientWidth,mini.clientHeight);
    ctx.strokeStyle='#ffe0a1';ctx.strokeRect(ox+(c.x-w/(2*c.z))*scale,oy+(c.y-h/(2*c.z))*scale,w/c.z*scale,h/c.z*scale);
  }
}
