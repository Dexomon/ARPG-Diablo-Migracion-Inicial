"""Skeletal animation library for Edran humanoid warriors (Blender 5.3 NLA tracks).

Generates 6 fluid, full-body animations with weight transfer, anticipation, follow-through,
and secondary cloak motion:
  - idle   (60 frames @ 30fps = 2.00s, loop)
  - walk   (36 frames @ 30fps = 1.20s, loop)
  - run    (24 frames @ 30fps = 0.80s, loop)
  - attack (36 frames @ 30fps = 1.20s, heavy greatsword cleave)
  - hit    (20 frames @ 30fps = 0.67s, stagger recoil & guard recovery)
  - defeat (42 frames @ 30fps = 1.40s, knee buckle & collapse)
"""
import math
import bpy
from mathutils import Euler, Vector


def _set_world_delta(arm_obj, bone_name: str, rx: float = 0.0, ry: float = 0.0, rz: float = 0.0, loc=None):
    """Apply an intuitive armature/world-space XYZ rotation (radians) and optional translation to a pose bone."""
    pb = arm_obj.pose.bones[bone_name]
    rest_mat = arm_obj.data.bones[bone_name].matrix_local.to_3x3()
    rest_inv = rest_mat.inverted()
    world_rot = Euler((rx, ry, rz), "XYZ").to_matrix()
    local_rot = rest_inv @ world_rot @ rest_mat
    pb.rotation_mode = "XYZ"
    pb.rotation_euler = local_rot.to_euler("XYZ")
    if loc is not None:
        pb.location = rest_inv @ Vector(loc)


def _reset_pose(arm_obj):
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = (0.0, 0.0, 0.0)
        pb.location = (0.0, 0.0, 0.0)
    # Natural combat grip curl on right hand (greatsword) and left hand (shield grip)
    for bname, ang in (
        ("index_01_R", 0.75), ("index_02_R", 0.85),
        ("middle_01_R", 0.80), ("middle_02_R", 0.90),
        ("thumb_01_R", -0.35), ("thumb_02_R", -0.45),
        ("index_01_L", 0.55), ("index_02_L", 0.65),
        ("middle_01_L", 0.60), ("middle_02_L", 0.70),
    ):
        if bname in arm_obj.pose.bones:
            arm_obj.pose.bones[bname].rotation_euler = (ang, 0.0, 0.0)


def _key_all_deform(arm_obj, frame: int):
    for pb in arm_obj.pose.bones:
        if not arm_obj.data.bones[pb.name].use_deform:
            continue
        pb.keyframe_insert(data_path="rotation_euler", frame=frame)
        if pb.name == "pelvis":
            pb.keyframe_insert(data_path="location", frame=frame)


def _pose_idle(arm_obj, u: float):
    """Combat-ready breathing stance with subtle weight shift, sword guard, and cloak sway."""
    s = math.sin(u * 2.0 * math.pi)
    c = math.cos(u * 2.0 * math.pi)
    _reset_pose(arm_obj)

    # Grounded heroic stance (slight knee softness, chest expansion, subtle head scan)
    _set_world_delta(arm_obj, "pelvis", rx=-0.03, ry=0.02 * s, rz=0.14, loc=(0.012 * s, 0.0, -0.018 + 0.008 * c))
    _set_world_delta(arm_obj, "spine_01", rx=0.04 + 0.015 * s, rz=-0.05)
    _set_world_delta(arm_obj, "spine_02", rx=0.03 + 0.018 * s, rz=-0.04)
    _set_world_delta(arm_obj, "chest", rx=-0.02 + 0.022 * s, rz=-0.05)
    _set_world_delta(arm_obj, "neck", rx=-0.02 - 0.01 * s, rz=-0.03)
    _set_world_delta(arm_obj, "head", rx=-0.02, ry=0.02 * c, rz=0.05 * s)

    # Right arm holding greatsword low-ready guard
    _set_world_delta(arm_obj, "clavicle_R", ry=-0.04)
    _set_world_delta(arm_obj, "upperarm_R", rx=0.22 + 0.03 * s, ry=0.16, rz=0.12)
    _set_world_delta(arm_obj, "lowerarm_R", rx=0.42 + 0.04 * c, rz=0.14)
    _set_world_delta(arm_obj, "hand_R", rx=-0.12, ry=0.06)

    # Left arm braced with shield in front-left guard
    _set_world_delta(arm_obj, "clavicle_L", ry=0.04)
    _set_world_delta(arm_obj, "upperarm_L", rx=0.34 - 0.02 * s, ry=-0.18, rz=-0.18)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.58 + 0.03 * s, rz=-0.38)
    _set_world_delta(arm_obj, "hand_L", rx=0.10)

    # Subtle planted stance on legs
    _set_world_delta(arm_obj, "thigh_L", rx=0.14, ry=0.04, rz=-0.08)
    _set_world_delta(arm_obj, "shin_L", rx=-0.22)
    _set_world_delta(arm_obj, "foot_L", rx=0.09)
    _set_world_delta(arm_obj, "thigh_R", rx=-0.10, ry=-0.04, rz=0.06)
    _set_world_delta(arm_obj, "shin_R", rx=-0.16)
    _set_world_delta(arm_obj, "foot_R", rx=0.24)

    # Secondary cloak drift
    _set_world_delta(arm_obj, "cloak_01", rx=-0.06 + 0.03 * s, ry=0.02 * c)
    _set_world_delta(arm_obj, "cloak_02", rx=-0.04 + 0.05 * c, ry=0.03 * s)


