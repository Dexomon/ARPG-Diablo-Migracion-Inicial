extends CharacterBody3D

signal strike(count: int)
signal changed
signal resonance_context_changed
signal presentation_event(kind: String, position: Vector3, direction: Vector3)
const Health = preload("res://scripts/health.gd")
const Combat = preload("res://scripts/combat.gd")
const Visual = preload("res://scripts/visual.gd")

const Classes = preload("res://scripts/character/class_catalog.gd")
const SkillCatalog = preload("res://scripts/abilities/catalog.gd")
const Abilities = preload("res://scripts/abilities/controller.gd")
const Status = preload("res://scripts/abilities/status_effects.gd")
const Targeting = preload("res://scripts/abilities/targeting.gd")
const Feedback = preload("res://scripts/abilities/feedback.gd")
const BasicFlights=preload("res://scripts/integration/basic_ranged_flights.gd")
var basic_flights:BasicFlights
const PooledFeedback=preload("res://scripts/presentation_v2/action_feedback_pool/local_feedback.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Stats = preload("res://scripts/progression/stats.gd")
var progression = Progression.new()
var stat_preview: Dictionary = {}
var calibrated: bool = false
var combat_stats_provider: Callable
var action_trace
var combat_bridge
var rng := RandomNumberGenerator.new()
var _attack_hit_at: float = 0.65
var last_combat_event := ""
var estimated_dps := 0.0
var _attack_snapshot: Dictionary = {}
var _attack_heading := Vector3.FORWARD
var _attack_target_id := 0
var _attack_has_point := false
var cursor_target_id := 0
var _cursor_refresh_left := 0.0

func apply_calibrated_stats(refill: bool = false) -> bool:
	if not calibrated or not stat_preview.get("effective") is Dictionary: return false
	var stats: Dictionary = stat_preview.effective
	var attack_profile: Dictionary = combat_bridge.attack_profile(stats)
	if attack_profile.is_empty(): return false
	estimated_dps = attack_profile.dps
	if not is_finite(stats.health) or stats.health < 1: return false
	if refill: health.setup(roundi(stats.health))
	else: health.resize(roundi(stats.health))
	abilities.configure_stats(stats)
	return true

func _hit_calibrated(target, skill: String = "", committed_stats: Dictionary = {}) -> bool:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: bool=_hit_calibrated_impl(target,skill,committed_stats)
	if started>=0:action_trace.end("outgoing_hit",started)
	return result

func _hit_calibrated_impl(target, skill: String = "", committed_stats: Dictionary = {}) -> bool:
	var stats: Dictionary = stat_preview.effective if committed_stats.is_empty() else committed_stats
	if skill_runtime!=null: stats=skill_runtime._effective_stats(stats)
	var outcome: Dictionary = combat_bridge.outgoing(stats,skill,float(rng.randi()) / 4294967296.0)
	if outcome.is_empty(): return false
	var before:int=target.health.current
	var amount:int=roundi(outcome.damage*skill_runtime.damage_multiplier()) if skill_runtime!=null else outcome.damage
	if not target.receive_hit(amount): return false
	last_combat_event = "Escudo absorbió el impacto" if before==target.health.current else (("Crítico" if outcome.critical else "Golpe") + " · %d" % (before-target.health.current))
	presentation_event.emit("critical" if outcome.critical else "impact", target.global_position, heading)
	return true

func _attack_duration() -> float:
	return 1.0 / (stat_preview.effective.attacksPerSecond*(skill_runtime.attack_speed_multiplier() if skill_runtime!=null else 1.0)) if calibrated else 1.2

var _stats = Stats.new()
const CHARACTER_CLASS := "guerrero" # compatibility default
var character_class := Classes.DEFAULT
var appearance: Dictionary = {}
var skill_ids: Array = []
var skill_runtime
var skill_authority
var _class_spec: Dictionary = {}
const Assets=preload("res://scripts/asset_core/asset_catalog.gd")
var abilities = Abilities.new()
var effects = Status.new()
var feedback = Feedback.new()
func configure_feedback_pool(enabled:bool)->bool:
	if is_inside_tree():return false
	if not enabled or feedback is PooledFeedback:return true
	feedback.free()
	feedback=PooledFeedback.new()
	return true

var skill_timer: float = 0.0
var health = Health.new()
var visual = Visual.new()
const EquipmentActor = preload("res://scripts/expeditions_c/equipment_actor.gd")
var equipment_actor: EquipmentActor

func bind_equipment(inventory, outside_menu: Callable = Callable()) -> void:
	if equipment_actor != null:
		return
	equipment_actor = EquipmentActor.new()
	add_child(equipment_actor)
	equipment_actor.bind(self, inventory, outside_menu)

var heading := Vector3(0, 0, 1)
const STAMINA_MAX := 100.0
const DODGE_COST := 25.0
const DODGE_BUFFER_MS := 140
var _dodge_until := -1
var _evade_announced := false
const SPRINT_DRAIN := 14.0
const STAMINA_REGEN := 18.0
const SPRINT_RECOVERY_THRESHOLD := 35.0
const SPRINT_RECOVERY_SECONDS := 1.0
const POTION_RECHARGE_SECONDS := 30.0
var stamina: float = STAMINA_MAX
var sprint_exhausted := false
var sprint_recovery_left := 0.0
var potion_cooldown := 0.0
var attack_timer: float = 0.0
# 0: clásico (quieto); 1: manual móvil; 2: automático móvil.
var attack_mode: int = 1
const TouchPad = preload("res://scripts/integration_c/encargo_touch_input.gd")
var touch_pad: TouchPad
var cooldown: float = 0.0
var dodge_timer: float = 0.0
var did_hit: bool = false
var active: bool = true
var inventory_open: bool = false
var block_menu_click: bool = false

func _ready() -> void:
	rng.randomize()
	if not Classes.valid(character_class): character_class = Classes.DEFAULT
	_class_spec = Classes.definition(character_class)
	abilities.character_class = character_class
	skill_ids = SkillCatalog.for_class(character_class).map(func(skill): return skill.id)
	collision_layer = 2
	collision_mask = 1 | 4
	add_to_group("player")
	add_child(health)
	health.setup(100)
	health.defeated.connect(_defeat)
	progression.changed.connect(_on_progression_changed)
	_refresh_stats()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	add_child(visual)
	add_child(feedback)
	if _class_spec.shape=="single":
		basic_flights=BasicFlights.new()
		add_child(basic_flights)
		basic_flights.configure(character_class,float(_class_spec.reach))
	if not appearance.is_empty():
		visual.setup_custom(appearance)
		return
	var asset:String=_class_spec.asset
	var source_x:=false
	if asset.is_empty():
		var record:=Assets.class_asset(character_class)
		if record.get("available",false):
			asset=record.resourcePath
			source_x=true
	visual.setup(asset,Color(_class_spec.color),.38,1.8,source_x)
	visual.enable_hero_motion(character_class)

func _refresh_stats() -> void:
	stat_preview = _stats.evaluate(character_class, progression.snapshot())

func _on_progression_changed(_result: Dictionary) -> void:
	if not calibrated: _refresh_stats()
	changed.emit()

func receive_hit(amount: int) -> bool:
	return receive_elemental_hit(amount,0.0)

func receive_elemental_hit(amount:int,fraction:float)->bool:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: bool=_receive_hit_impl(amount,fraction)
	if started>=0:action_trace.end("incoming_hit",started)
	return result

func _receive_hit_impl(amount: int,fraction:float=0.0) -> bool:
	var channels:=preload("res://scripts/integration/elemental_channels.gd").split(amount,fraction)
	if channels.is_empty():return false
	if health.invulnerable and dodge_timer > 0 and amount > 0 and not _evade_announced:
		_evade_announced = true
		feedback.combat_text("Esquiva", Color("#93ebcf"), 2.15)
	if health.invulnerable or (skill_runtime != null and skill_runtime.inv_time>0): return false
	var applied := amount
	if calibrated and amount > 0 and not health.invulnerable and health.alive():
		var outcome: Dictionary = combat_bridge.incoming(stat_preview.effective,progression.snapshot().level,channels.physical,channels.elemental,float(rng.randi()) / 4294967296.0,float(rng.randi()) / 4294967296.0)
		if outcome.is_empty(): return false
		if outcome.dodged:
			last_combat_event = "Esquivado"
			return false
		last_combat_event = ("Bloqueo" if outcome.blocked else ("Impacto elemental" if fraction>0.0 else "Impacto")) + " · %d" % outcome.damage
		applied = outcome.damage
	var final_damage: int = effects.mitigate_demo(applied)
	if calibrated and effects.remaining("guard") > 0 and final_damage < applied:
		last_combat_event += " · guardia: %d" % final_damage
	if skill_runtime != null: final_damage=skill_runtime.absorb(roundi(final_damage*skill_runtime.defense_multiplier()))
	var before: int = health.current
	if not health.damage(final_damage):
		return false
	feedback.damage_number(before - health.current, Color("#f09b92"), 2.15)
	if active and attack_timer <= 0 and skill_timer <= 0 and dodge_timer <= 0:
		visual.react()
	# Incoming nonlethal damage never interrupts a committed swing or skill.
	# Death remains the only damage-driven cancellation.
	changed.emit()
	return true

func _defeat() -> void:
	_dodge_until = -1
	clear_basic_flights()
	clear_cursor_target()
	if skill_runtime != null: skill_runtime.reset()
	active = false
	attack_timer = 0.0
	skill_timer = 0.0
	did_hit = true
	_attack_snapshot.clear()
	effects.clear()
	resonance_context_changed.emit()
	velocity = Vector3.ZERO
	visual.play("defeat", true)

func try_heal() -> bool:
	if not active or inventory_open or potion_cooldown > 0 or not health.heal(maxi(1,roundi(health.maximum * .35))):
		return false
	potion_cooldown = POTION_RECHARGE_SECONDS
	presentation_event.emit("heal", global_position, heading)
	changed.emit()
	return true

func _execute_skill(skill: Dictionary, _cast_id: int) -> bool:
	var started:int=action_trace.begin() if action_trace!=null else -1
	var result: bool=_execute_skill_impl(skill,_cast_id)
	if started>=0:action_trace.end("legacy_skill",started)
	return result

func _execute_skill_impl(skill: Dictionary, _cast_id: int) -> bool:
	if skill.shape == "self":
		if not effects.add_guard():
			return false
		resonance_context_changed.emit()
		feedback.flash(Color("#79b4ef"), 0.9)
	else:
		var cast_stats: Dictionary = stat_preview.get("effective",{}).duplicate(true)
		if calibrated and combat_stats_provider.is_valid():
			var contextual: Dictionary = combat_stats_provider.call({"singleTarget":true} if skill.shape == "single" else {"area":true})
			if not contextual.is_empty(): cast_stats = contextual.effective
		var resolver := _hit_calibrated.bind(skill.id,cast_stats) if calibrated else Callable()
		_report_strike(Targeting.resolve(self, heading, get_tree().get_nodes_in_group("enemies"), skill,resolver))
		feedback.flash(Color("#e6b96a"), skill.reach)
	visual.cast_motion(skill.shape,.35)
	skill_timer = 0.35
	return true

func _report_strike(count: int) -> void:
	strike.emit(count)
	if count == 0:
		feedback.combat_text("Fallo", Color("#acb8bf"), 2.15)
	elif not calibrated:
		last_combat_event = "%d impacto(s)" % count

func try_skill(id: String) -> bool:
	if not active or inventory_open or attack_timer > 0 or dodge_timer > 0 or skill_timer > 0:
		return false
	return abilities.cast(id, _execute_skill)

## Exhaustion is latched; one tick of regeneration cannot restart sprint.
func _tick_sprint(held: bool, moving: bool, delta: float) -> bool:
	sprint_recovery_left = maxf(0.0,sprint_recovery_left-delta)
	if stamina <= 0.0 and not sprint_exhausted:
		sprint_exhausted = true
		sprint_recovery_left = SPRINT_RECOVERY_SECONDS
	if sprint_exhausted and sprint_recovery_left <= 0.0 and stamina > SPRINT_RECOVERY_THRESHOLD:
		sprint_exhausted = false
	var running := held and moving and not sprint_exhausted and stamina > 0.0
	if running:
		stamina = maxf(0.0,stamina-SPRINT_DRAIN*delta)
		if stamina <= 0.0:
			sprint_exhausted = true
			sprint_recovery_left = SPRINT_RECOVERY_SECONDS
			return false
	else:
		stamina = minf(STAMINA_MAX,stamina+STAMINA_REGEN*delta)
	return running

# Screen ray projected to the combat plane; movement remains independent.
static func aim_plane(ray_origin: Vector3, ray_direction: Vector3, height: float) -> Variant:
	if not ray_origin.is_finite() or not ray_direction.is_finite() or not is_finite(height) or absf(ray_direction.y)<.00001:return null
	var distance:float=(height-ray_origin.y)/ray_direction.y
	if distance<0:return null
	return ray_origin+ray_direction*distance

static func aim_geometry(origin:Vector3,point:Vector3,fallback:Vector3,max_range:float)->Dictionary:
	var offset:=point-origin
	offset.y=0
	var forward:=Vector3(fallback.x,0,fallback.z).normalized()
	if forward.length_squared()<.00001:forward=Vector3.FORWARD
	var distance:=offset.length()
	if distance>.001:forward=offset/distance
	return {"aim":forward,"target":origin+forward*minf(distance,maxf(0.0,max_range)),"targetId":0}

func aim_at_screen(camera:Camera3D,screen:Vector2,max_range:float=10.0)->Dictionary:
	if not is_instance_valid(camera) or not is_inside_tree() or not screen.is_finite():return {}
	var ray_origin:=camera.project_ray_origin(screen)
	var ray_direction:=camera.project_ray_normal(screen)
	var point:Variant=aim_plane(ray_origin,ray_direction,global_position.y)
	if point==null:return {}
	var target_id:=0
	var hit:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ray_origin,ray_origin+ray_direction*2000.0,1|4))
	if not hit.is_empty():
		var actor:Variant=hit.get("collider")
		if is_instance_valid(actor) and actor is Node3D and actor.is_in_group("enemies") and actor.health.alive():
			point=actor.global_position
			target_id=actor.get_instance_id()
	var result:=aim_geometry(global_position,point,heading,max_range)
	var start:=global_position
	var finish:Vector3=result.target
	start.y=.5
	finish.y=.5
	if start.distance_squared_to(finish)>.00001:
		var obstruction:=get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,finish,1))
		if not obstruction.is_empty():
			var distance:=maxf(0.0,start.distance_to(obstruction.position)-.15)
			result.target=global_position+result.aim*distance
			target_id=0
	result.targetId=target_id
	return result

