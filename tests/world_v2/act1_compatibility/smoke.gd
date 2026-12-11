extends SceneTree
const C = preload("res://scripts/world_v2/act1_compatibility/compatibility.gd")
func _initialize()->void:
	for prefix in ["f","c","h","r","m","s","l"]:
		for seed in range(30):
			var row:=C.compare(prefix+"0",seed,1,seed%4)
			if not row.get("ok",false) or row.legacyValidatorAcceptsCandidate or not row.reusedSpawnIds.is_empty() or not row.freshExpeditionOnly:
				push_error(str(row))
				quit(1)
				return
			print(JSON.stringify(row))
	if not C.compare("f1",0,15,0).is_empty():
		quit(1)
		return
	quit(0)
