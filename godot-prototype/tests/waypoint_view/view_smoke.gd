extends SceneTree
const Scene:=preload("res://scenes/waypoint_view/waypoint_view.tscn")
const Fixture:=preload("fixture.gd")
const Demo:=preload("res://scenes/qa/waypoint_demo.tscn")
var checks:=0
var failed:=0
var _intents:Array[Dictionary]=[]
var _closed:=0

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failed+=1;printerr("FAIL ",label)

func find(n:Node,id:String)->Control:
	return n.find_child(id,true,false) as Control

func frame()->void:
	await process_frame
	await process_frame

func mouse(viewport:Viewport,p:Vector2,button:MouseButton=MOUSE_BUTTON_LEFT)->void:
	var motion:=InputEventMouseMotion.new();motion.position=p;motion.global_position=p
	viewport.push_input(motion,true)
	var event:=InputEventMouseButton.new()
	event.position=p;event.global_position=p;event.button_index=button
	event.pressed=true;viewport.push_input(event,true)
	event=event.duplicate();event.pressed=false;viewport.push_input(event,true)
	await frame()

func click(viewport:Viewport,control:Control)->void:
	await mouse(viewport,control.get_global_rect().get_center())

func accept(viewport:Viewport,control:Control)->void:
	control.grab_focus();await frame()
	check(control.has_focus(),"keyboard focus "+str(control.name))
	var event:=InputEventKey.new();event.keycode=KEY_ENTER;event.pressed=true;viewport.push_input(event,true)
	event=event.duplicate();event.pressed=false;viewport.push_input(event,true)
	await frame()

func check_geometry(view:Control,size:Vector2i)->void:
	var bounds:=Rect2(Vector2.ZERO,Vector2(size))
	for id in ["Title","Close","Context","Atlas","RouteGraph","DestinationScroll","Actions","Selection","Status","Travel","Return","Cancel"]:
		var c:=find(view,id)
		check(c!=null and bounds.encloses(c.get_global_rect()),"visible "+id+" "+str(size)+" "+str(c.get_global_rect() if c else Rect2()))
	var graph:=find(view,"RouteGraph")
	var nodes:Array[Rect2]=[]
	for child in graph.get_children():
		var rect:Rect2=child.get_global_rect()
		check(graph.get_global_rect().encloses(rect),"map button within graph")
		for other in nodes:check(not rect.intersects(other),"map buttons no overlap")
		nodes.append(rect)
	var scroll:=find(view,"DestinationScroll") as ScrollContainer
	check(scroll.get_v_scroll_bar().max_value>scroll.get_v_scroll_bar().page,"scrollable 36 rows")
	var footer:=find(view,"Actions");check(not footer.get_global_rect().intersects(scroll.get_global_rect()),"footer outside list")

