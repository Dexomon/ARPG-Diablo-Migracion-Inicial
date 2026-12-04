"""Smooth anatomical weight painting and validation for Blender armatures.

Assigns normalized (sum = 1.0, max 4 influences) capsule-based skinning weights with
anatomical region isolation (no cross-limb or torso/arm bleed) and rigid binding option
for weapons, shields, and helmets.
"""
import math
import bpy
from mathutils import Vector


def _point_to_segment_dist(p: Vector, a: Vector, b: Vector) -> float:
    ab = b - a
    len_sq = ab.length_squared
    if len_sq < 1e-10:
        return (p - a).length
    t = max(0.0, min(1.0, (p - a).dot(ab) / len_sq))
    proj = a + ab * t
    return (p - proj).length


def bind_mesh_rigid(mesh_obj: bpy.types.Object, arm_obj: bpy.types.Object, bone_name: str):
    """Bind an entire rigid equipment mesh (weapon, shield, helmet) 100% to a single deform bone."""
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    vg = mesh_obj.vertex_groups.new(name=bone_name)
    all_idx = [v.index for v in mesh_obj.data.vertices]
    vg.add(all_idx, 1.0, "REPLACE")


def bind_mesh_organic(
    mesh_obj: bpy.types.Object,
    arm_obj: bpy.types.Object,
    bone_segments: dict,
    region: str = "body",
    max_influences: int = 4,
    falloff_power: float = 4.2,
):
    """Bind an organic or layered-armor mesh with smooth, normalized capsule weights.

    region:
      - 'body': full humanoid body + armor (automatically isolates torso, head, L/R arms, L/R legs)
      - 'cloak': blends cleanly along chest -> cloak_01 -> cloak_02
    """
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj

    # Pre-create vertex groups for relevant bones
    vgroups = {name: mesh_obj.vertex_groups.new(name=name) for name in bone_segments}

    torso_bones = ["pelvis", "spine_01", "spine_02", "chest", "neck", "head", "clavicle_L", "clavicle_R"]
    head_bones = ["neck", "head", "jaw"]
    arm_l_bones = ["clavicle_L", "upperarm_L", "lowerarm_L", "hand_L", "thumb_01_L", "thumb_02_L", "index_01_L", "index_02_L", "middle_01_L", "middle_02_L"]
    arm_r_bones = ["clavicle_R", "upperarm_R", "lowerarm_R", "hand_R", "thumb_01_R", "thumb_02_R", "index_01_R", "index_02_R", "middle_01_R", "middle_02_R"]
    leg_l_bones = ["pelvis", "thigh_L", "shin_L", "foot_L", "toe_L"]
    leg_r_bones = ["pelvis", "thigh_R", "shin_R", "foot_R", "toe_R"]
    cloak_bones = ["chest", "cloak_01", "cloak_02"]

    mw = mesh_obj.matrix_world
    for v in mesh_obj.data.vertices:
        p = mw @ v.co
        x, y, z = p.x, p.y, p.z

        if region == "cloak":
            candidates = cloak_bones
        else:
            # Anatomical spatial partition prevents arm-to-torso, hand-to-tasset, or leg-to-leg bleeding
            if z >= 1.50:
                candidates = head_bones if (z >= 1.54 and abs(x) < 0.14) else ["chest", "neck", "head", "clavicle_L", "clavicle_R"]
            elif (abs(x) >= 0.28 and z >= 0.72) or (abs(x) >= 0.22 and z >= 1.12):
                candidates = arm_l_bones if x > 0 else arm_r_bones
            elif z < 0.94:
                if abs(x) < 0.025 and z > 0.84:
                    candidates = ["pelvis", "thigh_L", "thigh_R"]
                else:
                    candidates = leg_l_bones if x >= 0 else leg_r_bones
            else:
                # Torso + shoulder bridge zone (tassets stay strictly on pelvis/thigh!)
                candidates = list(torso_bones)
                if z >= 1.24 and x > 0.14:
                    candidates.append("upperarm_L")
                elif z >= 1.24 and x < -0.14:
                    candidates.append("upperarm_R")
                if z < 1.03:
                    candidates.append("thigh_L" if x >= 0 else "thigh_R")

        scored = []
        for bname in candidates:
            a, b = bone_segments[bname]
            d = _point_to_segment_dist(p, a, b)
            # Keep jaw influence strictly focused on chin/lower jaw area
            if bname == "jaw":
                if not (z < 1.67 and y < -0.02):
                    continue
                d *= 1.4
            # Keep finger bones tightly focused near fingers
            if any(k in bname for k in ("thumb", "index", "middle")):
                d *= 1.25
            w = 1.0 / ((d + 0.018) ** falloff_power)
            scored.append((bname, w))

        scored.sort(key=lambda item: item[1], reverse=True)
        top = scored[:max_influences]
        total = sum(w for _, w in top)
        if total <= 0.0:
            vgroups["pelvis"].add([v.index], 1.0, "REPLACE")
        else:
            for bname, w in top:
                nw = w / total
                if nw >= 1e-4:
                    vgroups[bname].add([v.index], nw, "REPLACE")

    # Re-normalize strictly inside Blender to guarantee exact sum = 1.0
    bpy.context.view_layer.objects.active = mesh_obj
    bpy.ops.object.vertex_group_normalize_all(group_select_mode="BONE_DEFORM", lock_active=False)


def validate_skin_weights(mesh_objs: list, max_influences: int = 4) -> dict:
    """Inspect all vertices across skinned meshes and verify normalized, bounded weights."""
    total_verts = 0
    max_inf_seen = 0
    max_sum_err = 0.0
    unweighted = 0

    for obj in mesh_objs:
        for v in obj.data.vertices:
            total_verts += 1
            infs = [g.weight for g in v.groups if g.weight > 1e-5]
            if not infs:
                unweighted += 1
                continue
            max_inf_seen = max(max_inf_seen, len(infs))
            max_sum_err = max(max_sum_err, abs(sum(infs) - 1.0))

    if unweighted > 0:
        raise RuntimeError(f"Found {unweighted} unweighted vertices")
    if max_inf_seen > max_influences:
        raise RuntimeError(f"Found vertex with {max_inf_seen} influences (limit {max_influences})")
    if max_sum_err > 1e-3:
        raise RuntimeError(f"Weight normalization error {max_sum_err}")

    return {
        "total_vertices": total_verts,
        "unweighted_vertices": unweighted,
        "max_influences_observed": max_inf_seen,
        "max_weight_sum_error": round(max_sum_err, 6),
    }