def _pose_walk(arm_obj, u: float):
    """Heavy armored patrol march with weight shift, knee lift, shoulder counter-twist, and cloak trail."""
    a = u * 2.0 * math.pi
    s = math.sin(a)
    c = math.cos(a)
    bob = abs(math.sin(a)) * 0.032 - 0.022
    _reset_pose(arm_obj)

    _set_world_delta(arm_obj, "pelvis", rx=-0.06, ry=-0.05 * s, rz=0.11 * s, loc=(0.022 * s, 0.0, bob))
    _set_world_delta(arm_obj, "spine_01", rx=-0.03, ry=0.03 * s, rz=-0.06 * s)
    _set_world_delta(arm_obj, "spine_02", rx=-0.02, rz=-0.07 * s)
    _set_world_delta(arm_obj, "chest", rx=-0.02, rz=-0.08 * s)
    _set_world_delta(arm_obj, "neck", rx=0.05, rz=0.05 * s)
    _set_world_delta(arm_obj, "head", rx=0.04, rz=0.04 * s)

    # Legs with realistic swing & knee flexion on recovery phase
    swing_l = 0.48 * s
    swing_r = -0.48 * s
    knee_l = -0.10 - max(0.0, c) * 0.62
    knee_r = -0.10 - max(0.0, -c) * 0.62

    _set_world_delta(arm_obj, "thigh_L", rx=swing_l)
    _set_world_delta(arm_obj, "shin_L", rx=knee_l)
    _set_world_delta(arm_obj, "foot_L", rx=-(swing_l + knee_l) * 0.65)
    _set_world_delta(arm_obj, "toe_L", rx=max(0.0, -s) * 0.25)

    _set_world_delta(arm_obj, "thigh_R", rx=swing_r)
    _set_world_delta(arm_obj, "shin_R", rx=knee_r)
    _set_world_delta(arm_obj, "foot_R", rx=-(swing_r + knee_r) * 0.65)
    _set_world_delta(arm_obj, "toe_R", rx=max(0.0, s) * 0.25)

    # Counter-swinging armored arms carrying greatsword and shield
    _set_world_delta(arm_obj, "upperarm_R", rx=0.18 + 0.30 * s, ry=0.14)
    _set_world_delta(arm_obj, "lowerarm_R", rx=0.45 + 0.10 * s, rz=0.12)
    _set_world_delta(arm_obj, "upperarm_L", rx=0.34 - 0.24 * s, ry=-0.16, rz=-0.16)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.62 - 0.08 * s, rz=-0.38)

    # Cloak trailing behind stride
    _set_world_delta(arm_obj, "cloak_01", rx=-0.18 - 0.05 * abs(s), ry=-0.06 * s)
    _set_world_delta(arm_obj, "cloak_02", rx=-0.16 + 0.07 * c, ry=-0.08 * c)


