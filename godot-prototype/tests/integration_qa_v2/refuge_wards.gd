extends SceneTree
## Run in the assembled and imported project. Never uses campaign checkpoints.
const Refuge = preload("res://scripts/world/refuge_view.gd")
const Start = preload("res://scenes/refuge_start.tscn")
var failures := 0
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(what)

func _move(player: CharacterBody3D, pos: Vector3) -> void:
	player.global_position = pos + Vector3.UP*.1
	player.velocity = Vector3.ZERO
	await physics_frame

func _run() -> void:
	var arena = Start.instantiate()
	arena.checkpoints_enabled = false
	root.add_child(arena)
	current_scene = arena
	await physics_frame
	var player: CharacterBody3D = arena.player
	if not arena.calibrated or not arena.in_refuge or not is_instance_valid(player) or not is_instance_valid(arena.refuge_view):
		_check(false,"actual calibrated campaign starts in refuge")
		quit(1)
		return
	var inventory = arena.inventory
	var wallet: int = arena.workshop.wallet_gold()
	var xp: int = player.progression.snapshot().totalXp
	var start: Node3D = arena.refuge_view
	_check(start.get_node("StreetLife").get_child_count()==9,"residents")
	_check(start.get_node("QuarterLife").get_child_count()==10,"new residents")
	for key in Refuge.LOCATIONS:
		var point: Vector3 = Refuge.LOCATIONS[key]
		await _move(player,point)
		_check(arena.refuge_view.nearby(player)==("" if key=="training" else key),"reachable "+key)
	for key in Refuge.Plan.ROOMS:
		var town: Node3D = arena.refuge_view
		var facade := town.get_node("FortifiedRefuge").find_child(key,true,false) as MeshInstance3D
		var porch: Vector3 = Refuge.LOCATIONS[key]
		_check(facade!=null and facade.global_position.is_equal_approx(porch-Vector3.BACK*1.45),"door "+key)
		var ring: MeshInstance3D = arena.refuge_view._rings[key]
		_check(ring.position.is_equal_approx(porch+Vector3.UP*.12),"circle "+key)
		await _move(player,porch+Vector3.RIGHT*1.55)
		_check(arena.refuge_view.nearby(player)!=key,"side rejected "+key)
		await _move(player,porch+Vector3.BACK*.8)
		if not arena._interact() or arena.interior_view==null:
			_check(false,"enter "+key)
			break
		await physics_frame
		var room = arena.interior_view
		_check(room.layout.id==key and room.nearby(player).is_empty(),"free landing "+key)
		for id in room.markers:
			var npc: Node3D = room.markers[id]
			await _move(player,npc.global_position+Vector3.BACK)
			if room.nearby(player)!=id:
				for side in [Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT]:
					await _move(player,npc.global_position+side)
					if room.nearby(player)==id: break
			var reachable: bool = room.nearby(player)==id
			_check(reachable,"unobstructed service "+id)
			if reachable:
				_check(arena._interact() and paused and arena.campaign_panel.panel.visible,"real dialogue "+id)
				arena._close_panels()
				_check(not paused and not player.inventory_open,"dialogue returns control "+id)
		await _move(player,room.exit_marker.global_position)
		if not arena._interact() or not arena.in_refuge:
			_check(false,"exit "+key)
			break
		await physics_frame
		_check(player.global_position.distance_to(porch)<.32,"same door "+key)
	_check(arena.inventory==inventory and arena.player==player and arena.workshop.wallet_gold()==wallet and player.progression.snapshot().totalXp==xp,"interior visits preserve character, inventory, currency and XP")
	_check(not arena.save_character(),"test never writes campaign save")
	print("REFUGE_QUARTERS: ",checks-failures,"/",checks,"; failures: ",failures)
	quit(1 if failures else 0)
