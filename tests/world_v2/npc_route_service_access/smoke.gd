extends SceneTree
const Access = preload("res://scripts/world_v2/npc_route_service_access/access.gd")
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const Refuge = preload("res://scripts/world/refuge_view.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
var count := 0
var waits := 0
var obstacles := 0
func _valid(report: Dictionary, expected: int) -> bool:
	if report.is_empty() or report.paths.size()!=expected or not report.unreachable.is_empty():
		printerr("expected ",expected," missing=",report.get("unreachable",[]))
		return false
	for path in report.paths.values():
		var reverse: Array=path.out.duplicate()
		reverse.reverse()
		if reverse!=path.back: return false
	count+=report.paths.size()
	waits+=report.wait.size()
	obstacles+=report.obstructions.size()
	return true

func _initialize()->void:
	var circuits := []
	for line in Streets.REFUGE+Streets.QUARTERS:
		circuits.append(Streets.stops(line,Vector3.UP*.017))
	var town := Access.refuge(int(Refuge.EXTENT),Refuge.Plan.TOWN.solids,Refuge.LOCATIONS,Refuge.SPAWN,circuits)
	if not _valid(town,Refuge.LOCATIONS.size()-1):
		quit(1)
		return
	print("refuge waits=",waits," obstructions=",town.obstructions)
	for hub in World.list_hubs():
		for seed in [0,7,42]:
			var view := Directory.View.new()
			if not view.configure_v2(Directory.Layout.generate_hub(hub.id,seed)):
				view.free()
				quit(1)
				return
			var directory := Directory.new()
			directory.configure(view,hub.entryZone,Directory.LABELS.keys())
			var lines := Streets.hub_routes(view,directory)
			var report := Access.hub(view,directory,lines)
			var blocked := Access.hub(view,directory,lines,[directory.destinations.stash.cell])
			var same := report==Access.hub(view,directory,lines)
			view.free()
			if not _valid(report,9) or not same or not blocked.unreachable.has("stash") or report.wait.is_empty() or not report.obstructions.is_empty():
				printerr(hub.id,seed,lines.size(),report.get("wait",[]))
				quit(1)
				return
	print("173B routes=",count," waits=",waits," obstructions=",obstacles)
	quit(0 if count==146 else 1)
