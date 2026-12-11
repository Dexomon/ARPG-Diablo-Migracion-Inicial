extends SceneTree
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Legacy = preload("res://scripts/world_core/world_catalog.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var regions := World.list_regions()
	check(regions.size() == 35, "regions")
	check(World.list_hubs().size() == 5, "hubs")
	for region in regions:
		var id: String = region.id
		check(region.name == Legacy.display_name(id), "name " + id)
		var copied := World.get_region(id)
		copied.name = "changed"
		check(World.get_region(id).name == region.name, "copy")
		for n in World.neighbors(id):
			check(World.neighbors(n).has(id), "reciprocal")
			check(World.gate(id, n).returnGateId == World.gate(n, id).id, "gate")
		for seed in range(100):
			var forward := World.route(region.hubId, id, seed, region.actIndex)
			var back := World.route(id, region.hubId, seed, region.actIndex)
			check(forward.size() >= 2 and back.size() >= 2, "route")
			check(forward == World.route(region.hubId, id, seed, region.actIndex), "repeat")
	for zone in Legacy.list_zones():
		for neighbor in Legacy.list_neighbors(zone.id):
			var ref := World.legacy_gate_reference(zone.id, neighbor)
			check(ref.legacyGateId == Legacy.get_gate(zone.id, neighbor).id, "legacy id")
			check(ref.requiresAuthority and ref.fallbackZoneId == zone.id, "migration")
	check(World.get_region("unknown").is_empty(), "bad id")
	check(World.route("f0","f1",0,0).is_empty(), "act boundary")
	check(World.route("town","f0",-1).is_empty(), "bad seed")
	print("WORLD_V2_SMOKE ", checks-failures, "/", checks)
	quit(0 if failures == 0 else 1)