func run_size(size:Vector2i)->void:
	var vp:=SubViewport.new();vp.size=size;vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
	var view:=Scene.instantiate() as Control
	var a:=Fixture.authority()
	check(view.configure(a),"configure before ready")
	check(not view.configure(a),"single bind")
	vp.add_child(view)
	_intents.clear();view.action_requested.connect(func(intent:Dictionary)->void:_intents.append(intent))
	view.close_requested.connect(func()->void:_closed+=1)
	await frame()
	check_geometry(view,size)
	var travel:=find(view,"Travel") as Button
	var back:=find(view,"Return") as Button
	var cancel:=find(view,"Cancel") as Button
	var detail:=find(view,"Selection") as Label
	var status:=find(view,"Status") as Label
	var scroll:=find(view,"DestinationScroll") as ScrollContainer
	check(travel.disabled and not back.disabled,"current destination not travel")
	# Mouse map -> locked secondary -> reason; map hub -> two-step.
	await click(vp,find(view,"Map_c"))
	check(travel.disabled and detail.text.contains("no habilitado"),"locked map selection")
	await click(vp,find(view,"Map_town"))
	check(not travel.disabled and detail.text.contains("Refugio"),"hub via map")
	await click(vp,travel)
	check(_intents.is_empty() and travel.text=="Confirmar viaje" and not cancel.disabled,"first click only pending")
	check(view.refresh(a) and travel.text=="Confirmar viaje","same revision no-op")
	await click(vp,cancel)
	check(_intents.is_empty() and travel.text=="Viajar al destino","cancel")
	# Scroll real wheel. Focus list row and accept Enter.
	scroll.scroll_vertical=0;await frame()
	await mouse(vp,scroll.get_global_rect().get_center(),MOUSE_BUTTON_WHEEL_DOWN)
	check(scroll.scroll_vertical>0,"mouse wheel scroll")
	var row:=find(view,"Row_f1") as Button
	await accept(vp,row)
	check(detail.text.contains("Mar de Cenizas") and not travel.disabled,"keyboard selects row")
	check((find(view,"Act") as OptionButton).selected==1,"act follows list")
	await accept(vp,travel)
	check(_intents.is_empty(),"keyboard confirm arm")
	await accept(vp,travel)
	check(_intents.size()==1 and _intents[0]=={"kind":"travel","characterId":"qa/waypoints","revision":1,"waypointId":"waypoint/f1","zoneId":"f1"},"exact travel intent")
	check(travel.disabled and back.disabled,"waiting no duplicate")
	await click(vp,travel)
	check(_intents.size()==1,"repeat suppressed")
	check(view.refresh(a) and travel.disabled,"same revision not acknowledgement")
	var b:=Fixture.authority(2)
	check(view.refresh(b),"new revision accepts")
	await click(vp,back)
	check(back.text=="Confirmar regreso" and _intents.size()==1,"return armed")
	var stale:=Fixture.authority(1)
	check(not view.refresh(stale) and travel.disabled and back.disabled,"stale fail closed")
	check(not view.refresh(b),"same revision can't recover from invalid")
	b=Fixture.authority(3)
	check(view.refresh(b) and back.text=="Regresar al Refugio","fresh cancels confirmation")
	await click(vp,back);await click(vp,back)
	check(_intents.size()==2 and _intents[1]=={"kind":"return","characterId":"qa/waypoints","revision":3,"waypointId":"waypoint/town","zoneId":"town"},"exact return intent")
	b=Fixture.authority(4);b.channelState="channeling";b.channelRemainingMs=3000
	check(view.refresh(b) and travel.disabled and back.disabled and status.text.contains("3.0"),"channel provider")
	b.channelRemainingMs=1500
	check(view.refresh(b) and status.text.contains("1.5"),"same revision countdown")
	await frame()
	check(status.text.contains("1.5"),"no local timer")
	b.channelRemainingMs=1600
	check(not view.refresh(b) and back.disabled,"increasing same rev invalid")
	b=Fixture.authority(5);b.channelState="cancelled";b.channelReason="Canal interrumpido por daño."
	check(view.refresh(b) and status.text.contains("daño"),"damage provider")
	b=Fixture.authority(6);b.inCombat=true
	check(view.refresh(b) and travel.disabled and back.disabled and status.text.contains("Combate"),"combat lock")
	b.inCombat=false
	check(not view.refresh(b) and back.disabled,"changed same revision invalid")
	b=Fixture.authority(7);b.atWaypointId=""
	check(view.refresh(b) and travel.disabled and not back.disabled,"contact required only travel")
	b.characterId="qa/other";b.revision=8
	check(not view.refresh(b) and back.disabled,"cross character invalid")
	b=Fixture.authority(8);b.availableWaypointIds=["waypoint/town"];b.destinationReasons={"waypoint/f1":"Campaña bloqueada."}
	check(view.refresh(b),"campaign snapshot")
	view.select_waypoint("waypoint/f1")
	check(travel.disabled and detail.text.contains("Campaña"),"campaign reason")
	b.destinationReasons["waypoint/f1"]="mutated"
	check(detail.text.contains("Campaña"),"copied provider")
	var prior:=_closed
	await click(vp,find(view,"Close"))
	check(_closed==prior+1,"close emits separately")
	check_geometry(view,size)
	vp.free()
	await frame()
	print("WAYPOINT_VIEW viewport ",size," tested")

func run_extra(size:Vector2i)->void:
	var vp:=SubViewport.new();vp.size=size;root.add_child(vp)
	var demo:=Demo.instantiate();vp.add_child(demo);await frame()
	var displayed:=find(demo,"WaypointView")
	check(displayed!=null and Rect2(Vector2.ZERO,Vector2(size)).encloses(find(displayed,"Actions").get_global_rect()),"demo footer fits")
	check(demo.get_child(0).get_child(0).text.contains("DEMO QA"),"demo synthetic warning")
	demo.free()
	var view:=Scene.instantiate() as Control;vp.add_child(view)
	var a:=Fixture.authority()
	check(view.configure(a),"configure after ready")
	await frame()
	var back:=find(view,"Return") as Button
	await click(vp,back)
	check(back.text=="Confirmar regreso","armed before revision")
	a=Fixture.authority(2)
	check(view.refresh(a) and back.text=="Regresar al Refugio","revision cancels previous confirmation")
	# Callback can remove the UI immediately, as A does on navigation.
	var events:Array[Dictionary]=[]
	view.action_requested.connect(func(value:Dictionary)->void:
		events.append(value);vp.remove_child(view))
	await click(vp,back);await click(vp,back)
	check(events.size()==1 and events[0].revision==2 and view.get_parent()==null,"synchronous removal")
	view.free();vp.free();await frame()

func _initialize()->void:call_deferred("_run")
func _run()->void:
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		await run_size(size)
		await run_extra(size)
	print("WAYPOINT_VIEW ",checks-failed,"/",checks," | 3 viewports | ",failed," failures")
	quit(1 if failed else 0)
