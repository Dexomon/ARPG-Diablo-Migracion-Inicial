extends Node3D
## Translates confirmed gameplay events into presentation. Never grants damage,
## XP, loot or objective progress. The master bus is owned by menu_settings.
const Audio = preload("res://scripts/audio_feedback/combat_audio.gd")
const PooledAudio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
const Ambient = preload("res://scripts/ambient_audio/ambient_director.gd")
const UiFeedback = preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const Effects = preload("res://scripts/combat_feedback_view/feedback_view.gd")
const VFX := ["melee","area","dash","guard","heal","impact","critical","death"]
var sfx = Audio.new()
func configure_feedback_pool(enabled:bool)->bool:
	if is_inside_tree():return false
	if not enabled or sfx is PooledAudio:return true
	sfx.free()
	sfx=PooledAudio.new()
	return true

var ui = UiFeedback.new()
var _ui_sequence:=0
var ambient = Ambient.new()
var effects = Effects.new()
var _elapsed := 0.0
var _clock := 0
var _sequence := 0
var _paused := false
var _context := {}
var _scan_at := 0
var _mode := "exploration"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The dummy driver can leak OGG playback resources when tests exit within one frame.
	# Headless tests validate real imported streams, routing and timing, not sound output.
	sfx.simulate_playback = DisplayServer.get_name() == "headless"
	ambient.simulate_playback = sfx.simulate_playback
	add_child(sfx)
	sfx.configure({"maxVoices":13})
	sfx.prewarm()
	ui.simulate_playback=sfx.simulate_playback
	add_child(ui)
	ui.bind_combat_audio(sfx)
	add_child(ambient)
	add_child(effects)

func tick(delta: float, paused: bool, zone: String, biome: String, player, world: Node3D) -> void:
	if paused != _paused:
		_paused = paused
		sfx.configure({"paused":paused})
		ambient.configure({"paused":paused})
		effects.configure({"paused":paused})
	if not paused:
		_elapsed += delta * 1000.0
		_clock = int(_elapsed)
		if _clock >= _scan_at:
			_scan_at = _clock + 200
			_mode = "exploration"
			if is_instance_valid(world) and player.health.alive():
				for enemy in get_tree().get_nodes_in_group("enemies"):
					if enemy.get_parent() != world or not enemy.health.alive() or enemy.global_position.distance_squared_to(player.global_position) > 169.0: continue
					_mode = "boss" if enemy.boss else "combat"
					if _mode == "boss": break
	var context := {"zoneId":zone,"biome":biome,"mode":_mode,"paused":paused}
	if context != _context and ambient.set_context(context.merged({"nowMs":_clock})):
		_context = context
	ui.advance(Time.get_ticks_msec())
	sfx.advance(_clock)
	ambient.advance(_clock)
	effects.advance(_clock)

func menu_event(kind:String)->void:
	_ui_sequence+=1
	ui.consume({"id":"game-ui:%d"%_ui_sequence,"kind":kind,"nowMs":Time.get_ticks_msec()})

func emit_event(kind: String, position: Vector3, direction: Vector3 = Vector3.BACK) -> void:
	if _paused or get_tree().paused: return
	_sequence += 1
	var event := {"id":"av:%d" % _sequence,"kind":kind,"position":position,"direction":direction,"nowMs":_clock}
	if Audio.KINDS.has(kind):
		sfx.consume(event)
	elif kind == "dash":
		sfx.consume(event.merged({"kind":"dodge"},true))
	if VFX.has(kind):
		effects.consume(event)

func collected_item(payload: Dictionary) -> void:
	var kind := "loot_common"
	match str(payload.get("rarity","común")):
		"poco común": kind = "loot_magic"
		"épico": kind = "loot_rare"
		"legendario", "mítico": kind = "loot_legendary"
	emit_event(kind,Vector3.ZERO)

func clear_world() -> void:
	sfx.clear(true)
	effects.clear()
	_scan_at = 0
	_mode = "exploration"
	_context = {}

func _exit_tree() -> void:
	# Stop and release streams before the nodes are destroyed; do not mutate the tree during exit.
	for manager in [sfx,ambient]:
		for voice in manager.get_children():
			if voice is AudioStreamPlayer or voice is AudioStreamPlayer3D:
				voice.stop()
				voice.stream = null
