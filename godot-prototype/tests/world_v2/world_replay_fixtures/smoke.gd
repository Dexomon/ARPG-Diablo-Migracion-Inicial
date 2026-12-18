extends SceneTree
const Replay = preload("res://scripts/world_v2/world_replay_fixtures/replay.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
func _initialize() -> void:
	var count := 0
	for hub in Replay.World.list_hubs():
		var zone: String=hub.entryZone
		var m := Fixture.layout(zone,7,hub.actIndex*14+1,0)
		var maps := {zone:m,hub.id:Fixture.Hubs.generate_hub(hub.id,7)}
		var member: String=m.packs[0].members[0].id
		var registered := {zone:{"fixture/add":member}}
		var events := [
			{"receiptId":"one","kind":"travel","targetId":Replay.World.gate(hub.id,zone).id,"zoneId":hub.id},
			{"receiptId":"two","kind":"reinforcement","targetId":"fixture/add","zoneId":zone},
			{"receiptId":"three","kind":"site","targetId":m.sites[0].siteId,"zoneId":zone},
			{"receiptId":"four","kind":"defeat","targetId":member,"zoneId":zone},
			{"receiptId":"five","kind":"travel","targetId":Replay.World.gate(zone,hub.id).id,"zoneId":zone}]
		var before := events.duplicate(true)
		var result := Replay.project(hub.id,maps,registered,events)
		if result.is_empty() or result.current!=hub.id or result.defeated.get(member)!=zone or result.consumed.size()!=1 or result.registered.size()!=1:
			quit(1)
			return
		var invalid := events.duplicate(true)
		invalid[4].receiptId="two"
		for bad in [invalid,events.slice(1),[events[0],events[3],events[1]],events+[events[0]]]:
			if not Replay.project(hub.id,maps,registered,bad).is_empty():
				quit(1)
				return
		if events!=before or not Replay.project(hub.id,maps,{},events).is_empty():
			quit(1)
			return
		count+=1
	print("102B replay=",count," negative=",count*5)
	quit(0 if count==5 else 1)
