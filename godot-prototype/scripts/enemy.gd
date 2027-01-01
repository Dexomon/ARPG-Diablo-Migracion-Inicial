extends CharacterBody3D

signal defeated(enemy)
signal regional_hit(enemy)
signal shield_changed(remaining:int)
signal boss_phase_changed(stage:int)
signal presentation_event(kind: String, position: Vector3, direction: Vector3)
const Health = preload("res://scripts/health.gd")
const Combat = preload("res://scripts/combat.gd")
const Visual = preload("res://scripts/visual.gd")
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const Assets=preload("res://scripts/asset_core/asset_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Silhouette = preload("res://scripts/integration/creature_silhouette.gd")
const CreaturePresentation = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
static var _presentation_registry: CreaturePresentation
const Feedback = preload("res://scripts/abilities/feedback.gd")
var feedback = Feedback.new()

enum State { IDLE, CHASE, WINDUP, RECOVERY, DEAD }
var health = Health.new()
var visual = Visual.new()
const PackTactics = preload("res://scripts/integration_c/c114_pack_tactics.gd")
var _pack_tactics: PackTactics
const GuardianSteps = preload("res://scripts/integration_c/c115_guardian_steps.gd")
var _guardian_steps: GuardianSteps
const Bestiary = preload("res://scripts/bestiary_c/look.gd")
const BeastArt = preload("res://scripts/expeditions_c/beast_art.gd")
const EnemyMotion = preload("res://scripts/expeditions_c/enemy_motion.gd")
const EnemyFX = preload("res://scripts/expeditions_c/enemy_fx.gd")
var _attack_art: EnemyFX
const FieldMotion = preload("res://scripts/integration_c/encargo_motion.gd")
var _motion_style := ""
var _family := ""
var _gesture := ""
var _follow_through := 0.0
var _crest: Node3D
var _crest_height := 0.0
var _recoil := 0.0
var _windup_duration := 0.0
var target: CharacterBody3D
var boss: bool = false
var encounter_profile: Dictionary = {}
var state: State = State.IDLE
var timer: float = 0.0
var heading := Vector3.FORWARD
var telegraph: MeshInstance3D
const Elements=preload("res://scripts/integration/elemental_channels.gd")
const EliteAffixes=preload("res://scripts/integration/elite_affixes.gd")
var elite_affixes:Dictionary={}
var _affix_label:Label3D
var _vamp_elapsed:=0.0

func _tick_vampiric(delta:float,distance:float)->void:
	if boss or not elite_affixes.get("vampiric",false) or not health.alive() or health.current>=health.maximum or not is_finite(distance) or distance>8.0:
		_vamp_elapsed=0.0
		return
	if get_tree().paused or not is_finite(delta) or delta<=0.0:return
	_vamp_elapsed+=minf(delta,1.0)
	if _vamp_elapsed<1.0:return
	_vamp_elapsed-=1.0
	var amount:=mini(health.maximum-health.current,maxi(1,roundi(float(health.maximum)*.03)))
	if health.heal(amount):
		feedback.combat_text("+%d"%amount,Color("#86efac"),2.45)

var damage_channel:Dictionary={"id":"physical","fraction":0.0,"label":"Físico"}
var damage_amount: int = 12
var reach: float = 1.7
var move_speed: float = 2.4
var path_provider: Callable
var skill_slow := 0.0
var skill_stun:=0.0
var skill_mark:=0.0
# Shield is a separate finite pool; the canonical health/defeat signal stays unchanged.
const AURA_RADIUS:=12.0
const AURA_DAMAGE:=1.2
const AURA_SPEED:=1.25
var regional_leader:=false
var _aura_source:WeakRef
var _leader_ring:MeshInstance3D
static var _leader_mesh:TorusMesh
static var _leader_material:StandardMaterial3D

static func leader_eligible(id:String,profile:Dictionary)->bool:
	return not id.is_empty() and not id.begins_with("summon/") and profile.get("archetype","")=="élite" and posmod(("leader/"+id).hash(),100)<35

func set_aura_source(source:Node3D)->void:
	_aura_source=weakref(source) if is_instance_valid(source) else null

func aura_active()->bool:
	if _aura_source==null or not health.alive() or boss or regional_leader:return false
	var source=_aura_source.get_ref()
	return is_instance_valid(source) and source!=self and source.regional_leader and source.health.alive() and source.get_parent()==get_parent() and source.global_position.distance_squared_to(global_position)<=AURA_RADIUS*AURA_RADIUS

func effective_damage()->int:
	return roundi(damage_amount*1.25) if phases_enabled and phase_stage>=2 else (roundi(damage_amount*AURA_DAMAGE) if aura_active() else damage_amount)

func effective_move_speed()->float:
	return move_speed*1.4 if phases_enabled and phase_stage>=2 else (move_speed*AURA_SPEED if aura_active() else move_speed)

func _setup_leader()->void:
	if not regional_leader:return
	if _leader_mesh==null:
		_leader_mesh=TorusMesh.new()
		_leader_mesh.inner_radius=.85
		_leader_mesh.outer_radius=.96
		_leader_material=StandardMaterial3D.new()
		_leader_material.albedo_color=Color("#e7b75d")
		_leader_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_leader_ring=MeshInstance3D.new()
	_leader_ring.mesh=_leader_mesh
	_leader_ring.material_override=_leader_material
	_leader_ring.position.y=.09
	_leader_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_leader_ring)
	display_name+=" · Líder"

