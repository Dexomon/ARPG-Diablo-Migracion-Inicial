extends SceneTree
const Kit = preload("res://scripts/presentation_v2/world/act_art_kit.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var kit := Kit.new()
	var count := 0
	for a in range(5):
		var style := kit.act_style(a)
		check(not style.is_empty(), "style")
		check(kit.make_environment(a) != null, "environment")
		for id in style.kitIds:
			count += 1
			for lod in [0, 1]:
				var row := kit.resolve(id, lod)
				check(not row.is_empty(), id)
				if row.is_empty(): continue
				check(not row.fallback, id + " import")
				check(row.mesh is Mesh, "mesh")
				var bounds: AABB = row.mesh.get_aabb()
				check(absf(bounds.position.y) < 0.01, id + " ground pivot")
				check(bounds.size.x <= float(row.footprint[0]) + 0.02 and bounds.size.z <= float(row.footprint[1]) + 0.02, "footprint")
				check(bounds.size.y > 0.0, "height")
				check(row.mesh.get_surface_count() > 0, "surfaces")
	check(count == 39, "39 pieces")
	check(kit.lookup("../bad", 0).is_empty(), "allowlist")
	check(kit.lookup("art-v2/forest/rock", 2).is_empty(), "lod")
	var placements := [
		{"id":"a","kitId":"art-v2/forest/rock","position":Vector3.ZERO},
		{"id":"b","kitId":"art-v2/forest/building","position":Vector3.ZERO},
		{"id":"c","kitId":"art-v2/forest/landmark","position":Vector3(10,0,0)},
		{"id":"d","kitId":"art-v2/forest/path","position":Vector3(20,0,0)}]
	var reserved := [Rect2(7,-4,6,8),Rect2(17,-3,6,6)]
	var plan := kit.plan_sector(placements,reserved,0)
	check(plan.accepted.size()==2 and plan.omitted.size()==2,"overlap / reservation")
	var node := kit.build_sector(placements,reserved,1)
	check(node != null,"sector")
	if node != null:
		root.add_child(node)
		await process_frame
		check(node.get_child_count()==2,"batches")
		for child in node.get_children(): check(child is MultiMeshInstance3D,"no collider")
		node.queue_free()
		await process_frame
		check(not is_instance_valid(node),"cleanup")
	check(kit.plan_sector([placements[0],placements[0]],[],0).is_empty(),"duplicate")
	check(kit.plan_sector(placements,[Rect2()],0).is_empty(),"bad reservation")
	kit.clear()
	check(kit.inspection().cachedMeshes==0,"cache clear")
	print("ACT_ART_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
