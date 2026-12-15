extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _gate(view,to:String)->Dictionary:
	for g in view.projection_snapshot().layout.gates:
		if g.toZone==to:return g
	return {}
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var p=scene._actor
	var offers:Array=scene._contracts.snapshot().offers
	check(offers.size()==5 and not scene._hub_contracts_available(),"five offers, no field board")
	check(not scene._accept_contract(offers[0].id),"remote accept refused")
	p.global_position=scene._view.position_for(_gate(scene._view,"hub/act-0"))
	check(scene._travel_gate() and scene._hub_contracts_available(),"actual safe hub board")
	scene._toggle_contracts()
	check(scene._contract_panel.visible and p.inventory_open,"board opens")
	for offer in offers:
		check(scene._accept_contract(offer.id),"accept actual offer")
	check(not scene._accept_contract(offers[0].id),"duplicate accept refused")
	scene._close_contracts()
	check(not scene._contract_panel.visible and not p.inventory_open,"close unlocks movement")
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	check(scene._travel_gate() and not scene._hub_contracts_available(),"return to combat")
	var chosen:Dictionary={}
	for offer in offers:
		if offer.kind in ["archetype","elite"]:
			for row in scene._view.projection_snapshot().members:
				if row.archetype==offer.target:
					chosen=row
					break
			if not chosen.is_empty():break
	if chosen.is_empty():
		chosen=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(chosen)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(chosen.id)
	check(is_instance_valid(actor),"canonical actor exists")
	if is_instance_valid(actor):actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	var snap:Dictionary=scene._contracts.snapshot()
	check(snap.eventIds.has("region/"+str(chosen.id)) and snap.eventIds.size()==1,"confirmed regional death receipt")
	for entry in snap.active:
		var offer:Dictionary={}
		for o in offers:
			if o.id==entry.id:offer=o
		var expected:int=int(offer.kind in ["archetype","elite"] and offer.target==chosen.archetype)
		check(entry.progress==expected,"only matching progress")
	var event={"id":"region/"+str(chosen.id),"archetype":chosen.archetype,"activityId":"region","level":chosen.level,"elite":chosen.archetype=="élite"}
	check(not scene._contracts.record_defeat(event) and scene._contracts.snapshot()==snap,"duplicate receipt refused")
	check(snap.claimed.is_empty(),"no reward claims")
	scene.free()
	await process_frame
	print("WORLD_V2_CONTRACTS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
