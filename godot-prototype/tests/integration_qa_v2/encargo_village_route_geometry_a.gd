extends SceneTree
const Generator=preload("res://scripts/region_core/region_generator.gd")
const Catalog=preload("res://scripts/region_core/region_catalog.gd")
const Validator=preload("res://scripts/region_core/region_validator.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Planner=preload("res://scripts/open_world_content/planner.gd")
const Stone=preload("res://scripts/waypoint_core/projection.gd")
var cases:=0
var endpoints:=0
var missing:=0
var errors:=0
func _initialize()->void:
	for idx in 5:
		for prefix in ["f","h","c","r","m"]:
			var zone: String=str(prefix)+str(idx)
			var meta:=Catalog.get_region(zone)
			for seed in range(30):
				var layout:=Generator.generate(zone,seed,meta.minLevel,2)
				cases+=1
				if not Validator.validate(layout):
					errors+=1
					continue
				var sites:=Planner.plan(layout,Sites.list_for_zone(zone))
				var tile:=9.0 if meta.kind=="field" else 6.0
				var waypoint:=Stone.project_region(layout,sites) if prefix=="f" else {}
				if prefix=="f" and waypoint.is_empty(): missing+=1
				for gate in layout.gates:
					var anchor: Dictionary = waypoint.cell if not waypoint.is_empty() else gate
					var offset:=3.25 if not waypoint.is_empty() else 2.1
					var site:=Vector2((anchor.x+.5)*tile+offset,(anchor.y+.5)*tile)
					var cell:=Vector2i(floori(site.x/tile),floori(site.y/tile))
					endpoints+=1
					var ok:bool=layout.tiles[cell.y][cell.x]==0
					for other in layout.gates:
						if site.distance_to(Vector2((other.x+.5)*tile,(other.y+.5)*tile))<=1.45:
							ok=false
					if not waypoint.is_empty() and offset<=2.4: ok=false
					if not ok:
						errors+=1
						printerr(zone," ",seed," ",anchor)
	print("VILLAGE ROUTES candidates=",cases," endpoints=",endpoints," fields without stone=",missing," errors=",errors)
	quit(int(errors>0))
