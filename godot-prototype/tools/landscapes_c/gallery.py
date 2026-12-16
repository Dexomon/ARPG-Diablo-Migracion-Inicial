"""Offline review of the actual GLB. blender -b -t 6 -P tools/landscapes_c/gallery.py"""
import bpy
from mathutils import Vector
from pathlib import Path

root = Path(__file__).resolve().parents[2]
out = root/'docs/landscapes_c'
out.mkdir(parents=True, exist_ok=True)


def render(key, rows):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_landscapes_c/landscapes.glb'))
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 8
    scene.cycles.use_denoising = False
    scene.render.resolution_percentage = 100
    scene.render.resolution_x = 1440
    scene.render.resolution_y = 360*len(rows)
    scene.render.image_settings.file_format = 'JPEG'
    scene.render.image_settings.quality = 95
    scene.world = bpy.data.worlds.new('Sky')
    scene.world.color = (.32, .42, .51)
    scene.view_settings.look = 'AgX - Medium High Contrast'
    for obj in list(scene.objects):
        if obj.type == 'MESH':
            obj.hide_render = True
    pitch = 12.63
    for j, row in enumerate(rows):
        for i, model in enumerate(row):
            obj = scene.objects[model]
            obj.hide_render = False
            obj.location = ((i-1.5)*6.68, ((len(rows)-1)/2-j)*pitch, 0)
            obj.rotation_mode = 'XYZ'
            obj.rotation_euler.z = -.42 if i%2 == 0 else .41
    bpy.ops.mesh.primitive_plane_add(size=160, location=(0, 0, -.013))
    mat = bpy.data.materials.new('Slate')
    mat.diffuse_color = (.036, .062, .069, 1)
    bpy.context.object.data.materials.append(mat)
    for angle, power, color in [((.68, -.5, -.31), 5, (1, .8, .63)), ((.82, .5, 2.74), 2.5, (.58, .81, 1))]:
        bpy.ops.object.light_add(type='SUN', rotation=angle)
        bpy.context.object.data.energy = power
        bpy.context.object.data.color = color
        bpy.context.object.data.angle = .27
    bpy.ops.object.camera_add()
    cam = bpy.context.object
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = 26.72
    offset = Vector((0, -50, 31))
    cam.location = offset + Vector((0, 0, 2.02))
    cam.rotation_euler = (-offset).to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam
    scene.render.filepath = str(out/(key+'.jpg'))
    bpy.ops.render.render(write_still=True)


render('acto-i', [('waystone', 'stile', 'niche', 'sarcophagus'),
                  ('croft', 'well', 'archway', 'brazier'),
                  ('pier', 'sedge', 'crane', 'seam'),
                  ('oath', 'lectern', 'meadow', 'lilies')])
render('refugios', [('dome', 'lodge', 'belfry', 'orrery'), ('court1', 'court2', 'court3', 'court4')])
