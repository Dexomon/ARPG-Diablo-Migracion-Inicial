"""Blender Principled BSDF PBR material builder with full glTF 2.0 ORM/Normal export."""
from pathlib import Path
import bpy
from textures import generate_material_maps


def _ensure_gltf_ao_group() -> bpy.types.NodeTree:
    """Create the glTF 2.0 exporter's standard 'glTF Material Output' group for Occlusion."""
    name = "glTF Material Output"
    if name in bpy.data.node_groups:
        return bpy.data.node_groups[name]
    ng = bpy.data.node_groups.new(name, "ShaderNodeTree")
    ng.interface.new_socket(name="Occlusion", in_out="INPUT", socket_type="NodeSocketFloat")
    return ng


def build_pbr_material(mat_id: str, tex_size: int, tex_dir: Path, normal_strength: float = 0.85) -> bpy.types.Material:
    name = f"mat_warrior_{mat_id}"
    if name in bpy.data.materials:
        bpy.data.materials.remove(bpy.data.materials[name])

    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    out.location = (520, 0)

    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.location = (220, 0)
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])

    maps = generate_material_maps(mat_id, tex_size, tex_dir)

    uv = nt.nodes.new("ShaderNodeTexCoord")
    uv.location = (-720, 0)

    # Base Color
    tex_bc = nt.nodes.new("ShaderNodeTexImage")
    tex_bc.image = maps["basecolor"]
    tex_bc.location = (-400, 260)
    nt.links.new(uv.outputs["UV"], tex_bc.inputs["Vector"])
    nt.links.new(tex_bc.outputs["Color"], bsdf.inputs["Base Color"])

    # ORM (R=AO, G=Roughness, B=Metallic)
    tex_orm = nt.nodes.new("ShaderNodeTexImage")
    tex_orm.image = maps["orm"]
    tex_orm.location = (-400, -20)
    nt.links.new(uv.outputs["UV"], tex_orm.inputs["Vector"])

    sep = nt.nodes.new("ShaderNodeSeparateColor")
    sep.location = (-100, -20)
    nt.links.new(tex_orm.outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Green"], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs["Blue"], bsdf.inputs["Metallic"])

    # glTF Material Output -> Occlusion (R channel)
    gltf_ao = nt.nodes.new("ShaderNodeGroup")
    gltf_ao.node_tree = _ensure_gltf_ao_group()
    gltf_ao.location = (220, -280)
    nt.links.new(sep.outputs["Red"], gltf_ao.inputs["Occlusion"])

    # Tangent-space Normal Map
    tex_nm = nt.nodes.new("ShaderNodeTexImage")
    tex_nm.image = maps["normal"]
    tex_nm.location = (-400, -300)
    nt.links.new(uv.outputs["UV"], tex_nm.inputs["Vector"])

    nmap = nt.nodes.new("ShaderNodeNormalMap")
    nmap.inputs["Strength"].default_value = normal_strength
    nmap.location = (-100, -300)
    nt.links.new(tex_nm.outputs["Color"], nmap.inputs["Color"])
    nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])

    return mat


def build_warrior_materials(tex_size: int, tex_dir: Path) -> dict:
    """Create the 7 core PBR materials for the Edran Warrior reference character."""
    return {
        "skin": build_pbr_material("skin", tex_size, tex_dir, normal_strength=0.40),
        "eye": build_pbr_material("eye", 256, tex_dir, normal_strength=0.10),
        "hair": build_pbr_material("hair", tex_size, tex_dir, normal_strength=0.75),
        "steel": build_pbr_material("steel", tex_size, tex_dir, normal_strength=0.65),
        "bronze": build_pbr_material("bronze", tex_size, tex_dir, normal_strength=0.65),
        "leather": build_pbr_material("leather", tex_size, tex_dir, normal_strength=0.85),
        "cloth": build_pbr_material("cloth", tex_size, tex_dir, normal_strength=0.80),
    }
