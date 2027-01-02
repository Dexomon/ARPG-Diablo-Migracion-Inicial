extends SceneTree
const View = preload("res://scripts/collection_view/collection.gd")
const State = preload("res://scripts/collection_core/state.gd")
const Assets = preload("res://scripts/asset_core/asset_catalog.gd")
var checks := 0
var failures := 0
var current := State.empty("observer")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var view := View.new()
	root.add_child(view)
	view.configure(func(): return current)
	view.toggle()
	view._category.select(1)
	view._render()
	view._select(0)
	var stage := view._pose
	var preview := view._preview
	check(not stage.visible and not preview.has_model() and stage._registry==null,"hidden entry")
	var proof := {"characterId":"observer","activeCharacterId":"observer","events":{}}
	for row in State.Creatures.list_creatures():
		var event_id := "qa/"+str(current.revision)
		var event := {"id":event_id,"kind":"defeat","targetId":row.id,"count":1}
		proof.events[event_id] = {"event":event,"occurrenceId":event_id,"archetype":row.archetypes[0]}
		current = State.apply(current,event,proof)
	check(State.validate(current,proof),"confirmed collection")
	var before := current.duplicate(true)
	view.refresh()
	var original_viewport := preview._viewport
	var baseline := preview._stage.get_child_count()
	var previous: WeakRef
	paused = true
	for i in view._visible_rows.size():
		var id: String = view._visible_rows[i].targetId
		view._select(i)
		check(previous==null or previous.get_ref()==null,"release before "+id)
		check(preview.has_model()==Assets.creature_asset(id).available,"original "+id)
		stage._toggle.button_pressed = true
		check(stage._tools.visible and preview.has_model() and stage._clips.item_count>=4,"field "+id)
		if not preview.has_model() or stage._player==null: continue
		check(preview._viewport==original_viewport and preview._stage.get_child_count()==baseline+1,"single model")
		previous = weakref(preview._model)
		for j in stage._clips.item_count:
			stage._play(j)
			check(stage._running and stage._length>0,"play "+id)
			stage._seek(500)
			check(not stage._running and is_equal_approx(stage._time,stage._length*.5),"scrub")
			stage._set_running(true)
			stage._process(.01)
			check(stage._time<stage._length and stage._time>=0,"loop")
		preview.orbit(TAU*4,20)
		check(preview._zoom==2.0 and preview._camera.position.is_finite(),"zoom in")
		preview.orbit(-TAU*3,-20)
		check(is_equal_approx(preview._zoom,.7),"zoom out")
		if i==0:
			await process_frame
			stage._toggle.button_pressed = false
			check(previous.get_ref()==null and not stage.is_processing(),"stop on static")
	view.toggle()
	check(paused and not stage.is_processing() and not preview.has_model(),"close while paused")
	check(previous.get_ref()==null and preview._rest.is_empty(),"no stale joints")
	check(before==current,"no mutation")
	paused = false
	view.free()
	print("C136 poses ",checks," checks, ",failures," failures")
	quit(int(failures>0))
