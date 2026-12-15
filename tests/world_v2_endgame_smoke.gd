extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Season=preload("res://scripts/presentation_v2/v2_season_journal_view/journal.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	var p=scene._actor
	var ledger=scene._endgame
	check(is_instance_valid(ledger),"actual pilot ledger")
	check(ledger.snapshot().progress.is_empty(),"no synthetic starting level")
	scene._toggle_journal()
	check(not scene._journal_open(),"field journal refused")
	var m:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(m)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(m.id)
	check(is_instance_valid(actor),"actual actor")
	if not is_instance_valid(actor):scene.free();quit(1);return
	actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	check(ledger.inspection().sources==1 and ledger.inspection().buffered==1,"actual defeat buffered")
	var e:Dictionary={"id":"region/"+m.id,"archetype":m.archetype}
	check(not ledger.defeat(e,1),"duplicate defeat refused")
	var gate:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="hub/act-0":gate=g
	p.global_position=scene._view.position_for(gate)
	check(scene._travel_gate(),"safe hub")
	scene._toggle_journal()
	check(scene._journal_open() and p.inventory_open,"open journal")
	var s:Dictionary=ledger.snapshot()
	check(s.progress.k100==1 and s.revision==1 and s.claimed.is_empty(),"canonical progress without claim")
	check(Season.project(s,true).size()==33,"D view exact catalogue")
	scene._close_journal()
	check(not scene._journal_open() and not p.inventory_open,"close unlocks movement")
	check(ledger.flush() and ledger.snapshot()==s,"no duplicate replay")
	scene.free()
	await process_frame
	print("WORLD_V2_ENDGAME: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
