"""Humanoid armature builder with deform skeleton, IK controls, and equipment sockets."""
import bpy
from mathutils import Vector
from conventions import DEFORM_BONES, SOCKETS


def _add_bone(edit_bones, name, head, tail, parent=None, connected=False, deform=True):
    b = edit_bones.new(name)
    b.head = Vector(head)
    b.tail = Vector(tail)
    b.use_deform = deform
    if parent is not None:
        b.parent = edit_bones[parent]
        b.use_connect = connected
    return b


def build_humanoid_armature(name: str = "armature_warrior") -> tuple:
    """Create a 1.84m semi-realistic humanoid armature facing -Y, Z-up, ground at Z=0.

    Returns (armature_obj, bone_segments_dict, socket_objs_dict).
    """
    arm_data = bpy.data.armatures.new(name)
    arm_obj = bpy.data.objects.new(name, arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")

    eb = arm_data.edit_bones

    # Spine & head chain (anatomical proportions for 1.84m adult male warrior — realistic neck height!)
    _add_bone(eb, "pelvis",   (0.0, 0.00, 0.96), (0.0, 0.00, 1.08))
    _add_bone(eb, "spine_01", (0.0, 0.00, 1.08), (0.0, 0.01, 1.22), "pelvis", True)
    _add_bone(eb, "spine_02", (0.0, 0.01, 1.22), (0.0, 0.01, 1.37), "spine_01", True)
    _add_bone(eb, "chest",    (0.0, 0.01, 1.37), (0.0, 0.00, 1.50), "spine_02", True)
    _add_bone(eb, "neck",     (0.0, 0.00, 1.50), (0.0, -0.01, 1.565), "chest", True)
    _add_bone(eb, "head",     (0.0, -0.01, 1.565), (0.0, -0.01, 1.795), "neck", True)
    _add_bone(eb, "jaw",      (0.0, -0.03, 1.605), (0.0, -0.10, 1.555), "head", False)

    # Secondary cloak bones (attached to upper back)
    _add_bone(eb, "cloak_01", (0.0, 0.14, 1.44), (0.0, 0.19, 1.00), "chest", False)
    _add_bone(eb, "cloak_02", (0.0, 0.19, 1.00), (0.0, 0.23, 0.44), "cloak_01", True)

    # Arms + articulated fingers (A-pose ~30 deg down for clean shoulder deformation!)
    for side, s in (("L", 1.0), ("R", -1.0)):
        _add_bone(eb, f"clavicle_{side}", (s * 0.04, 0.00, 1.45), (s * 0.20, 0.00, 1.45), "chest", False)
        _add_bone(eb, f"upperarm_{side}", (s * 0.20, 0.00, 1.45), (s * 0.36, 0.02, 1.20), f"clavicle_{side}", True)
        _add_bone(eb, f"lowerarm_{side}", (s * 0.36, 0.02, 1.20), (s * 0.47, -0.04, 0.96), f"upperarm_{side}", True)
        _add_bone(eb, f"hand_{side}",     (s * 0.47, -0.04, 0.96), (s * 0.51, -0.06, 0.87), f"lowerarm_{side}", True)

        # Fingers (thumb, index, middle for gripping greatsword/shield cleanly)
        _add_bone(eb, f"thumb_01_{side}",  (s * 0.47, -0.06, 0.93), (s * 0.48, -0.10, 0.89), f"hand_{side}", False)
        _add_bone(eb, f"thumb_02_{side}",  (s * 0.48, -0.10, 0.89), (s * 0.48, -0.13, 0.86), f"thumb_01_{side}", True)
        _add_bone(eb, f"index_01_{side}",  (s * 0.50, -0.07, 0.88), (s * 0.52, -0.09, 0.83), f"hand_{side}", False)
        _add_bone(eb, f"index_02_{side}",  (s * 0.52, -0.09, 0.83), (s * 0.53, -0.10, 0.79), f"index_01_{side}", True)
        _add_bone(eb, f"middle_01_{side}", (s * 0.51, -0.05, 0.88), (s * 0.53, -0.06, 0.82), f"hand_{side}", False)
        _add_bone(eb, f"middle_02_{side}", (s * 0.53, -0.06, 0.82), (s * 0.54, -0.07, 0.78), f"middle_01_{side}", True)

        # Legs (subtle anatomical knee bend toward -Y for clean IK pole resolution)
        _add_bone(eb, f"thigh_{side}", (s * 0.105, 0.00, 0.95), (s * 0.115, -0.02, 0.52), "pelvis", False)
        _add_bone(eb, f"shin_{side}",  (s * 0.115, -0.02, 0.52), (s * 0.115, 0.01, 0.09), f"thigh_{side}", True)
        _add_bone(eb, f"foot_{side}",  (s * 0.115, 0.01, 0.09), (s * 0.120, -0.11, 0.03), f"shin_{side}", True)
        _add_bone(eb, f"toe_{side}",   (s * 0.120, -0.11, 0.03), (s * 0.120, -0.18, 0.02), f"foot_{side}", True)

        # Non-deforming IK control bones (preserved in .blend for animators; omitted from glTF skin via export_def_bones)
        _add_bone(eb, f"ik_foot_{side}", (s * 0.115, 0.01, 0.09), (s * 0.115, 0.11, 0.09), None, False, deform=False)
        _add_bone(eb, f"ik_hand_{side}", (s * 0.47, -0.04, 0.96), (s * 0.55, -0.04, 0.96), None, False, deform=False)

    # Record world-space bone segments before leaving edit mode (used by skinning)
    bone_segments = {b.name: (b.head.copy(), b.tail.copy()) for b in eb if b.use_deform}

    # Verify exact deform bone contract
    created_deform = [b.name for b in eb if b.use_deform]
    missing = set(DEFORM_BONES) - set(created_deform)
    if missing:
        raise RuntimeError(f"Missing deform bones: {sorted(missing)}")

    bpy.ops.object.mode_set(mode="POSE")

    # Configure XYZ rotation mode on all pose bones and attach toggleable IK constraints (influence 0 by default for FK clips)
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "XYZ"

    for side in ("L", "R"):
        shin = arm_obj.pose.bones[f"shin_{side}"]
        ik_leg = shin.constraints.new("IK")
        ik_leg.name = f"IK_Leg_{side}"
        ik_leg.target = arm_obj
        ik_leg.subtarget = f"ik_foot_{side}"
        ik_leg.chain_count = 2
        ik_leg.influence = 0.0  # Animator can dial to 1.0 in Blender .blend

        forearm = arm_obj.pose.bones[f"lowerarm_{side}"]
        ik_arm = forearm.constraints.new("IK")
        ik_arm.name = f"IK_Arm_{side}"
        ik_arm.target = arm_obj
        ik_arm.subtarget = f"ik_hand_{side}"
        ik_arm.chain_count = 2
        ik_arm.influence = 0.0

    bpy.ops.object.mode_set(mode="OBJECT")

    # Create modular equipment & VFX sockets parented to deform bones
    sockets = {}
    for sock_name, (bone_name, local_offset) in SOCKETS.items():
        empty = bpy.data.objects.new(sock_name, None)
        empty.empty_display_type = "ARROWS"
        empty.empty_display_size = 0.08
        bpy.context.collection.objects.link(empty)
        empty.parent = arm_obj
        empty.parent_type = "BONE"
        empty.parent_bone = bone_name
        # Bone-parented coordinates are relative to bone tail; place relative to bone head cleanly
        head, tail = bone_segments[bone_name]
        empty.matrix_parent_inverse = (
            arm_obj.matrix_world @ arm_obj.pose.bones[bone_name].matrix
        ).inverted()
        empty.location = head + Vector(local_offset)
        sockets[sock_name] = empty

    return arm_obj, bone_segments, sockets
