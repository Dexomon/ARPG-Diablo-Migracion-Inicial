"""Reference character builder: Guerrero de Edran (ARPG-008C2B.1).

Builds an anatomically proportioned (~1.84m) dark gothic medieval convoy-guard Warrior
composed of modular skinned meshes:
  - mesh_body_organic: sculpted head/face/hair/beard, neck, torso, limbs, 5-fingered hands, boots
  - mesh_armor_plate: fluted forged steel cuirass, bronze trim/rivets, layered pauldrons, vambraces, belt, tassets, greaves
  - mesh_cloak_fabric: heavy draped oxblood convoy cloak rigged to cloak_01/02
  - eq_helmet: open-faced gothic sallet/barbute framing the face (modular, toggleable)
  - eq_weapon_mandoble: Edran two-handed/bastard greatsword (modular, toggleable)
  - eq_shield: riveted convoy-guard heater shield (modular, toggleable)
"""
import math
import bpy
import bmesh
from mathutils import Vector, Matrix
from geometry import (
    ensure_uv_layer,
    add_loft,
    add_limb_tube,
    add_sculpted_head,
    add_curved_plate,
    add_rivet_dome,
)


def _new_mesh_obj(name: str, bm: bmesh.types.BMesh, materials: list) -> bpy.types.Object:
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for m in materials:
        mesh.materials.append(m)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def _build_body_organic(mat_list: list, idx: dict) -> bpy.types.Object:
    """Organic head, muscular neck/traps, athletic torso/under-gambeson, thick armored arms, 5-fingered hands, legs, and boots."""
    bm = bmesh.new()

    # 1. Sculpted anatomical head, ears, realistic sclera+iris eyes, eyelids, eyebrows, hair, mustache & beard (Z = 1.655)
    add_sculpted_head(bm, (0.0, -0.015, 1.655), idx["skin"], idx["hair"], idx["eye"])

    # 2. Muscular neck & broad trapezius transition (natural human proportions — no giraffe neck!)
    neck_rings = [
        ((0.0, 0.005, 1.44), 0.165, 0.115, 0.0),
        ((0.0, 0.000, 1.485), 0.118, 0.092, 0.0),
        ((0.0, -0.008, 1.525), 0.072, 0.070, 0.0),
        ((0.0, -0.012, 1.565), 0.062, 0.064, 0.0),
        ((0.0, -0.014, 1.600), 0.058, 0.060, 0.0),
    ]
    add_loft(bm, neck_rings, mat_index=idx["skin"], segments=18, uv_scale=(1.0, 1.0))

    # Padded quilted arming collar wrapping base of neck
    collar_rings = [
        ((0.0, 0.002, 1.460), 0.148, 0.122, 0.0),
        ((0.0, -0.004, 1.510), 0.098, 0.092, 0.0),
        ((0.0, -0.008, 1.545), 0.082, 0.080, 0.0),
    ]
    add_loft(bm, collar_rings, mat_index=idx["leather"], segments=20, uv_scale=(2.0, 0.6))

    # 3. Athletic torso + quilted oxblood gambeson & dark leather under-tunic
    torso_rings = [
        ((0.0, 0.000, 0.88), 0.165, 0.118, 0.0),  # Pelvis base
        ((0.0, -0.004, 0.96), 0.172, 0.122, 0.0), # Hips
        ((0.0, -0.006, 1.06), 0.158, 0.114, 0.0), # Waist taper
        ((0.0, -0.008, 1.18), 0.174, 0.124, 0.0), # Lower ribcage
        ((0.0, -0.010, 1.30), 0.205, 0.138, 0.0), # Chest / pectorals
        ((0.0, -0.004, 1.41), 0.222, 0.132, 0.0), # Broad shoulders / upper chest
        ((0.0, 0.002, 1.48), 0.168, 0.105, 0.0),  # Collar line
    ]

    def torso_shape(r_idx, ang, lx, ly):
        st = math.sin(ang)
        # Subtle pectoral fullness in front (-Y) and dorsal spine valley in back (+Y)
        if r_idx in (4, 5) and st < -0.2:
            pec = math.exp(-((abs(lx) - 0.085) / 0.065) ** 2) * (-st)
            ly -= 0.016 * pec
        if st > 0.4 and abs(lx) < 0.04:
            ly -= 0.010 * st
        return lx, ly

    add_loft(bm, torso_rings, mat_index=idx["cloth"], segments=24, uv_scale=(2.0, 2.0), shape_fn=torso_shape)

    # 4. Quilted padded gambeson skirt / hem over upper thighs
    skirt_rings = [
        ((0.0, 0.002, 0.68), 0.215, 0.155, 0.0),
        ((0.0, 0.000, 0.78), 0.195, 0.142, 0.0),
        ((0.0, -0.002, 0.89), 0.176, 0.128, 0.0),
    ]
    add_loft(bm, skirt_rings, mat_index=idx["cloth"], segments=22, cap_start=False, uv_scale=(2.5, 1.0))

    # 5. Muscular armored arms (deltoid -> thick quilted bicep -> elbow -> forearm -> wrist) & 5-fingered hands
    for side, s in (("L", 1.0), ("R", -1.0)):
        arm_pts = [
            ((s * 0.185, 0.000, 1.445), 0.084, 0.080),  # Broad deltoid
            ((s * 0.242, 0.006, 1.375), 0.075, 0.072),  # Deltoid cap
            ((s * 0.305, 0.014, 1.285), 0.066, 0.064),  # Muscular bicep/tricep + gambeson sleeve
            ((s * 0.360, 0.020, 1.200), 0.058, 0.056),  # Elbow
            ((s * 0.415, -0.010, 1.080), 0.058, 0.055), # Muscular forearm
            ((s * 0.468, -0.040, 0.962), 0.040, 0.038), # Wrist
        ]
        add_limb_tube(bm, arm_pts, mat_index=idx["leather"], segments=16, uv_scale=(1.5, 2.5))

        # Sculpted palm & wrist transition (skin/leather armored glove — exposed skin at fingers/knuckles or fitted leather)
        palm_pts = [
            ((s * 0.468, -0.040, 0.960), 0.035, 0.026),
            ((s * 0.488, -0.052, 0.918), 0.044, 0.024),
            ((s * 0.506, -0.062, 0.878), 0.042, 0.020),
        ]
        add_limb_tube(bm, palm_pts, mat_index=idx["leather"], segments=14, uv_scale=(1.0, 1.0))

        # 5 articulated fingers per hand (thumb + 4 fingers)
        # Thumb
        thumb_pts = [
            ((s * 0.472, -0.058, 0.930), 0.013, 0.012),
            ((s * 0.478, -0.095, 0.892), 0.011, 0.010),
            ((s * 0.480, -0.126, 0.862), 0.008, 0.008),
        ]
        add_limb_tube(bm, thumb_pts, mat_index=idx["leather"], segments=8, uv_scale=(1.0, 1.0))

        # Index, middle, ring, pinky
        finger_specs = [
            (-0.020, 0.000, 0.082, 0.0095),
            (-0.006, 0.006, 0.088, 0.0098),
            (0.008,  0.008, 0.082, 0.0092),
            (0.022,  0.006, 0.068, 0.0080),
        ]
        for dy_off, dx_off, flen, frad in finger_specs:
            base = Vector((s * (0.502 + dx_off), -0.058 + dy_off, 0.880))
            mid = base + Vector((s * 0.018, -0.014, -flen * 0.55))
            tip = mid + Vector((s * 0.008, -0.016, -flen * 0.45))
            add_limb_tube(
                bm,
                [(base, frad, frad * 0.9), (mid, frad * 0.88, frad * 0.82), (tip, frad * 0.65, frad * 0.65)],
                mat_index=idx["leather"],
                segments=8,
                uv_scale=(1.0, 1.0),
            )

        # 6. Muscular legs (thigh -> knee -> calf -> ankle) in dark reinforced leather trousers
        leg_pts = [
            ((s * 0.105, 0.000, 0.945), 0.092, 0.088),  # Hip joint
            ((s * 0.112, -0.008, 0.760), 0.082, 0.080), # Mid thigh
            ((s * 0.115, -0.020, 0.530), 0.062, 0.064), # Knee
            ((s * 0.115, -0.004, 0.360), 0.064, 0.066), # Calf muscle bulge
            ((s * 0.115, 0.008, 0.180), 0.047, 0.048),  # Lower shin
            ((s * 0.115, 0.010, 0.090), 0.044, 0.046),  # Ankle
        ]
        add_limb_tube(bm, leg_pts, mat_index=idx["leather"], segments=16, uv_scale=(1.5, 3.0))

        # 7. Contoured medieval armored boots / feet (ground firmly at Z = 0.0)
        foot_pts = [
            ((s * 0.115, 0.042, 0.048), 0.048, 0.046),   # Heel
            ((s * 0.118, -0.035, 0.042), 0.052, 0.042),  # Instep / arch
            ((s * 0.120, -0.115, 0.034), 0.050, 0.034),  # Ball of foot
            ((s * 0.120, -0.182, 0.024), 0.034, 0.022),  # Armored toe cap
        ]
        add_limb_tube(bm, foot_pts, mat_index=idx["leather"], segments=14, uv_scale=(1.2, 1.5))

    return _new_mesh_obj("mesh_body_organic", bm, mat_list)


