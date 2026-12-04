"""Procedural PBR texture generator (NumPy -> Blender images + PNG export).

Produces original tileable 512x512 BaseColor (sRGB), Tangent-Space Normal (Non-Color),
and ORM (R=AO, G=Roughness, B=Metallic, Non-Color) maps for Edran's dark medieval craft.
Zero external textures or licensed downloads required.
"""
from pathlib import Path
import numpy as np
import bpy


def _value_noise(size: int, freq: int, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    grid = rng.random((freq, freq), dtype=np.float32)
    # Periodic bilinear interpolation with smoothstep
    coords = np.linspace(0, freq, size, endpoint=False, dtype=np.float32)
    x0 = np.floor(coords).astype(np.int32)
    fx = coords - x0
    u = fx * fx * (3.0 - 2.0 * fx)
    x1 = (x0 + 1) % freq

    gx0, gy0 = np.meshgrid(x0, x0, indexing="xy")
    gx1, gy1 = np.meshgrid(x1, x1, indexing="xy")
    ux, uy = np.meshgrid(u, u, indexing="xy")

    c00 = grid[gy0, gx0]
    c10 = grid[gy0, gx1]
    c01 = grid[gy1, gx0]
    c11 = grid[gy1, gx1]
    return (c00 * (1 - ux) + c10 * ux) * (1 - uy) + (c01 * (1 - ux) + c11 * ux) * uy


def _fbm(size: int, base_freq: int, octaves: int, seed: int, persistence: float = 0.5) -> np.ndarray:
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total = 0.0
    for i in range(octaves):
        acc += amp * _value_noise(size, base_freq * (2 ** i), seed + i * 97)
        total += amp
        amp *= persistence
    return acc / total


def _height_to_normal(height: np.ndarray, strength: float = 2.0) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx = -dx
    ny = -dy
    nz = np.ones_like(height)
    inv_len = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    rgb = np.stack([(nx * inv_len) * 0.5 + 0.5, (ny * inv_len) * 0.5 + 0.5, (nz * inv_len) * 0.5 + 0.5], axis=-1)
    return np.clip(rgb, 0.0, 1.0).astype(np.float32)


def _to_blender_image(name: str, rgb: np.ndarray, colorspace: str, save_dir: Path) -> bpy.types.Image:
    h, w, _ = rgb.shape
    rgba = np.concatenate([rgb, np.ones((h, w, 1), dtype=np.float32)], axis=-1)
    if name in bpy.data.images:
        bpy.data.images.remove(bpy.data.images[name])
    img = bpy.data.images.new(name, width=w, height=h, alpha=False, float_buffer=False)
    img.colorspace_settings.name = colorspace
    img.pixels.foreach_set(np.ascontiguousarray(rgba[::-1]).ravel())
    save_dir.mkdir(parents=True, exist_ok=True)
    out_path = save_dir / f"{name}.png"
    img.filepath_raw = str(out_path)
    img.file_format = "PNG"
    img.save()
    img.pack()
    return img


def generate_material_maps(mat_id: str, size: int, save_dir: Path) -> dict:
    """Generate (basecolor, normal, orm) Blender images for a named Edran PBR surface."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size

    if mat_id == "steel":
        # Forged darkened medieval steel: subtle hammer dimples, fine directional brush, pitted patina (no zebra bands)
        hammer = _fbm(size, 10, 4, 101, 0.52)
        fine = _fbm(size, 40, 3, 107, 0.55)
        micro = _value_noise(size, 96, 119)
        brush = _fbm(size, 4, 3, 127, 0.5) * 0.4 + _value_noise(size, 128, 131) * 0.6
        # Fine scattered micro-scratches from subtle noise peaks
        pits = np.clip((0.36 - hammer) * 3.5, 0.0, 1.0)
        grime = np.clip((0.48 - hammer) * 2.1, 0.0, 1.0)
        height = hammer * 0.50 + fine * 0.30 + micro * 0.12 - pits * 0.28

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.26 + 0.11 * hammer + 0.04 * brush - 0.10 * grime
        base_col[..., 1] = 0.28 + 0.11 * hammer + 0.04 * brush - 0.10 * grime
        base_col[..., 2] = 0.31 + 0.12 * hammer + 0.04 * brush - 0.10 * grime

        rough = np.clip(0.30 + 0.26 * grime + 0.12 * fine + 0.10 * pits, 0.22, 0.76)
        metal = np.clip(0.92 - 0.22 * grime - 0.15 * pits, 0.58, 0.96)
        ao = np.clip(0.86 + 0.14 * hammer - 0.24 * pits, 0.52, 1.0)
        normal = _height_to_normal(height, strength=1.5)

    elif mat_id == "bronze":
        # Hammered antique bronze trim & convoy-guard filigree with dark verdigris/oil crevices
        n1 = _fbm(size, 8, 4, 201, 0.55)
        n2 = _fbm(size, 24, 3, 211, 0.5)
        rivet_grid = np.sin(xx * 16 * np.pi) * np.sin(yy * 16 * np.pi)
        crevice = np.clip((0.46 - n1) * 3.0, 0.0, 1.0)
        height = n1 * 0.6 + n2 * 0.25 + np.clip(rivet_grid, 0, 1) * 0.15

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.56 + 0.14 * n1 - 0.26 * crevice
        base_col[..., 1] = 0.41 + 0.11 * n1 - 0.18 * crevice
        base_col[..., 2] = 0.21 + 0.06 * n1 - 0.07 * crevice

        rough = np.clip(0.30 + 0.32 * crevice + 0.10 * n2, 0.22, 0.78)
        metal = np.clip(0.88 - 0.28 * crevice, 0.50, 0.94)
        ao = np.clip(0.82 + 0.18 * n1 - 0.22 * crevice, 0.50, 1.0)
        normal = _height_to_normal(height, strength=2.4)

    elif mat_id == "leather":
        # Worn boiled oxhide leather: organic pebble grain, creases, stitched edges
        grain = _fbm(size, 28, 4, 301, 0.58)
        crease = _fbm(size, 5, 3, 307, 0.55)
        wear = np.clip((crease - 0.56) * 2.4, 0.0, 1.0)
        height = grain * 0.55 + crease * 0.45

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.15 + 0.09 * wear + 0.04 * grain
        base_col[..., 1] = 0.095 + 0.06 * wear + 0.025 * grain
        base_col[..., 2] = 0.065 + 0.035 * wear + 0.015 * grain

        rough = np.clip(0.68 - 0.16 * wear + 0.12 * grain, 0.45, 0.88)
        metal = np.full((size, size), 0.03, dtype=np.float32)
        ao = np.clip(0.76 + 0.24 * height, 0.55, 1.0)
        normal = _height_to_normal(height, strength=3.2)

    elif mat_id == "cloth":
        # Heavy oxblood/crimson woven wool gambeson & convoy cloak with diamond quilting/weave
        warp = 0.5 + 0.5 * np.sin(xx * size * 0.5 * np.pi)
        weft = 0.5 + 0.5 * np.sin(yy * size * 0.5 * np.pi)
        weave = 0.5 * (warp + weft)
        quilt = np.abs(np.sin((xx + yy) * 10 * np.pi) * np.sin((xx - yy) * 10 * np.pi))
        seam = np.clip((0.08 - quilt) / 0.08, 0.0, 1.0)
        stain = _fbm(size, 6, 4, 401, 0.55)
        height = weave * 0.35 + (1.0 - seam) * 0.45 + stain * 0.20

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.30 + 0.10 * stain - 0.11 * seam
        base_col[..., 1] = 0.075 + 0.035 * stain - 0.04 * seam
        base_col[..., 2] = 0.070 + 0.030 * stain - 0.035 * seam

        rough = np.clip(0.84 + 0.10 * weave - 0.05 * stain, 0.74, 0.96)
        metal = np.full((size, size), 0.0, dtype=np.float32)
        ao = np.clip(0.84 - 0.30 * seam + 0.14 * stain, 0.48, 1.0)
        normal = _height_to_normal(height, strength=3.0)

    elif mat_id == "skin":
        # Weathered human warrior skin: subtle pores, warm undertone variation, realistic matte dermis
        pores = _fbm(size, 42, 3, 501, 0.55)
        mottle = _fbm(size, 7, 4, 509, 0.52)
        warmth = _fbm(size, 14, 3, 521, 0.5)
        height = pores * 0.55 + mottle * 0.45

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.52 + 0.06 * mottle + 0.03 * warmth - 0.03 * pores
        base_col[..., 1] = 0.34 + 0.04 * mottle - 0.02 * warmth - 0.02 * pores
        base_col[..., 2] = 0.25 + 0.03 * mottle - 0.02 * warmth - 0.02 * pores

        rough = np.clip(0.58 + 0.14 * pores + 0.06 * mottle, 0.46, 0.78)
        metal = np.full((size, size), 0.0, dtype=np.float32)
        ao = np.clip(0.88 + 0.12 * height, 0.72, 1.0)
        normal = _height_to_normal(height, strength=0.9)

    elif mat_id == "eye":
        # Realistic human eyeball texture (UV spherical: center at u=0.5, v=0.5 is front iris+pupil)
        du = (xx - 0.5) * 2.0
        dv = (yy - 0.5) * 2.0
        rad = np.sqrt(du * du + dv * dv)
        ang = np.arctan2(dv, du)
        fibers = 0.5 + 0.5 * np.sin(ang * 24.0 + _fbm(size, 12, 3, 577) * 5.0)
        sclera_vein = _fbm(size, 14, 3, 587)

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        # Off-white sclera with warm shadow toward edges
        base_col[..., 0] = 0.78 - 0.18 * np.clip(rad, 0, 1) - 0.04 * sclera_vein
        base_col[..., 1] = 0.74 - 0.20 * np.clip(rad, 0, 1) - 0.06 * sclera_vein
        base_col[..., 2] = 0.70 - 0.20 * np.clip(rad, 0, 1) - 0.06 * sclera_vein

        # Steel-hazel iris ring (rad < 0.34) + dark limbal ring + deep black pupil (rad < 0.15)
        iris_mask = rad < 0.35
        limbal = (rad >= 0.28) & (rad < 0.35)
        pupil_mask = rad < 0.14

        base_col[iris_mask, 0] = 0.24 + 0.14 * fibers[iris_mask]
        base_col[iris_mask, 1] = 0.20 + 0.10 * fibers[iris_mask]
        base_col[iris_mask, 2] = 0.13 + 0.07 * fibers[iris_mask]
        base_col[limbal] *= 0.45
        base_col[pupil_mask] = 0.02

        rough = np.full((size, size), 0.14, dtype=np.float32)
        metal = np.full((size, size), 0.0, dtype=np.float32)
        ao = np.clip(1.0 - 0.25 * np.clip(rad, 0, 1), 0.75, 1.0)
        normal = _height_to_normal(np.zeros((size, size), dtype=np.float32), strength=0.0)

    elif mat_id == "hair":
        # Dark chestnut-charcoal warrior hair & beard with directional strands
        strands = _fbm(size, 8, 4, 601, 0.6)
        fine_y = 0.5 + 0.5 * np.sin((xx * 72.0 + strands * 4.0) * np.pi)
        salt = np.clip((_fbm(size, 18, 3, 613) - 0.72) * 3.2, 0.0, 1.0) * 0.25
        height = fine_y * 0.65 + strands * 0.35

        base_col = np.zeros((size, size, 3), dtype=np.float32)
        base_col[..., 0] = 0.095 + 0.04 * fine_y + salt * 0.32
        base_col[..., 1] = 0.075 + 0.03 * fine_y + salt * 0.30
        base_col[..., 2] = 0.065 + 0.025 * fine_y + salt * 0.28

        rough = np.clip(0.62 + 0.18 * (1.0 - fine_y), 0.45, 0.85)
        metal = np.full((size, size), 0.0, dtype=np.float32)
        ao = np.clip(0.70 + 0.30 * fine_y, 0.50, 1.0)
        normal = _height_to_normal(height, strength=2.6)

    else:  # "dark_iron" / eyes / fallback
        n1 = _fbm(size, 10, 4, 701, 0.55)
        height = n1
        base_col = np.stack([0.14 + 0.07 * n1, 0.15 + 0.07 * n1, 0.17 + 0.08 * n1], axis=-1)
        rough = np.clip(0.46 + 0.20 * n1, 0.30, 0.75)
        metal = np.full((size, size), 0.82, dtype=np.float32)
        ao = np.clip(0.80 + 0.20 * n1, 0.60, 1.0)
        normal = _height_to_normal(height, strength=2.0)

    base_col = np.clip(base_col, 0.0, 1.0).astype(np.float32)
    orm = np.stack([ao, rough, metal], axis=-1).astype(np.float32)

    return {
        "basecolor": _to_blender_image(f"tex_warrior_{mat_id}_basecolor", base_col, "sRGB", save_dir),
        "normal": _to_blender_image(f"tex_warrior_{mat_id}_normal", normal, "Non-Color", save_dir),
        "orm": _to_blender_image(f"tex_warrior_{mat_id}_orm", orm, "Non-Color", save_dir),
    }