def _pose_run(arm_obj, u: float):
    """Athletic battle charge with forward lean, driving stride, and billowing cloak."""
    a = u * 2.0 * math.pi
    s = math.sin(a)
    c = math.cos(a)
    bob = abs(math.sin(a)) * 0.065 - 0.055
    _reset_pose(arm_obj)

    _set_world_delta(arm_obj, "pelvis", rx=-0.18, ry=-0.07 * s, rz=0.16 * s, loc=(0.025 * s, 0.0, bob))
    _set_world_delta(arm_obj, "spine_01", rx=-0.08, rz=-0.09 * s)
    _set_world_delta(arm_obj, "spine_02", rx=-0.06, rz=-0.10 * s)
    _set_world_delta(arm_obj, "chest", rx=-0.05, rz=-0.10 * s)
    _set_world_delta(arm_obj, "neck", rx=0.18)
    _set_world_delta(arm_obj, "head", rx=0.12)

    swing_l = 0.82 * s
    swing_r = -0.82 * s
    knee_l = -0.18 - max(0.0, c) * 0.95
    knee_r = -0.18 - max(0.0, -c) * 0.95

    _set_world_delta(arm_obj, "thigh_L", rx=swing_l)
    _set_world_delta(arm_obj, "shin_L", rx=knee_l)
    _set_world_delta(arm_obj, "foot_L", rx=-(swing_l + knee_l) * 0.55)
    _set_world_delta(arm_obj, "thigh_R", rx=swing_r)
    _set_world_delta(arm_obj, "shin_R", rx=knee_r)
    _set_world_delta(arm_obj, "foot_R", rx=-(swing_r + knee_r) * 0.55)

    # Braced sword back-and-forth pump + shield tucked forward
    _set_world_delta(arm_obj, "upperarm_R", rx=-0.15 + 0.42 * s, ry=0.22, rz=0.15)
    _set_world_delta(arm_obj, "lowerarm_R", rx=0.65 + 0.15 * s, rz=0.10)
    _set_world_delta(arm_obj, "upperarm_L", rx=0.52 - 0.30 * s, ry=-0.20, rz=-0.25)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.85, rz=-0.45)

    _set_world_delta(arm_obj, "cloak_01", rx=-0.48 - 0.10 * abs(s), ry=-0.08 * s)
    _set_world_delta(arm_obj, "cloak_02", rx=-0.32 + 0.14 * c, ry=-0.12 * c)


