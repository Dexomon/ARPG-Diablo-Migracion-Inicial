extends SceneTree
const Signs = preload("res://scripts/presentation_v2/services/service_sign.gd")
const Stations = preload("res://scripts/presentation_v2/services/service_station.gd")
const Probe = preload("res://scripts/presentation_v2/services/population_probe.gd")
var checks := 0
var failures := 0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var signs := Signs.new()
	var stations := Stations.new()
	for biome in ["forest","ash","frost","citadel","abyss"]:
		for id in Signs.LABELS:
			var row := signs.describe(id,biome)
			check(not row.is_empty(),"known service")
			for reduced in [false,true]:
				var node := signs.build(id,biome,reduced)
				check(node != null,"sign")
				if node == null: continue
				root.add_child(node)
				check(node.get_meta("serviceId")==id,"identity")
				check(not node.get_meta("iconFallback"),"imported SVG")
				for child in node.get_children(): check(not child is CollisionObject3D,"presentation only")
				node.free()
	for biome in ["forest","ash","frost","citadel","abyss"]:
		for id in ["herrero-equipment","mercader-shop"]:
			for reduced in [false,true]:
				var station := stations.build(id,biome,reduced)
				check(station != null,"station")
				if station == null: continue
				root.add_child(station)
				check(station.get_meta("decorativeOnly"),"station presentation")
				check(station.get_meta("serviceId")==id,"station identity")
				check(station.get_child_count()>8,"station geometry")
				for child in station.get_children(): check(not child is CollisionObject3D,"station no collision")
				station.free()
	stations.clear()
	check(stations.describe("joyero-gems","forest").is_empty(),"station allowlist")
	check(signs.build("../shop","forest")==null,"allowlist")
	check(signs.build("mercader-shop","unknown")==null,"biome")
	for count in [32,64,128,256]:
		for logical in [640,832]:
			for dormant in [0,64,logical-count]:
				var snapshot := Probe.fixture(logical,count,dormant)
				check(not snapshot.is_empty(),"fixture")
				check(Probe.from_provider(func(): return snapshot)==snapshot,"provider")
				var copy := snapshot.duplicate()
				copy.remaining+=1
				check(Probe.validate(copy).is_empty(),"conservation")
				copy=snapshot.duplicate()
				copy.balanced=false
				check(Probe.validate(copy).is_empty(),"flag")
				copy=snapshot.duplicate()
				copy.active=1.5
				check(Probe.validate(copy).is_empty(),"type")
	check(Probe.fixture(640,256,600).is_empty(),"overflow")
	check(Probe.from_provider(Callable()).is_empty(),"missing provider")
	signs.clear()
	print("SERVICE_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