func clear_cursor_target() -> void:
	cursor_target_id=0
	_cursor_refresh_left=0.0

func movement_input() -> Vector2:
	if touch_pad!=null and touch_pad.held("move"): return touch_pad.axis
	return Input.get_vector("move_left","move_right","move_forward","move_backward")

func action_down(action: String) -> bool:
	if touch_pad!=null:
		if action=="run" and touch_pad.held("move"): return touch_pad.sprint
		if touch_pad.held(action): return true
	return Input.is_action_pressed(action)

func _pressed(action: String) -> bool:
	return (touch_pad!=null and touch_pad.take(action)) or Input.is_action_just_pressed(action)

func cursor_aim(max_range:float=10.0)->Dictionary:
	if DisplayServer.get_name()=="headless" or not is_inside_tree() or inventory_open:return {}
	var viewport:=get_viewport()
	if viewport==null:return {}
	if touch_pad!=null:
		# Only taps on the world supply an aim point. Empty aim invokes the
		# normal skill targeting policy instead of aiming at an emulated mouse.
		if Time.get_ticks_msec()>touch_pad.aim_until: return {}
		return aim_at_screen(viewport.get_camera_3d(),touch_pad.aim_point,max_range)
	var mouse:=viewport.get_mouse_position()
	if not viewport.get_visible_rect().has_point(mouse):return {}
	return aim_at_screen(viewport.get_camera_3d(),mouse,max_range)