# Regional guardian phases; training and dungeon enemies stay unchanged.
var phases_enabled:=false
var phase_stage:=0
var _phase_pulse_pending:=false
var _phase_pulse_attack:=false

static func phase_for_health(hp:int,maximum:int)->int:
	if hp<=0 or maximum<=0:return 0
	var ratio:=float(hp)/float(maximum)
	return 3 if ratio<.15 else (2 if ratio<.40 else (1 if ratio<.70 else 0))

func _advance_boss_phase()->void:
	if not phases_enabled or not boss or not health.alive():return
	var next:=phase_for_health(health.current,health.maximum)
	while phase_stage<next:
		phase_stage+=1
		if phase_stage==3:
			shield_capacity=maxi(1,roundi(float(health.maximum)*.1))
			shield_remaining=shield_capacity
			_show_shield()
			_phase_pulse_pending=true
		feedback.flash(Color("#c084fc"),2.1)
		feedback.combat_text("Fase %d"%(phase_stage+1),Color("#dfb6ff"),3.2)
		boss_phase_changed.emit(phase_stage)

const PHASE_PULSE_WINDUP := 1.2

func _begin_phase_pulse()->void:
	_phase_pulse_pending=false
	_phase_pulse_attack=true
	state=State.WINDUP
	timer=PHASE_PULSE_WINDUP
	_windup_duration = timer
	attack_plan=Attacks.plan({"shape":"disk","range":6.0,"radius":0.0},global_position,target.global_position)
	heading=attack_plan.forward
	Attacks.visualize(telegraph,attack_plan)
	presentation_event.emit("boss_warning",global_position,heading)
	_prepare_strike(true)

var shield_enabled:=false
var initial_shield:=-1
var shield_remaining:=0
var shield_capacity:=0
var _shield_ring:MeshInstance3D
static var _shield_mesh:TorusMesh
static var _shield_material:StandardMaterial3D

static func roaming_spawn(id:String)->bool:
	return "/roam/" in id or id.begins_with("pack-v2/")

static func regional_shield_eligible(id:String)->bool:
	return roaming_spawn(id) and posmod(id.hash(),100)<7

func _setup_shield()->void:
	if not shield_enabled or boss:return
	shield_capacity=maxi(1,roundi(float(health.maximum)*.5))
	shield_remaining=shield_capacity if initial_shield<0 else clampi(initial_shield,0,shield_capacity)
	if shield_remaining==0:return
	_show_shield()

func _show_shield()->void:
	if is_instance_valid(_shield_ring):
		_shield_ring.show()
		return
	if _shield_mesh==null:
		_shield_mesh=TorusMesh.new()
		_shield_mesh.inner_radius=.62
		_shield_mesh.outer_radius=.69
		_shield_material=StandardMaterial3D.new()
		_shield_material.albedo_color=Color("#93c5fd")
		_shield_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_shield_ring=MeshInstance3D.new()
	_shield_ring.mesh=_shield_mesh
	_shield_ring.material_override=_shield_material
	_shield_ring.position.y=.07
	if boss:_shield_ring.scale=Vector3(1.7,1.0,1.7)
	_shield_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shield_ring)

