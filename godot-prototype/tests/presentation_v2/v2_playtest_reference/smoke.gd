extends SceneTree
const Ref = preload("res://scripts/presentation_v2/v2_playtest_reference/reference.gd")
func _initialize() -> void:
	var view := {"built":true,"runtimeEnabled":false,"candidateMembers":15}
	var pop := {"configured":true,"rewardEnabled":false,"active":6,"dormant":3,"pending":4,"dead":2,"total":15,"lastBatch":6,"balanced":true}
	var bad := 0
	if not Ref.report(view,pop).ok: bad += 1
	for k in ["active","dormant","pending","dead","total","lastBatch"]:
		var broken := pop.duplicate()
		broken[k] = -1
		if Ref.report(view,broken).ok: bad += 1
	var wrong := pop.duplicate()
	wrong.rewardEnabled = true
	if Ref.report(view,wrong).ok: bad += 1
	if Ref.report(view,pop).campaign_verified: bad += 1
	quit(1 if bad else 0)
