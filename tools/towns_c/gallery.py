"""Blender 4, from project root. Offline turnarounds of the actual GLB parts."""
import bpy
import sys
import json
import math
from mathutils import Matrix
from pathlib import Path
from random import Random
from math import radians as rad
from mathutils import Vector

root=Path(__file__).resolve().parents[2]
data=(root/'scripts/towns_c/roster.gd').read_text()
fixed=json.loads(data.split('const FIXED := ')[1].split('\nconst SKINS')[0])
names=['Herrero','Armero','Mercader','Joyero','Capitán','Cocinero','Posadero','Guía','Sacerdote','Instructor',
       'Elira Vann','Tarek Mol','Naelia Sair','Irden Val','Brena Tal','Ceyr Aven','Mael Hord','Neris Damar',
       'Ardan','Vhor','Mera','Kaldor']
palette=[0,1,2,4,3,'543323','efbc63','f5e4bf','1e1721','843f37','555969','5ff1e0','39252a','be8853','94462c','a7b6c0']
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_towns_c/wardrobe.glb'))
kit={o.name:o.data for o in bpy.data.objects if o.type=='MESH'}
assert len(kit)==61
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o,do_unlink=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=12
scene.cycles.use_denoising=False
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Clouds')
scene.world.color=(.24,.31,.4)
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.image_settings.file_format='JPEG'
scene.render.image_settings.quality=94
scene.render.resolution_y=1340
bpy.ops.object.camera_add(location=(0,-16,3.8),rotation=(math.pi/2-.14,0,0))
cam=bpy.context.object
cam.data.type='ORTHO'
scene.camera=cam
for angle,energy,col in [((.88,-.5,-.3),5.5,(1,.80,.64)),((.94,.3,2.78),6,(.49,.87,1)),((1.24,.08,.53),1.5,(.84,.90,1))]:
    bpy.ops.object.light_add(type='SUN',rotation=angle)
    light=bpy.context.object.data
    light.energy=energy
    light.color=col
    light.angle=.38


def material(key):
    m=bpy.data.materials.new(key)
    m.diffuse_color=[(c/255)**2.2 for c in bytes.fromhex(key)]+[1]
    m.roughness=.73
    return m


def cube(x,y,z,w,d,h,m):
    bpy.ops.mesh.primitive_cube_add(location=(x,y,z))
    ob=bpy.context.object
    ob.dimensions=(w,d,h)
    if z>1:ob.visible_shadow=False
    ob.data.materials.append(m)


def label(x,y,z,title,scale):
    bpy.ops.object.text_add(location=(x,y,z),rotation=(math.pi/2-.14,0,0))
    ob=bpy.context.object
    ob.data.body=title
    ob.data.size=scale
    ob.data.space_character=1.12
    ob.data.align_x='CENTER'
    ob.data.align_y='CENTER'
    ob.data.materials.append(typeface)


def dress(p,origin,turn,hero=False,geared=False):
    colors=[material(p[11+i] if isinstance(i,int) else i) for i in palette]
    if p[1]==7:colors[14]=colors[7]
    if hero:
        colors[10]=material(p[16])
        colors[15]=material(''.join('%02x'%round(i*.66+255*.34) for i in bytes.fromhex(p[16])))
    base=Matrix.Translation(origin)@Matrix.Rotation(turn,4,'Z')@Matrix.Diagonal((p[10]*[1,1.14,.91][p[2]],p[10],p[10],1))
    def piece(id,index,x=0,z=0,tilt=0,spread=0):
        name=id+str(2 if geared and id=='wrist' else p[index])
        paints=colors.copy()
        if hero and id in ('shoe','calf','wrist'):
            dye,indices={'shoe':(19,[12]),'calf':(18,[7,10,12]),'wrist':(17,[5,10])}[id]
            for channel in indices:paints[channel]=material(p[dye])
        mesh=kit[name].copy()
        mesh.materials.clear()
        for m in paints:mesh.materials.append(m)
        uv=mesh.uv_layers[0].data
        for face in mesh.polygons: face.material_index=int(uv[face.loop_start].uv[0]*16)
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
        obj.matrix_world=base@Matrix.Translation((x,0,z))@Matrix.Rotation(tilt,4,'X')@Matrix.Rotation(spread,4,'Y')
    for part,index in [('body',2),('top',3),('lower',4),('accessory',9)]: piece(part,index,0,.87)
    piece('face',0,0,1.468)
    piece('haircut',1,0,1.468)
    for side in [-1,1]:
        piece('arm',5,.245*side,1.36,-.04,-.15*side)
        piece('wrist',5,.29*side,1.063,-.24,-.13*side)
        piece('leg',6,.107*side,.87)
        piece('calf',7,.107*side,.48)
        piece('shoe',8,.107*side,.12)
    if geared:
        bpy.ops.mesh.primitive_cone_add(vertices=8,radius1=.030,radius2=.024,depth=.014)
        seal=bpy.context.object
        seal.data.materials.append(material(''.join('%02x'%round(i*.68+255*.32) for i in bytes.fromhex(p[14]))))
        seal.matrix_world=(base@Matrix.Translation((.29,0,1.063))@Matrix.Rotation(-.24,4,'X')
                           @Matrix.Rotation(-.13,4,'Y')@Matrix.Translation((.012,-.104,-.302))@Matrix.Rotation(math.pi*.5,4,'X'))


