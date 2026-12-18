extends SceneTree
const Consumer = preload("res://scripts/world_v2/runtime_content_readiness/consumer.gd")

func _initialize() -> void:
	var total := 0
	for row in Consumer.Events.Data.DATA:
		var z := Consumer.Layout.World.get_region(row.zoneId)
		var level: int=z.actIndex*14+1
		var yes := Consumer.read(z.id,42,level,0,[row.siteId],[row.family])
		var no := Consumer.read(z.id,42,level,0,[],[row.family])
		if yes.get("event",{}).get("id")!=row.id or no.is_empty() or not no.event.is_empty() or yes.doors<1:
			printerr("failed ",row.id)
			quit(1)
			return
		total+=1
	print("131B authorized=",total," hidden=",total)
	quit(0 if total==35 else 1)
