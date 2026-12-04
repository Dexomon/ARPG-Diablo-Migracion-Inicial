extends SceneTree
const View := preload("res://scripts/world_presentation_view/view.gd")
const Gen := preload("res://scripts/region_core/region_generator.gd")
const Regions := preload("res://scripts/region_core/region_catalog.gd")
const Styles := preload("res://scripts/world_presentation_core/biome_style.gd")
const Poi := preload("res://scripts/world_presentation_core/poi_catalog.gd")
var checks := 0
var failed := 0
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var view := View.new()
	root.add_child(view)
	for region in Regions.list_regions():
		for seed in [0,17,4294967295]:
			var layout := Gen.generate(region.zoneId,seed,region.minLevel,0)
			var spec := {"style":Styles.get_style(region.biome),"pois":Poi.list_for_zone(region.zoneId),"tileSize":2.0,"origin":Vector3(-10,0,5)}
			var before := layout.duplicate(true)
			check(view.build(layout,spec),"build")
			var r := view.inspection()
			check(r.paletteId == region.biome and r.seed == seed,"palette")
			check(r.props.size()+r.pois.size() <= 256 and r.lights <= 4,"caps")
			check(r.batches > 0 and r.batches < 50,"batching")
			check(view.build(layout,spec) and view.inspection() == r,"determinism")
			check(layout == before,"purity")
			var seen := {}
			for p in r.props+r.pois:
				var v := Vector2i(p.x,p.y)
				check(layout.tiles[p.y][p.x]==0 and not seen.has(v),"unique floor")
				seen[v]=true
				if p.kind != "gate":
					for spawn in layout.spawns:
						check(absi(p.x-spawn.x)+absi(p.y-spawn.y)>=3,"enemy clearance")
					for gate in layout.gates:
						check(absi(p.x-gate.x)+absi(p.y-gate.y)>=3,"gate clearance")
			for gate in layout.gates:
				check(seen.has(Vector2i(gate.x,gate.y)),"gate POI")
			var count := inspect(view)
			check(count > 0,"real instances")
			r.props.clear()
			check(view.inspection().props.size() > 0,"copy")
			var prior := view.inspection()
			check(not view.build(layout,{"style":{}}) and view.inspection()==prior,"invalid atomic")
			view.clear()
			check(view.get_child_count()==0 and view.inspection().is_empty(),"clear")
		var env := View.make_environment(region.biome)
		check(env.fog_enabled and env.fog_density < 0.01,"mist")
	var sample := Gen.generate("f0",42,1,0)
	check(view.build(sample,{"environment":true}),"catalog fallback and env")
	check(view.inspection().environment,"environment")
	check(not view.build({},{}),"invalid layout")
	check(not view.build(sample,{"tileSize":NAN}),"invalid size")
	check(not view.build(sample,{"origin":Vector3(INF,0,0)}),"invalid origin")
	check(not view.build(sample,{"pois":[{}]}),"invalid POI")
	view.free()
	print("WORLD_PRESENTATION_VIEW: ",checks-failed,"/",checks)
	quit(int(failed>0))
func inspect(node: Node) -> int:
	check(not node is CollisionObject3D and not node is CollisionShape3D and not node is NavigationRegion3D,"no physics")
	var n := 0
	if node is MultiMeshInstance3D:
		var mm: MultiMesh = node.multimesh
		check(mm.mesh != null and mm.instance_count > 0,"mesh")
		for i in range(mm.instance_count):
			check(mm.get_instance_transform(i).is_finite(),"finite transform")
		n += mm.instance_count
	for child in node.get_children():
		n += inspect(child)
	return n
