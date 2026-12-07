extends SceneTree
var errors := []
var requests := []
func check(ok: bool, what: String):
	if not ok: errors.append(what)
func _initialize(): call_deferred("run")

# Layout-only fixture with more destinations than fit even in a 1080p window.
func targets(id: String) -> Array:
	var rows := []
	if id=="g1":
		for i in 80: rows.append({"itemId":"qa-%d"%i,"label":"Coraza %d"%i,"index":1,"cost":{}})
	return rows

func run():
	var view = preload("res://scenes/workshop_redesign/workshop_view.tscn").instantiate()
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(view)
	view.action_requested.connect(func(r): requests.append(r))
	var rev := 0
	for size_px in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1738,978),Vector2i(1920,1080)]:
		root.size = size_px
		rev += 1
		var model := {"revision":rev,"gems":[{"type":"rubi","id":"g1","rank":1},{"type":"rubi","id":"g2","rank":2}],"targets":targets}
		check(view.refresh(model),"refresh")
		view.gem_list.item_selected.emit(1)
		check(view.choices.get_child_count()==0 and view.confirm.disabled,"incompatible")
		view.gem_list.item_selected.emit(0)
		await process_frame
		await process_frame
		var last: Button = view.choices.get_child(-1)
		last.grab_focus()
		await process_frame
		await process_frame
		var area: Rect2 = view.scroll.get_global_rect()
		check(view.scroll.scroll_vertical>0 and area.grow(1).encloses(last.get_global_rect()),"focus "+str(size_px))
		check(area.position.y>=view.heading.get_global_rect().end.y and area.end.y<=view.confirm.global_position.y and view.confirm.get_global_rect().end.y<=size_px.y,"fixed chrome "+str(size_px))
		last.pressed.emit()
		check(not view.confirm.disabled and view.message.text.contains("Sin coste"),"quote")
		view.confirm.pressed.emit()
		view.confirm.pressed.emit()
		check(requests.size()==rev and requests[-1].itemId=="qa-79" and requests[-1].revision==rev,"once")
		check(not view.refresh(model),"stale")
		print(size_px," foco y scroll ",view.scroll.scroll_vertical)
	view.free()
	print("Taller: ",errors)
	quit(int(not errors.is_empty()))