# Only validated region metadata; never used to calculate damage or rewards.
var creature_content: Dictionary = {}
var display_name := ""
var attack_spec: Dictionary = {}
var attack_plan: Dictionary = {}
# Arena, regions and dungeons share an XZ floor at local Y=0. Leave a
# two-millimetre gap above the floor (larger than the 1 mm safe margin).
# Flying, pouncing and diving are animations of Visual, never of the collider.
const GROUND_Y := 0.002

# Dormancy is runtime-only. The original node, HP, ID and transform stay live.
const REGION_SLEEP_DISTANCE := 48.0
const REGION_WAKE_DISTANCE := 36.0
var _region_dormant := false
const REGION_ACQUIRE_DISTANCE:=18.0
const REGION_RETAIN_DISTANCE:=28.0
var _regional_engaged:=false

# Regional-only hysteresis: a group does not drop pursuit at the acquire edge.
# This is transient behavior, not a change to damage, XP or enemy identity.
func regional_pursuit(distance:float)->bool:
	if not has_meta("region_spawn_id"):return distance<=13.0
	if not is_finite(distance) or distance<0.0 or distance>REGION_RETAIN_DISTANCE:
		_regional_engaged=false
	elif distance<=REGION_ACQUIRE_DISTANCE:
		_regional_engaged=true
	return _regional_engaged

func alert_region(observer:Vector3)->bool:
	if not has_meta("region_spawn_id") or not health.alive() or boss or not observer.is_finite():return false
	var offset:=observer-global_position
	offset.y=0.0
	if offset.length_squared()>REGION_RETAIN_DISTANCE*REGION_RETAIN_DISTANCE:return false
	_regional_engaged=true
	_wake_region_actor()
	return true

func attack_label() -> String:
	match attack_spec.get("shape","disk"):
		"arc": return "Barrido frontal"
		"line": return "Disparo dirigido"
		"circle": return "Impacto de área"
	return "Golpe cercano"

# Only present affixes actually configured on this actor, not catalog entries.
func confirmed_affix_ids()->Array[String]:
	var result:Array[String]=[]
	if not health.alive():return result
	var base_id:String={"fast":"veloz","armored":"blindado","furious":"furioso"}.get(str(elite_affixes.get("base","")),"")
	if not base_id.is_empty():
		result.append(base_id)
		if elite_affixes.get("vampiric",false):result.append("vamp")
	if regional_leader:result.append("lider")
	return result

func inspection() -> Dictionary:
	var info := {"name":display_name,"archetype":creature_content.get("archetype",encounter_profile.get("archetype","jefe" if boss else "normal")),"level":creature_content.get("level",0),"hp":health.current,"maxHp":health.maximum,"boss":boss,"attack":attack_label(),"windup":state == State.WINDUP,"shield":shield_remaining,"shieldMax":shield_capacity,"leader":regional_leader,"aura":aura_active(),"phase":phase_stage+1 if phases_enabled else 0,"damageType":damage_channel.label,"elementalFraction":damage_channel.fraction,"affixes":EliteAffixes.label(elite_affixes),"affixIds":confirmed_affix_ids(),"guardianId":str(creature_content.get("creatureId","")) if boss and phases_enabled and health.alive() else "","phasePulse":_phase_pulse_attack and state==State.WINDUP}
	# A value-only copy for the HUD. Never expose the mutable combat plan.
	if state==State.WINDUP and timer>0 and health.alive() and not attack_plan.is_empty():
		info["cast"] = {"remaining":timer,"duration":_windup_duration,"plan":attack_plan.duplicate()}
	return info


# Session-only V2 snapshot: no attack plan, target, timers or status effects
# cross scene boundaries. An interrupted pending boss pulse is re-armed.
func v2_survivor_state()->Dictionary:
	if not health.alive():return {}
	return {"hp":health.current,"maxHp":health.maximum,"shield":shield_remaining,"shieldMax":shield_capacity,"phase":phase_stage,"pulse":_phase_pulse_pending or _phase_pulse_attack,"position":global_position}

