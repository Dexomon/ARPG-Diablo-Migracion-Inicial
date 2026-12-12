extends SceneTree
const Audit=preload("res://scripts/presentation_v2/v2_pack_lod_regression/audit.gd")
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
func _initialize()->void:
	var members:Array=[]
	var creatures:Dictionary={}
	var observations:Array=[]
	for i in range(6):
		var id:="pack-v2/f0/1/"+str(i)
		members.append({"id":id})
		creatures[id]={"creatureId":"forest-wolf"}
		observations.append({"confirmed":true,"id":id,"state":"active" if i<2 else "dormant"})
	var id:="guardian-v2/f0"
	members.append({"id":id})
	creatures[id]={"creatureId":"forest-rey-esqueleto"}
	observations.append({"confirmed":true,"id":id,"state":"pending"})
	var p:={"ok":true,"layout":{"zoneId":"f0"},"members":members,"creatures":creatures}
	var result:=Audit.audit(p,observations,Registry.new())
	var good:=not result.is_empty() and result.active.size()==2 and result.hiddenObservations==5 and result.issues.is_empty() and result.active[0].candidateLod==1 and not result.active[0].actualConfirmed
	var bad:=observations.duplicate(true)
	bad.append(observations[0])
	if not Audit.audit(p,bad,Registry.new()).is_empty():good=false
	quit(0 if good else 1)
