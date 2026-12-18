extends RefCounted
const Rooms = preload("res://scripts/world_v2/dungeon_room_encounters/room_encounters.gd")
const Rift = preload("res://scripts/activities/rift_run.gd")
const Variants = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")

# Leave one ledger slot for a guardian. Stage numbers are assigned by A.
static func project(candidate: Dictionary, quote: Dictionary, stage: int, registered: int, alive: int) -> Dictionary:
	var ctx: Variant=quote.get("context")
	if not ctx is Dictionary or Rift.Catalog.entry_quote(ctx)!=quote or ctx.activityType=="contract": return {}
	if stage<0 or stage>=Rift.MAX_REGISTERED or alive<0 or alive>registered or registered>=Rift.MAX_REGISTERED: return {}
	var placement := Rooms.project(candidate)
	if placement.is_empty() or candidate.layout.seed!=ctx.seed or candidate.layout.level!=ctx.level: return {}
	var n: int=placement.memberCount-1
	if alive+n>Rift.MAX_ALIVE or registered+n+1>Rift.MAX_REGISTERED: return {}
	var groups := []
	var boss := {}
	for room in placement.rooms:
		if room.kind=="rest": continue
		var slots := []
		for slot in room.slots:
			var row: Dictionary=slot.duplicate()
			row.id="stage/%d/%s"%[stage,slot.id]
			if not Rift.Rules.ascii_id(row.id,64): return {}
			if room.kind=="guardian":
				boss={"id":row.id,"x":row.x,"y":row.y,"requiresGuardianReady":true}
			else:
				if row.archetype=="jefe": return {}
				slots.append(row)
		if not slots.is_empty(): groups.append({"room":room.roomId,"slots":slots})
	if boss.is_empty(): return {}
	return {"variantId":candidate.variantId,"groups":groups,"ordinary":n,"guardianSlot":boss,
		"exit":placement.exitCell,"returnPath":placement.returnPath,"returnZone":placement.returnZone,
		"geometryDifficulty":candidate.layout.difficultyIndex,"combatDifficulty":ctx.difficultyIndex,"runtimeEnabled":false}
