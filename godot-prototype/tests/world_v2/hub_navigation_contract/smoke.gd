extends SceneTree
const Nav = preload("res://scripts/world_v2/hub_navigation_contract/navigation.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var cases := 0
	var destinations := 0
	for hub in World.list_hubs():
		var gate: String=World.gate(hub.id,hub.entryZone).id
		var services := ["herrero-equipment","joyero-gems","mercader-shop","tablon-quests","mapa-routes"]
		if not Nav.project(hub.id,0,["unknown"]).is_empty() or not Nav.project(hub.id,0,[],[],"bad").is_empty():
			quit(1)
			return
		for seed in 100:
			var entry := gate if seed%2==1 else ""
			var result := Nav.project(hub.id,seed,services,[],entry)
			if result.is_empty() or result.routes.size()!=9 or result.travelAllowed:
				printerr("navigation ",hub.id,"/",seed)
				quit(1)
				return
			var m := Nav.Services.Hubs.generate_hub(hub.id,seed)
			var occupied := {}
			for id in result.routes:
				var row: Dictionary=result.routes[id]
				if row.path.front()!=result.source or row.arrival!=row.path.back():
					quit(1)
					return
				if seed==0:
					var p := Nav.Waypoint._point(row.arrival)
					if occupied.has(p):
						quit(1)
						return
					occupied[p]=true
				for i in range(1,row.path.size()):
					var point := Nav.Waypoint._point(row.path[i])
					if m.tiles[point.y][point.x]!=0 or point.distance_squared_to(Nav.Waypoint._point(row.path[i-1]))!=1:
						quit(1)
						return
				destinations+=1
			cases+=1
		print("hub ",hub.id," cases=",cases)
	print("107B cases=",cases," destinations=",destinations)
	quit(0 if cases==500 and destinations==4500 else 1)
