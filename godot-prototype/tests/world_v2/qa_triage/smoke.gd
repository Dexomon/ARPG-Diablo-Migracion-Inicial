extends SceneTree
const Triage = preload("res://scripts/world_v2/qa_triage/triage.gd")
func _initialize()->void:
	var regions:=0
	var errors:=0
	for seed in range(100):
		var result:=Triage.inspect(seed,seed%4)
		regions+=result.regions
		errors+=result.errors.size()
		print("B_TRIAGE ",JSON.stringify(result))
	print("B_TRIAGE_SUMMARY ",JSON.stringify({"regions":regions,"errors":errors}))
	quit(0 if regions==3500 and errors==0 else 1)
