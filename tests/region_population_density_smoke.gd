extends SceneTree
const P = preload("res://scripts/integration/region_population.gd")
const G = preload("res://scripts/region_core/region_generator.gd")
const C = preload("res://scripts/region_core/region_catalog.gd")

func _initialize() -> void:
	var failures := 0
	var count := 0
	for region in C.list_regions():
		for seed in [0,7,42]:
			for difficulty in [0,3]:
				var layout := G.generate(region.zoneId,seed,region.minLevel,difficulty)
				var members := P.compose(layout)
				var ids := {}
				var bases := {}
				for row in layout.spawns: bases[row.id]=row
				var original := 0
				for row in members:
					if ids.has(row.id) or not bases.has(row.baseId) or layout.tiles[row.y][row.x]!=0: failures+=1
					ids[row.id]=true
					if row.id==row.baseId: original+=1
					if "/roam/" in row.id and row.archetype in ["jefe","élite"]: failures+=1
				if original!=layout.spawns.size() or members!=P.compose(layout): failures+=1
				if region.kind=="field" and members.size()<=layout.spawns.size()*3: failures+=1
				if members.size()>maxi(180,layout.spawns.size()*3): failures+=1
				count+=1
	print("GODOT-047A population cases: ",count," failures: ",failures)
	quit(0 if failures==0 else 1)
