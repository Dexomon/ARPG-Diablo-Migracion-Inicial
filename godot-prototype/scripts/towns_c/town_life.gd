extends Node3D
## One owner per loaded refuge. No colliders, interactables, saved state or shared RNG.
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Local = preload("res://scripts/integration_c/encargo_citizen.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const SPACING := [
	[Vector3.ZERO],
	[Vector3(-.68,0,.29),Vector3(.68,0,-.29)],
	[Vector3(-.79,0,.48),Vector3(.79,0,.48),Vector3(0,0,-.89)]
]

class Company:
	var members: Array[Node3D] = []
	var path := PackedVector3Array()
	var index := 0
	var center := Vector3.ZERO
	var speed := 0.0
	var wait := 0.0
	var turn := 0.0
	var speaker := 0

var _groups: Array[Company] = []
var _random := RandomNumberGenerator.new()
var _looks := {}
var _hero: Node3D

func populate(routes: Array, visit_seed: int = -1, pool: Array = [], district_seed: int = -1) -> void:
	if not _groups.is_empty():
		return
	if visit_seed < 0:
		_random.randomize()
	else:
		_random.seed = visit_seed
	# In campaign, keep clothing stable between visits while paths keep moving.
	var wardrobe := _random
	if district_seed>=0:
		wardrobe = RandomNumberGenerator.new()
		wardrobe.seed = district_seed
	var ordinal := 0
	for row in routes:
		var group := Company.new()
		group.path = row[1].duplicate()
		if _random.randi()%2 == 1:
			group.path.reverse()
		group.center = group.path[0]
		group.speed = _random.randf_range(1.12,1.72)
		for i in row[0]:
			var actor: Citizen = Citizen.new() if pool.is_empty() else Local.new()
			var profile := Roster.resident(wardrobe)
			for attempt in 12:
				if not _looks.has(profile.slice(0,10)):
					break
				profile = Roster.resident(wardrobe)
			_looks[profile.slice(0,10)] = true
			var sex_key := Citizen.CivilianKit.neighbor(wardrobe.seed,ordinal)
			if actor is Local:
				(actor as Local).dress_local(profile,pool[ordinal%pool.size()],wardrobe.randi_range(0,23),sex_key)
			else:
				actor.dress(profile,"",sex_key)
			ordinal += 1
			var offset: Vector3 = SPACING[row[0]-1][i]
			actor.position = group.center + offset
			actor.rotation.y = atan2(-offset.x,-offset.z)
			group.members.append(actor)
			add_child(actor)
		_groups.append(group)
		if row[0] > 1:
			_rest(group)

func _rest(group: Company) -> void:
	group.wait = _random.randf_range(5.0,10.0) if group.members.size()>1 else _random.randf_range(1.1,3.3)
	group.speaker = _random.randi()%group.members.size()
	group.turn = _random.randf_range(1.4,2.4)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group("player") as Node3D
	var dt := minf(.12,delta)
	for group in _groups:
		_step(group,dt)

func _step(group: Company, dt: float) -> void:
	var resting := group.wait > 0
	var count := group.members.size()
	var target := group.path[(group.index+1)%group.path.size()]
	var heading := group.center.direction_to(target)
	var pace := 0.0
	if resting:
		group.wait -= dt
		group.turn -= dt
		if group.turn <= 0:
			group.speaker = (group.speaker+1)%count
			group.turn = _random.randf_range(1.45,2.6)
	else:
		pace = group.speed
		group.center = group.center.move_toward(target,dt*pace)
		if group.center.is_equal_approx(target):
			group.index = (group.index+1)%group.path.size()
			_rest(group)
	for i in count:
		var actor := group.members[i] as Citizen
		var offset: Vector3 = SPACING[count-1][i]
		var goal := group.center+offset
		var talking := resting and count>1
		var look := -offset if talking else heading
		if resting and count==1:
			look = heading.rotated(Vector3.UP,.78*sin(group.wait*1.9))
		# Yield visually without changing the player's trajectory or a service radius.
		if is_instance_valid(_hero) and _hero.is_inside_tree():
			var away := goal-to_local(_hero.global_position)
			away.y = 0
			if away.length_squared() < 1.15:
				goal += away.normalized()*minf(.42,1.08-away.length())
		actor.position = actor.position.move_toward(goal,dt*(group.speed+1.5))
		actor.rotation.y = lerp_angle(actor.rotation.y,atan2(look.x,look.z),minf(1,dt*6))
		actor.walking = pace
		actor.speaking = talking and group.speaker==i
		actor.listening = talking and group.speaker!=i
