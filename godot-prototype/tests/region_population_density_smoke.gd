extends SceneTree
const P = preload("res://scripts/integration/region_population.gd")
const G = preload("res://scripts/region_core/region_generator.gd")
const C = preload("res://scripts/region_core/region_catalog.gd")
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")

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
				var species := {}
				var pools := {}
				var cursors := {}
				for row in members:
					if ids.has(row.id) or not bases.has(row.baseId) or layout.tiles[row.y][row.x]!=0: failures+=1
					ids[row.id]=true
					if row.id==row.baseId: original+=1
					if "/roam/" in row.id and row.archetype in ["jefe","élite"]: failures+=1
					if row.id!=row.baseId:
						var content:=Bridge.companion_content(layout,row,pools,cursors)
						if content.is_empty(): failures+=1; continue
						var creature:=Creatures.get_creature(content.creatureId)
						if creature.is_empty() or row.archetype not in creature.archetypes or creature.biome!=region.biome: failures+=1
						species[content.creatureId]=true
				if original!=layout.spawns.size() or members!=P.compose(layout): failures+=1
				if region.kind=="field" and (members.size()<320 or species.size()<7): failures+=1
				if members.size()>maxi(P.FIELD_CAP,layout.spawns.size()*3): failures+=1
				count+=1
	print("GODOT-048A population and species cases: ",count," failures: ",failures)
	quit(0 if failures==0 else 1)
