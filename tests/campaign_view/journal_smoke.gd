extends SceneTree
const View := preload("res://scripts/campaign_view/journal.gd")
const Campaign := preload("res://scripts/campaign_core/campaign_catalog.gd")
var checks:=0
var failed:=0
var provider_data: Variant={}
var calls: Array[Dictionary]=[]
var accept := true
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func provide() -> Variant:
	return provider_data
func action(intent: Dictionary) -> bool:
	calls.append(intent.duplicate(true))
	intent.id="malicious callback mutation"
	return accept
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var v:=View.new()
	root.add_child(v)
	provider_data={"chapterId":0,"quests":[{"id":"camp-0-arrival","status":"completed","progress":1,"revision":1},
		{"id":"camp-0-interior-0","status":"active","progress":0,"revision":1}],"dialogue":{"id":"camp-0-brief","revision":1},
		"services":[{"id":"tablon-quests","available":true,"revision":1},{"id":"cocinero-fish","available":false,"revision":1}]}
	var original: Dictionary=provider_data.duplicate(true)
	v.configure(provide,action)
	check(not v.panel.visible and v.process_mode==Node.PROCESS_MODE_ALWAYS,"initial")
	check(v.toggle(),"toggle open")
	check(v.panel.find_child("Close",true,false).has_focus(),"initial focus")
	await process_frame
	for size_ in [Vector2i(960,540),Vector2i(1280,720)]:
		root.content_scale_size=Vector2i.ZERO
		root.size=size_
		await process_frame
		await process_frame
		var rect: Rect2=v.panel.get_global_rect()
		print("resolution ",size_," actual ",root.size," visible ",root.get_visible_rect()," panel ",rect)
		check(rect.size.x>500 and rect.size.y>300 and rect.position.x>=0 and rect.end.x<=root.size.x and rect.end.y<=root.size.y,"fit")
		check(v.panel.find_child("Scroll",true,false) is ScrollContainer,"scroll")
		var act: OptionButton=v.panel.find_child("Acts",true,false)
		check(act.item_count==5,"five acts")
		for index in range(5):
			act.select(index)
			act.item_selected.emit(index)
			check(count_named(v.panel,"Quest_")==Campaign.objectives(index).size(),"all objectives")
		act.select(0)
		act.item_selected.emit(0)
	var b: Button=v.panel.find_child("Action_track_camp-0-interior-0",true,false)
	check(b!=null and not b.disabled,"track available")
	accept=false
	b.pressed.emit()
	check(calls.size()==1 and calls[-1].kind=="track","rejected callback")
	accept=true
	b.pressed.emit()
	check(calls.size()==2 and calls[-1].id=="camp-0-interior-0","accepted track")
	b.pressed.emit()
	check(calls.size()==2,"stale no duplicate")
	b=v.panel.find_child("Action_track_camp-0-interior-0",true,false)
	check(b.disabled,"accepted dedup")
	var dialogue: Button=v.panel.find_child("Action_dialogue_camp-0-brief",true,false)
	dialogue.pressed.emit()
	check(calls[-1].choice=="close","dialogue callback")
	var svc: Button=v.panel.find_child("Action_service_tablon-quests",true,false)
	svc.pressed.emit()
	check(calls[-1].kind=="service","service callback")
	check(v.panel.find_child("Action_service_cocinero-fish",true,false)==null,"disabled service")
	check(provider_data==original,"provider untouched")
	root.get_tree().paused=true
	check(v.toggle()==false and root.get_tree().paused,"close no pause mutation")
	check(v.toggle() and root.get_tree().paused,"open while paused")
	root.get_tree().paused=false
	var invalids: Array=[null,[],{},{"chapterId":6,"quests":[],"dialogue":{},"services":[]}]
	for field in ["quests","dialogue","services"]:
		var bad:=original.duplicate(true)
		bad[field]=[null]
		invalids.append(bad)
	var duplicate:=original.duplicate(true); duplicate.quests.append(duplicate.quests[0])
	invalids.append(duplicate)
	var bad_progress:=original.duplicate(true); bad_progress.quests[0].progress=999
	invalids.append(bad_progress)
	var bad_service:=original.duplicate(true); bad_service.services[0].id="fake"
	invalids.append(bad_service)
	for x in invalids:
		provider_data=x
		v.refresh()
		check(count_named(v.panel,"Action_")==0,"invalid disabled")
	provider_data=original.duplicate(true)
	provider_data.quests[1].revision=2
	v.refresh()
	b=v.panel.find_child("Action_track_camp-0-interior-0",true,false)
	check(not b.disabled,"new revision")
	b.pressed.emit()
	check(calls[-1].revision==2,"revised intent")
	var close: Button=v.panel.find_child("Close",true,false)
	close.pressed.emit()
	check(not v.panel.visible,"close button")
	check(v.toggle(),"open for escape")
	var escape:=InputEventKey.new()
	escape.keycode=KEY_ESCAPE
	escape.pressed=true
	v._unhandled_key_input(escape)
	check(not v.panel.visible,"escape closes")
	v.free()
	await process_frame
	print("CAMPAIGN_VIEW: ",checks-failed,"/",checks)
	quit(int(failed>0))
func count_named(node: Node,prefix: String) -> int:
	var n:=int(str(node.name).begins_with(prefix))
	for child in node.get_children():
		n+=count_named(child,prefix)
	return n
