extends SceneTree
const Index = preload("res://scripts/integration_c/c136_field_index.gd")
const View = preload("res://scripts/collection_view/collection.gd")
const State = preload("res://scripts/collection_core/state.gd")
var failures := 0
var checks := 0
var snapshot := State.empty("reader")
var authority := {"characterId":"reader","activeCharacterId":"reader","events":{}}

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func add(kind: String, target: String, profile: String = "") -> void:
	var id := "event/"+str(snapshot.revision)
	var event := {"id":id,"kind":kind,"targetId":target,"count":1}
	authority.events[id] = {"event":event,"occurrenceId":id,"archetype":profile}
	snapshot = State.apply(snapshot,event,authority)
	check(not snapshot.is_empty(),"receipt "+id)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var index := Index.new()
	var entries := State.Catalog.list_entries("all")
	var all := {}
	for row in entries: all[row.id] = true
	index.rebuild(entries,all)
	var bosses := 0
	for row in entries:
		var card := index.get_card(row.id)
		check(not card.is_empty(),"card "+row.id)
		for other: String in card.links:
			check(row.id in index.get_card(other).links,"symmetric "+row.id)
		if row.kind=="bestiary":
			check(not card.links.is_empty() and card.text.contains("Aviso"),"tactics "+row.id)
			check(index.matches(row.id,"",card.act,card.shape),"filters "+row.id)
			if index.matches(row.id,"",-1,"guardian"): bosses += 1
	check(bosses==5,"five guardians")
	check(Index.fold("  ÁREA  ")=="area","accent")
	index.rebuild(entries,{"discovery/f0":true})
	check(index.get_card("discovery/f0").links.is_empty(),"no secret neighbor")
	check(not index.matches("bestiary/forest-archer","",0,"line"),"unknown attack")
	add("discover","f0")
	add("defeat","forest-archer","normal")
	add("discover","town")
	var view := View.new()
	root.add_child(view)
	view.configure(func(): return snapshot)
	view.toggle()
	var before := snapshot.duplicate(true)
	view._category.select(1)
	view._attack.select(Index.FILTERS.find("line"))
	view._render()
	check(view._table.item_count==1,"hidden siblings excluded")
	view._select(0)
	check(view._detail.text.contains("Disparo") and view._related.item_count==1,"only known field")
	view._go_to_link()
	check(view._title.text==Index.World.display_name("f0") and view._related.item_count==2,"visited exits")
	view._go_back()
	check(view._selected_id=="bestiary/forest-archer" and view._trail.is_empty(),"back")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	for dims: Vector2i in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size = dims
		await process_frame
		await process_frame
		var rect := view.panel.get_global_rect()
		check(rect.end.x<=dims.x and rect.end.y<=dims.y and view._table.size.y>100,"layout "+str(dims))
	check(snapshot==before,"no mutations")
	snapshot = {}
	view.refresh()
	check(view._table.item_count==0 and view._related.item_count==0 and view._selected_id.is_empty(),"invalid clears")
	view.free()
	print("C136 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
