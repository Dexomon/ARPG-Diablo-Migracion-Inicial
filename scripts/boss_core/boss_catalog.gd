extends RefCounted
## IDs de criatura existentes; el contenido de legacyParams es sólo fuente.
const ROWS := [
	["forest-rey-esqueleto","summon","support",600,{"requestedMinions":4,"legacyMinionCheck":8,"summonFamily":"skeleton"}],
	["ash-matriarca-arana","fan","arc",750,{"projectiles":7,"angleStepRad":0.16}],
	["frost-coloso-magma","magma","circle",1200,{"markers":4,"legacyRadius":55,"legacyOffset":110}],
	["citadel-senor-vacio","nova","circle",800,{"markers":1,"legacyRadius":110,"legacyTeleportOffset":120}],
	["abyss-dragon-ancestral","breath","arc",750,{"projectiles":11,"angleStepRad":0.07}]]
const PHASE_THRESHOLDS := [0.7,0.4,0.15]

static func _make(row: Array) -> Dictionary:
	var params: Dictionary = row[4].duplicate(true)
	params.merge({"firstMs":5000,"skill":row[1],"phaseThresholds":PHASE_THRESHOLDS.duplicate(),
		"phaseOneMinions":4,"phaseThreeProjectiles":16,"phaseThreeShieldLegacy":0.1})
	return {"id":row[0],"source":"js/main.js:bossTick,z11,BOSSES","trigger":"periodic",
		"intervalMs":6000,"warningMs":row[3],"shape":row[2],"legacyParams":params,
		"implementation":"intent_only"}

static func get_boss(id: String) -> Dictionary:
	for row in ROWS:
		if id == row[0]: return _make(row)
	return {}

static func list_bosses() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in ROWS: out.append(_make(row))
	return out
