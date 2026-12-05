"""Blender asset preview, camera at the authored +X facing direction."""
import bpy,sys
from pathlib import Path
from mathutils import Vector
src,out=map(lambda p:Path(p).resolve(),sys.argv[sys.argv.index('--')+1:])
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(src))
for ob in bpy.data.objects:
    if ob.animation_data:
        ob.animation_data.action=None
        for track in ob.animation_data.nla_tracks:track.mute=True
    if ob.type=='ARMATURE':
        for bone in ob.pose.bones:bone.matrix_basis.identity()
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.03))
mat=bpy.data.materials.new('Stage');mat.diffuse_color=(.055,.074,.087,1);bpy.context.object.data.materials.append(mat)
def look(ob,target):ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(4,-2.2,2.25));cam=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=2.45;look(cam,(0,0,.85));bpy.context.scene.camera=cam
for pos,energy,size in [((3,-3,5),320,3),((3,3,3),260,3),((-3,-2,4),300,2)]:
    bpy.ops.object.light_add(type='AREA',location=pos);ob=bpy.context.object;ob.data.energy=energy;ob.data.size=size;look(ob,(0,0,.9))
scene=bpy.context.scene;scene.world.color=(.16,.16,.16);scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=False
scene.render.resolution_x=800;scene.render.resolution_y=900;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='JPEG';scene.render.image_settings.quality=88;scene.render.filepath=str(out)
bpy.ops.render.render(write_still=True)
