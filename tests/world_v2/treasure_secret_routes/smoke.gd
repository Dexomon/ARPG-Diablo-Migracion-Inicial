extends SceneTree
const B = preload("res://scripts/world_v2/treasure_secret_routes/treasures.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed treasure_secret_routes")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var clues := {}
	for spec in B.Secret.Variants.Data.DATA:
		var source := {"zone":spec.returnZone,"kind":"buried","id":"treasure/site/"+spec.returnZone+"/ruin"}
		var found := false
		for seed in 10:
			var c := B.Secret.Layouts.generate(spec.id,seed,spec.minLevel,1)
			var e := {"characterId":"probe","activeCharacterId":"probe","variantId":spec.id,"seed":seed,
				"level":spec.minLevel,"difficultyIndex":1,"accessConfirmed":true,"clueConfirmed":true,"discoveryConfirmed":false}
			if not B.project(c,e,[source]).is_empty() or B.clue(c,e).has("point"): return false
			e.discoveryConfirmed=true
			var answer := B.project(c,e,[source])
			if answer.is_empty(): continue
			var back: Array=answer.route.duplicate()
			back.reverse()
			if back!=answer.returnRoute or answer.point in c.mainPath or answer.sourceRef!=source.id: return false
			if not B.project(c,e,[source],[c.layout.entrance]).is_empty(): return false
			e.activeCharacterId="other"
			if not B.clue(c,e).is_empty() or not B.project(c,e,[source]).is_empty(): return false
			clues[answer.clue]=true
			found=true
			break
		if not found:
			printerr(spec.id)
			return false
	print("112B hidden routes=",clues.size())
	return clues.size()==15
