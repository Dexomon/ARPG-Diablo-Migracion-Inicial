"""Offline review of the actual GLB. blender -b -t 6 -P tools/landscapes_c/gallery.py"""
import bpy
import sys
from mathutils import Matrix, Vector
import json
from math import sin
import subprocess
from tempfile import TemporaryDirectory
from pathlib import Path

root = Path(__file__).resolve().parents[2]
out = root/'docs/landscapes_c'
out.mkdir(parents=True, exist_ok=True)


def render(key, rows, library="landscapes"):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(root/'assets/edran_landscapes_c'/(library+'.glb')))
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
    pitch = 12.63 if library=="landscapes" else 13.12
    for j, row in enumerate(rows):
        for i, model in enumerate(row):
            obj = scene.objects[model]
            obj.hide_render = False
            obj.location = ((i-1.5)*6.68, ((len(rows)-1)/2-j)*pitch, 0)
            obj.rotation_mode = 'XYZ'
            obj.rotation_euler.z = -.42 if i%2 == 0 else .41
            moving = scene.objects.get(model+'_moving')
            if moving:
                moving.hide_render = False
                moving.location = obj.location
                moving.rotation_mode = 'XYZ'
                moving.rotation_euler = obj.rotation_euler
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
    cam.data.sensor_fit = 'HORIZONTAL'
    cam.data.ortho_scale = 26.72 if library=="landscapes" else 27.68
    offset = Vector((0, -50, 31))
    cam.location = offset + Vector((0, 0, 2.02 if library=="landscapes" else 2.36))
    cam.rotation_euler = (-offset).to_track_quat('-Z', 'Y').to_euler()
    scene.camera = cam
    if key == 'movimiento':
        preview(scene)
    else:
        scene.render.filepath = str(out/(key+'.jpg'))
        bpy.ops.render.render(write_still=True)


def preview(scene):
    # Reproduce the part pivots in Blender (Z up). The gallery uses its own
    # world locations, hence a different initial phase from a live expedition.
    text = (root/'scripts/landscapes_c/vistas.gd').read_text()
    motion = json.JSONDecoder().raw_decode(text.split('const MOTION := ')[1])[0]
    bpy.context.view_layer.update()
    objects = {k: scene.objects[k+'_moving'] for k in motion}
    base = {k: obj.matrix_world.copy() for k,obj in objects.items()}
    scene.render.resolution_x = 960
    scene.render.resolution_y = 480
    scene.cycles.samples = 3
    scene.render.use_persistent_data = True
    scene.render.image_settings.file_format = 'PNG'
    fps = 20
    with TemporaryDirectory() as frames:
        for frame in range(5*fps):
            for k,(mode,x,y,rate,amplitude) in motion.items():
                start = base[k].translation
                cycle = rate*frame/fps + .43*start.x - .29*start.y
                if mode == 3:
                    delta = Matrix.Translation((0,0,amplitude*sin(cycle)))
                else:
                    angle = cycle if mode == 1 else amplitude*sin(cycle)
                    origin = Matrix.Translation((x,0,y))
                    delta = origin @ Matrix.Rotation(-angle,4,'Y') @ origin.inverted()
                objects[k].matrix_world = base[k] @ delta
            scene.render.filepath = str(Path(frames)/f'{frame:03}.png')
            bpy.ops.render.render(write_still=True)
        subprocess.run(['ffmpeg','-v','error','-y','-framerate',str(fps),'-i',
                        str(Path(frames)/'%03d.png'),'-c:v','libx264','-pix_fmt','yuv420p',
                        '-movflags','+faststart','-crf','17',str(out/'movimiento.mp4')], check=True)


if '--roadside' in sys.argv:
    render('viajeros', [('stockade0','stockade1','stockade2','stockade3'),
                         ('stockade4','camp','inn','shell'),
                         ('fire','signal','cage','stone')], 'roadside')
elif '--motion-preview' in sys.argv:
    render('movimiento', [('sluice','telescope','sundial','labyrinth'),
                           ('covenant','islands','diadem','fracture')], 'vistas')
elif '--vistas' in sys.argv:
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from vistas import REGIONS
    rows = [[model.__name__ for model in row] for row in zip(*REGIONS)]
    render('vistas', rows, 'vistas')
else:
    render('acto-i', [('waystone', 'stile', 'niche', 'sarcophagus'),
                      ('croft', 'well', 'archway', 'brazier'),
                      ('pier', 'sedge', 'crane', 'seam'),
                      ('oath', 'lectern', 'meadow', 'lilies')])
    render('refugios', [('dome', 'lodge', 'belfry', 'orrery'), ('court1', 'court2', 'court3', 'court4')])
