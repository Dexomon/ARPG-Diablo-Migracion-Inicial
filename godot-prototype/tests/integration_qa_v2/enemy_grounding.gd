extends SceneTree
## Diagnostic for A. Run this same file before and after the fix. The crowd
## phase never injects motion. The adversarial phase is reported separately.
const Mob = preload("res://scripts/enemy.gd")
const Catalog = preload("res://scripts/encounter_core/creature_catalog.gd")
const Scatter = preload("res://scripts/expeditions_c/pack_scatter.gd")
const EPS := .006

class Bait:
	extends CharacterBody3D
	var health = preload("res://scripts/health.gd").new()
	var hits := 0

	func _ready() -> void:
		collision_layer = 2
		collision_mask = 1 | 4
		add_child(health)
		var capsule := CapsuleShape3D.new()
		capsule.height = 1.8
		capsule.radius = .38
		var shape := CollisionShape3D.new()
		shape.shape = capsule
		shape.position.y = .9
		add_child(shape)

	func receive_hit(_amount: int) -> bool:
		hits += 1
		return true

var checks := 0
var failures := 0
var samples := 0
var warnings := 0
var peak_y := 0.0
var peak_visual := 0.0
var peak_speed := 0.0

func _initialize() -> void:
	_run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		if failures <= 8:
			push_error(message)

func _box(zone: Node3D, center: Vector3, size: Vector3) -> void:
	var floor_body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	floor_body.position = center
	floor_body.add_child(collider)
	zone.add_child(floor_body)

func _spawn(zone: Node3D, bait: Bait, point: Vector3, key: String, i: int) -> Mob:
	var mob := Mob.new()
	var content := Catalog.get_creature(key)
	assert(not content.is_empty(),key)
	content.creatureId = key
	mob.creature_content = content
	mob.boss = content.archetypes.has("jefe")
	mob.target = bait
	mob.set_meta("region_spawn_id","qa/f0/roam/000/%d"%i)
	mob.position = point
	zone.add_child(mob)
	return mob

func _sample(mob: Mob) -> void:
	samples += 1
	peak_y = maxf(peak_y,absf(mob.position.y))
	peak_visual = maxf(peak_visual,absf(mob.visual.position.y))
	peak_speed = maxf(peak_speed,absf(mob.velocity.y))
	_check(mob.global_position.is_finite() and absf(mob.position.y) <= EPS,"feet "+str(mob.position))
	_check(absf(mob.velocity.y)<.001,"vertical carry "+str(mob.velocity))
	_check(absf(mob.visual.position.y)<=.381,"unbounded local rise")
	if mob.telegraph.visible:
		warnings += 1
		_check(absf(mob.telegraph.global_position.y-.035)<.001,"telegraph left its plane")
		_check(mob.state==Mob.State.WINDUP and not mob.attack_plan.is_empty(),"orphan warning")

func _report(label: String) -> void:
	print("GROUND ",label," samples=",samples," maxBodyY=",peak_y," maxVisualY=",peak_visual,
		" maxVy=",peak_speed," warnings=",warnings)
	samples = 0
	warnings = 0
	peak_y = 0
	peak_speed = 0
	peak_visual = 0

func _crowd() -> void:
	var zone := Node3D.new()
	root.add_child(zone)
	_box(zone,Vector3(0,-.25,0),Vector3(160,.5,160))
	var bait := Bait.new()
	bait.position = Vector3(64,0,0)
	zone.add_child(bait)
	var members: Array[Mob] = []
	var ids := ["forest-wolf","forest-archer","forest-goblin","forest-spider","forest-bat","forest-cultist"]
	var offsets := Scatter.new(42,"f0/ground").scatter(30,9.0,{Vector2i.ZERO:true})
	_check(offsets.size()==30,"complete pack")
	for i in offsets.size():
		var p := offsets[i]
		var mob := _spawn(zone,bait,Vector3(p.x,.1,p.y),ids[i%ids.size()],i)
		_check(mob.update_region_dormancy(bait.position),"far sleep")
		members.append(mob)
	await physics_frame
	bait.position = Vector3(14,0,0)
	for mob in members:
		_check(not mob.update_region_dormancy(bait.position),"near wake")
	var initial: Vector3 = members.front().global_position
	for frame in 300:
		if frame==65:
			bait.position = Vector3(5,0,0)
		if frame==175:
			bait.position = Vector3(5,0,2)
		await physics_frame
		for mob in members:
			_sample(mob)
	_check(initial.distance_to(members.front().global_position)>.05,"crowd can advance")
	_check(warnings>0 and bait.hits>0,"warnings and impacts observed")
	_report("crowd")
	zone.free()

func _adversarial() -> void:
	var zone := Node3D.new()
	root.add_child(zone)
	_box(zone,Vector3(0,-.25,0),Vector3(100,.5,100))
	_box(zone,Vector3(0,1,-6),Vector3(.4,2,5))
	var bait := Bait.new()
	bait.position = Vector3(1.35,0,0)
	zone.add_child(bait)
	var close := _spawn(zone,bait,Vector3(0,.1,0),"forest-goblin",0)
	var blocked := _spawn(zone,bait,Vector3(-3,.1,-6),"forest-wolf",1)
	var king := _spawn(zone,bait,Vector3(-4,.1,3),"forest-rey-esqueleto",2)
	var saved := close.v2_survivor_state()
	saved.position = Vector3(0,1.75,0)
	var untouched := saved.duplicate(true)
	_check(close.restore_v2_survivor(saved) and saved==untouched,"restore input")
	_check(close.health.current==saved.hp and close.position.x==saved.position.x and close.position.z==saved.position.z,"restore XZ and HP")
	close.velocity.y = 16.0
	king.velocity.y = 24.0
	for frame in 220:
		if frame==15:
			bait.position = Vector3(3,0,-6)
		if frame==100:
			blocked.position.y = 5.0
			blocked.velocity.y = -40.0
		await physics_frame
		for mob in [close,blocked,king]:
			_sample(mob)
		_check(blocked.position.x<0,"crossed the wall")
	_check(warnings>0,"injected actor still attacks")
	_report("injected")
	zone.free()

func _run() -> void:
	await _crowd()
	await _adversarial()
	print("ENEMY_GROUNDING ",checks-failures,"/",checks)
	quit(1 if failures else 0)
