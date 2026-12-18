extends SceneTree
const Clearance = preload("res://scripts/world_v2/act_landmark_clearance/clearance.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const Vistas = preload("res://scripts/landscapes_c/vistas.gd")
var checked := 0
var shelves := 0
var conflicts := 0
var variations := 0
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	for z in World.list_regions():
		for seed in [0,7,42]:
			var m := Clearance.Fixture.layout(z.id,seed,z.actIndex*14+1,seed%4)
			var view := View.new()
			if not view.configure_v2(m):
				view.free()
				quit(1)
				return
			root.add_child(view)
			var before := view.projection_snapshot()
			var ok := _check(m,view.get_node("RegionalLandscape").inspection()) and before==view.projection_snapshot()
			view.free()
			if not ok:
				printerr(z.id,"/",seed)
				quit(1)
				return
			checked+=1
			await process_frame
	print("172B cases=",checked," shelves=",shelves," excluded=",conflicts," variants=",variations)
	quit(0 if checked==105 and variations==84 and shelves>0 else 1)

func _check(m: Dictionary, report: Dictionary) -> bool:
	var actual: Dictionary=report.shelves
	var audit := Clearance.plan(m,report.roads,actual)
	if audit.is_empty() or audit.keep.size()+audit.exclude.size()!=actual.size(): return false
	var entry := Clearance.Fixture._pos(m.entrance)
	if not Clearance.plan(m,report.roads,{entry:Vector2i.DOWN}).exclude.has(entry): return false
	if not Vistas.MODELS.has(m.zoneId): return actual.is_empty()
	if actual.is_empty() or report.meshes.get(Vistas.MODELS[m.zoneId])!=actual.size(): return false
	shelves+=actual.size()
	conflicts+=audit.conflicts.size()
	var first: Vector2i=actual.keys()[0]
	var neg := Clearance.plan(m,report.roads,actual,{first:"fixture/site"})
	if not neg.exclude.has(first) or neg.conflicts[0].owner!="fixture/site": return false
	var variant := Vistas.plan(m,report.roads,actual)
	var alt := Clearance.plan(m,report.roads,variant)
	if alt!=Clearance.plan(m,report.roads,variant): return false
	for p in variant:
		if actual.has(p): return false
	variations+=1
	return true
