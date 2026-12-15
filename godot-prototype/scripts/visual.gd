extends Node3D

const Motion = preload("res://scripts/hero_motion_c/rig.gd")
const HeroDoll = preload("res://scripts/character/hero_doll.gd")
var _motion: Motion
var animation_player: AnimationPlayer
var model: Node3D
var fallback: MeshInstance3D
var current_clip: String = ""
var visual_forward_offset: float = 0.0
var _selected := false
var _original_overlays: Dictionary = {}
static var _selection_material: ShaderMaterial

static func _outline_material() -> ShaderMaterial:
	if _selection_material == null:
		var shader := Shader.new()
		shader.code = "shader_type spatial; render_mode unshaded, cull_front, depth_draw_never; void vertex() { VERTEX += NORMAL * 0.035; } void fragment() { ALBEDO = vec3(1.0, 0.19, 0.12); EMISSION = vec3(0.8, 0.07, 0.025); }"
		_selection_material = ShaderMaterial.new()
		_selection_material.shader = shader
	return _selection_material

func _collect_outline(node: Node) -> void:
	if node is MeshInstance3D and node.visible:
		_original_overlays[node] = node.material_overlay
		node.material_overlay = _outline_material()
	for child in node.get_children():
		_collect_outline(child)

# Presentation only; never affects collisions, health, combat or loot.
func set_selected(value: bool) -> void:
	if _selected == value: return
	_selected = value
	if value:
		_collect_outline(self)
	else:
		for mesh in _original_overlays:
			if is_instance_valid(mesh): mesh.material_overlay = _original_overlays[mesh]
		_original_overlays.clear()

func setup(asset: String, color: Color, radius: float, height: float, source_front_x: bool = false) -> void:
	# This node's origin is the feet; gameplay body uses the same origin.
	fallback = MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = radius
	capsule.height = height
	fallback.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	fallback.material_override = material
	fallback.position.y = height * 0.5
	add_child(fallback)
	if asset.is_empty() or not ResourceLoader.exists(asset):
		return
	var packed := load(asset) as PackedScene
	if packed == null:
		return
	model = packed.instantiate() as Node3D
	if model == null:
		return
	add_child(model)
	# All gameplay actors face +Z; earlier generated assets face +X.
	visual_forward_offset = -PI / 2.0 if source_front_x else 0.0
	model.rotation.y += visual_forward_offset
	fallback.hide()
	animation_player = _find_animation(model)
	play("idle")

func _find_animation(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root
	for child in root.get_children():
		var found := _find_animation(child)
		if found != null:
			return found
	return null

func setup_custom(look: Dictionary) -> void:
	var doll := HeroDoll.new()
	add_child(doll)
	doll.build(look)
	model = doll
	animation_player = doll.animator
	_motion = doll.motion
	play("idle",true)

func enable_hero_motion(cls: String) -> void:
	var candidate := Motion.new()
	if candidate.install(model,animation_player,cls):
		_motion = candidate
		play("idle",true)

func basic(duration: float, gear: String) -> void:
	play("attack",true,duration,_motion.basic(gear,duration) if _motion != null else "")

func cast_motion(kind: String, duration: float, held: bool = false) -> void:
	play("attack",true,duration,_motion.spell(kind,held) if _motion != null else "")

func react() -> void:
	if _motion != null and current_clip == "idle":
		play("hit",true,.24)

func play(clip: String, force: bool = false, duration: float = 0.0, gesture: String = "") -> void:
	if animation_player == null:
		return
	if not force and current_clip == clip:
		return
	if _motion != null:
		if not force and current_clip == "hit" and clip == "idle" and animation_player.is_playing():
			return
		var local := _motion.resolve(clip,gesture)
		if not local.is_empty() and animation_player.has_animation(local):
			current_clip = clip
			var length := animation_player.get_animation(local).length
			var rate := length / duration if duration > 0 else 1.0
			var blend := minf(.085,duration*.14) if duration > 0 else .11
			animation_player.play(local,blend,rate)
			return
	var resolved := ""
	for name in animation_player.get_animation_list():
		var parts := String(name).split("/")
		if parts[-1] == clip or String(name).ends_with("_" + clip):
			resolved = name
			break
	if resolved.is_empty() and clip == "dodge":
		play("run", force, duration)
		return
	if resolved.is_empty() and clip == "run":
		play("walk", force)
		return
	if resolved.is_empty():
		return
	# Avoid changing shared import resources; looping is handled per instance.
	current_clip = clip
	var speed := 1.0
	if duration > 0.0:
		speed = maxf(0.01, animation_player.get_animation(resolved).length / duration)
	animation_player.play(resolved, minf(0.12, duration * 0.15) if duration > 0.0 else 0.12, speed)
	if clip in ["idle", "walk", "run"] and not animation_player.animation_finished.is_connected(_on_finished):
		animation_player.animation_finished.connect(_on_finished)

func _on_finished(_name: StringName) -> void:
	if current_clip in ["idle", "walk", "run"]:
		play(current_clip, true)
