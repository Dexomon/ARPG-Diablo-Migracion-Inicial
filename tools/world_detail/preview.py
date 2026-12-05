"""Render an original asset contact sheet; optional, not a runtime dependency.
blender -b -t 4 -P tools/world_detail/preview.py -- assets/edran_world_detail /tmp/world-detail.jpg
"""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector
args=sys.argv[sys.argv.index('--')+1:]
src=Path(args[0]).resolve(); output=Path(args[1]).resolve()
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
rows=[('forest_oak','ash_deadwood','frost_pine','citadel_ruin','abyss_fracture'),('forest_mossrock','ash_strata','frost_crystal','citadel_rubble','abyss_basalt'),('refuge_house',)]
for row,ids in enumerate(rows):
    for i,id in enumerate(ids):
        before=set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=str(src/(id+'.glb')))
        obs=set(bpy.data.objects)-before
        for ob in obs:
            if ob.parent is None:ob.location+=Vector(((i-(len(ids)-1)*.5)*5.0,(1-row)*10.7,0))
        bpy.ops.object.text_add(location=((i-(len(ids)-1)*.5)*5.0,(1-row)*10.7-(3.7 if id=="refuge_house" else 2.1),.05))
        text=bpy.context.object;text.data.body=id.replace('_',' ');text.data.align_x='CENTER';text.data.size=.34;text.data.extrude=.006
        mat=bpy.data.materials.get('Label')
        if mat is None:
            mat=bpy.data.materials.new('Label');mat.diffuse_color=(.72,.65,.5,1)
        text.data.materials.append(mat)
bpy.ops.mesh.primitive_plane_add(size=100)
ground=bpy.context.object;ground.location.z=-.09
mat=bpy.data.materials.new('Stage');mat.diffuse_color=(.055,.067,.07,1);ground.data.materials.append(mat)
def point(ob,p):ob.rotation_euler=(Vector(p)-ob.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(0,-29,32));cam=bpy.context.object;point(cam,(0,0,1.1));cam.data.type='ORTHO';cam.data.ortho_scale=27.7;bpy.context.scene.camera=cam
for loc,energy,size in [((-8,-5,13),2200,10),((7,5,13),2800,9),((0,-15,9),2400,9)]:
    bpy.ops.object.light_add(type='AREA',location=loc);light=bpy.context.object;light.data.energy=energy;light.data.shape='DISK';light.data.size=size;point(light,(0,0,0))
scene=bpy.context.scene;scene.world.color=(.15,.15,.15)
scene.render.engine='CYCLES';scene.cycles.samples=12;scene.cycles.use_denoising=False
scene.render.resolution_x=1400;scene.render.resolution_y=1450;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='JPEG';scene.render.image_settings.quality=87;scene.render.filepath=str(output)
bpy.ops.render.render(write_still=True)