def _pose_attack(arm_obj, u: float):
    """Heavy greatsword diagonal cleave: wind-up (0..0.32) -> strike (0.32..0.58) -> follow-through (0.58..0.78) -> recover."""
    _reset_pose(arm_obj)
    if u < 0.32:
        t = math.sin((u / 0.32) * (math.pi * 0.5))
        twist = -0.68 * t
        lean = 0.14 * t
        arm_r_x = 0.22 + 1.55 * t
        arm_r_z = -0.35 * t
        elb_r = 0.42 + 0.45 * t
        step = -0.08 * t
        cloak_x = -0.05 + 0.12 * t
    elif u < 0.58:
        t = (u - 0.32) / 0.26
        e = t * t * (3.0 - 2.0 * t)
        twist = -0.68 + 1.48 * e
        lean = 0.14 - 0.42 * e
        arm_r_x = 1.77 - 1.45 * e
        arm_r_z = -0.35 + 1.05 * e
        elb_r = 0.87 - 0.52 * e
        step = -0.08 + 0.26 * e
        cloak_x = 0.07 - 0.48 * e
    elif u < 0.78:
        t = (u - 0.58) / 0.20
        twist = 0.80 + 0.08 * math.sin(t * math.pi)
        lean = -0.28
        arm_r_x = 0.32 - 0.12 * t
        arm_r_z = 0.70
        elb_r = 0.35
        step = 0.18
        cloak_x = -0.41 + 0.15 * t
    else:
        t = (u - 0.78) / 0.22
        e = t * t * (3.0 - 2.0 * t)
        twist = 0.80 * (1.0 - e) + 0.14 * e
        lean = -0.28 * (1.0 - e) - 0.03 * e
        arm_r_x = 0.20 * (1.0 - e) + 0.22 * e
        arm_r_z = 0.70 * (1.0 - e) + 0.12 * e
        elb_r = 0.35 * (1.0 - e) + 0.42 * e
        step = 0.18 * (1.0 - e)
        cloak_x = -0.26 * (1.0 - e) - 0.06 * e

    _set_world_delta(arm_obj, "pelvis", rx=lean * 0.45, rz=twist * 0.40, loc=(0.0, -step * 0.45, -0.035 - abs(step) * 0.14))
    _set_world_delta(arm_obj, "spine_01", rx=lean * 0.35, rz=twist * 0.25)
    _set_world_delta(arm_obj, "spine_02", rx=lean * 0.35, rz=twist * 0.25)
    _set_world_delta(arm_obj, "chest", rx=lean * 0.30, rz=twist * 0.30)
    _set_world_delta(arm_obj, "neck", rx=-lean * 0.45, rz=-twist * 0.40)
    _set_world_delta(arm_obj, "head", rx=-lean * 0.35, rz=-twist * 0.35)

    _set_world_delta(arm_obj, "upperarm_R", rx=arm_r_x, ry=0.18, rz=arm_r_z)
    _set_world_delta(arm_obj, "lowerarm_R", rx=elb_r, rz=0.15)
    _set_world_delta(arm_obj, "hand_R", rx=-0.18)

    # Shield arm pulls back during swing for counterbalance
    _set_world_delta(arm_obj, "upperarm_L", rx=0.32 - twist * 0.35, ry=-0.22, rz=-0.22)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.68, rz=-0.42)

    # Lunging front foot & planted rear foot
    _set_world_delta(arm_obj, "thigh_L", rx=0.28 + step * 1.4)
    _set_world_delta(arm_obj, "shin_L", rx=-0.36 - abs(step) * 1.2)
    _set_world_delta(arm_obj, "foot_L", rx=0.10)
    _set_world_delta(arm_obj, "thigh_R", rx=-0.22 - step * 1.1)
    _set_world_delta(arm_obj, "shin_R", rx=-0.18)
    _set_world_delta(arm_obj, "foot_R", rx=0.35)

    _set_world_delta(arm_obj, "cloak_01", rx=cloak_x, rz=-twist * 0.35)
    _set_world_delta(arm_obj, "cloak_02", rx=cloak_x * 0.85, rz=-twist * 0.45)


def _pose_hit(arm_obj, u: float):
    """Sharp stagger recoil from frontal blow followed by quick guard recovery."""
    b = math.sin(u * math.pi)
    snap = math.sin(min(1.0, u * 2.5) * math.pi * 0.5) * (1.0 - max(0.0, (u - 0.35) / 0.65))
    _reset_pose(arm_obj)

    _set_world_delta(arm_obj, "pelvis", rx=0.18 * snap, rz=-0.18 * snap, loc=(0.0, 0.09 * b, -0.04 * b))
    _set_world_delta(arm_obj, "spine_01", rx=0.16 * snap)
    _set_world_delta(arm_obj, "spine_02", rx=0.18 * snap)
    _set_world_delta(arm_obj, "chest", rx=0.20 * snap, rz=-0.14 * snap)
    _set_world_delta(arm_obj, "neck", rx=0.24 * snap)
    _set_world_delta(arm_obj, "head", rx=0.28 * snap, rz=0.18 * snap)

    _set_world_delta(arm_obj, "upperarm_R", rx=-0.20 * snap, ry=0.32 * b)
    _set_world_delta(arm_obj, "lowerarm_R", rx=0.35 + 0.25 * b)
    _set_world_delta(arm_obj, "upperarm_L", rx=0.55 * b, ry=-0.20, rz=-0.30)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.95 * b, rz=-0.50)

    _set_world_delta(arm_obj, "thigh_L", rx=0.25 * b)
    _set_world_delta(arm_obj, "shin_L", rx=-0.38 * b)
    _set_world_delta(arm_obj, "thigh_R", rx=-0.15 * b)
    _set_world_delta(arm_obj, "shin_R", rx=-0.28 * b)

    _set_world_delta(arm_obj, "cloak_01", rx=0.22 * snap)
    _set_world_delta(arm_obj, "cloak_02", rx=0.30 * b)


