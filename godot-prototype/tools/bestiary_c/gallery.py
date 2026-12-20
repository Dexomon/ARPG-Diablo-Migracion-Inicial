"""blender -b -t 4 --factory-startup -P tools/bestiary_c/gallery.py -- /tmp/enemies.png"""
import bpy
import sys
from math import pi
from pathlib import Path
from mathutils import Vector

root=Path(__file__).resolve().parents[2]/'assets/edran_bestiary_c'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=24
scene.cycles.max_bounces=2
scene.cycles.use_denoising=False
scene.render.resolution_x=1664
scene.render.resolution_y=1300
scene.render.resolution_percentage=100
scene.view_settings.view_transform='Standard'
scene.world=bpy.data.worlds.new('Studio')
scene.world.color=(.45,.51,.58)
slots=['goblin-forest','archer','cultist','skeleton-crypt','archerS','mage','knight',
       'ghoul','ogre','treant','imp','lavaImp','ghost','wraith',
       'wolf','wolfdark','frostwolf','bat','spider-cave','scorp','slime',
       'golem-abyss','frost_guardian','rey-esqueleto','matriarca-arana','coloso-magma','senor-vacio','dragon-ancestral',
       'goblin-ash','skeleton-citadel','spider-ash','golem-frost']

for f in sorted(root.glob('*.glb')):
    before=set(scene.objects)
    bpy.ops.import_scene.gltf(filepath=str(f))
    objs=set(scene.objects)-before
    nodes=[o for o in objs if o.type=='MESH' and not o.hide_render and
           (f.stem!='frost_guardian' or o.find_armature() is not None)]
    assert nodes and any(o.animation_data for o in objs),f
    if f.stem not in slots:
        for obj in objs: obj.hide_render=True
        continue
    no=slots.index(f.stem)
    old=f.stem in ('goblin-forest','skeleton-crypt','spider-cave','golem-abyss','frost_guardian') or no>=23
    pivot=bpy.data.objects.new('pivot',None)
    scene.collection.objects.link(pivot)
    for o in objs:
        if not o.parent: o.parent=pivot
    pivot.rotation_euler.z=(-pi/2 if old else 0)+.44
    bpy.context.view_layer.update()
    deps=bpy.context.evaluated_depsgraph_get()
    coords=[o.matrix_world@v.co for o in nodes for v in o.evaluated_get(deps).data.vertices]
    lo,hi=[Vector(fn(p[i] for p in coords) for i in range(3)) for fn in (min,max)]
    scale=min(2.55/max(hi.x-lo.x,hi.z-lo.z),2.2)
    pivot.scale=(scale,)*3
    pivot.location=Vector(((no%7-2 if no>=28 else no%7-3)*3.02,(3-no//7)*6.89,0))-(hi+lo)*scale*.5
    print('BESTIARY',f.stem,tuple(round(x,3) for x in hi-lo),round(lo.z,3))

bpy.ops.object.camera_add(location=(0,-29.8,17.5))
cam=bpy.context.object
cam.rotation_euler=(Vector((0,6.89,0))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO'
cam.data.ortho_scale=21.7
scene.camera=cam
for loc,power,color in [((-6,-6,9),2.9,(1,.89,.73)),((5,3,6),3,(.64,.9,1))]:
    bpy.ops.object.light_add(type='SUN',location=loc)
    light=bpy.context.object
    light.rotation_euler=(-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    light.data.energy=power
    light.data.color=color
    light.data.angle=.26
scene.render.film_transparent=True
scene.use_nodes=True
tree=scene.node_tree
mix=tree.nodes.new('CompositorNodeAlphaOver')
mix.inputs[1].default_value=(.009,.021,.027,1)
tree.links.new(tree.nodes['Render Layers'].outputs['Image'],mix.inputs[2])
tree.links.new(mix.outputs[0],tree.nodes['Composite'].inputs[0])
scene.render.filepath=sys.argv[-1]
bpy.ops.render.render(write_still=True)
