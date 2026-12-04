"""Organic anatomical and hard-surface geometry builders for Blender 5.3 (bmesh).

Generates smooth-shaded, UV-mapped, quad-dominant meshes for semi-realistic dark fantasy
characters — never relying on disconnected primitive blocks for organic anatomy.
"""
import math
import bmesh
from mathutils import Vector, Matrix


def ensure_uv_layer(bm: bmesh.types.BMesh):
    return bm.loops.layers.uv.verify()


def add_loft(
    bm: bmesh.types.BMesh,
    rings: list,
    mat_index: int = 0,
    segments: int = 20,
    cap_start: bool = True,
    cap_end: bool = True,
    uv_scale: tuple = (1.0, 1.0),
    shape_fn=None,
    smooth: bool = True,
):
    """Build a continuous lofted organic mesh along a list of ring specs.

    Each ring spec is (center_xyz, rx, ry, rot_x_rad) where rx is X half-width and ry is Y half-depth
    (in the ring's local frame, tilted around X by rot_x_rad if non-zero).
    Optional shape_fn(ring_idx, u_angle, x, y) -> (x, y) allows anatomical sculpting (pectorals, spine groove, etc.).
    """
    uv_layer = ensure_uv_layer(bm)
    vert_rings = []
    n_rings = len(rings)

    for r_idx, spec in enumerate(rings):
        cx, cy, cz = spec[0]
        rx, ry = spec[1], spec[2]
        tilt = spec[3] if len(spec) > 3 else 0.0
        ct, st = math.cos(tilt), math.sin(tilt)
        ring_verts = []
        for s in range(segments):
            ang = (s / segments) * 2.0 * math.pi
            lx = math.cos(ang) * rx
            ly = math.sin(ang) * ry
            if shape_fn is not None:
                lx, ly = shape_fn(r_idx, ang, lx, ly)
            # Tilt around local X axis
            wy = cy + ly * ct
            wz = cz + ly * st
            wx = cx + lx
            ring_verts.append(bm.verts.new((wx, wy, wz)))
        vert_rings.append(ring_verts)

    faces = []
    for r in range(n_rings - 1):
        v0 = r / max(1, n_rings - 1) * uv_scale[1]
        v1 = (r + 1) / max(1, n_rings - 1) * uv_scale[1]
        for s in range(segments):
            s_next = (s + 1) % segments
            u0 = (s / segments) * uv_scale[0]
            u1 = ((s + 1) / segments) * uv_scale[0]
            try:
                f = bm.faces.new((
                    vert_rings[r][s],
                    vert_rings[r][s_next],
                    vert_rings[r + 1][s_next],
                    vert_rings[r + 1][s],
                ))
                f.material_index = mat_index
                f.smooth = smooth
                uvs = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
                for loop, uv in zip(f.loops, uvs):
                    loop[uv_layer].uv = uv
                faces.append(f)
            except ValueError:
                pass

    if cap_start and n_rings > 0:
        cx, cy, cz = rings[0][0]
        c_vert = bm.verts.new((cx, cy, cz))
        for s in range(segments):
            s_next = (s + 1) % segments
            try:
                f = bm.faces.new((vert_rings[0][s_next], vert_rings[0][s], c_vert))
                f.material_index = mat_index
                f.smooth = smooth
                for loop in f.loops:
                    loop[uv_layer].uv = (0.5, 0.0)
                faces.append(f)
            except ValueError:
                pass

    if cap_end and n_rings > 0:
        cx, cy, cz = rings[-1][0]
        c_vert = bm.verts.new((cx, cy, cz))
        for s in range(segments):
            s_next = (s + 1) % segments
            try:
                f = bm.faces.new((vert_rings[-1][s], vert_rings[-1][s_next], c_vert))
                f.material_index = mat_index
                f.smooth = smooth
                for loop in f.loops:
                    loop[uv_layer].uv = (0.5, 1.0)
                faces.append(f)
            except ValueError:
                pass

    return faces


