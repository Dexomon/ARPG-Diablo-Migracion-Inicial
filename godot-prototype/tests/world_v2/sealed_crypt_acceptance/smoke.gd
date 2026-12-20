extends SceneTree
const Gate = preload("res://scripts/world_v2/sealed_crypt_acceptance/threshold.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
var errors := 0

func check(value: bool, label: String) -> void:
	if not value:
		errors += 1
		push_error(label)

func _base(row: Dictionary, seed: int) -> Dictionary:
	match row.act:
		0: return Gate.Discovery.Forest.generate(row.zoneId,seed,row.minLevel,1)
		1: return Gate.Discovery.Ash.generate_act_ii(row.zoneId,seed,row.minLevel,1)
		2: return Gate.Discovery.Frost.generate_act_iii(row.zoneId,seed,row.minLevel,1)
		3: return Gate.Discovery.Citadel.generate_act_iv(row.zoneId,seed,row.minLevel,1)
		4: return Gate.Discovery.Abyss.generate_act_v(row.zoneId,seed,row.minLevel,1)
	return {}

func _exercise(row: Dictionary, seed: int) -> bool:
	var m := _base(row,seed)
	if m.is_empty():
		return false
	var ctx := {"characterId":"qa","visitId":"visit","mapId":"map","scope":"region",
		"locationId":row.zoneId,"seed":seed,"level":row.minLevel,"difficultyIndex":1}
	var visit := ctx.merged({"confirmed":true,"receiptId":"visit/1"})
	var inspection := ctx.merged({"confirmed":true,"receiptId":"inspect/1","visitReceiptId":"visit/1","targetId":row.siteId})
	var g := {"characterId":"qa","zoneId":row.guardianZone,"creatureId":row.guardianId,
		"receiptId":"guardian/1","defeated":true}
	var zones := Gate.Crypt.World.route(row.guardianZone,row.zoneId,seed,row.act)
	var facts := {"characterId":"qa","visitId":"visit","mapId":"map","accessibleZones":zones,
		"discoveredSiteIds":[row.siteId],"entryEligible":true,"guardian":g}
	var answer := Gate.assess(m,ctx,visit,inspection,facts)
	check(not answer.travelAllowed and not answer.runtimeEnabled,"never authorize")
	if not answer.requirementsMet:
		return false
	check(answer.returnZone==m.zoneId and answer.variantId==row.variantId,"reciprocal")
	var active := Fixture.layout(row.zoneId,seed,row.minLevel,1)
	check(Gate.assess_live(m,active,ctx,visit,inspection,facts)==answer,"density compatibility")
	active.tiles[0][0] = 1-active.tiles[0][0]
	check(Gate.assess_live(m,active,ctx,visit,inspection,facts).state=="unknown","forged floor")
	for key in facts:
		var missing := facts.duplicate(true)
		missing.erase(key)
		check(Gate.assess(m,ctx,visit,inspection,missing).state=="sealed","missing "+key)
	var bad := facts.duplicate(true)
	bad.guardian.receiptId = visit.receiptId
	check(not Gate.assess(m,ctx,visit,inspection,bad).requirementsMet,"receipt reuse")
	bad = facts.duplicate(true)
	bad.accessibleZones.erase(row.guardianZone)
	check(not Gate.assess(m,ctx,visit,inspection,bad).requirementsMet,"inaccessible")
	check(Gate.assess(m,ctx,visit,inspection,facts,[m.entrance]).state=="blocked","reserved")
	inspection.mapId = "old"
	var unknown := Gate.assess(m,ctx,visit,inspection,facts)
	check(unknown.state=="unknown" and unknown.text.is_empty(),"no leak")
	return true

func _initialize() -> void:
	for row in Gate.Crypt.Data.DATA:
		var found := false
		for seed in [17,42,1,0,2,3,4,5,6,7,8,9,1337,2026]:
			if _exercise(row,seed):
				found = true
				break
		check(found,row.id)
	print("155B errors=",errors)
	quit(1 if errors else 0)