static func validate_v2_survivor(row:Dictionary,hp_max:int,boss_actor:bool,shield_actor:bool)->bool:
	if row.size()!=7 or not row.get("hp") is int or not row.get("maxHp") is int or row.maxHp!=hp_max or row.hp<1 or row.hp>hp_max:return false
	if not row.get("phase") is int or row.phase<0 or row.phase>3 or not row.get("pulse") is bool:return false
	if boss_actor:
		if row.phase!=phase_for_health(row.hp,hp_max) or (row.pulse and row.phase!=3):return false
	elif row.phase!=0 or row.pulse:return false
	var cap:=maxi(1,roundi(float(hp_max)*.1)) if boss_actor and row.phase==3 else (maxi(1,roundi(float(hp_max)*.5)) if shield_actor and not boss_actor else 0)
	if not row.get("shield") is int or not row.get("shieldMax") is int or row.shieldMax!=cap or row.shield<0 or row.shield>cap:return false
	return row.get("position") is Vector3 and row.position.is_finite()

func restore_v2_survivor(row:Dictionary)->bool:
	if not is_node_ready() or not health.alive() or not validate_v2_survivor(row,health.maximum,boss,shield_enabled):return false
	health.current=row.hp
	health.changed.emit(health.current,health.maximum)
	phase_stage=row.phase
	shield_capacity=row.shieldMax
	shield_remaining=row.shield
	if shield_remaining>0:_show_shield()
	elif is_instance_valid(_shield_ring):_shield_ring.hide()
	_phase_pulse_pending=row.pulse
	_phase_pulse_attack=false
	global_position=row.position
	_ground_body()
	return true

func _ground_body() -> void:
	if not is_equal_approx(position.y,GROUND_Y):
		position.y = GROUND_Y
	velocity.y = 0.0

