"""blender -b -t 6 -P tools/refuge_c/gallery.py. Offline renders of the static GLBs."""
import bpy
import math
from pathlib import Path
from mathutils import Vector

root=Path(__file__).resolve().parents[2]
gallery=root/'docs/refuge_c'
gallery.mkdir(parents=True,exist_ok=True)

def prepare(key):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_refuge_c'/(key+'.glb')))
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.cycles.samples=10
    scene.cycles.use_denoising=False
    scene.render.resolution_percentage=100
    scene.render.resolution_x=1360
    scene.render.resolution_y=860
    scene.render.image_settings.file_format='JPEG'
    scene.render.image_settings.quality=94
    scene.world=bpy.data.worlds.new('Dusk')
    scene.world.color=(.26,.36,.46)
    scene.view_settings.look='AgX - Medium High Contrast'
    for angle,power,color in [((.68,-.5,-.31),5,(1,.8,.63)),((.82,.5,2.74),2.2,(.58,.81,1))]:
        bpy.ops.object.light_add(type='SUN',rotation=angle)
        sun=bpy.context.object.data
        sun.energy=power
        sun.color=color
        sun.angle=.27
    bpy.ops.object.camera_add()
    cam=bpy.context.object
    cam.data.type='ORTHO'
    cam.data.clip_end=420
    scene.camera=cam
    return scene,cam


def render(key,tag,target,offset,width):
    scene,cam=prepare(key)
    cam.location=Vector(target)+Vector(offset)
    cam.rotation_euler=(-Vector(offset)).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=width
    scene.render.filepath=str(gallery/(tag+'.jpg'))
    bpy.ops.render.render(write_still=True)


render('refuge','forja',(-14,-10,1.95),(4,-23,17),23)
render('i3','templo',(0,0,0),(1,-16,24),31)
render('refuge','villa',(0,0,1),(1,-29,56),132)
render('i0','herreria',(0,0,0),(1,-16,24),31)
render('i1','tienda',(0,0,0),(1,-16,24),31)
render('i2','gremio',(0,0,0),(1,-16,24),32)
render('refuge','porton',(0,36,2),(6,-27,17),22)