def add_limb_tube(
    bm: bmesh.types.BMesh,
    points: list,
    mat_index: int = 0,
    segments: int = 16,
    cap_start: bool = True,
    cap_end: bool = True,
    uv_scale: tuple = (1.0, 2.0),
    smooth: bool = True,
):
    """Build a smooth anatomical limb along a 3D spine curve.

    Each point is ((x, y, z), radius_a, radius_b). Automatically aligns cross-sections
    perpendicular to the limb tangent using parallel transport.
    """
    uv_layer = ensure_uv_layer(bm)
    pts = [Vector(p[0]) for p in points]
    n = len(pts)
    vert_rings = []

    prev_t = None
    ref_n = Vector((0.0, -1.0, 0.0))

    for i in range(n):
        if i == 0:
            t = (pts[1] - pts[0]).normalized()
        elif i == n - 1:
            t = (pts[-1] - pts[-2]).normalized()
        else:
            t = (pts[i + 1] - pts[i - 1]).normalized()

        if prev_t is None:
            if abs(t.dot(ref_n)) > 0.92:
                ref_n = Vector((1.0, 0.0, 0.0))
            n_vec = (ref_n - t * ref_n.dot(t)).normalized()
        else:
            axis = prev_t.cross(t)
            if axis.length > 1e-6:
                ang = prev_t.angle(t)
                rot = Matrix.Rotation(ang, 3, axis.normalized())
                n_vec = (rot @ n_vec).normalized()
            n_vec = (n_vec - t * n_vec.dot(t)).normalized()
        b_vec = t.cross(n_vec).normalized()
        prev_t = t

        ra, rb = points[i][1], points[i][2]
        ring = []
        for s in range(segments):
            ang = (s / segments) * 2.0 * math.pi
            pos = pts[i] + n_vec * (math.cos(ang) * ra) + b_vec * (math.sin(ang) * rb)
            ring.append(bm.verts.new(pos))
        vert_rings.append(ring)

    faces = []
    for r in range(n - 1):
        v0 = r / max(1, n - 1) * uv_scale[1]
        v1 = (r + 1) / max(1, n - 1) * uv_scale[1]
        for s in range(segments):
            s_next = (s + 1) % segments
            u0 = (s / segments) * uv_scale[0]
            u1 = ((s + 1) / segments) * uv_scale[0]
            try:
                f = bm.faces.new((
                    vert_rings[r][s],
                    vert_rings[r][s_next],
                    vert_rings[r + 1][s_next],
                    vert_rings[r + 1][s],
                ))
                f.material_index = mat_index
                f.smooth = smooth
                for loop, uv in zip(f.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                    loop[uv_layer].uv = uv
                faces.append(f)
            except ValueError:
                pass

    if cap_start:
        c = bm.verts.new(pts[0])
        for s in range(segments):
            s_next = (s + 1) % segments
            try:
                f = bm.faces.new((vert_rings[0][s_next], vert_rings[0][s], c))
                f.material_index = mat_index
                f.smooth = smooth
                for loop in f.loops:
                    loop[uv_layer].uv = (0.5, 0.0)
                faces.append(f)
            except ValueError:
                pass

    if cap_end:
        c = bm.verts.new(pts[-1])
        for s in range(segments):
            s_next = (s + 1) % segments
            try:
                f = bm.faces.new((vert_rings[-1][s], vert_rings[-1][s_next], c))
                f.material_index = mat_index
                f.smooth = smooth
                for loop in f.loops:
                    loop[uv_layer].uv = (0.5, 1.0)
                faces.append(f)
            except ValueError:
                pass

    return faces


def add_sculpted_head(
    bm: bmesh.types.BMesh,
    center: tuple,
    skin_mat: int,
    hair_mat: int,
    eye_mat: int,
):
    """Sculpt an anatomically proportioned dark-fantasy warrior head facing -Y.

    Features cranium, brow ridge, deep orbital sockets, cheekbones, sculpted nose & nostrils,
    upper & lower lips, jaw/chin, ears, eyeballs, eyebrows, swept-back hair, and trimmed beard.
    """
    uv_layer = ensure_uv_layer(bm)
    cx, cy, cz = center
    u_seg, v_seg = 32, 24

    # Build spherical grid and displace anatomically
    rings = []
    for vi in range(1, v_seg):
        phi = (vi / v_seg) * math.pi  # 0=top(+Z), pi=bottom(-Z)
        sp, cp = math.sin(phi), math.cos(phi)
        ring = []
        for ui in range(u_seg):
            theta = (ui / u_seg) * 2.0 * math.pi  # 0=+X, -pi/2=-Y (front)
            ct, st = math.cos(theta), math.sin(theta)

            # Base cranial ellipsoid (natural human proportions: ~15.5cm wide, 20cm deep, 23cm tall)
            rx, ry, rz = 0.082, 0.102, 0.118
            x = rx * sp * ct
            y = ry * sp * st
            z = rz * cp

            # Front mask: -Y is front (st < 0)
            front = max(0.0, -st)
            ax = abs(x)

            # Narrow lower face into masculine jaw & chin
            if z < -0.01:
                t_jaw = min(1.0, (-z - 0.01) / 0.105)
                x *= 1.0 - 0.30 * (t_jaw ** 1.4)
                # Slightly square jawline at sides
                jaw_corner = math.exp(-((ax - 0.048) / 0.022) ** 2) * math.exp(-((z + 0.068) / 0.028) ** 2)
                x += math.copysign(0.007 * jaw_corner, x)
                # Chin projection forward (-Y)
                chin = math.exp(-(ax / 0.024) ** 2) * math.exp(-((z + 0.095) / 0.022) ** 2) * front
                y -= 0.016 * chin
                z -= 0.006 * chin

            # Flatten temples slightly & add cranium back fullness
            if st > 0.2 and z > -0.02:
                y += 0.008 * st * max(0.0, 1.0 - abs(z - 0.02) / 0.09)

            # Prominent masculine brow ridge + stern inner frown
            brow = math.exp(-((z - 0.024) / 0.011) ** 2) * math.exp(-(ax / 0.056) ** 2) * (front ** 1.4)
            glabella = math.exp(-(ax / 0.012) ** 2) * math.exp(-((z - 0.018) / 0.010) ** 2) * (front ** 2)
            y -= 0.015 * brow + 0.006 * glabella

            # Deep recessed orbital eye sockets (left and right)
            socket = math.exp(-((ax - 0.031) / 0.016) ** 2) * math.exp(-((z - 0.004) / 0.014) ** 2) * (front ** 2)
            y += 0.022 * socket

            # Prominent cheekbones (zygomatic arch) + nasolabial fold
            cheek = math.exp(-((ax - 0.048) / 0.020) ** 2) * math.exp(-((z + 0.018) / 0.018) ** 2) * (front ** 1.2)
            y -= 0.013 * cheek
            x += math.copysign(0.007 * cheek, x)

            # Sharp sculpted aquiline nose bridge, tip, and nostril wings
            nose_bridge = math.exp(-(ax / 0.009) ** 2) * math.exp(-((z + 0.008) / 0.024) ** 2) * (front ** 2)
            nose_tip = math.exp(-(ax / 0.010) ** 2) * math.exp(-((z + 0.029) / 0.010) ** 2) * (front ** 2)
            nostril_wing = math.exp(-((ax - 0.013) / 0.006) ** 2) * math.exp(-((z + 0.033) / 0.006) ** 2) * (front ** 2)
            y -= 0.024 * nose_bridge + 0.020 * nose_tip + 0.011 * nostril_wing

            # Sculpted upper lip, deep mouth crease, full lower lip & chin cleft
            upper_lip = math.exp(-(ax / 0.022) ** 2) * math.exp(-((z + 0.054) / 0.0055) ** 2) * (front ** 2)
            mouth_cut = math.exp(-(ax / 0.025) ** 2) * math.exp(-((z + 0.060) / 0.0038) ** 2) * (front ** 2)
            lower_lip = math.exp(-(ax / 0.019) ** 2) * math.exp(-((z + 0.067) / 0.0055) ** 2) * (front ** 2)
            y -= 0.011 * upper_lip + 0.010 * lower_lip
            y += 0.009 * mouth_cut

            ring.append(bm.verts.new((cx + x, cy + y, cz + z)))
        rings.append(ring)

    top_v = bm.verts.new((cx, cy, cz + 0.118))
    bot_v = bm.verts.new((cx, cy, cz - 0.112))

    # Connect faces with spherical UVs
    for vi in range(len(rings) - 1):
        v0 = (vi + 1) / v_seg
        v1 = (vi + 2) / v_seg
        for ui in range(u_seg):
            un = (ui + 1) % u_seg
            u0, u1 = ui / u_seg, (ui + 1) / u_seg
            f = bm.faces.new((rings[vi][ui], rings[vi + 1][ui], rings[vi + 1][un], rings[vi][un]))
            f.material_index = skin_mat
            f.smooth = True
            for loop, uv in zip(f.loops, [(u0, v0), (u0, v1), (u1, v1), (u1, v0)]):
                loop[uv_layer].uv = uv

    for ui in range(u_seg):
        un = (ui + 1) % u_seg
        ft = bm.faces.new((top_v, rings[0][ui], rings[0][un]))
        ft.material_index = skin_mat
        ft.smooth = True
        for loop in ft.loops:
            loop[uv_layer].uv = (ui / u_seg, 0.0)
        fb = bm.faces.new((bot_v, rings[-1][un], rings[-1][ui]))
        fb.material_index = skin_mat
        fb.smooth = True
        for loop in fb.loops:
            loop[uv_layer].uv = (ui / u_seg, 1.0)

    # Sculpted ears (left & right pinna shells)
    for side in (-1.0, 1.0):
        ear_rings = [
            ((cx + side * 0.078, cy + 0.006, cz - 0.028), 0.007, 0.011, 0.0),
            ((cx + side * 0.088, cy + 0.010, cz - 0.012), 0.009, 0.017, 0.0),
            ((cx + side * 0.090, cy + 0.012, cz + 0.008), 0.009, 0.018, 0.0),
            ((cx + side * 0.083, cy + 0.008, cz + 0.022), 0.006, 0.012, 0.0),
        ]
        add_loft(bm, ear_rings, mat_index=skin_mat, segments=10, smooth=True)

    # Recessed realistic eyeballs (planar-projected front UVs -> iris/pupil at 0.5,0.5) + sculpted eyelids + stern eyebrows
    for side in (-1.0, 1.0):
        ex, ey, ez = cx + side * 0.031, cy - 0.080, cz + 0.004
        rad_e = 0.0115
        ret = bmesh.ops.create_uvsphere(
            bm, u_segments=14, v_segments=10, radius=rad_e,
            matrix=Matrix.Translation((ex, ey, ez)),
        )
        for v in ret["verts"]:
            for f in v.link_faces:
                f.material_index = eye_mat
                f.smooth = True
                for loop in f.loops:
                    co = loop.vert.co
                    u = 0.5 + (co.x - ex) / (rad_e * 2.05)
                    vv = 0.5 + (co.z - ez) / (rad_e * 2.05)
                    loop[uv_layer].uv = (max(0.0, min(1.0, u)), max(0.0, min(1.0, vv)))

        # Sculpted upper & lower eyelids framing the eye into an almond shape (eliminates button-eye look!)
        upper_lid = [
            ((ex - side * 0.014, ey - 0.007, ez + 0.002), 0.0032, 0.0035),
            ((ex,                ey - 0.012, ez + 0.0075), 0.0042, 0.0042),
            ((ex + side * 0.014, ey - 0.006, ez + 0.001), 0.0030, 0.0032),
        ]
        lower_lid = [
            ((ex - side * 0.013, ey - 0.007, ez - 0.003), 0.0026, 0.0028),
            ((ex,                ey - 0.011, ez - 0.0070), 0.0030, 0.0030),
            ((ex + side * 0.013, ey - 0.006, ez - 0.002), 0.0024, 0.0026),
        ]
        add_limb_tube(bm, upper_lid, mat_index=skin_mat, segments=8, smooth=True)
        add_limb_tube(bm, lower_lid, mat_index=skin_mat, segments=8, smooth=True)

        # Stern angled veteran eyebrow ridge
        brow_pts = [
            ((cx + side * 0.012, cy - 0.098, cz + 0.015), 0.0038, 0.0042),
            ((cx + side * 0.029, cy - 0.096, cz + 0.020), 0.0046, 0.0052),
            ((cx + side * 0.048, cy - 0.084, cz + 0.018), 0.0030, 0.0036),
        ]
        add_limb_tube(bm, brow_pts, mat_index=hair_mat, segments=8, smooth=True)

    # Sculpted mustache above upper lip
    stache_pts = [
        ((cx - 0.036, cy - 0.072, cz - 0.064), 0.006, 0.006),
        ((cx - 0.018, cy - 0.094, cz - 0.048), 0.009, 0.008),
        ((cx,         cy - 0.099, cz - 0.045), 0.009, 0.007),
        ((cx + 0.018, cy - 0.094, cz - 0.048), 0.009, 0.008),
        ((cx + 0.036, cy - 0.072, cz - 0.064), 0.006, 0.006),
    ]
    add_limb_tube(bm, stache_pts, mat_index=hair_mat, segments=8, smooth=True)

    # Swept-back dark warrior hair cap (organic layered volume)
    hair_rings = [
        ((cx, cy + 0.020, cz - 0.045), 0.070, 0.072, 0.0),
        ((cx, cy + 0.016, cz - 0.005), 0.087, 0.092, 0.0),
        ((cx, cy + 0.006, cz + 0.042), 0.091, 0.104, 0.0),
        ((cx, cy + 0.002, cz + 0.082), 0.082, 0.096, 0.0),
        ((cx, cy + 0.004, cz + 0.114), 0.056, 0.068, 0.0),
        ((cx, cy + 0.004, cz + 0.128), 0.022, 0.026, 0.0),
    ]

    def hair_shape(r_idx, ang, lx, ly):
        # Open the front face (-Y) below hairline
        st = math.sin(ang)
        if st < -0.15 and r_idx < 3:
            ly *= 0.15
        # Subtle swept hair ridges
        ridge = 1.0 + 0.035 * math.cos(ang * 9.0 + r_idx * 0.5)
        return lx * ridge, ly * ridge

    add_loft(bm, hair_rings, mat_index=hair_mat, segments=22, shape_fn=hair_shape, smooth=True)

    # Trimmed Edran convoy-guard beard & mustache (sculpted jaw wrap)
    beard_rings = [
        ((cx, cy - 0.038, cz - 0.126), 0.028, 0.032, 0.0),
        ((cx, cy - 0.030, cz - 0.098), 0.058, 0.068, 0.0),
        ((cx, cy - 0.022, cz - 0.068), 0.068, 0.074, 0.0),
        ((cx, cy - 0.016, cz - 0.044), 0.072, 0.068, 0.0),
    ]

    def beard_shape(r_idx, ang, lx, ly):
        st = math.sin(ang)
        if st > 0.05:
            ly *= 0.18
        if r_idx == 3 and st < -0.45 and abs(lx) < 0.030:
            # Leave mouth opening cleanly visible
            ly *= 0.62
        furrow = 1.0 + 0.04 * math.cos(ang * 12.0)
        return lx * furrow, ly * furrow

    add_loft(bm, beard_rings, mat_index=hair_mat, segments=20, shape_fn=beard_shape, smooth=True)


def add_curved_plate(
    bm: bmesh.types.BMesh,
    center: tuple,
    radius_x: float,
    radius_y: float,
    height: float,
    thickness: float,
    ang_start: float,
    ang_end: float,
    mat_index: int,
    u_segs: int = 14,
    v_segs: int = 6,
    taper_top: float = 1.0,
    taper_bot: float = 1.0,
    keel: float = 0.0,
    smooth: bool = True,
):
    """Build a solid curved armor plate shell with bevel/thickness and clean UVs."""
    uv_layer = ensure_uv_layer(bm)
    cx, cy, cz = center
    outer_grid = []
    inner_grid = []

    for vi in range(v_segs + 1):
        tv = vi / v_segs
        z = cz + (tv - 0.5) * height
        scale = taper_bot * (1.0 - tv) + taper_top * tv
        # Subtle vertical belly bulge
        bulge = 1.0 + 0.06 * math.sin(tv * math.pi)
        o_row, i_row = [], []
        for ui in range(u_segs + 1):
            tu = ui / u_segs
            ang = ang_start + (ang_end - ang_start) * tu
            # Optional gothic central keel ridge at center of arc (tu == 0.5)
            k_boost = keel * (1.0 - min(1.0, abs(tu - 0.5) * 4.0)) * math.sin(tv * math.pi)
            rx = (radius_x * scale * bulge + k_boost)
            ry = (radius_y * scale * bulge + k_boost)
            ox = cx + math.cos(ang) * rx
            oy = cy + math.sin(ang) * ry
            ix = cx + math.cos(ang) * max(0.005, rx - thickness)
            iy = cy + math.sin(ang) * max(0.005, ry - thickness)
            o_row.append(bm.verts.new((ox, oy, z)))
            i_row.append(bm.verts.new((ix, iy, z)))
        outer_grid.append(o_row)
        inner_grid.append(i_row)

    def mk_quad(a, b, c, d, uvs, sm):
        try:
            f = bm.faces.new((a, b, c, d))
            f.material_index = mat_index
            f.smooth = sm
            for loop, uv in zip(f.loops, uvs):
                loop[uv_layer].uv = uv
        except ValueError:
            pass

    for vi in range(v_segs):
        v0, v1 = vi / v_segs, (vi + 1) / v_segs
        for ui in range(u_segs):
            u0, u1 = ui / u_segs, (ui + 1) / u_segs
            # Outer face
            mk_quad(
                outer_grid[vi][ui], outer_grid[vi][ui + 1],
                outer_grid[vi + 1][ui + 1], outer_grid[vi + 1][ui],
                [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], smooth,
            )
            # Inner face (reversed winding)
            mk_quad(
                inner_grid[vi][ui + 1], inner_grid[vi][ui],
                inner_grid[vi + 1][ui], inner_grid[vi + 1][ui + 1],
                [(u1, v0), (u0, v0), (u0, v1), (u1, v1)], smooth,
            )

    # Top & bottom rims
    for ui in range(u_segs):
        u0, u1 = ui / u_segs, (ui + 1) / u_segs
        mk_quad(
            outer_grid[-1][ui], outer_grid[-1][ui + 1],
            inner_grid[-1][ui + 1], inner_grid[-1][ui],
            [(u0, 0.95), (u1, 0.95), (u1, 1.0), (u0, 1.0)], False,
        )
        mk_quad(
            inner_grid[0][ui], inner_grid[0][ui + 1],
            outer_grid[0][ui + 1], outer_grid[0][ui],
            [(u0, 0.0), (u1, 0.0), (u1, 0.05), (u0, 0.05)], False,
        )

    # Side rims
    for vi in range(v_segs):
        v0, v1 = vi / v_segs, (vi + 1) / v_segs
        mk_quad(
            inner_grid[vi][0], outer_grid[vi][0],
            outer_grid[vi + 1][0], inner_grid[vi + 1][0],
            [(0.0, v0), (0.05, v0), (0.05, v1), (0.0, v1)], False,
        )
        mk_quad(
            outer_grid[vi][-1], inner_grid[vi][-1],
            inner_grid[vi + 1][-1], outer_grid[vi + 1][-1],
            [(0.95, v0), (1.0, v0), (1.0, v1), (0.95, v1)], False,
        )


def add_rivet_dome(bm: bmesh.types.BMesh, pos: tuple, radius: float, mat_index: int):
    uv_layer = ensure_uv_layer(bm)
    ret = bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=5, radius=radius, matrix=Matrix.Translation(pos))
    for v in ret["verts"]:
        for f in v.link_faces:
            f.material_index = mat_index
            f.smooth = True
            for loop in f.loops:
                loop[uv_layer].uv = (0.5, 0.5)