func _ready() -> void:
	# Crowded capsules are obstacles, not moving platforms or ramps.
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	axis_lock_linear_y = true
	platform_floor_layers = 0
	platform_wall_layers = 0
	platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	_ground_body()
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	add_to_group("enemies")
	add_child(health)
	if boss:elite_affixes.clear()
	var factors:=EliteAffixes.factors(elite_affixes)
	var hp:int=roundi(encounter_profile.health) if not encounter_profile.is_empty() else (220 if boss else 56)
	health.setup(roundi(float(hp)*float(factors.health)))
	if creature_content.get("wanderingBoss",false):health.setup(health.maximum*3)
	_setup_shield()
	health.defeated.connect(_defeat)
	if boss:
		damage_amount = 25
		reach = 2.8
		move_speed = 1.8
	if not encounter_profile.is_empty(): damage_amount = maxi(1,roundi(encounter_profile.damage))
	damage_amount=maxi(1,roundi(float(damage_amount)*float(factors.damage)))
	move_speed*=float(factors.speed)
	var h := 2.5 if boss else 1.6
	var r := 0.65 if boss else 0.35
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = r
	capsule.height = h
	collider.shape = capsule
	collider.position.y = h * 0.5
	add_child(collider)
	add_child(visual)
	add_child(feedback)
	var asset := "res://assets/models/rey_esqueleto.gltf" if boss else "res://assets/models/esqueleto.gltf"
	var tint := Color("#ad6552") if boss else Color("#c6c0a0")
	var source_front_x := true
	var model_scale := 1.0
	display_name = "Guardián de entrenamiento" if boss else "Esqueleto"
	if not creature_content.is_empty():
		var creature := Creatures.get_creature(creature_content.creatureId)
		display_name = creature_content.get("name",creature.name)
		tint = Color(creature_content.tint)
		match creature_content.modelKey:
			"skeleton": asset = "res://assets/models/esqueleto.gltf"
			"skeleton_king": asset = "res://assets/models/rey_esqueleto.gltf"
			_: asset = ""
		var record:=Assets.creature_asset(creature_content.creatureId)
		if record.get("available",false) and ResourceLoader.exists(record.resourcePath): asset=record.resourcePath
		# Art upgrade only. Existing catalog, combat/collision/loot stay canonical.
		if creature_content.creatureId == "frost-golem" and ResourceLoader.exists("res://assets/edran_world_detail/frost_guardian.glb"):
			asset = "res://assets/edran_world_detail/frost_guardian.glb"
	# Preserve existing working models; fill missing regular-family art from D.
		if asset.is_empty() and not boss:
			if _presentation_registry==null: _presentation_registry=CreaturePresentation.new()
			var lod := 1 if roaming_spawn(str(get_meta("region_spawn_id",""))) else 0
			var presentation: Dictionary = _presentation_registry.resolve(str(creature_content.creatureId),lod)
			if not presentation.is_empty():
				asset=presentation.resourcePath
				source_front_x=bool(presentation.sourceFrontX)
				model_scale=float(presentation.scale)
	var spawn_id:String=str(get_meta("region_spawn_id",""))
	if not spawn_id.is_empty():damage_channel=Elements.channel(str(creature_content.get("creatureId","")))
	if creature_content.get("wanderingBoss",false):display_name+=" · Jefe errante"
	elif spawn_id.begins_with("summon/"):display_name+=" · Esbirro"
	elif has_meta("region_spawn_id") and not boss and preload("res://scripts/integration/region_summon_ledger.gd").eligible(spawn_id,str(creature_content.get("creatureId",""))):display_name+=" · Invocador"
	_setup_leader()
	var affix_text:=EliteAffixes.label(elite_affixes)
	if not affix_text.is_empty():
		_affix_label=Label3D.new()
		_affix_label.text=affix_text
		_affix_label.position.y=2.05
		_affix_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		_affix_label.font_size=27
		_affix_label.outline_size=8
		_affix_label.pixel_size=.008
		_affix_label.modulate=Color("#f4ce79")
		add_child(_affix_label)
		preload("res://scripts/bestiary_c/pack_labels.gd").register(_affix_label)
	attack_spec = Attacks.spec(str(creature_content.get("patternId","")),boss)
	_family=EnemyMotion.family(str(creature_content.get("creatureId","")),boss)
	reach = attack_spec.range
	if not spawn_id.is_empty() and ((boss and phases_enabled) or creature_content.get("wanderingBoss",false)):
		var steps := GuardianSteps.new()
		if steps.configure(spawn_id,creature_content,boss and phases_enabled):
			_guardian_steps = steps
	elif "/roam/" in spawn_id and not boss and not has_meta("campaign_elite_id"):
		var order := PackTactics.new()
		if order.configure(spawn_id,creature_content,regional_leader):
			_pack_tactics = order
	# The new meshes carry their own helmets and crowns. Keep the rank
	# markers from BeastArt and the entire prior look if art is unavailable.
	asset = Bestiary.resolve(asset)
	visual.setup(asset,tint,r,h,source_front_x)
	_motion_style = FieldMotion.group(_family)
	if is_instance_valid(visual.model): visual.model.scale*=model_scale
	# Preserve imported models; an original lightweight silhouette replaces
	# the generic capsule only for missing regular-creature art.
	if not boss and not creature_content.is_empty() and visual.model==null:
		if Silhouette.build(visual,str(creature_content.creatureId),tint): visual.fallback.hide()
	_crest = BeastArt.dress(visual, visual.model, asset, boss, regional_leader, not elite_affixes.is_empty())
	if _crest != null:
		_crest_height = _crest.position.y
	telegraph = MeshInstance3D.new()
	telegraph.material_override=Attacks.telegraph_material()
	telegraph.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(telegraph)
	telegraph.top_level = true
	telegraph.hide()

# A geometric warning only. Resolve damage exclusively through _resolve_attack.
func warning_at(point: Vector3) -> Dictionary:
	if state != State.WINDUP or timer <= 0 or not Attacks.contains(attack_plan, point):
		return {}
	return {"remaining": timer, "duration": _windup_duration, "shape": attack_plan.shape,
		"pulse": _phase_pulse_attack, "source": display_name}

func _prepare_strike(pulse: bool) -> void:
	var style: Array = EnemyMotion.PULSE if pulse else EnemyMotion.STYLES[_family]
	_gesture=style[0]
	_follow_through=0.0
	EnemyMotion.play(visual,_gesture,timer)
	var zone := get_parent()
	if zone==null or not is_inside_tree(): return
	if not is_instance_valid(_attack_art):
		if zone.has_meta(EnemyFX.ACTIVE):
			_attack_art=zone.get_meta(EnemyFX.ACTIVE) as EnemyFX
		if not is_instance_valid(_attack_art):
			_attack_art=EnemyFX.new()
			zone.add_child(_attack_art)
			zone.set_meta(EnemyFX.ACTIVE,_attack_art)
	_attack_art.arm(self,attack_plan,timer,style)

