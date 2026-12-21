"""Blender 4, from project root. Offline turnarounds of the actual GLB parts."""
import bpy
import json
import math
from mathutils import Matrix
from pathlib import Path

root=Path(__file__).resolve().parents[2]
palette=[0,1,2,4,3,'543323','efbc63','f5e4bf','1e1721','843f37','555969','5ff1e0','39252a','be8853','94462c','a7b6c0']
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_towns_c/wardrobe.glb'))
bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_lineages_c/kin.glb'))
kit={o.name:o.data for o in bpy.data.objects if o.type=='MESH'}
assert len(kit)==92
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o,do_unlink=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=10
scene.cycles.use_denoising=False
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Clouds')
scene.world.color=(.24,.31,.4)
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.image_settings.file_format='JPEG'
scene.render.image_settings.quality=94
scene.render.resolution_y=1888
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
    ob.visible_shadow=False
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



def dress(key,look,origin,turn,slot):
    # Comparison at similar portrait size, not a height chart.
    p=[0,1,look['build'],[0,1,3,4][slot%4],slot%3,slot%2,0,1,1,slot%6]
    if key=='tharun':
        p[3],p[5],p[9]=1,1,6
    cloth=['435c65','874832','563e5c','336267','795333','304d72']
    dyes=[(look['skin'] or ['ac7459'])[0],(look['hair'] or ['45261e'])[0],cloth[slot%6],'e2b858','342e3b']
    colors=[material(dyes[i] if isinstance(i,int) else i) for i in palette]
    sx=[1,1.14,.91][p[2]]*{'durgan':1.18,'gharok':1.08,'grivak':.93}.get(key,1)
    base=Matrix.Translation(origin)@Matrix.Rotation(turn,4,'Z')@Matrix.Diagonal((sx,1,1,1))
    def piece(name,x=0,z=0,tilt=0,spread=0,y=0):
        mesh=kit[name].copy()
        mesh.materials.clear()
        for paint in colors:mesh.materials.append(paint)
        uv=mesh.uv_layers[0].data
        for face in mesh.polygons:face.material_index=int(uv[face.loop_start].uv[0]*16)
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
        obj.matrix_world=base@Matrix.Translation((x,y,z))@Matrix.Rotation(tilt,4,'X')@Matrix.Rotation(spread,4,'Y')
        if key=='grivak' and name.endswith('Head'):obj.scale*=1.17
    for part,index in [('body',2),('top',3),('lower',4),('accessory',9)]:piece(part+str(p[index]),0,.87)
    if key=='tharun':
        piece('tharunRod',-.36,1.068,y=-.36)
    if key=='human':
        piece('face0',0,1.468)
        piece('haircut1',0,1.468)
    else:piece(key+'Head',0,1.468,y=-.008)
    if key+'Mantle' in kit:piece(key+'Mantle',0,.87)
    if key+'Tail' in kit:piece(key+'Tail',0,.91,y=.118)
    for side in [-1,1]:
        piece('arm'+str(p[5]),.245*side,1.36,-.04,-.15*side)
        piece('wrist'+str(p[5]),.29*side,1.063,-1.56 if key=='tharun' and side<0 else -.24,-.13*side)
        piece('leg0',.107*side,.87)
        piece('calf1',.107*side,.48)
        piece('vaelunHoof' if key=='vaelun' else 'shoe1',.107*side,.12)


typeface=material('fee1ab')
typeface.use_nodes=True
em=typeface.node_tree.nodes.new('ShaderNodeEmission')
em.inputs[0].default_value=(1.32,.96,.54,1)
typeface.node_tree.links.new(em.outputs[0],typeface.node_tree.nodes['Material Output'].inputs[0])
dark=material('162327')
back=material('22342f')
trim=material('bb9153')

catalog=(root/'scripts/integration_c/encargo_lineages.gd').read_text()
looks=json.JSONDecoder().raw_decode(catalog.split('const LOOKS := ')[1])[0]
cam.data.ortho_scale=10.04
cam.location.z=2.89
scene.render.resolution_x=1680
cube(0,2,1,20,.1,13,back)
label(0,0,4.77,'E D R A N     /     L I N A J E S',.217)
for row in range(3):
    z=2.1-2.85*row
    cube(0,0,z-.20,20,1.75,.399,dark)
    cube(0,-.89,z-.005,20,.019,.019,trim)
for slot,(key,look) in enumerate(looks.items()):
    z=2.1-2.85*(slot//6)
    x=(slot%6-2.5)*1.4
    dress(key,look,(x,0,z),-.26 if slot%2 else .32,slot)
    label(x,-.9,z-.175,look['name'],.136)

scene.render.filepath=str(root/'docs/lineages_c/linajes.jpg')
bpy.ops.render.render(write_still=True)