def _build_armor_plate(mat_list: list, idx: dict) -> bpy.types.Object:
    """Multi-layered dark gothic forged steel plate armor with bronze trim, belt, and tassets."""
    bm = bmesh.new()

    # 1. Forged steel cuirass (front breastplate with central keel + backplate)
    # Front arc centered at -pi/2 (-Y)
    add_curved_plate(
        bm, center=(0.0, -0.012, 1.275),
        radius_x=0.220, radius_y=0.148, height=0.355, thickness=0.015,
        ang_start=-math.pi * 0.94, ang_end=-math.pi * 0.06,
        mat_index=idx["steel"], u_segs=18, v_segs=8,
        taper_top=1.06, taper_bot=0.80, keel=0.030, smooth=True,
    )
    # Backplate
    add_curved_plate(
        bm, center=(0.0, 0.008, 1.280),
        radius_x=0.214, radius_y=0.142, height=0.340, thickness=0.014,
        ang_start=math.pi * 0.08, ang_end=math.pi * 0.92,
        mat_index=idx["steel"], u_segs=16, v_segs=6,
        taper_top=1.05, taper_bot=0.80, keel=0.014, smooth=True,
    )

    # Tall contoured steel & bronze gorget protecting lower neck + clavicle transition
    add_curved_plate(
        bm, center=(0.0, -0.004, 1.490),
        radius_x=0.132, radius_y=0.110, height=0.088, thickness=0.014,
        ang_start=-math.pi * 0.98, ang_end=math.pi * 0.98,
        mat_index=idx["steel"], u_segs=20, v_segs=4,
        taper_top=0.72, taper_bot=1.18, keel=0.014, smooth=True,
    )
    add_curved_plate(
        bm, center=(0.0, -0.006, 1.530),
        radius_x=0.096, radius_y=0.084, height=0.020, thickness=0.012,
        ang_start=-math.pi * 0.96, ang_end=math.pi * 0.96,
        mat_index=idx["bronze"], u_segs=20, v_segs=2,
        taper_top=0.96, taper_bot=1.04, smooth=True,
    )
    add_curved_plate(
        bm, center=(0.0, -0.014, 1.430),
        radius_x=0.228, radius_y=0.156, height=0.028, thickness=0.014,
        ang_start=-math.pi * 0.88, ang_end=-math.pi * 0.12,
        mat_index=idx["bronze"], u_segs=16, v_segs=2,
        taper_top=1.0, taper_bot=1.0, keel=0.022, smooth=True,
    )
    # Rivets along breastplate upper trim
    for rx_off in (-0.15, -0.08, 0.0, 0.08, 0.15):
        ry_off = -0.156 - (0.022 if rx_off == 0.0 else 0.008 * (1.0 - abs(rx_off) / 0.16))
        add_rivet_dome(bm, (rx_off, ry_off, 1.430), 0.009, idx["bronze"])

    # 2. Heavy war-belt & forged bronze convoy-guard buckle + overlapping steel tassets
    belt_rings = [
        ((0.0, -0.005, 0.995), 0.194, 0.144, 0.0),
        ((0.0, -0.005, 1.075), 0.190, 0.140, 0.0),
    ]
    add_loft(bm, belt_rings, mat_index=idx["leather"], segments=24, uv_scale=(3.0, 0.5))
    # Bronze central buckle plate
    add_curved_plate(
        bm, center=(0.0, -0.016, 1.035),
        radius_x=0.196, radius_y=0.146, height=0.090, thickness=0.018,
        ang_start=-math.pi * 0.60, ang_end=-math.pi * 0.40,
        mat_index=idx["bronze"], u_segs=8, v_segs=3, keel=0.012,
    )

    # Segmented steel tassets (left, right, and front apron plates)
    tasset_arcs = [
        (-math.pi * 0.92, -math.pi * 0.62),  # Right hip tasset
        (-math.pi * 0.38, -math.pi * 0.08),  # Left hip tasset
        (-math.pi * 0.60, -math.pi * 0.40),  # Center groin fauld
    ]
    for a0, a1 in tasset_arcs:
        for tier, (tz, rad_boost) in enumerate(((0.935, 0.004), (0.835, 0.014))):
            add_curved_plate(
                bm, center=(0.0, -0.005, tz),
                radius_x=0.200 + rad_boost, radius_y=0.150 + rad_boost, height=0.105, thickness=0.012,
                ang_start=a0, ang_end=a1,
                mat_index=idx["steel"], u_segs=8, v_segs=3,
                taper_top=0.96, taper_bot=1.06, keel=0.008,
            )
            add_curved_plate(
                bm, center=(0.0, -0.005, tz - 0.048),
                radius_x=0.206 + rad_boost, radius_y=0.156 + rad_boost, height=0.016, thickness=0.012,
                ang_start=a0, ang_end=a1,
                mat_index=idx["bronze"], u_segs=8, v_segs=2,
            )

    # 3. Closed sculpted domed steel pauldrons + layered spaulder lames, steel couters (elbows), vambraces, poleyns & greaves
    for side, s in (("L", 1.0), ("R", -1.0)):
        # Sculpted domed pauldron shell (closed smooth anatomical dome hugging shoulder, no open cylinder!)
        pauldron_rings = [
            ((s * 0.275, 0.004, 1.335), 0.092, 0.095, 0.0),
            ((s * 0.268, 0.003, 1.395), 0.112, 0.114, 0.0),
            ((s * 0.248, 0.002, 1.455), 0.116, 0.116, 0.0),
            ((s * 0.215, 0.002, 1.505), 0.092, 0.096, 0.0),
            ((s * 0.175, 0.002, 1.525), 0.042, 0.052, 0.0),
        ]
        add_loft(bm, pauldron_rings, mat_index=idx["steel"], segments=18, cap_start=False, cap_end=True, uv_scale=(1.5, 1.2))
        # Bronze pauldron trim ridge & lower band
        trim_rings = [
            ((s * 0.276, 0.004, 1.328), 0.098, 0.100, 0.0),
            ((s * 0.273, 0.004, 1.348), 0.099, 0.101, 0.0),
        ]
        add_loft(bm, trim_rings, mat_index=idx["bronze"], segments=18, cap_start=False, cap_end=False)
        trim_mid = [
            ((s * 0.264, 0.003, 1.402), 0.118, 0.120, 0.0),
            ((s * 0.258, 0.003, 1.420), 0.119, 0.121, 0.0),
        ]
        add_loft(bm, trim_mid, mat_index=idx["bronze"], segments=18, cap_start=False, cap_end=False)
        # Shoulder rivet accents
        add_rivet_dome(bm, (s * 0.280, -0.095, 1.430), 0.010, idx["bronze"])
        add_rivet_dome(bm, (s * 0.280, 0.095, 1.430), 0.010, idx["bronze"])

        # Steel elbow cop (couter)
        couter_pts = [
            ((s * 0.345, 0.028, 1.235), 0.062, 0.060),
            ((s * 0.365, 0.032, 1.198), 0.068, 0.064),
            ((s * 0.378, 0.018, 1.165), 0.060, 0.058),
        ]
        add_limb_tube(bm, couter_pts, mat_index=idx["steel"], segments=14, uv_scale=(1.0, 0.6))

        # Forearm steel vambrace & bronze cuff
        vamb_pts = [
            ((s * 0.382, 0.008, 1.155), 0.065, 0.062),
            ((s * 0.422, -0.014, 1.065), 0.064, 0.060),
            ((s * 0.460, -0.036, 0.980), 0.050, 0.048),
        ]
        add_limb_tube(bm, vamb_pts, mat_index=idx["steel"], segments=14, uv_scale=(1.2, 1.2))
        cuff_pts = [
            ((s * 0.452, -0.031, 0.996), 0.055, 0.052),
            ((s * 0.464, -0.038, 0.972), 0.053, 0.050),
        ]
        add_limb_tube(bm, cuff_pts, mat_index=idx["bronze"], segments=14, uv_scale=(1.0, 0.4))

        # Knee cop (poleyn) with bronze crest
        add_curved_plate(
            bm, center=(s * 0.115, -0.022, 0.535),
            radius_x=0.074, radius_y=0.078, height=0.105, thickness=0.013,
            ang_start=-math.pi * 0.92, ang_end=-math.pi * 0.08,
            mat_index=idx["steel"], u_segs=10, v_segs=4,
            taper_top=0.86, taper_bot=0.88, keel=0.018,
        )
        add_rivet_dome(bm, (s * 0.115, -0.105, 0.535), 0.011, idx["bronze"])

        # Contoured steel shin greave
        add_curved_plate(
            bm, center=(s * 0.115, 0.002, 0.305),
            radius_x=0.072, radius_y=0.074, height=0.355, thickness=0.012,
            ang_start=-math.pi * 0.98, ang_end=-math.pi * 0.02,
            mat_index=idx["steel"], u_segs=12, v_segs=6,
            taper_top=1.06, taper_bot=0.76, keel=0.014,
        )
        # Bronze greave top trim
        add_curved_plate(
            bm, center=(s * 0.115, -0.004, 0.468),
            radius_x=0.077, radius_y=0.079, height=0.022, thickness=0.012,
            ang_start=-math.pi * 0.95, ang_end=-math.pi * 0.05,
            mat_index=idx["bronze"], u_segs=10, v_segs=2,
        )
        # Armored steel sabaton toe plate
        add_curved_plate(
            bm, center=(s * 0.120, -0.115, 0.040),
            radius_x=0.055, radius_y=0.068, height=0.036, thickness=0.008,
            ang_start=-math.pi * 0.95, ang_end=-math.pi * 0.05,
            mat_index=idx["steel"], u_segs=10, v_segs=2,
            taper_top=0.80, taper_bot=1.05, keel=0.008,
        )

    return _new_mesh_obj("mesh_armor_plate", bm, mat_list)


