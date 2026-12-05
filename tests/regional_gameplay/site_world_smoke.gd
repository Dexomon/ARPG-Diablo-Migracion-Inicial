extends SceneTree
const World = preload("res://scripts/world_core/world_catalog.gd")
const G = preload("res://scripts/region_core/region_generator.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const View = preload("res://scripts/world/region_view.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var regions := 0
	var placed := 0
	var gates := 0
	for zone in World.list_zones():
		if zone.safe: continue
		var layout := G.generate(zone.id,713,zone.minLevel if zone.has("minLevel") else zone.actIndex*14+1,0)
		var view := View.new()
		verify(view.configure(layout),"layout "+zone.id)
		root.add_child(view)
		regions+=1
		placed+=view.site_placements.size()
		gates+=view.entrance_views.size()
		verify(view.site_placements.size()==Sites.list_for_zone(zone.id).size(),"all sites "+zone.id)
		verify(view.entrance_views.size()==layout.gates.size(),"real gates "+zone.id)
		var reserved := {}
		for site in view.site_placements:
			var c := Vector2i(site.x,site.y)
			reserved[c]=true
			verify(view.walkable(c) and view.road_plan.has(c),"road endpoint "+site.siteId)
			verify(view.distance_tiles(c,Vector2i(layout.entrance.x,layout.entrance.y))>0,"reachable "+site.siteId)
		verify(not view.detail_report.positions.any(func(p):return reserved.has(p.cell)),"detail reservation "+zone.id)
		root.remove_child(view)
		view.free()
		await process_frame
	print("REGIONAL_SITE_WORLD %d/%d | %d regions | %d sites | %d gates" % [checks-failures,checks,regions,placed,gates])
	quit(0 if failures==0 else 1)
