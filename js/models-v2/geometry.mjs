// Shared topology for native renderer and glTF exporter.
// All geometry centered at origin, each axis has extent one.
const octagon=[[-.5,-.32],[-.32,-.5],[.32,-.5],[.5,-.32],[.5,.32],[.32,.5],[-.32,.5],[-.5,.32]];
const regular=n=>Array.from({length:n},(_,i)=>[Math.cos(i*2*Math.PI/n)*.5,Math.sin(i*2*Math.PI/n)*.5]);
const quad=[[-.5,-.5],[.5,-.5],[.5,.5],[-.5,.5]];
function mesh(ring,levels){
  const positions=[],normals=[];
  const rings=levels.map(([y,s])=>ring.map(([x,z])=>[x*s,y,z*s]));
  function triangle(a,b,c){
    const ab=b.map((v,i)=>v-a[i]),ac=c.map((v,i)=>v-a[i]);
    let n=[ab[1]*ac[2]-ab[2]*ac[1],ab[2]*ac[0]-ab[0]*ac[2],ab[0]*ac[1]-ab[1]*ac[0]];
    const len=Math.hypot(...n);if(len<1e-10)return;
    n=n.map(v=>v/len);
    for(const p of [a,b,c]){positions.push(...p);normals.push(...n);}
  }
  for(let k=0;k<rings.length-1;k++)for(let i=0;i<ring.length;i++){
    const j=(i+1)%ring.length,a=rings[k][i],b=rings[k][j],c=rings[k+1][j],d=rings[k+1][i];
    triangle(a,d,c);triangle(a,c,b);
  }
  for(let i=1;i<ring.length-1;i++){
    triangle(rings[0][0],rings[0][i],rings[0][i+1]);
    triangle(rings.at(-1)[0],rings.at(-1)[i+1],rings.at(-1)[i]);
  }
  return {positions,normals,triangles:positions.length/9};
}
export const SHAPES=Object.freeze({
  box:mesh(quad,[[-.5,1],[.5,1]]),
  plate:mesh(octagon,[[-.5,.77],[-.35,1],[.35,1],[.5,.77]]),
  taper:mesh(octagon,[[-.5,1],[.14,.85],[.5,.42]]),
  gem:mesh(regular(6),[[-.5,0],[-.12,1],[.15,1],[.5,0]]),
  rod:mesh(regular(8),[[-.5,1],[.5,1]]),
  rib:mesh(quad,[[-.5,.75],[0,1],[.5,.75]])
});
