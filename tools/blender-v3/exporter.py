"""Export .blend, .glb (glTF 2.0), Blender EEVEE inspection renders, and JSON metrics report."""
import json
import math
from pathlib import Path
import bpy
from mathutils import Vector
from conventions import FPS


def collect_mesh_stats(mesh_objs: list, arm_obj: bpy.types.Object) -> dict:
    per_mesh = {}
    total_tris = 0
    total_verts = 0
    mats = set()

    for obj in mesh_objs:
        me = obj.data
        me.calc_loop_triangles()
        tris = len(me.loop_triangles)
        verts = len(me.vertices)
        total_tris += tris
        total_verts += verts
        m_names = [m.name for m in me.materials if m]
        mats.update(m_names)
        per_mesh[obj.name] = {
            "triangles": tris,
            "vertices": verts,
            "materials": m_names,
            "uv_layers": len(me.uv_layers),
        }

    deform_bones = [b.name for b in arm_obj.data.bones if b.use_deform]
    ctrl_bones = [b.name for b in arm_obj.data.bones if not b.use_deform]

    return {
        "total_triangles": total_tris,
        "total_vertices": total_verts,
        "mesh_count": len(mesh_objs),
        "material_count": len(mats),
        "materials": sorted(mats),
        "deform_bone_count": len(deform_bones),
        "control_bone_count": len(ctrl_bones),
        "deform_bones": deform_bones,
        "per_mesh": per_mesh,
    }


def save_blend(path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(path))


def export_glb(path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=False,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_skins=True,
        export_def_bones=True,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_bake_animation=True,
        export_anim_single_armature=True,
        export_rest_position_armature=False,
    )


def render_inspection_views(render_dir: Path, arm_obj: bpy.types.Object):
    """Render 4 studio EEVEE inspection PNGs (front, isometric 3/4, face close-up, back)."""
    render_dir.mkdir(parents=True, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 768
    scene.render.resolution_y = 960
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "Standard"

    # Dark gothic studio backdrop
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.045, 0.055, 0.068, 1.0)
        bg.inputs[1].default_value = 0.85

    # Studio 3-point lighting (warm torch key, cool steel rim, soft fill)
    lights = []
    light_specs = [
        ("KeyLight",  "AREA", (2.2, -2.6, 2.8), (1.0, 0.88, 0.72), 260.0, 1.6),
        ("FillLight", "AREA", (-2.4, -1.8, 1.9), (0.68, 0.78, 0.95), 110.0, 2.2),
        ("RimLight",  "AREA", (0.5, 2.6, 2.5), (0.75, 0.88, 1.0), 210.0, 1.4),
    ]
    for lname, ltype, loc, col, energy, size in light_specs:
        ld = bpy.data.lights.new(lname, type=ltype)
        ld.color = col
        ld.energy = energy
        ld.size = size
        lo = bpy.data.objects.new(lname, ld)
        lo.location = Vector(loc)
        direction = Vector((0.0, 0.0, 1.1)) - lo.location
        lo.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
        bpy.context.collection.objects.link(lo)
        lights.append(lo)

    cam_data = bpy.data.cameras.new("StudioCam")
    cam_obj = bpy.data.objects.new("StudioCam", cam_data)
    bpy.context.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    views = [
        ("blender_front.png",        (0.0, -2.95, 1.04),   (0.0, 0.0, 0.94),  52.0),
        ("blender_iso.png",          (-2.0, -2.25, 2.15),  (0.0, 0.0, 0.90),  48.0),
        ("blender_closeup_face.png", (-0.24, -0.78, 1.66), (0.0, -0.02, 1.62), 70.0),
        ("blender_back.png",         (0.55, 2.95, 1.10),   (0.0, 0.0, 0.94),  52.0),
    ]

    # Mute NLA tracks temporarily during studio renders so explicit combat idle pose shows cleanly
    orig_mutes = []
    if arm_obj.animation_data:
        for tr in arm_obj.animation_data.nla_tracks:
            orig_mutes.append((tr, tr.mute))
            tr.mute = True
        bpy.context.view_layer.update()

    rendered = []
    for fname, loc, target, lens in views:
        cam_data.lens = lens
        cam_obj.location = Vector(loc)
        direction = Vector(target) - cam_obj.location
        cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
        out_file = render_dir / fname
        scene.render.filepath = str(out_file)
        bpy.ops.render.render(write_still=True)
        rendered.append(str(out_file))

    for tr, m in orig_mutes:
        tr.mute = m

    # Clean up temporary studio lighting/camera before leaving scene
    bpy.data.objects.remove(cam_obj, do_unlink=True)
    for lo in lights:
        bpy.data.objects.remove(lo, do_unlink=True)

    return rendered


def write_meta_json(path: Path, payload: dict):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
