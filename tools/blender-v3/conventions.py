"""Conventions, scales, budgets, and naming contracts for ARPG-008C2B (Edran 3D v3)."""
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
ASSETS_V3_DIR = REPO_ROOT / "assets" / "models-v3"
SOURCE_DIR = ASSETS_V3_DIR / "source"
TEXTURE_DIR = ASSETS_V3_DIR / "textures"
RENDER_DIR = ASSETS_V3_DIR / "renders"

# Metric scale: 1 Blender unit = 1 meter, ground at Z = 0, facing -Y in Blender (+Z in glTF Y-up).
# Engine comparison factor: 16 engine units = 1 meter (consistent with 008C1/008C2 glTF scale 0.0625).
HUMAN_HEIGHT_M = 1.84
ENGINE_UNITS_PER_METER = 16.0
FPS = 30

# Performance budgets for LOD0 hero reference character (ARPG-008C2B.1)
HERO_BUDGET = {
    "max_triangles": 24000,
    "min_triangles": 5000,
    "max_draw_calls": 14,
    "max_materials": 8,
    "max_deform_bones": 48,
    "max_influences_per_vertex": 4,
    "texture_size": 512,
    "max_glb_bytes": 8 * 1024 * 1024,
}

# Standard humanoid deform bone hierarchy (exported in glTF skins)
DEFORM_BONES = [
    "pelvis",
    "spine_01",
    "spine_02",
    "chest",
    "neck",
    "head",
    "jaw",
    "clavicle_L",
    "upperarm_L",
    "lowerarm_L",
    "hand_L",
    "thumb_01_L",
    "thumb_02_L",
    "index_01_L",
    "index_02_L",
    "middle_01_L",
    "middle_02_L",
    "clavicle_R",
    "upperarm_R",
    "lowerarm_R",
    "hand_R",
    "thumb_01_R",
    "thumb_02_R",
    "index_01_R",
    "index_02_R",
    "middle_01_R",
    "middle_02_R",
    "thigh_L",
    "shin_L",
    "foot_L",
    "toe_L",
    "thigh_R",
    "shin_R",
    "foot_R",
    "toe_R",
    "cloak_01",
    "cloak_02",
]

# Equipment & VFX sockets (parented to deform bones, preserved in glTF)
SOCKETS = {
    "socket_head": ("head", (0.0, 0.0, 0.09)),
    "socket_chest": ("chest", (0.0, -0.14, 0.06)),
    "socket_shoulder_L": ("clavicle_L", (0.14, 0.0, 0.04)),
    "socket_shoulder_R": ("clavicle_R", (-0.14, 0.0, 0.04)),
    "socket_hand_R": ("hand_R", (0.0, -0.02, -0.055)),
    "socket_hand_L": ("hand_L", (0.0, -0.02, -0.055)),
    "socket_back": ("chest", (0.0, 0.14, 0.05)),
    "socket_waist": ("pelvis", (0.0, -0.13, 0.02)),
}

REQUIRED_CLIPS = ["idle", "walk", "run", "attack", "hit", "defeat"]