def _build_cloak_fabric(mat_list: list, idx: dict) -> bpy.types.Object:
    """Heavy oxblood convoy-guard cloak draped from shoulders with sculpted cloth folds."""
    bm = bmesh.new()
    uv_layer = ensure_uv_layer(bm)

    rows, cols = 12, 16
    front_grid = []
    back_grid = []
    thickness = 0.010

    for r in range(rows + 1):
        tr = r / rows  # 0=shoulders (Z=1.47), 1=hem (Z=0.35)
        z = 1.47 - tr * 1.12
        half_w = 0.22 + tr * 0.17
        base_y = 0.178 + tr * 0.110 + 0.020 * math.sin(tr * math.pi)
        f_row, b_row = [], []
        for c in range(cols + 1):
            tc = (c / cols) * 2.0 - 1.0  # -1..1
            x = tc * half_w
            # Gentle shoulder wrap without ever intersecting backplate
            curve_y = -0.025 * (1.0 - tr * 0.70) * (tc * tc)
            # Natural hanging vertical drapery folds increasing toward hem
            fold = math.sin(tc * math.pi * 3.5) * 0.022 * (0.12 + 0.88 * tr)
            y = base_y + curve_y + fold
            f_row.append(bm.verts.new((x, y, z)))
            b_row.append(bm.verts.new((x, y + thickness, z)))
        front_grid.append(f_row)
        back_grid.append(b_row)

    def quad(a, b, c, d, uvs, mat_i):
        try:
            f = bm.faces.new((a, b, c, d))
            f.material_index = mat_i
            f.smooth = True
            for loop, uv in zip(f.loops, uvs):
                loop[uv_layer].uv = uv
        except ValueError:
            pass

    for r in range(rows):
        v0, v1 = r / rows * 2.0, (r + 1) / rows * 2.0
        for c in range(cols):
            u0, u1 = c / cols * 2.0, (c + 1) / cols * 2.0
            mat_i = idx["bronze"] if (r == rows - 1) else idx["cloth"]
            # Outer back surface (+Y)
            quad(
                back_grid[r][c], back_grid[r][c + 1],
                back_grid[r + 1][c + 1], back_grid[r + 1][c],
                [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], mat_i,
            )
            # Inner surface (-Y)
            quad(
                front_grid[r][c + 1], front_grid[r][c],
                front_grid[r + 1][c], front_grid[r + 1][c + 1],
                [(u1, v0), (u0, v0), (u0, v1), (u1, v1)], idx["cloth"],
            )

    # Close hem & side edges
    for c in range(cols):
        quad(
            back_grid[-1][c], back_grid[-1][c + 1],
            front_grid[-1][c + 1], front_grid[-1][c],
            [(0.0, 0.0), (1.0, 0.0), (1.0, 0.1), (0.0, 0.1)], idx["bronze"],
        )
    for r in range(rows):
        quad(
            front_grid[r][0], back_grid[r][0],
            back_grid[r + 1][0], front_grid[r + 1][0],
            [(0.0, 0.0), (0.1, 0.0), (0.1, 1.0), (0.0, 1.0)], idx["cloth"],
        )
        quad(
            back_grid[r][-1], front_grid[r][-1],
            front_grid[r + 1][-1], back_grid[r + 1][-1],
            [(0.0, 0.0), (0.1, 0.0), (0.1, 1.0), (0.0, 1.0)], idx["cloth"],
        )

    # Forged bronze cloak clasps at collar + dark leather shoulder mantle roll across upper back
    for s in (-1.0, 1.0):
        add_rivet_dome(bm, (s * 0.138, -0.098, 1.465), 0.020, idx["bronze"])
    mantle_pts = [
        ((-0.23, 0.11, 1.47), 0.036, 0.030),
        ((-0.12, 0.175, 1.485), 0.042, 0.034),
        ((0.0,   0.192, 1.490), 0.044, 0.036),
        ((0.12,  0.175, 1.485), 0.042, 0.034),
        ((0.23,  0.11, 1.47), 0.036, 0.030),
    ]
    add_limb_tube(bm, mantle_pts, mat_index=idx["leather"], segments=10, uv_scale=(2.0, 1.0))

    return _new_mesh_obj("mesh_cloak_fabric", bm, mat_list)