func _reset_strike() -> void:
	if is_instance_valid(_attack_art): _attack_art.cancel(self)
	_follow_through=0.0
	_gesture=""
	visual.position=Vector3.ZERO
	visual.rotation.x=0
	visual.rotation.z=0

func _begin_attack() -> void:
	state = State.WINDUP
	timer = attack_spec.windup
	_windup_duration = timer
	attack_plan = Attacks.plan(attack_spec,global_position,target.global_position)
	heading = attack_plan.forward
	Attacks.visualize(telegraph,attack_plan)
	if boss or encounter_profile.get("archetype","") == "élite":
		presentation_event.emit("boss_warning" if boss else "elite_warning",global_position,heading)
	_prepare_strike(false)

func _resolve_attack() -> bool:
	telegraph.hide()
	var hit := false
	if is_instance_valid(target) and target.health.alive() and Attacks.contains(attack_plan,target.global_position) and Combat.clear_path(self,target):
		if float(damage_channel.fraction)>0.0 and target.has_method("receive_elemental_hit"):
			hit=target.receive_elemental_hit(effective_damage(),float(damage_channel.fraction))
		else:
			hit = target.receive_hit(effective_damage())
	if not attack_plan.is_empty():
		_follow_through=.32*_windup_duration
		if is_instance_valid(_attack_art):
			_attack_art.release(self,hit,target.global_position if hit and is_instance_valid(target) else Vector3.ZERO)
	attack_plan = {}
	state = State.RECOVERY
	timer = 1.2 if _phase_pulse_attack else attack_spec.recovery
	if _guardian_steps!=null and not _phase_pulse_attack and not _phase_pulse_pending and skill_stun<=0:
		_guardian_steps.after_strike(self,heading,effective_move_speed(),hit)
	_phase_pulse_attack=false
	if _pack_tactics!=null and skill_stun<=0 and is_instance_valid(target) and target.health.alive():
		var gap := target.global_position-global_position
		gap.y = 0
		_pack_tactics.after_attack(self,gap,effective_move_speed(),hit)
	return hit

## Only Arena calls this at the regional population tick. Hysteresis keeps
## distant idle bodies from scheduling physics every frame. Keep collision,
## group membership and node identity so targeting, site events and receipts
## still refer to exactly the same actor. Never sleep a pending attack/status.
func update_region_dormancy(observer: Vector3) -> bool:
	if not has_meta("region_spawn_id") or not health.alive(): return false
	var delta := observer-global_position
	delta.y=0.0
	var distance_squared := delta.length_squared()
	var busy := state not in [State.IDLE,State.CHASE] or not attack_plan.is_empty() or skill_slow>0.0 or skill_stun>0.0 or skill_mark>0.0
	if _region_dormant:
		if busy or distance_squared<=REGION_WAKE_DISTANCE*REGION_WAKE_DISTANCE:
			_wake_region_actor()
		return _region_dormant
	# Do not take ownership of a physics callback disabled by another system.
	if boss or busy or not is_physics_processing() or distance_squared<=REGION_SLEEP_DISTANCE*REGION_SLEEP_DISTANCE:
		return false
	_region_dormant=true
	if _guardian_steps!=null: _guardian_steps.reset()
	if _pack_tactics!=null: _pack_tactics.reset()
	_reset_strike()
	_vamp_elapsed=0.0
	if is_instance_valid(_affix_label):_affix_label.hide()
	_regional_engaged=false
	state=State.IDLE
	velocity=Vector3.ZERO
	visual.play("idle")
	if visual.animation_player!=null: visual.animation_player.active=false
	set_physics_process(false)
	return true

func region_dormant() -> bool:
	return _region_dormant

func _wake_region_actor() -> void:
	if not _region_dormant: return
	_ground_body()
	_region_dormant=false
	if not health.alive(): return
	if is_instance_valid(_affix_label):_affix_label.show()
	set_physics_process(true)
	if visual.animation_player!=null: visual.animation_player.active=true

