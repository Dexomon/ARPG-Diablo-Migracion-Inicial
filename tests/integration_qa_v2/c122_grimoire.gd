extends "res://tests/integration_qa_v2/c120_cards.gd"
const Reader = preload("res://scripts/integration_c/c122_rune_reader.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")

func _reader(cls: String) -> void:
	var auth := Authority.new()
	check(auth.configure(cls, Progress.new()), "configure " + cls)
	var book := PanelScript.new()
	book.authority = auth
	book.can_edit = func(): return true
	root.add_child(book)
	book.toggle()
	var before := auth.snapshot()
	book._compare.button_pressed = true
	check(not book._choices.visible and book.assign_button.disabled, "reader mode")
	for index in book.list.item_count:
		book.list.select(index)
		book.list.item_selected.emit(index)
		var id: String = book.list.get_item_metadata(index)
		var content: String = book._rune_detail.text
		check(content == Reader.compare(id, -1, 1, {}), id)
		for r in 5:
			check(Catalog.get_rune(id, r).name in content, "rune " + id)
		book._assign()
		book._rune(0)
		check(auth.snapshot() == before, "read only")
	book._compare.button_pressed = false
	check(book._choices.visible, "return to details")
	book.free()

func _run() -> void:
	for cls in ["nigromante", "monje"]:
		await verify_class(cls)
	for cls in Classes.IDS:
		_reader(cls)
	var army := Cards.describe(Spec.compose("nigromante/5", 0), {}, "Mejora", 70)
	check("3 aliados durante 12 s" in army.body and "Mejora personal" in army.body, "separate durations")
	check("conservan su duración" in Reader.compare("nigromante/5", 0, 70, {}), "unchanged summons")
	check(Reader.compare("inexistente/0", -1, 1, {}).is_empty(), "unknown")
	check(cases == 720, "coverage")
	print("C122 ", cases, " cases, errors ", failures)
	quit(int(failures > 0))