def _build_helmet(mat_list: list, idx: dict) -> bpy.types.Object:
    """Modular open-faced forged steel gothic barbute/sallet framing the warrior's face."""
    bm = bmesh.new()
    cx, cy, cz = 0.0, -0.012, 1.685

    # Main forged helmet dome (open over the face so eyes, nose, lips & beard remain clearly visible)
    dome_rings = [
        ((cx, cy + 0.010, cz - 0.022), 0.100, 0.114, 0.0),
        ((cx, cy + 0.008, cz + 0.018), 0.105, 0.121, 0.0),
        ((cx, cy + 0.004, cz + 0.058), 0.097, 0.113, 0.0),
        ((cx, cy + 0.002, cz + 0.092), 0.072, 0.086, 0.0),
        ((cx, cy + 0.000, cz + 0.116), 0.034, 0.042, 0.0),
    ]

    def helm_shape(r_idx, ang, lx, ly):
        st = math.sin(ang)
        if r_idx == 0 and st < -0.28:
            return lx, ly * 0.86
        return lx, ly

    add_loft(bm, dome_rings, mat_index=idx["steel"], segments=24, cap_start=False, shape_fn=helm_shape)

    # Flared sallet tail protecting the back of the neck
    add_curved_plate(
        bm, center=(cx, cy + 0.018, cz - 0.052),
        radius_x=0.105, radius_y=0.116, height=0.070, thickness=0.010,
        ang_start=math.pi * 0.08, ang_end=math.pi * 0.92,
        mat_index=idx["steel"], u_segs=14, v_segs=3,
        taper_top=0.96, taper_bot=1.20, keel=0.014,
    )

    # Bronze brow band, short nasal guard & central crest ridge
    add_curved_plate(
        bm, center=(cx, cy + 0.004, cz + 0.004),
        radius_x=0.108, radius_y=0.124, height=0.020, thickness=0.010,
        ang_start=-math.pi * 0.92, ang_end=-math.pi * 0.08,
        mat_index=idx["bronze"], u_segs=14, v_segs=2, keel=0.014,
    )
    # Tapered gothic crest ridge along top center
    crest_pts = [
        ((0.0, cy - 0.110, cz + 0.014), 0.007, 0.011),
        ((0.0, cy - 0.074, cz + 0.086), 0.009, 0.016),
        ((0.0, cy + 0.000, cz + 0.128), 0.010, 0.018),
        ((0.0, cy + 0.084, cz + 0.094), 0.009, 0.015),
        ((0.0, cy + 0.122, cz + 0.010), 0.007, 0.011),
    ]
    add_limb_tube(bm, crest_pts, mat_index=idx["bronze"], segments=8, uv_scale=(1.0, 2.0))

    # Tapered contoured cheek guards seamlessly framing the cheekbones/ears (not boxy squares!)
    for s in (-1.0, 1.0):
        ang0 = -math.pi * 0.28 if s > 0 else -math.pi * 0.96
        ang1 = -math.pi * 0.02 if s > 0 else -math.pi * 0.72
        add_curved_plate(
            bm, center=(cx, cy + 0.008, cz - 0.056),
            radius_x=0.099, radius_y=0.106, height=0.074, thickness=0.008,
            ang_start=ang0, ang_end=ang1,
            mat_index=idx["steel"], u_segs=8, v_segs=3,
            taper_top=1.02, taper_bot=0.76,
        )

    return _new_mesh_obj("eq_helmet", bm, mat_list)


