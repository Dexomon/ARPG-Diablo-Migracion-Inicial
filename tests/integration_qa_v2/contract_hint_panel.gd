extends SceneTree
## The panel is only a projection; fixtures test UI states, not rewards.
const ContractPanelScript = preload("res://scripts/ui/world_v2_contract_panel.gd")
const Board = preload("res://scripts/activities/contract_board.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr(label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var board := Board.new()
	if not board.configure(42,"hint-panel",1):
		quit(1)
		return
	var snapshot := board.snapshot()
	var before := snapshot.duplicate(true)
	var id: String = snapshot.offers[0].id
	var panel := ContractPanelScript.new()
	root.add_child(panel)
	panel.show()
	var intents: Array[String] = []
	panel.accept_requested.connect(func(value: String): intents.append(value))
	panel.regional_hint_provider = func(offers: Array) -> Dictionary:
		var hints := {}
		if not offers.is_empty():
			hints[offers[0].id] = "No regional destination"
		return hints
	panel.refresh(snapshot,true,true)
	var row: Dictionary = panel._rows[0]
	check("Sin ruta regional por ahora" in row.title.text,"inline notice")
	check(row.button.tooltip_text == "No regional destination" and row.title.tooltip_text == row.button.tooltip_text,"reason accessible")
	check(not row.button.disabled and row.action == "accept","hint does not block a possible future contract")
	check(intents.is_empty() and snapshot == before and board.snapshot() == before,"refresh is read-only")
	row.button.pressed.emit()
	check(intents == [id] and board.snapshot() == before,"one intent, no authority")
	var completed := snapshot.duplicate(true)
	completed.active = [{"id":id,"progress":snapshot.offers[0].goal}]
	panel.refresh(completed,true,true)
	row = panel._rows[0]
	check(row.action == "claim" and not row.button.disabled,"valid claim unchanged")
	check(row.button.tooltip_text.is_empty() and not "Sin ruta regional" in row.title.text,"completed notice cleared")
	panel.refresh({},false,false)
	row = panel._rows[0]
	check(row.button.disabled and row.button.tooltip_text.is_empty() and row.title.tooltip_text.is_empty(),"hidden row cleared")
	panel.regional_hint_provider = Callable()
	panel.refresh(snapshot,true,true)
	row = panel._rows[0]
	check(row.button.tooltip_text.is_empty() and not "Sin ruta regional" in row.title.text,"legacy panel unchanged")
	check(intents == [id] and board.snapshot() == before,"no duplicate intent or mutation")
	panel.queue_free()
	await process_frame
	print("CONTRACT_HINT_PANEL ",checks-failures,"/",checks)
	quit(1 if failures else 0)
