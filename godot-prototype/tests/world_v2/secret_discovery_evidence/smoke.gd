extends SceneTree
const Discovery = preload("res://scripts/world_v2/secret_discovery_evidence/discovery.gd")
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
var errors := 0
var tested := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func _initialize() -> void:
	for spec in Layouts.Data.DATA:
		var c := Layouts.generate(spec.id,42,spec.minLevel,2)
		for i in 14:
			var ctx := {"characterId":"hero-%d"%i,"visitId":"visit-%d"%i,"mapId":"map-%d"%i,
				"scope":"dungeon","locationId":spec.id,"level":spec.minLevel,"seed":42,"difficultyIndex":2}
			var v := ctx.merged({"receiptId":"v/%d"%i,"confirmed":true})
			var inspection := ctx.merged({"receiptId":"i/%d"%i,"visitReceiptId":v.receiptId,
				"targetId":"clue/"+spec.id,"confirmed":true})
			var before := inspection.duplicate(true)
			var result := Discovery.dungeon(c,ctx,v,inspection)
			check(not result.is_empty() and inspection==before,"valid")
			for key in ["point","route","reward","x","y","sourceRef","returnRoute"]:
				check(not result.has(key),"redaction")
			var changes := {"confirmed":false,"visitId":"previous","mapId":"other","characterId":"other",
				"scope":"region","locationId":"unknown","seed":42.0,"level":0,"difficultyIndex":3,
				"receiptId":v.receiptId,"visitReceiptId":"other","targetId":"other","x":1,"reward":1}
			var key: String = changes.keys()[i]
			inspection[key] = changes[key]
			check(Discovery.dungeon(c,ctx,v,inspection).is_empty(),key)
			tested += 1
	check(tested==210,"coverage")
	print("154B pairs=",tested," errors=",errors)
	quit(1 if errors else 0)
