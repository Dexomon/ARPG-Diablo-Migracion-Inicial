extends SceneTree
const P = preload("res://scripts/integration/region_population.gd")
const G = preload("res://scripts/region_core/region_generator.gd")
const C = preload("res://scripts/region_core/region_catalog.gd")
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")

func _initialize() -> void:
	var failures := 0
	var count := 0
	var before := 0
	var after := 0
	var groups_before := 0
	var groups_after := 0
	var min_growth := 100.0
	var min_groups := 100.0
	for region in C.list_regions():
		for seed in [0,7,42]:
			for difficulty in [0,3]:
				var layout := G.generate(region.zoneId,seed,region.minLevel,difficulty)
				var baseline := P.compose(layout,false)
				var members := P.compose(layout)
				if members.slice(0,baseline.size())!=baseline: failures+=1
				var old_groups := _groups(baseline)
				var new_groups := _groups(members)
				if new_groups.size()<=old_groups.size() or members.size()<=baseline.size():
					failures+=1
					if failures<=10: printerr("no growth ",region.zoneId,"/",seed,"/",difficulty," old/new groups ",old_groups.size(),"/",new_groups.size())
				for key in new_groups:
					if new_groups[key]>32: failures+=1
				before+=baseline.size()
				after+=members.size()
				groups_before+=old_groups.size()
				groups_after+=new_groups.size()
				if baseline.size()>0: min_growth=minf(min_growth,float(members.size())/float(baseline.size()))
				if old_groups.size()>0: min_groups=minf(min_groups,float(new_groups.size())/float(old_groups.size()))
				var ids := {}
				var bases := {}
				for row in layout.spawns: bases[row.id]=row
				var original := 0
				var species := {}
				var pools := {}
				var cursors := {}
				var events := {}
				var regular_count := 0
				for row in members:
					if ids.has(row.id) or not bases.has(row.baseId) or layout.tiles[row.y][row.x]!=0: failures+=1
					ids[row.id]=true
					if row.id==row.baseId: original+=1
					if row.has("eventId"):
						var event_id: String = row.eventId
						var kind: String = row.get("eventKind","")
						if not event_id.begins_with("event/%s/" % region.zoneId) or kind not in ["ambush","cursed_altar","guarded_chest","wandering_boss"] or "/roam/" not in row.id: failures+=1
						if not events.has(event_id): events[event_id] = {"kind":kind,"count":0,"leaders":0}
						var event: Dictionary = events[event_id]
						if event.kind != kind: failures+=1
						event.count += 1
						if row.archetype in ["jefe","élite"]:
							event.leaders += 1
							if row.archetype != "élite" or kind not in ["cursed_altar","wandering_boss"] or not row.id.ends_with("/0"): failures+=1
					else:
						regular_count += 1
						if "/roam/" in row.id and row.archetype in ["jefe","élite"]: failures+=1
					if row.id!=row.baseId:
						var content:=Bridge.companion_content(layout,row,pools,cursors)
						if content.is_empty(): failures+=1; continue
						var creature:=Creatures.get_creature(content.creatureId)
						if creature.is_empty() or row.archetype not in creature.archetypes or creature.biome!=region.biome: failures+=1
						species[content.creatureId]=true
				if original!=layout.spawns.size() or members!=P.compose(layout): failures+=1
				if region.kind=="field" and (members.size()<320 or species.size()<7): failures+=1
				var cap := P.FIELD_CAP if region.kind=="field" else P.OTHER_CAP
				if regular_count>maxi(cap,layout.spawns.size()*3): failures+=1
				if events.size()>(10 if region.kind=="field" else 4): failures+=1
				var sizes := {"ambush":Vector2i(8,14),"cursed_altar":Vector2i(5,8),"guarded_chest":Vector2i(5,5),"wandering_boss":Vector2i(1,1)}
				for event in events.values():
					var bounds: Vector2i = sizes.get(event.kind,Vector2i.ZERO)
					if event.count<bounds.x or event.count>bounds.y or event.leaders>1: failures+=1
				count+=1
	print("GODOT-048A population and species cases: ",count," failures: ",failures," members=",before,"->",after," groups=",groups_before,"->",groups_after," min_growth=",min_growth," min_groups=",min_groups)
	quit(0 if failures==0 else 1)

func _groups(rows: Array[Dictionary]) -> Dictionary:
	var result := {}
	for row in rows:
		if "/roam/" not in row.id or row.has("eventId"): continue
		var key: String = row.id.substr(0,row.id.rfind("/"))
		result[key]=int(result.get(key,0))+1
	return result
