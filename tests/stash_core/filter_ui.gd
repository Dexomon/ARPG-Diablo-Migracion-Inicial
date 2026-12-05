extends SceneTree
const F=preload("res://scripts/stash_core/filter_rules.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if ok: print("PASS "+msg)
	else: failures+=1; push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var scene=load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled=false
	root.add_child(scene)
	current_scene=scene
	await physics_frame
	var p=scene.inventory_panel
	var inv=scene.inventory
	for n in 15:
		var context={"cls":"guerrero","encounterLevel":1,"playerLevel":1,"difficultyIndex":0,"source":"normal","encounterId":"filter-ui","rewardId":"qa"+str(n)}
		var piece:Dictionary=scene.loot_bridge.generate(context,123,n)
		if not piece.is_empty(): inv.add(piece)
	var before:Dictionary=inv.export_state()
	scene._toggle_menu(p)
	ck(p.panel.visible and paused and p._filter_rarity.visible,"real paused filter menu")
	ck(p.bag_list.item_count==inv.bag().size() and inv.bag().size()>0,"all pieces by default")
	p._filter_rarity.select(3)
	p._filter_rarity.item_selected.emit(3)
	ck(p.bag_list.item_count==0 and inv.export_state()==before,"filter hides, never deletes")
	p._filter_rarity.select(0)
	p._filter_rarity.item_selected.emit(0)
	p._filter_slot.select(1)
	p._filter_slot.item_selected.emit(1)
	var expected:int=inv.bag().filter(func(item):return item.slot=="arma").size()
	ck(p.bag_list.item_count==expected and inv.export_state()==before,"real slot filter")
	p._filter_slot.select(0)
	p._filter_slot.item_selected.emit(0)
	ck(p.bag_list.item_count==inv.bag().size(),"reset reveals all")
	scene._close_panels()
	ck(not paused,"resume")
	print("FILTER_UI ",checks-failures,"/",checks)
	quit(1 if failures else 0)
