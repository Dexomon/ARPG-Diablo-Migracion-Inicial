extends RefCounted
const Stages = preload("res://scripts/world_v2/rift_stage_candidates/stages.gd")
const Phases = preload("res://scripts/world_v2/guardian_fixtures/guardian_fixtures.gd")
const World = Stages.Variants.World

static func project(candidate: Dictionary, stage: Dictionary, confirmed_id: String, confirmed_phases: Array, blocked: Array=[]) -> Dictionary:
	if not Stages.Rooms.Layouts.validate(candidate) or stage.get("variantId")!=candidate.variantId: return {}
	var spec := Stages.Variants.get_variant(candidate.variantId)
	var lair := "l"+str(spec.act)
	var source := Phases.Ecology.guardian(lair)
	var biome: String=World.get_region(lair).biome
	if source.is_empty() or source.creatureId!=confirmed_id or World.get_region(candidate.returnZone).biome!=biome: return {}
	if Phases.phase_fixture(100,100,confirmed_phases).is_empty(): return {}
	var m: Dictionary=candidate.layout
	var room: Dictionary=m.rooms.back()
	var rect := Rect2i(room.x,room.y,room.width,room.height)
	var anchor := Phases._cell(m,stage.get("guardianSlot"))
	if not rect.has_point(anchor) or anchor!=Phases._cell(m,m.spawns.back()): return {}
	var reserved := {}
	for p in blocked:
		var cell := Phases._cell(m,p)
		if not Phases._floor(m,cell): return {}
		reserved[cell]=true
	var reachable := Phases._reachable(m,Phases._cell(m,m.entrance),reserved)
	if not reachable.has(anchor) or not reachable.has(Phases._cell(m,m.exit)): return {}
	var space := 0
	for d in Phases.DIRS:
		if rect.has_point(anchor+d) and reachable.has(anchor+d): space+=1
	if space<2: return {}
	return {"creatureRef":confirmed_id,"biome":biome,"slot":anchor,"clearSides":space,
		"confirmedPhases":confirmed_phases.duplicate(),"requiresGuardianReady":true,"runtimeEnabled":false}