def _build_mandoble(mat_list: list, idx: dict) -> bpy.types.Object:
    """Modular Edran forged steel greatsword (Mandoble) placed in hand_R grip."""
    bm = bmesh.new()
    uv_layer = ensure_uv_layer(bm)

    # Build in local sword space (+Z = blade tip, origin = middle of grip), then transform into hand_R
    # Grip (ribbed dark leather)
    grip_rings = [
        ((0.0, 0.0, -0.15), 0.017, 0.021, 0.0),
        ((0.0, 0.0, -0.08), 0.019, 0.023, 0.0),
        ((0.0, 0.0,  0.00), 0.018, 0.022, 0.0),
        ((0.0, 0.0,  0.08), 0.020, 0.024, 0.0),
        ((0.0, 0.0,  0.14), 0.021, 0.026, 0.0),
    ]
    add_loft(bm, grip_rings, mat_index=idx["leather"], segments=12, uv_scale=(1.0, 2.0))

    # Faceted bronze & steel wheel pommel
    pommel_rings = [
        ((0.0, 0.0, -0.225), 0.014, 0.014, 0.0),
        ((0.0, 0.0, -0.195), 0.036, 0.026, 0.0),
        ((0.0, 0.0, -0.165), 0.032, 0.024, 0.0),
        ((0.0, 0.0, -0.148), 0.018, 0.018, 0.0),
    ]
    add_loft(bm, pommel_rings, mat_index=idx["bronze"], segments=10, smooth=False)

    # Swept forged gothic crossguard
    guard_pts = [
        ((-0.155, 0.0, 0.175), 0.016, 0.016),
        ((-0.085, 0.0, 0.152), 0.014, 0.018),
        ((0.000,  0.0, 0.155), 0.024, 0.032),
        ((0.085,  0.0, 0.152), 0.014, 0.018),
        ((0.155,  0.0, 0.175), 0.016, 0.016),
    ]
    add_limb_tube(bm, guard_pts, mat_index=idx["bronze"], segments=10, uv_scale=(1.0, 2.0))

    # Diamond cross-section beveled greatsword blade with central fuller ridge (length 1.02m)
    blade_levels = [
        (0.165, 0.044, 0.013),
        (0.320, 0.041, 0.012),
        (0.580, 0.036, 0.010),
        (0.840, 0.029, 0.0085),
        (1.040, 0.020, 0.0065),
        (1.185, 0.002, 0.0020),
    ]
    blade_rings = []
    for z, w, t in blade_levels:
        # 6-point beveled diamond cross-section (sharp edges along +-X, fuller spine along +-Y)
        pts = [
            (w, 0.0, z),
            (w * 0.32, t, z),
            (-w * 0.32, t, z),
            (-w, 0.0, z),
            (-w * 0.32, -t, z),
            (w * 0.32, -t, z),
        ]
        blade_rings.append([bm.verts.new(p) for p in pts])

    for r in range(len(blade_rings) - 1):
        v0, v1 = r / 5.0 * 3.0, (r + 1) / 5.0 * 3.0
        for s in range(6):
            sn = (s + 1) % 6
            f = bm.faces.new((blade_rings[r][s], blade_rings[r][sn], blade_rings[r + 1][sn], blade_rings[r + 1][s]))
            f.material_index = idx["steel"]
            f.smooth = False
            for loop, uv in zip(f.loops, [(s / 6.0, v0), ((s + 1) / 6.0, v0), ((s + 1) / 6.0, v1), (s / 6.0, v1)]):
                loop[uv_layer].uv = uv

    # Transform blade cleanly into right hand_R grip (-0.50, -0.075, 0.875), pointing forward & slightly up (-Y/+Z)
    xform = (
        Matrix.Translation((-0.500, -0.075, 0.875))
        @ Matrix.Rotation(math.radians(78.0), 4, "X")
        @ Matrix.Rotation(math.radians(-14.0), 4, "Z")
    )
    bmesh.ops.transform(bm, matrix=xform, verts=bm.verts)

    return _new_mesh_obj("eq_weapon_mandoble", bm, mat_list)


