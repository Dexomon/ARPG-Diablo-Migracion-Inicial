"""CLI entry point to build, skin, animate, export, and render the ARPG-008C2B.1 reference Warrior.

Usage:
  "E:\\Steam\\steamapps\\common\\Blender\\blender.exe" --background --python tools/blender-v3/build_warrior.py
"""
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

import bpy
from conventions import ASSETS_V3_DIR, SOURCE_DIR, TEXTURE_DIR, RENDER_DIR, HERO_BUDGET, SOCKETS
from materials import build_warrior_materials
from armature import build_humanoid_armature
from warrior import build_warrior_meshes
from skinning import bind_mesh_organic, bind_mesh_rigid, validate_skin_weights
from animations import build_warrior_animations, _pose_idle
from exporter import collect_mesh_stats, save_blend, export_glb, render_inspection_views, write_meta_json


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def main():
    clear_scene()

    # 1. Generate original procedural PBR textures + materials
    materials = build_warrior_materials(HERO_BUDGET["texture_size"], TEXTURE_DIR)

    # 2. Build 37-bone deform humanoid skeleton + 4 IK controls + 8 modular sockets
    arm_obj, bone_segments, sockets = build_humanoid_armature("armature_warrior")

    # 3. Build high-detail anatomical body, layered armor, cloak, helmet, greatsword & shield
    meshes = build_warrior_meshes(materials)

    # 4. Bind organic/deformable & rigid modular meshes with normalized <=4-bone weights
    bind_mesh_organic(meshes["body"], arm_obj, bone_segments, region="body", max_influences=4, falloff_power=4.2)
    bind_mesh_organic(meshes["armor"], arm_obj, bone_segments, region="body", max_influences=4, falloff_power=4.6)
    bind_mesh_organic(meshes["cloak"], arm_obj, bone_segments, region="cloak", max_influences=3, falloff_power=3.6)
    bind_mesh_rigid(meshes["helmet"], arm_obj, "head")
    bind_mesh_rigid(meshes["weapon"], arm_obj, "hand_R")
    bind_mesh_rigid(meshes["shield"], arm_obj, "lowerarm_L")

    all_meshes = list(meshes.values())
    weight_report = validate_skin_weights(all_meshes, max_influences=HERO_BUDGET["max_influences_per_vertex"])

    # 5. Author 6 skeletal animation clips as NLA tracks
    clips = build_warrior_animations(arm_obj)

    # 6. Save editable .blend (with packed textures & IK rig intact)
    blend_path = SOURCE_DIR / "warrior_reference.blend"
    save_blend(blend_path)

    # 7. Export GLB (glTF 2.0 binary with skins, PBR maps, sockets & NLA clips)
    glb_path = ASSETS_V3_DIR / "warrior_reference.glb"
    export_glb(glb_path)

    # 8. Render Blender EEVEE multi-angle inspection views in heroic combat-ready idle pose
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="POSE")
    _pose_idle(arm_obj, 0.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    renders = render_inspection_views(RENDER_DIR, arm_obj)

    # 9. Emit reproducible metadata report
    mesh_stats = collect_mesh_stats(all_meshes, arm_obj)
    report = {
        "id": "warrior_reference",
        "label": "Guerrero de Edran (v3 · Blender)",
        "blender_version": bpy.app.version_string,
        "glb_file": "assets/models-v3/warrior_reference.glb",
        "blend_file": "assets/models-v3/source/warrior_reference.blend",
        "glb_bytes": glb_path.stat().st_size,
        "blend_bytes": blend_path.stat().st_size,
        "sockets": sorted(SOCKETS.keys()),
        "clips": clips,
        "weights": weight_report,
        "stats": mesh_stats,
        "renders": [Path(r).name for r in renders],
    }
    meta_path = ASSETS_V3_DIR / "warrior_reference.meta.json"
    write_meta_json(meta_path, report)

    print("WARRIOR_V3_BUILD_OK", glb_path.stat().st_size, "bytes", mesh_stats["total_triangles"], "tris", mesh_stats["deform_bone_count"], "bones", len(clips), "clips")


if __name__ == "__main__":
    main()