func receive_hit(amount: int) -> bool:
	_wake_region_actor()
	if amount<=0 or not health.alive() or health.invulnerable:return false
	var applied:=roundi(amount*1.3) if skill_mark>0 else amount
	if shield_remaining>0:
		var absorbed:=mini(applied,shield_remaining)
		shield_remaining-=absorbed
		applied-=absorbed
		feedback.damage_number(absorbed,Color("#93c5fd"),2.4)
		if shield_remaining==0:
			if is_instance_valid(_shield_ring):_shield_ring.hide()
			feedback.combat_text("Escudo roto",Color("#93c5fd"),2.65)
		shield_changed.emit(shield_remaining)
	if applied>0:
		var before:int=health.current
		if not health.damage(applied):return false
		feedback.damage_number(before-health.current,Color("#f0cd8a"),3.0 if boss else 2.0)
		_advance_boss_phase()
		if health.alive():
			_recoil = .12
	if has_meta("region_spawn_id") and not boss:
		if is_instance_valid(target):alert_region(target.global_position)
		regional_hit.emit(self)
	return true

func _defeat() -> void:
	if _guardian_steps!=null: _guardian_steps.reset()
	if _crest != null:
		_crest.hide()
	_reset_strike()
	_vamp_elapsed=0.0
	if is_instance_valid(_affix_label):_affix_label.hide()
	_phase_pulse_pending=false
	_phase_pulse_attack=false
	if is_instance_valid(_leader_ring):_leader_ring.hide()
	_aura_source=null
	if is_instance_valid(_shield_ring):_shield_ring.hide()
	_region_dormant=false
	_regional_engaged=false
	visual.set_selected(false)
	state = State.DEAD
	attack_plan = {}
	velocity = Vector3.ZERO
	telegraph.hide()
	if visual.animation_player != null: visual.animation_player.active = true
	visual.play("defeat", true)
	collision_layer = 0
	collision_mask = 0
	defeated.emit(self)
	get_tree().create_timer(1.5, false).timeout.connect(queue_free)

# Optional approach for visible targets. Occluded actors keep pathfinding.
func _idle_motion(delta: float) -> Vector3:
	if _guardian_steps!=null and skill_stun<=0:
		var pace := minf(1.0,effective_move_speed())*(.4 if skill_slow>0 else 1.0)
		var motion := _guardian_steps.idle(self,delta,pace)
		if not motion.is_zero_approx(): heading = motion.normalized()
		return motion
	return Vector3.ZERO

func _open_approach(offset: Vector3) -> Vector3:
	if _guardian_steps!=null:
		return _guardian_steps.approach(self,offset,reach)
	if _pack_tactics!=null:
		return _pack_tactics.approach(self,offset,target.velocity,reach)
	return offset

func _recovery_motion() -> Vector3:
	return _pack_tactics.recovery() if _pack_tactics!=null else Vector3.ZERO

func _pose(delta: float) -> void:
	# Local angles on the presentation parent preserve animation tracks,
	# heading, the committed floor shape and the collision body.
	_recoil = maxf(0, _recoil-delta)
	var charge := 0.0
	var pose := Vector3.ZERO
	var rise := 0.0
	if state==State.WINDUP or _follow_through>0:
		var duration := maxf(.001,_windup_duration)
		charge=clampf(1.0-timer/duration,0,1) if state==State.WINDUP else 1.32-_follow_through/duration
		pose=EnemyMotion.gesture(_gesture,charge)
		rise=EnemyMotion.rise(_gesture,charge)
		_follow_through=maxf(0,_follow_through-delta)
	if _recoil>0: pose.x-=(.048 if boss else .125)*sin(PI*_recoil/.12)
	if skill_stun>0: pose=Vector3(.185,0,0)
	visual.rotation.x=move_toward(visual.rotation.x,pose.x,delta*6.4)
	visual.rotation.z=move_toward(visual.rotation.z,pose.y,delta*6.4)
	visual.position=heading*pose.z+Vector3.UP*rise
	if _crest != null:
		_crest.position.y = _crest_height + .16*sin(PI*minf(1.0,charge))

