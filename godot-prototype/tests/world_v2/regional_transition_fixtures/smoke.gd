extends SceneTree
const T = preload("res://scripts/world_v2/regional_transition_fixtures/transition.gd")
func _initialize() -> void:
	var total := 0
	for h in T.Travel.World.list_hubs():
		var level: int=h.actIndex*14+1
		var access := [h.id,h.entryZone]
		for seed in 20:
			var c := {"level":level,"difficultyIndex":seed%4}
			var ctx := {h.entryZone:c}
			var frozen := T.freeze(h.id,h.entryZone,seed,level,access,ctx)
			if frozen.is_empty() or not _case(frozen):
				printerr(h.id," ",seed)
				quit(1)
				return
			if not T.freeze(h.id,"unknown",seed,level,access,ctx).is_empty() or not T.freeze(h.id,"town",seed,level,access,ctx).is_empty():
				quit(1)
				return
			total+=1
		print("108B completed ",h.id)
	print("108B routes=",total)
	quit(0 if total==100 else 1)

func _case(f: Dictionary) -> bool:
	var contacts := []
	for i in 4:
		var out := i%2==0
		contacts.append({"zoneId":f.hub if out else f.region,"context":f.context.duplicate(),
			"gateId":f.edge.gateId if out else f.edge.returnGateId,"receiptId":"case/"+str(i),
			"cell":f.edge.departure if out else f.edge.arrival,"arrival":f.edge.arrival if out else f.edge.departure})
	var first := T.trace(f,contacts)
	if first.get("visits")!=[f.hub,f.region,f.hub,f.region,f.hub]: return false
	var stop := T.trace(f,contacts.slice(0,1),true)
	if stop.current!=f.region or not stop.aborted or stop.travelAllowed: return false
	for key in ["arrival","cell","context","gateId","receiptId"]:
		var bad := contacts.duplicate(true)
		bad[2][key]=contacts[0].receiptId if key=="receiptId" else "tamper"
		if not T.trace(f,bad).is_empty(): return false
	return first==T.trace(f,contacts)
