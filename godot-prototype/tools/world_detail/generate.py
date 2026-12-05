"""Original Edran meshes. Blender 4.x, deterministic, no downloaded assets.
blender -b -t 2 -P tools/world_detail/generate.py -- assets/edran_world_detail
Coordinates are Z up here, glTF exporter converts to Y up.
"""
import bpy, math, random, sys, json
from mathutils import Vector
from pathlib import Path
from math import sin, cos, pi

OUT = Path(sys.argv[sys.argv.index('--')+1]).resolve()
OUT.mkdir(parents=True, exist_ok=True)

def rgb(hex):
    # Blender vertex colors in linear space.
    x=[int(hex[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4 for c in x)

class Mesh:
    def __init__(self,name,seed):
        self.name=name;self.rng=random.Random(seed);self.v=[];self.f=[];self.c=[]
    def vert(self,p,col,variation=.12):
        shade=self.rng.uniform(1-variation,1+variation)
        self.v.append(tuple(p));self.c.append(tuple(min(1,max(0,s*shade)) for s in col)+(1,))
        return len(self.v)-1
    def face(self,*indices): self.f.append(indices)
    def link(self,rings):
        for a,b in zip(rings,rings[1:]):
            for i in range(len(a)):
                j=(i+1)%len(a);self.face(a[i],a[j],b[j],b[i])
        self.face(*rings[0][::-1]);self.face(*rings[-1])
    def tube(self,points,radii,col,n=9,ridges=.15):
        # Curved cross sections perpendicular to the tangent. Each ring
        # varies independently, with long bark furrows aligned along the tube.
        p=[Vector(q) for q in points]; rings=[]
        furrows=[self.rng.uniform(1-ridges,1+ridges) for _ in range(n)]
        for i,center in enumerate(p):
            t=(p[min(i+1,len(p)-1)]-p[max(0,i-1)]).normalized()
            u=t.cross(Vector((0,1,0)))
            if u.length<.1:u=t.cross(Vector((1,0,0)))
            u.normalize();v=t.cross(u).normalized()
            ring=[]
            for j in range(n):
                a=j*2*pi/n; r=radii[i]*furrows[j]*self.rng.uniform(.94,1.06)
                ring.append(self.vert(center+r*(cos(a)*u+sin(a)*v),col,.23))
            rings.append(ring)
        self.link(rings)
    def rock(self,base,rx,ry,h,col,n=10,layers=5,tilt=(0,0)):
        # Non-spherical sculpted rock, irregular strata and chipped facets.
        rings=[]; phases=[self.rng.uniform(.75,1.2) for _ in range(n)]
        for k in range(layers):
            t=k/(layers-1); profile=[.77,1,.87,.62,.16][round(t*4)]
            ring=[]
            for j in range(n):
                a=j*2*pi/n+.13*k;rad=profile*phases[j]*self.rng.uniform(.82,1.16)
                z=base[2]+h*t+(0 if k==0 else self.rng.uniform(-.07,.07)*h)
                tint=tuple(c*(.77+.25*t+(.13 if k%2==0 else 0)) for c in col)
                ring.append(self.vert((base[0]+cos(a)*rx*rad+tilt[0]*t,base[1]+sin(a)*ry*rad+tilt[1]*t,z),tint,.23))
            rings.append(ring)
        self.link(rings)
    def leaf(self,center,direction,length,width,col):
        d=Vector(direction).normalized();s=d.cross(Vector((0,0,1)))
        if s.length<.05:s=d.cross(Vector((0,1,0)))
        s.normalize();c=Vector(center);n=d.cross(s).normalized()
        a=self.vert(c,col);b=self.vert(c+d*length*.4+s*width,col);m=self.vert(c+d*length*.52+n*width*.35,col);e=self.vert(c+d*length,col);f=self.vert(c+d*length*.4-s*width,col)
        self.face(a,b,m);self.face(b,e,m);self.face(e,f,m);self.face(f,a,m)
    def leaf_cloud(self,center,radius,col,count):
        # Individual irregular lanceolate leaves, folded along their midrib.
        # A closed, lobed silhouette supplies volume; individual leaf tips add detail.
        self.rock((center[0],center[1],center[2]-radius*.58),radius*.85,radius*.76,radius*1.20,col,7,4)
        for _ in range(count):
            az=self.rng.uniform(0,2*pi);z=self.rng.uniform(-1,1);r=radius*self.rng.uniform(.2,1)**(1/3)
            d=Vector((cos(az)*math.sqrt(1-z*z),sin(az)*math.sqrt(1-z*z),z))
            c=Vector(center)+d*r
            self.leaf(c,d+Vector((.25,0,.22)),self.rng.uniform(.26,.48),self.rng.uniform(.09,.17),col)
    def export(self):
        bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.v,[],self.f);mesh.update()
        # Face orientation normalization with bmesh (not a stack of primitives).
        import bmesh
        bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
        colors=mesh.color_attributes.new(name='EDRAN_COLOR',type='FLOAT_COLOR',domain='POINT')
        for i,c in enumerate(self.c):colors.data[i].color=c
        mat=bpy.data.materials.new('Edran | '+self.name);mat.use_nodes=True;mat.use_backface_culling=False
        nt=mat.node_tree; bs=nt.nodes.get('Principled BSDF');vc=nt.nodes.new('ShaderNodeVertexColor');vc.layer_name=colors.name
        nt.links.new(vc.outputs['Color'],bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=.85
        mesh.materials.append(mat)
        ob=bpy.data.objects.new(self.name,mesh);bpy.context.collection.objects.link(ob);ob.select_set(True);bpy.context.view_layer.objects.active=ob
        bpy.ops.export_scene.gltf(filepath=str(OUT/(self.name+'.glb')),export_format='GLB',use_selection=True,export_vertex_color='MATERIAL',export_apply=True)
        mesh.calc_loop_triangles()
        return {'file':self.name+'.glb','vertices':len(mesh.vertices),'triangles':len(mesh.loop_triangles),'bounds':[round(max(v[i] for v in self.v)-min(v[i] for v in self.v),3) for i in range(3)]}

def tree(name,seed,living):
    m=Mesh(name,seed);r=m.rng
    bark=rgb('786044' if living else '766053');leaf=rgb('59773d')
    main=[(0,0,0),(.12,-.1,.55),(-.1,.08,1.3),(.08,.22,2.15),(.4,.1,3.1),(.32,.37,4.25),(.6,.32,5.05)]
    m.tube(main,[.43,.37,.31,.26,.16,.09,.023],bark,12,.32)
    for i in range(6):
        a=i*2*pi/6+.14; end=(cos(a)*1.12,sin(a)*1.03,.045)
        m.tube([(0,0,.48),(cos(a)*.48,sin(a)*.48,.14),end],[.22,.13,.018],bark,7)
    for i in range(7):
        a=i*2*pi/7+r.uniform(-.3,.3);z=1.45+i*.38
        base=Vector((.13,.15,z));mid=base+Vector((cos(a)*.55,sin(a)*.55,.45));end=mid+Vector((cos(a)*.7,sin(a)*.7,.61))
        m.tube([base,mid,end],[.15-i*.011,.085-i*.006,.018],bark,8,.27)
        for j in range(2):
            aa=a+(.72 if j else -.72); start=mid.lerp(end,.25+j*.3)
            tip=start+Vector((cos(aa)*.60,sin(aa)*.60,.40+r.random()*.35))
            m.tube([start,start.lerp(tip,.5)+Vector((0,0,.12)),tip],[.054,.031,.008],bark,6)
            if living:m.leaf_cloud(tip,.57,leaf,8)
        if living:m.leaf_cloud(end,.65,leaf,12)
    if living:m.leaf_cloud(main[-1],.67,rgb('718d49'),12)
    return m

def cliff(name,seed,palette):
    m=Mesh(name,seed)
    col=rgb(palette)
    # Sloped layered rock with asymmetric strata, fractured outcrops.
    m.rock((0,0,0),1.27,1.13,2.38,col,13,7,(.38,-.18))
    m.rock((-.88,.26,.03),.66,.71,1.36,col,9,5,(-.16,.07))
    m.rock((.77,-.44,.02),.61,.64,.87,col,10,5,(.25,.1))
    return m

def pine():
    m=Mesh('frost_pine',13);r=m.rng
    m.tube([(0,0,0),(.04,.03,1),(-.1,.03,2.5),(.05,0,4),(.15,.03,5.2)],[.27,.24,.17,.095,.009],rgb('6a5b4e'),10)
    for k in range(7):
        z=.8+k*.59;length=1.4-k*.15
        for j in range(5):
            a=j*2*pi/5+k*.53
            root=Vector((0,0,z));end=Vector((cos(a)*length,sin(a)*length,z-.16));mid=root.lerp(end,.51)+Vector((0,0,.19))
            m.tube([root,mid,end],[.055,.035,.009],rgb('4e5549'),6)
            for i in range(2):
                q=mid.lerp(end,.25+i*.53);d=Vector((cos(a+.8*(-1)**i),sin(a+.8*(-1)**i),.16))
                m.leaf_cloud(q+d*.16,.27,rgb('86a9a6' if i%3==0 else '466c61'),3)
    return m

def crystal():
    m=Mesh('frost_crystal',26);r=m.rng
    m.rock((0,0,0),1.22,.88,.59,rgb('78999c'),12,4)
    for i in range(8):
        a=i*2*pi/8; x=cos(a)*.66;y=sin(a)*.46;h=r.uniform(.7,2.2)
        rings=[];n=5
        for k,(z,rad) in enumerate([(0,.22),(h*.15,.35),(h*.72,.29),(h,.018)]):
            tint=rgb('a6e5ee' if i%2 else '68aabb')
            rings.append([m.vert((x+cos(j*2*pi/n)*rad+x*z*.18,y+sin(j*2*pi/n)*rad+y*z*.20,.24+z),tint,.16) for j in range(n)])
        m.link(rings)
    return m

def masonry():
    m=Mesh('citadel_ruin',38);r=m.rng
    # Each hand-cut voussoir has its own bevel ring and irregular sandstone.
    def block(x,y,z,w,d,h,col):
        rings=[]
        for dz,shrink in [(0,.84),(.05,1),(h-.05,1),(h,.83)]:
            corners=[(-1,-.83),(-.83,-1),(.83,-1),(1,-.83),(1,.83),(.83,1),(-.83,1),(-1,.83)]
            rings.append([m.vert((x+u*w*.5*shrink+r.uniform(-.017,.017),y+v*d*.5*shrink+r.uniform(-.017,.017),z+dz),col,.20) for u,v in corners])
        m.link(rings)
    col=rgb('8c8580')
    for k in range(7):
        for j in range(3 if k<4 else 2 if k<6 else 1):
            x=-1.05+(j+.5)*.66+(.12 if k%2 else 0)
            block(x,0,k*.38,.62,.74,.36,col)
    for side in [-1,1]:
        for k in range(5):block(side*1.12,0,k*.38,.53,.94,.36,rgb('75737c'))
    # a broken arch fragment with trapezoidal wedge stones
    for i in range(6):
        theta=i*pi/11; a=theta; b=theta+pi/11-.025; cx=0;cz=1.85
        corners=[(cos(a)*.81,sin(a)*.81),(cos(a)*1.15,sin(a)*1.15),(cos(b)*1.15,sin(b)*1.15),(cos(b)*.81,sin(b)*.81)]
        ids=[]
        for y in [-.36,.36]:
            ids.append([m.vert((cx+x,y,cz+z),rgb('ae9b82'),.18) for x,z in corners])
        m.link(ids)
    for i in range(6):
        m.rock((r.uniform(-1.1,1.1),r.choice([-1,1])*r.uniform(.45,.8),0),.23,.19,.23,rgb('625f62'),7,4)
    return m

def abyss():
    m=Mesh('abyss_fracture',51);r=m.rng
    m.rock((0,0,0),1.28,1.04,1.82,rgb('46404a'),13,6,(-.15,.12))
    for i in range(6):
        a=i*2*pi/6;h=r.uniform(1.0,2.5)
        m.rock((cos(a)*.68,sin(a)*.61,.26),.29,.31,h,rgb('403040'),6,5,(cos(a)*.33,sin(a)*.3))
        # Mineral vein: jagged narrow ribbon across the exposed outer face.
        coords=[]
        for k in range(6):
            z=.35+k*h/6;rr=.78+.07*sin(k*2.3)
            x=cos(a)*rr;y=sin(a)*rr
            coords.append((x,y,z))
        m.tube(coords,[.045,.052,.029,.053,.034,.011],rgb('e17f42'),5,.4)
    return m

def house():
    m=Mesh('refuge_house',73)
    stone=rgb('817d70');wood=rgb('5f4635');roof=rgb('544b48');plaster=rgb('aaa08a')
    def block(x,y,z,w,d,h,c):
        rings=[]
        for dz,shrink in [(0,.91),(.025,1),(h-.025,1),(h,.91)]:
            corners=[(-1,-.87),(-.87,-1),(.87,-1),(1,-.87),(1,.87),(.87,1),(-.87,1),(-1,.87)]
            rings.append([m.vert((x+u*w*.5*shrink,y+v*d*.5*shrink,z+dz),c,.13) for u,v in corners])
        m.link(rings)
    block(0,0,0,7,5.5,3.58,plaster)
    # Plinth courses: chipped stone at each face, no fake collider.
    for side in [-1,1]:
        for row in range(2):
            for j in range(9):
                x=-3.10+j*.77
                block(x,side*2.76,.08+row*.23,.72,.18,.21,stone)
            for j in range(6):
                block(side*3.51,-2.23+j*.88,.08+row*.23,.18,.82,.21,stone)
        # exposed timbers, cross braces and windows on front and rear
        for x in [-3.35,-1.8,1.8,3.35]:
            block(x,side*2.79,.48,.18,.19,3.10,wood)
        block(0,side*2.79,3.25,6.85,.2,.23,wood)
        block(0,side*2.79,1.04,6.85,.2,.16,wood)
        for x in [-2.6,2.6]:
            block(x,side*2.83,1.37,1.03,.10,.98,rgb('333b3c'))
            for shift in [-.49,.49]:block(x+shift,side*2.91,1.34,.12,.15,1.04,wood)
            for dz in [1.35,1.80,2.34]:block(x,side*2.92,dz,1.12,.18,.12,wood)
            block(x,side*2.94,1.43,.10,.16,.92,wood)
        for x in [-3.3,3.3]:
            m.tube([(x,side*2.91,3.18),(x*.58,side*2.91,2.44)],[.095,.095],wood,4,.01)
        # pointed door framed by jambs and curved lintel, carved plank grooves
        block(0,side*2.84,.07,1.18,.13,2.22,rgb('69503c'))
        for j in range(5):block(-.48+j*.24,side*2.92,.10,.025,.035,2.12,rgb('3d3029'))
        for x in [-.65,.65]:block(x,side*2.95,.07,.22,.22,2.26,wood)
        m.tube([(-.65,side*2.95,2.3),(-.43,side*2.95,2.57),(0,side*2.95,2.77),(.43,side*2.95,2.57),(.65,side*2.95,2.3)],[.13]*5,wood,6,.04)
    # gables and uneven slate rows. The roof is a set of connected,
    # sloped surfaces with small overlaps and individual slate colors.
    for y in [-2.76,2.76]:
        ids=[m.vert(p,stone) for p in [(-3.5,y,3.56),(3.5,y,3.56),(0,y,5.05)]]
        m.face(*ids)
    for side in [-1,1]:
        for row in range(7):
            near=row*.53; far=(row+1)*.53+.08
            def z(x):return 5.11-x*.415
            for j in range(8):
                ya=-3.09+j*.78+(0.09 if row%2 else 0)
                yb=min(3.12,ya+.75)
                tint=tuple(v*m.rng.uniform(.84,1.22) for v in roof)
                verts=[m.vert(p,tint) for p in [(side*near,ya,z(near)),(side*far,ya,z(far)),(side*far,yb,z(far)),(side*near,yb,z(near))]]
                m.face(*verts)
        m.tube([(side*3.79,-3.1,3.54),(side*3.79,3.1,3.54)],[.12,.12],wood,5,.03)
    m.tube([(0,-3.09,5.15),(0,3.09,5.15)],[.14,.14],roof,8,.04)
    return m

if __name__ == '__main__':
    models=[tree('forest_oak',11,True),cliff('forest_mossrock',15,'60714a'),tree('ash_deadwood',12,False),cliff('ash_strata',21,'a0815b'),pine(),crystal(),masonry(),cliff('citadel_rubble',31,'777078'),abyss(),cliff('abyss_basalt',52,'6a4350'),house()]
    manifest={'schema':'edran-world-detail-1','generator':'tools/world_detail/generate.py','models':[m.export() for m in models]}
    (OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('WORLD_DETAIL_MODELS',[(m['file'],m['triangles']) for m in manifest['models']])