func _physics_process(delta: float) -> void:
	if state == State.DEAD: return
	_ground_body()
	if not is_instance_valid(target) or not target.health.alive():
		if _pack_tactics!=null: _pack_tactics.reset()
		if _guardian_steps!=null: _guardian_steps.reset()
		# An interrupted chase can lose the target before the first gesture.
		velocity = Vector3.ZERO
		if state != State.IDLE or not _gesture.is_empty() or not visual.position.is_zero_approx():
			_reset_strike()
			visual.play("idle")
		_vamp_elapsed=0.0
		_phase_pulse_attack=false
		telegraph.hide()
		attack_plan = {}
		_regional_engaged=false
		state = State.IDLE
		return
	skill_slow=maxf(0,skill_slow-delta)
	skill_stun=maxf(0,skill_stun-delta)
	skill_mark=maxf(0,skill_mark-delta)
	var offset: Vector3 = target.global_position - global_position
	offset.y = 0
	var distance := offset.length()
	if _pack_tactics!=null:
		if distance>REGION_RETAIN_DISTANCE or skill_stun>0:
			_pack_tactics.reset()
		elif state!=State.IDLE or distance<=REGION_ACQUIRE_DISTANCE or _regional_engaged:
			_pack_tactics.tick(delta,target.get_instance_id())
	if _guardian_steps!=null:
		if skill_stun>0 or _phase_pulse_attack or _phase_pulse_pending:
			_guardian_steps.reset()
		elif distance<=REGION_RETAIN_DISTANCE and (distance<=REGION_ACQUIRE_DISTANCE or _regional_engaged):
			_guardian_steps.engage(target.get_instance_id(),delta)
		elif state!=State.IDLE:
			_guardian_steps.reset()
	_tick_vampiric(delta,distance)
	# Leave ongoing attacks/status timers intact, but skip distant idle actors.
	if has_meta("region_spawn_id") and distance > 32 and state in [State.IDLE,State.CHASE]:
		_regional_engaged=false
		state = State.IDLE
		velocity = Vector3.ZERO
		visual.play("idle")
		if visual.animation_player != null: visual.animation_player.active = false
		return
	if visual.animation_player != null and not visual.animation_player.active:
		visual.animation_player.active = true
	var desired := Vector3.ZERO
	match state:
		State.IDLE, State.CHASE:
			if _phase_pulse_pending and distance<=6.0 and Combat.clear_path(self,target):
				_begin_phase_pulse()
			elif not regional_pursuit(distance):
				state = State.IDLE
				desired = _idle_motion(delta)
				FieldMotion.play(visual,_motion_style,not desired.is_zero_approx())
			elif distance <= reach and Combat.clear_path(self, target):
				_begin_attack()
			else:
				state = State.CHASE
				var pursuit := offset
				if path_provider.is_valid() and not Combat.clear_path(self,target):
					pursuit = path_provider.call(global_position,target.global_position)-global_position
					pursuit.y = 0
				else:
					pursuit = _open_approach(offset)
				if pursuit.length_squared() > .0001: heading = pursuit.normalized()
				desired = pursuit.normalized() * effective_move_speed() * (.4 if skill_slow>0 else 1.0)
				FieldMotion.play(visual,_motion_style,true)
		State.WINDUP:
			timer -= delta
			if timer <= 0:
				_resolve_attack()
		State.RECOVERY:
			var step := _recovery_motion()
			if _guardian_steps!=null and _follow_through<=0:
				step = _guardian_steps.recovery(self,timer,delta)
			if not step.is_zero_approx() and skill_stun <= 0:
				desired = step * (.4 if skill_slow > 0 else 1.0)
				FieldMotion.play(visual,_motion_style,true)
			elif visual.current_clip == "walk":
				FieldMotion.play(visual,_motion_style,false)
			timer -= delta
			if timer <= 0:
				state = State.CHASE
				FieldMotion.play(visual,_motion_style,false)
	if state == State.WINDUP or _follow_through>0 or _recoil>0 or skill_stun>0 or visual.rotation.x!=0 or visual.rotation.z!=0 or visual.position!=Vector3.ZERO or _crest!=null:
		_pose(delta)
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(heading.x, heading.z), minf(1, delta * 12))
	if skill_stun>0: desired=Vector3.ZERO
	velocity = Vector3(desired.x,0.0,desired.z)
	move_and_slide()
	_ground_body()