func _try_manual_legacy(id:String)->bool:
	if inventory_open:return false
	var aimed:=cursor_aim()
	if not aimed.is_empty():heading=aimed.aim
	return try_skill(id)

func _wants_basic_attack() -> bool:
	_attack_target_id=0
	_attack_has_point=false
	var manual := (touch_pad!=null and touch_pad.take("attack")) or action_down("attack")
	if manual or (touch_pad==null and not block_menu_click and Input.is_action_pressed("attack_mouse")):
		var aimed:=cursor_aim(float(_class_spec.reach))
		if not aimed.is_empty():
			heading=aimed.aim
			_attack_has_point=true
			_attack_target_id=aimed.targetId
			return true
		if touch_pad==null: return true
	if not manual and attack_mode != 2: return false
	var closest: Node3D = null
	var best := minf(float(_class_spec.reach)*.9,18.0) if _class_spec.shape=="single" else float(_class_spec.reach)*.9
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.health.alive(): continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < best and Combat.clear_path(self,enemy):
			best=distance
			closest=enemy
	if closest == null: return manual
	var offset := closest.global_position-global_position
	offset.y=0
	if offset.length_squared()>.001: heading=offset.normalized()
	_attack_target_id=closest.get_instance_id()
	return true

func _physics_process(delta: float) -> void:
	if is_instance_valid(basic_flights):
		if active and not inventory_open and not get_tree().paused:basic_flights.tick(delta)
		basic_flights.show_range(active and not inventory_open and attack_timer>0 and not get_tree().paused)
	if not active or inventory_open:
		_dodge_until = -1
	if not active:
		cursor_target_id = 0
		return
	_cursor_refresh_left -= delta
	if _cursor_refresh_left <= 0.0:
		_cursor_refresh_left = .06
		var aimed := cursor_aim()
		cursor_target_id = int(aimed.get("targetId",0))
	abilities.tick(delta)
	var dodge_pressed := _pressed("dodge") and not inventory_open
	var now := Time.get_ticks_msec()
	if dodge_pressed and attack_timer > 0 and attack_timer <= DODGE_BUFFER_MS*.001 and stamina >= DODGE_COST:
		# The basic attack timer is decremented after input evaluation.
		_dodge_until = now + DODGE_BUFFER_MS + ceili(delta * 1000.0)
	if skill_runtime != null:
		if skill_runtime.channeling() and dodge_pressed and stamina >= DODGE_COST:
			skill_runtime.stop_channel()
			skill_timer=0
		skill_runtime.tick(delta)
	var was_guarded: bool = effects.remaining("guard") > 0
	effects.tick(delta)
	if was_guarded and effects.remaining("guard") <= 0: resonance_context_changed.emit()
	skill_timer = maxf(0, skill_timer - delta)
	cooldown = maxf(0, cooldown - delta)
	potion_cooldown = maxf(0.0,potion_cooldown-delta)
	if not Input.is_action_pressed("attack_mouse"): block_menu_click = false
	var input := movement_input()
	var direction := Vector3.ZERO if inventory_open else Vector3(input.x, 0, input.y)
	if not inventory_open and _pressed("heal"):
		try_heal()
	if dodge_timer <= 0 and attack_timer <= 0 and skill_timer <= 0:
		if direction.length_squared() > 0.001:
			heading = direction.normalized()
		var casted := false
		if skill_runtime != null:
			for slot in 6:
				if _pressed("skill_%d" % (slot+1)):
					casted = skill_runtime.cast(slot)
					break
		if casted:
			pass
		elif skill_runtime == null and _pressed("skill_1") and _try_manual_legacy(skill_ids[0]):
			pass
		elif skill_runtime == null and _pressed("skill_2") and _try_manual_legacy(skill_ids[1]):
			pass
		elif not inventory_open and (dodge_pressed or now <= _dodge_until) and stamina >= DODGE_COST:
			_dodge_until = -1
			_evade_announced = false
			stamina -= DODGE_COST
			dodge_timer = 0.28
			visual.play("dodge", true, dodge_timer)
			presentation_event.emit("dash", global_position, heading)
			health.invulnerable = true
		elif not inventory_open and cooldown <= 0 and _wants_basic_attack():
			_attack_heading=heading
			attack_timer = _attack_duration()
			cooldown = attack_timer
			_attack_hit_at = attack_timer * (0.65/1.2)
			_attack_snapshot = stat_preview.effective.duplicate(true) if calibrated else {}
			if calibrated and _class_spec.shape == "single" and combat_stats_provider.is_valid():
				var contextual: Dictionary = combat_stats_provider.call({"singleTarget":true})
				if not contextual.is_empty(): _attack_snapshot = contextual.effective
			did_hit = false
			visual.basic(attack_timer,equipment_actor.appearance() if equipment_actor != null else "")
			if equipment_actor != null:
				equipment_actor.attack(attack_timer)
			if _class_spec.shape == "arc": presentation_event.emit("melee", global_position, heading)
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(heading.x, heading.z), minf(delta * 15, 1))
	var desired := Vector3.ZERO
	if dodge_timer > 0:
		dodge_timer = maxf(0, dodge_timer - delta)
		desired = heading * 11.0
		if dodge_timer == 0:
			health.invulnerable = false
	elif attack_timer > 0:
		if attack_mode != 0 and not inventory_open:
			desired = direction * 3.5
		attack_timer = maxf(0, attack_timer - delta)
		if not did_hit and attack_timer <= _attack_hit_at:
			did_hit = true
			var resolver := _hit_calibrated.bind("",_attack_snapshot) if calibrated else Callable()
			if _class_spec.shape == "single":
				_release_basic_ranged(resolver)
			else:
				_report_strike(Combat.hit_targets(self, _attack_heading, get_tree().get_nodes_in_group("enemies"), _class_spec.reach, 28,resolver))
	elif skill_timer <= 0:
		var running := _tick_sprint(action_down("run"),direction.length_squared()>0.001,delta)
		desired = direction * (7.0 if running else 4.0)*(skill_runtime.movement_multiplier() if skill_runtime!=null else 1.0)
		visual.play("idle" if desired.length_squared() < 0.001 else ("run" if running else "walk"))
	velocity.x = move_toward(velocity.x, desired.x, 35 * delta)
	velocity.z = move_toward(velocity.z, desired.z, 35 * delta)
	velocity.y = -2.0 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()
	if global_position.y < -5:
		global_position = Vector3(0, 0.2, 0)
		velocity = Vector3.ZERO
	changed.emit()