def add_box_beveled(bm: bmesh.types.BMesh, center: tuple, size: tuple, mat_index: int, rot_euler=(0.0, 0.0, 0.0)):
    uv_layer = ensure_uv_layer(bm)
    sx, sy, sz = size
    mat = Matrix.Translation(center) @ Matrix.Euler(rot_euler, "XYZ").to_matrix().to_4x4() @ Matrix.Diagonal((sx, sy, sz, 1.0))
    ret = bmesh.ops.create_cube(bm, size=1.0, matrix=mat)
    verts = ret["verts"]
    edges = list({e for v in verts for e in v.link_edges})
    bmesh.ops.bevel(bm, geom=edges, offset=min(sx, sy, sz) * 0.14, segments=2, affect="EDGES", clamp_overlap=True)
    for f in bm.faces:
        if all(v in verts or any(nv in verts for nv in f.verts) for v in f.verts[:1]):
            pass
    # Assign material & box-projected UVs only to newly created faces around center
    cvec = Vector(center)
    bound = max(sx, sy, sz) * 1.15
    for f in bm.faces:
        if (f.calc_center_median() - cvec).length <= bound and f.material_index == 0 and mat_index != 0:
            f.material_index = mat_index
    for f in bm.faces:
        if (f.calc_center_median() - cvec).length <= bound:
            n = f.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for loop in f.loops:
                co = loop.vert.co
                if az >= ax and az >= ay:
                    loop[uv_layer].uv = (co.x * 2.0, co.y * 2.0)
                elif ax >= ay:
                    loop[uv_layer].uv = (co.y * 2.0, co.z * 2.0)
                else:
                    loop[uv_layer].uv = (co.x * 2.0, co.z * 2.0)