def _build_shield(mat_list: list, idx: dict) -> bpy.types.Object:
    """Modular riveted Edran convoy-guard heater shield mounted on left forearm/hand."""
    bm = bmesh.new()
    uv_layer = ensure_uv_layer(bm)

    # Heater shield profile in local space (X=width, Y=depth curve, Z=height), then placed on lowerarm_L
    rows, cols = 10, 10
    front_g, back_g = [], []
    thick = 0.022
    for r in range(rows + 1):
        tr = r / rows  # 0=bottom point, 1=top flat edge
        z = -0.34 + tr * 0.64
        # Classic medieval heater width profile
        half_w = 0.22 * (math.sin(tr * math.pi * 0.62) ** 0.78) if tr < 0.72 else 0.22
        half_w = max(0.012, half_w)
        fr, br = [], []
        for c in range(cols + 1):
            tc = (c / cols) * 2.0 - 1.0
            x = tc * half_w
            curve = -0.055 * (1.0 - tc * tc)
            fr.append(bm.verts.new((x, curve, z)))
            br.append(bm.verts.new((x, curve + thick, z)))
        front_g.append(fr)
        back_g.append(br)

    for r in range(rows):
        for c in range(cols):
            is_rim = (r == 0 or r == rows - 1 or c == 0 or c == cols - 1)
            mat_i = idx["steel"] if is_rim else idx["cloth"]
            u0, u1 = c / cols, (c + 1) / cols
            v0, v1 = r / rows, (r + 1) / rows
            for verts, sm_mat in (
                ((front_g[r][c], front_g[r][c + 1], front_g[r + 1][c + 1], front_g[r + 1][c]), mat_i),
                ((back_g[r][c + 1], back_g[r][c], back_g[r + 1][c], back_g[r + 1][c + 1]), idx["leather"]),
            ):
                try:
                    f = bm.faces.new(verts)
                    f.material_index = sm_mat
                    f.smooth = True
                    for loop, uv in zip(f.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                        loop[uv_layer].uv = uv
                except ValueError:
                    pass

    # Flattened authentic medieval bronze umbo (shield boss) + heraldic vertical/horizontal bronze bars
    umbo_ret = bmesh.ops.create_uvsphere(
        bm, u_segments=14, v_segments=8, radius=0.064,
        matrix=Matrix.Translation((0.0, -0.058, 0.04)) @ Matrix.Diagonal((1.0, 0.36, 1.0, 1.0)),
    )
    for v in umbo_ret["verts"]:
        for f in v.link_faces:
            f.material_index = idx["bronze"]
            f.smooth = True
            for loop in f.loops:
                loop[uv_layer].uv = (0.5, 0.5)

    # Embossed heraldic bronze cross ribs on front face
    add_limb_tube(bm, [((0.0, -0.056, -0.26), 0.014, 0.007), ((0.0, -0.062, 0.04), 0.018, 0.008), ((0.0, -0.056, 0.27), 0.014, 0.007)], mat_index=idx["bronze"], segments=8)
    add_limb_tube(bm, [((-0.19, -0.022, 0.04), 0.014, 0.007), ((0.0, -0.062, 0.04), 0.018, 0.008), ((0.19, -0.022, 0.04), 0.014, 0.007)], mat_index=idx["bronze"], segments=8)

    for rx, rz in ((-0.18, 0.24), (0.0, 0.26), (0.18, 0.24), (-0.17, 0.0), (0.17, 0.0), (0.0, -0.25)):
        add_rivet_dome(bm, (rx, -0.028 if abs(rx) > 0.1 else -0.055, rz), 0.009, idx["bronze"])

    # Position snug against outer left forearm (+X side of lowerarm_L)
    xform = (
        Matrix.Translation((0.485, -0.035, 1.045))
        @ Matrix.Rotation(math.radians(74.0), 4, "Z")
        @ Matrix.Rotation(math.radians(16.0), 4, "Y")
    )
    bmesh.ops.transform(bm, matrix=xform, verts=bm.verts)

    return _new_mesh_obj("eq_shield", bm, mat_list)


def build_warrior_meshes(materials: dict) -> dict:
    """Build all modular Warrior meshes sharing the 7 PBR materials."""
    mat_keys = ["skin", "eye", "hair", "steel", "bronze", "leather", "cloth"]
    mat_list = [materials[k] for k in mat_keys]
    idx = {k: i for i, k in enumerate(mat_keys)}

    return {
        "body": _build_body_organic(mat_list, idx),
        "armor": _build_armor_plate(mat_list, idx),
        "cloak": _build_cloak_fabric(mat_list, idx),
        "helmet": _build_helmet(mat_list, idx),
        "weapon": _build_mandoble(mat_list, idx),
        "shield": _build_shield(mat_list, idx),
    }