# Admin level changes invalidate committed attack/skill snapshots. No movement,
# healing, potion recharge or new character is needed.
func cancel_test_combat() -> void:
	_dodge_until=-1
	clear_basic_flights()
	clear_cursor_target()
	if skill_runtime!=null: skill_runtime.reset()
	attack_timer=0.0
	skill_timer=0.0
	dodge_timer=0.0
	did_hit=true
	_attack_snapshot.clear()
	_attack_target_id=0
	_attack_has_point=false
	health.invulnerable=false
	effects.clear()
	velocity=Vector3.ZERO
	resonance_context_changed.emit()
	visual.play("idle",true)
	changed.emit()

# New local expedition; preserve the character/progression authority.
func reset_expedition(destination: Vector3) -> void:
	_dodge_until = -1
	clear_basic_flights()
	if feedback is PooledFeedback:feedback.clear()
	if skill_runtime != null: skill_runtime.reset()
	global_position = destination
	velocity = Vector3.ZERO
	active = true
	heading = Vector3(0,0,1)
	stamina = STAMINA_MAX
	sprint_exhausted = false
	sprint_recovery_left = 0.0
	# Keep reusable potion cooldown across expedition/zone changes.
	attack_timer = 0
	cooldown = 0
	dodge_timer = 0
	skill_timer = 0
	did_hit = true
	_attack_snapshot.clear()
	_attack_target_id=0
	_attack_has_point=false
	cursor_target_id=0
	_cursor_refresh_left=0.0
	_attack_heading=heading
	last_combat_event = ""
	effects.clear()
	abilities = Abilities.new()
	abilities.character_class = character_class
	health.setup(health.maximum)
	resonance_context_changed.emit()
	if calibrated: apply_calibrated_stats(true)
	visual.play("idle",true)
	changed.emit()

