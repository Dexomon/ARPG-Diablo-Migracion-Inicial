extends SceneTree
const Projection=preload("res://scripts/presentation_v2/regional_pack_visual_identity/projection.gd")
func _initialize()->void:
	for family in Projection.FAMILY_FACTION:
		for size in [1,6,15,30]:
			var members: Array[Dictionary]=[]
			for i in range(size):
				members.append({"confirmed":true,"id":str(i),"family":family,"active":i%2==0,"leader":i==0,"summoner":false})
			var result:=Projection.project({"confirmed":true,"packId":"fixture","members":members})
			assert(result.activeCount==ceili(size/2.0))
			assert(result.rows[0].mark=="Líder")
			assert(result.hiddenCount==size-result.activeCount)
	assert(Projection.project({"confirmed":true,"packId":"fixture","members":[{"confirmed":false}]}).is_empty())
	quit()
