extends SceneTree
const E = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Gen = preload("res://scripts/region_core/region_generator.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const C = preload("res://scripts/encounter_core/creature_catalog.gd")
var checks := 0
var fails := 0
func check(v: bool, msg: String) -> void:
	checks+=1
	if not v:
		fails+=1
		push_error(msg)
func _initialize() -> void:
	check(E.list_families().size()==22,"families")
	check(E.list_variants().size()==74,"variants")
	for spec in E.list_variants():
		var row := C.get_creature(spec.creatureId)
		check(not row.is_empty() and row.modelKey==spec.modelKey and row.patternId==spec.patternId and row.role==spec.role and row.archetypes==spec.archetypes,"metadata")
	for a in range(5):
		var z := "f"+str(a)
		var region := Regions.get_region(z)
		check(E.guardian("l"+str(a)).creatureId==C.list_for_zone("l"+str(a),"jefe")[0].id,"guardian")
		check(E.guardian(z).is_empty(),"guardian not field")
		var all_seen := {}
		for seed in range(100):
			var layout := Gen.generate(z,seed,region.minLevel,seed%4)
			var cells := E.safe_cells(layout)
			check(cells.size()>1,"safe cells")
			if cells.size()<2: continue
			var slots: Array[Dictionary] = []
			var count := 6+seed%10
			for i in range(count):
				var cell: Vector2i = cells[0 if i<9 else cells.size()-1]
				var k := i%9
				var profile: String = region.enemyArchetypes[(i+seed)%region.enemyArchetypes.size()]
				if profile=="élite": profile="normal"
				slots.append({"id":"qa/%d"%i,"x":cell.x,"y":cell.y,"offsetX":float(k%3-1)*2.0,"offsetZ":float(floori(float(k)/3.0)-1)*2.0,"archetype":profile,"level":layout.level})
			var kind: String = ["mixed","pack","swarm","ranged","guard"][seed%5]
			if a>0 and seed%7==0:
				slots[0].archetype="élite"
				kind="elite"
			var pack := E.compose_pack(layout,"qa-pack",slots,[],kind)
			check(not pack.is_empty(),"pack")
			if pack.is_empty(): continue
			check(pack.members.size()==count and pack.familyCount>=3,"size/diversity")
			check(pack==E.compose_pack(layout,"qa-pack",slots,[],kind),"determinism")
			for i in range(count):
				var member: Dictionary=pack.members[i]
				check(member.slotId==slots[i].id and member.archetype==slots[i].archetype and member.archetype in C.get_creature(member.creatureId).archetypes,"slot profile")
				all_seen[member.familyKey]=true
			var bad := slots.duplicate(true)
			bad[0].x=layout.entrance.x
			bad[0].y=layout.entrance.y
			check(E.compose_pack(layout,"qa-pack",bad,[],kind).is_empty(),"entrance")
			bad=slots.duplicate(true)
			bad[1].id=bad[0].id
			check(E.compose_pack(layout,"qa-pack",bad,[],kind).is_empty(),"duplicate")
			bad=slots.duplicate(true)
			for key in ["x","y","offsetX","offsetZ"]:
				bad[1][key]=bad[0][key]
			check(E.compose_pack(layout,"qa-pack",bad,[],kind).is_empty(),"overlap")
			check(E.compose_pack(layout,"qa-pack",slots,[{"x":slots[0].x,"y":slots[0].y,"radius":0}],kind).is_empty(),"external reserved")
		var union := {}
		for p in region.enemyArchetypes:
			for row in E.roster(z,p):
				union[row.familyKey]=true
		check(all_seen.size()==union.size(),"field coverage")
	check(E.roster("town","normal").is_empty(),"safe zone")
	check(E.roster("f0","élite").is_empty(),"no unapproved elite")
	print("ECOLOGY_SMOKE ",checks-fails,"/",checks)
	quit(0 if fails==0 else 1)