def _pose_defeat(arm_obj, u: float):
    """Heavy armored fall: knee buckle -> forward-side collapse onto ground."""
    e = u * u * (3.0 - 2.0 * u)
    k = min(1.0, u / 0.45)
    k_ease = k * k * (3.0 - 2.0 * k)
    fall = max(0.0, (u - 0.35) / 0.65)
    f_ease = fall * fall * (3.0 - 2.0 * fall)
    _reset_pose(arm_obj)

    drop_z = -0.34 * k_ease - 0.44 * f_ease
    fwd_y = -0.18 * f_ease
    _set_world_delta(
        arm_obj, "pelvis",
        rx=-0.35 * k_ease - 0.95 * f_ease,
        ry=0.18 * f_ease,
        rz=-0.22 * f_ease,
        loc=(0.06 * f_ease, fwd_y, drop_z),
    )
    _set_world_delta(arm_obj, "spine_01", rx=-0.18 * e)
    _set_world_delta(arm_obj, "spine_02", rx=-0.16 * e)
    _set_world_delta(arm_obj, "chest", rx=-0.14 * e)
    _set_world_delta(arm_obj, "neck", rx=-0.24 * e)
    _set_world_delta(arm_obj, "head", rx=-0.28 * e, rz=0.25 * f_ease)

    _set_world_delta(arm_obj, "upperarm_R", rx=0.35 * k_ease - 0.55 * f_ease, ry=0.45 * f_ease)
    _set_world_delta(arm_obj, "lowerarm_R", rx=0.25 * (1.0 - f_ease))
    _set_world_delta(arm_obj, "upperarm_L", rx=0.45 * k_ease + 0.35 * f_ease, ry=-0.35 * f_ease)
    _set_world_delta(arm_obj, "lowerarm_L", rx=0.40 * k_ease)

    _set_world_delta(arm_obj, "thigh_L", rx=0.85 * k_ease + 0.35 * f_ease)
    _set_world_delta(arm_obj, "shin_L", rx=-1.55 * k_ease)
    _set_world_delta(arm_obj, "thigh_R", rx=0.72 * k_ease + 0.25 * f_ease)
    _set_world_delta(arm_obj, "shin_R", rx=-1.45 * k_ease)

    _set_world_delta(arm_obj, "cloak_01", rx=-0.12 * e)
    _set_world_delta(arm_obj, "cloak_02", rx=-0.08 * e)


CLIP_DEFS = [
    ("idle",   60, _pose_idle,   True),
    ("walk",   36, _pose_walk,   True),
    ("run",    24, _pose_run,    True),
    ("attack", 36, _pose_attack, False),
    ("hit",    20, _pose_hit,    False),
    ("defeat", 42, _pose_defeat, False),
]


def build_warrior_animations(arm_obj: bpy.types.Object) -> list:
    """Create all 6 skeletal animations and push them to NLA tracks for clean glTF export."""
    bpy.context.scene.render.fps = 30
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="POSE")

    if arm_obj.animation_data is None:
        arm_obj.animation_data_create()

    clip_meta = []
    for clip_name, n_frames, pose_fn, is_loop in CLIP_DEFS:
        act = bpy.data.actions.new(name=clip_name)
        arm_obj.animation_data.action = act

        # Sample every 2 frames + exact end frame for crisp curves and compact glTF size
        sample_frames = list(range(1, n_frames + 1, 2))
        if sample_frames[-1] != n_frames:
            sample_frames.append(n_frames)

        for f in sample_frames:
            u = (f - 1) / max(1, n_frames - 1)
            pose_fn(arm_obj, u)
            _key_all_deform(arm_obj, f)

        # Push action to dedicated NLA track so glTF exporter exports every clip by name
        track = arm_obj.animation_data.nla_tracks.new()
        track.name = clip_name
        strip = track.strips.new(clip_name, 1, act)
        strip.name = clip_name
        arm_obj.animation_data.action = None

        clip_meta.append({
            "name": clip_name,
            "frames": n_frames,
            "duration_s": round((n_frames - 1) / 30.0, 3),
            "loop": is_loop,
        })

    # Leave armature in clean idle pose frame 0 for viewport / .blend readability
    _pose_idle(arm_obj, 0.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    return clip_meta
