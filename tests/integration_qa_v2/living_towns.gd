extends SceneTree
## Run on the imported candidate. No inventory, economy or save operations.
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Life = preload("res://scripts/towns_c/town_life.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const Layout = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	for key in Roster.FIXED:
		Citizen.fixed(stage,key,Vector3.ZERO,0)
		var actor := stage.get_child(-1)
		_check(actor.find_children("*","MeshInstance3D",true,false).size()==16,key+" parts")
		_check(actor.find_children("*","CollisionObject3D",true,false).is_empty(),key+" visual only")
	_check(stage.get_child_count()==22,"fixed identities")
	stage.free()
	for zone in Layout.HUBS:
		for world_seed in [0,42,4294967295]:
			var view := View.new()
			var directory := Directory.new()
			var raw := Layout.generate_hub(zone,world_seed)
			_check(view.configure_v2(raw),"projection "+zone)
			directory.configure(view,"",Directory.LABELS.keys())
			var measured := Streets.hub_routes(view,directory)
			_check(measured.size()==11,"routes "+zone)
			view.free()
	var life := Life.new()
	root.add_child(life)
	var routes := []
	for line in Streets.REFUGE:
		routes.append([line[0],Streets.stops(line,Vector3.ZERO)])
	life.populate(routes,17)
	_check(life.get_child_count()==9,"population")
	var speakers := {}
	var movers := {}
	for tick in 500:
		life._process(.05)
		var talking := 0
		for child in life.get_children():
			var local := child as Citizen
			local._process(.05)
			if local.speaking:
				talking += 1
				speakers[local] = true
				_check(local.walking==0 and not local.listening,"speech state")
			if local.walking>0:
				movers[local] = true
			_check(local.position.is_finite(),"position")
		_check(talking<=3,"one voice in each group")
	_check(speakers.size()>=6 and movers.size()==9,"turns and departures")
	life.free()
	print("GODOT-076C failures ",failures)
	quit(1 if failures else 0)