# The targeting helper is used only to choose the existing assisted target.
# Damage is applied exclusively when the visible flight contacts an enemy.
func _release_basic_ranged(resolver:Callable=Callable())->bool:
	if not is_instance_valid(basic_flights) or not active or inventory_open:return false
	var forward:=_attack_heading
	# Ground taps and clicks commit to a ray. An empty or occluded point
	# must not silently select another actor in the 65 degree assist cone.
	if not _attack_has_point or _attack_target_id != 0:
		var chosen:Array[Node3D]=[]
		var capture:=func(actor:Node3D)->bool:
			chosen.append(actor)
			return true
		var reach := float(_class_spec.reach) if _attack_target_id != 0 else 10.0
		Targeting.resolve(self, _attack_heading, get_tree().get_nodes_in_group("enemies"),
			{"shape":"single", "reach":reach, "damage":28}, capture, _attack_target_id)
		if not chosen.is_empty() and (_attack_target_id==0 or chosen[0].get_instance_id()==_attack_target_id):
			forward=chosen[0].global_position-global_position
			forward.y=0.0
			if forward.length_squared()<.00001:forward=_attack_heading
	var hit_resolver:Callable=resolver if resolver.is_valid() else func(mob):return mob.receive_hit(28)
	var launched:=basic_flights.launch(global_position,forward,hit_resolver,_report_strike)
	if not launched:_report_strike(0)
	return launched

func clear_basic_flights()->void:
	if is_instance_valid(basic_flights):basic_flights.clear()
