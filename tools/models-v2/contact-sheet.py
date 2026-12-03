"""Offline orthographic rasterization of the exported glTF: no CDN/browser required.
Optional installed Python packages: NumPy and Pillow. No assets generated externally.
"""
from pathlib import Path
import base64,json,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont
root=Path(__file__).resolve().parents[2]
doc=json.loads((root/'assets/models-v2/collection.gltf').read_text())
data=base64.b64decode(doc['buffers'][0]['uri'].split(',')[1])
def array(idx):
    a=doc['accessors'][idx];v=doc['bufferViews'][a['bufferView']]
    return np.frombuffer(data,dtype='<f4',count=a['count']*{'SCALAR':1,'VEC3':3,'VEC4':4}[a['type']],offset=v.get('byteOffset',0)).reshape(a['count'],-1)
def matrix(n):
    x,y,z,w=n.get('rotation',[0,0,0,1]);m=np.eye(4)
    m[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])@np.diag(n.get('scale',[1,1,1]))
    m[:3,3]=n.get('translation',[0,0,0]);return m
def collect(idx,parent,meshes,top=False):
    n=doc['nodes'][idx];local=matrix(n)
    if top:local[:3,3]=0
    m=parent@local
    if 'mesh' in n:
        p=doc['meshes'][n['mesh']]['primitives'][0];v=array(p['attributes']['POSITION'])
        v=v@m[:3,:3].T+m[:3,3]
        color=np.asarray(doc['materials'][p['material']]['pbrMetallicRoughness']['baseColorFactor'][:3])
        meshes.append((v.reshape(-1,3,3),color))
    for c in n.get('children',[]):collect(c,m,meshes)
def raster(idx,width,height,angle=34,elev=16):
    meshes=[];collect(idx,np.eye(4),meshes,True)
    world=np.concatenate([v.reshape(-1,3) for v,_ in meshes]);ctr=(world.min(0)+world.max(0))/2
    az,el=np.deg2rad([angle,elev]);forward=np.array([np.cos(az)*np.cos(el),np.sin(el),np.sin(az)*np.cos(el)])
    right=np.array([-np.sin(az),0,np.cos(az)]);up=np.cross(right,forward)
    axes=np.stack([right,-up,forward],axis=1)
    projected=(world-ctr)@axes;extent=np.ptp(projected[:,:2],axis=0)
    scale=min(width*.81/max(extent[0],.01),height*.83/max(extent[1],.01))
    center=(projected[:,:2].max(0)+projected[:,:2].min(0))/2
    out=np.zeros((height,width,3),dtype=np.uint8);out[:]=[29,37,45]
    zbuf=np.full((height,width),-np.inf)
    source=np.array([.75,.9,.35]);source/=np.linalg.norm(source)
    for tris,color in meshes:
        normals=np.cross(tris[:,1]-tris[:,0],tris[:,2]-tris[:,0]);normals/=np.linalg.norm(normals,axis=1,keepdims=True)
        for face,normal in zip(tris,normals):
            if normal@forward<=0:continue
            p=(face-ctr)@axes;p[:,:2]=(p[:,:2]-center)*scale+[width/2,height/2]
            lo=np.maximum(np.floor(p[:,:2].min(0)).astype(int),0);hi=np.minimum(np.ceil(p[:,:2].max(0)).astype(int),[width-1,height-1])
            if np.any(hi<lo):continue
            X,Y=np.meshgrid(np.arange(lo[0],hi[0]+1)+.5,np.arange(lo[1],hi[1]+1)+.5)
            a,b,c=p;den=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
            if abs(den)<1e-7:continue
            u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/den
            v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/den;w=1-u-v
            depth=u*a[2]+v*b[2]+w*c[2];ys=slice(lo[1],hi[1]+1);xs=slice(lo[0],hi[0]+1)
            mask=(u>=0)&(v>=0)&(w>=0)&(depth>zbuf[ys,xs])
            zbuf[ys,xs][mask]=depth[mask]
            shaded=np.clip(color*(.44+.8*max(0,normal@source)),0,1)
            srgb=np.where(shaded<=.0031308,12.92*shaded,1.055*shaded**(1/2.4)-.055)
            out[ys,xs][mask]=np.round(srgb*255).astype(np.uint8)
    return Image.fromarray(out)
def font(size,bold=False):
    path='/usr/share/fonts/truetype/dejavu/DejaVuSans'+('-Bold' if bold else '')+'.ttf'
    try:return ImageFont.truetype(path,size)
    except OSError:return ImageFont.load_default()
def sheet(items,name,cols,w,h,title):
    rows=math.ceil(len(items)/cols);img=Image.new('RGB',(cols*w+16*(cols+1),rows*(h+40)+100),(17,23,29));draw=ImageDraw.Draw(img)
    draw.text((20,15),title,font=font(25,True),fill='#e5d8c3');draw.text((20,50),'ARPG 008C1 · render de geometría glTF original · prototipo',font=font(13),fill='#b4bdc4')
    for i,idx in enumerate(items):
        x=16+(i%cols)*(w+16);y=80+(i//cols)*(h+40);img.paste(raster(idx,w,h,angle=-34 if doc['nodes'][idx]['extras']['modelId']=='cazador' else 34),(x,y));label=doc['nodes'][idx]['extras']['modelId'].replace('daga2','daga secundaria').replace('paladin','paladín').replace('baculo','báculo').replace('guadana','guadaña').capitalize();draw.text((x+8,y+h+7),label,font=font(16,True),fill='#e5d8c3')
    img.save(root/'assets/models-v2'/name,optimize=True)
roots=doc['scenes'][0]['nodes']
sheet([i for i in roots if doc['nodes'][i]['extras']['kind']=='character'],'characters.png',4,260,320,'Colección de personajes — 7 clases')
sheet([i for i in roots if doc['nodes'][i]['extras']['kind']!='character'],'equipment.png',5,209,190,'Colección de equipamiento — 15 modelos')
