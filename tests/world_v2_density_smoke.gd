extends SceneTree
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Density = preload("res://scripts/integration/world_v2_density.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
var failures := 0
var checks := 0
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		if failures<=20: printerr(label)
func _initialize() -> void:
	var before := 0
	var after := 0
	var groups_before := 0
	var groups_after := 0
	var min_growth := 100.0
	var min_groups := 100.0
	var count := 0
	for region in World.list_regions():
		for seed in [0,7,42]:
			for difficulty in [0,3]:
				var base := Fixture.base_layout(region.id,seed,int(region.actIndex)*14+1,difficulty)
				var next := Density.expand(base.duplicate(true))
				var label := "%s/%d/%d"%[region.id,seed,difficulty]
				check(not base.is_empty() and not next.is_empty(),"layout "+label)
				if base.is_empty() or next.is_empty(): continue
				check(next.tiles==base.tiles and next.gates==base.gates and next.sites==base.sites and next.waypoint==base.waypoint and next.guardian==base.guardian and next.routes==base.routes,"geometry "+label)
				check(next==Density.expand(base.duplicate(true)),"determinism "+label)
				var ids := {}
				for i in base.packs.size():
					var old: Dictionary = base.packs[i]
					var pack: Dictionary = next.packs[i]
					check(pack.id==old.id and pack.sectorId==old.sectorId and pack.members.slice(0,old.members.size())==old.members,"legacy identities "+label+"/"+old.id)
				for pack in next.packs:
					check(pack.members.size()>=6 and pack.members.size()<=15,"pack size "+label)
					for row in pack.members:
						check(not ids.has(row.id),"unique id "+row.id)
						ids[row.id]=true
				check(ids.size()==next.metrics.memberCount and Fixture.audit(next).get("valid",false),"valid floor/reservations "+label)
				check(next.metrics.memberCount>base.metrics.memberCount and next.packs.size()>base.packs.size(),"growth "+label)
				if seed==42 and difficulty==0:
					var projection := Adapter.project(next,"")
					check(projection.get("ok",false),"real adapter "+label)
				before+=base.metrics.memberCount
				after+=next.metrics.memberCount
				groups_before+=base.packs.size()
				groups_after+=next.packs.size()
				min_growth=minf(min_growth,float(next.metrics.memberCount)/float(base.metrics.memberCount))
				min_groups=minf(min_groups,float(next.packs.size())/float(base.packs.size()))
				count+=1
	print("V2_DENSITY ",checks-failures,"/",checks," cases=",count," members=",before,"->",after," groups=",groups_before,"->",groups_after," min_growth=",min_growth," min_groups=",min_groups)
	quit(1 if failures else 0)