typeface=material('fee1ab')
typeface.use_nodes=True
em=typeface.node_tree.nodes.new('ShaderNodeEmission')
em.inputs[0].default_value=(1.32,.96,.54,1)
typeface.node_tree.links.new(em.outputs[0],typeface.node_tree.nodes['Material Output'].inputs[0])
dark=material('162327')
back=material('22342f')
trim=material('bb9153')
rng=Random(76)
options=[[0,1,2,3,4,5],list(range(7)),[0,1,2],[0,1,3,4],[0,1,2,4,5],[0,1,3],[0,1],[0,1,3],[0,1,3],[0,1,2,4,5,7,8,9]]
tints=[json.loads(data.split('const '+key+' := ')[1].splitlines()[0]) for key in ['SKINS','HAIR','COATS','TRIMS','LEGGINGS']]
locals_=[[rng.choice(s) for s in options]+[rng.uniform(.89,1.055)]+[rng.choice(s) for s in tints] for _ in range(12)]
sheets=[('oficios','OFICIOS DEL REFUGIO',list(fixed.values())[:10],names[:10]),
        ('historia','PERSONAJES DE EDRAN',list(fixed.values())[10:],names[10:]),
        ('vecinos','VIDA EN LA PLAZA',locals_,['Vecino %02d'%(i+1) for i in range(12)])]
heroes='--heroes' in sys.argv
if heroes:
    source=(root/'scripts/character/appearance.gd').read_text()
    literal=lambda k:json.JSONDecoder().raw_decode(source.split('const '+k+' := ')[1])[0]
    styles,gear=literal('STYLES'),literal('EQUIPPED')
    outfits=[]
    for cls,p in styles.items():
        armed=p.copy()
        for index,value in zip([1,3,5,6,7,8,9],gear[cls]):
            armed[index]=value
        outfits.append(armed)
    sheets=[('heroes','EDRAN    /    ROPA DE CLASE    +    PRUEBA DE EQUIPO',
             list(styles.values())+outfits,[c.capitalize() for c in styles]*2)]
for tag,title,profiles,labels in sheets:
    prior=set(bpy.data.objects)
    n=len(profiles)//2
    width=n*1.35+.24
    cam.data.ortho_scale=width
    scene.render.resolution_x=int(width*1340/5.65)
    cube(0,2,1,20,.1,12,back)
    label(0,0,4.12,title,.198)
    for row in [0,1]:
        z=1.82-2.48*row
        cube(0,0,z-.20,20,1.75,.399,dark)
        cube(0,-.89,z-.005,20,.019,.019,trim)
        for col in range(n):
            i=row*n+col
            x=(col-(n-1)*.5)*1.35
            dress(profiles[i],(x,0,z),(-.23 if col%2 else .33),heroes,heroes and row==1)
            label(x,-.9,z-.192,labels[i],.128)
    scene.render.filepath=str(root/'docs/towns_c'/(tag+'.jpg'))
    bpy.ops.render.render(write_still=True)
    for o in set(bpy.data.objects)-prior:
        bpy.data.objects.remove(o,do_unlink=True)
