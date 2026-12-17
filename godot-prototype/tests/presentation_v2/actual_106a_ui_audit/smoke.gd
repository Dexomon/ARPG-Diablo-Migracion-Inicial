extends SceneTree
const Audit = preload("res://scripts/presentation_v2/actual_106a_ui_audit/scene_audit.gd")
class Actor:
	extends Node
	var inventory_open := false
	var active := true
	var skill_runtime
	var skill_authority
	var skill_ids: Array = []
	var abilities
	var attack_timer := 0.0
	var dodge_timer := 0.0
	var skill_timer := 0.0
var checks := 0
var failures := 0
func check(ok:bool,msg:String)->void:
	checks += 1
	if not ok:
		failures += 1
		push_error(msg)
func _initialize()->void:call_deferred("_run")
func _ids(view: Dictionary)->Array:
	return view.findings.map(func(row):return row.id)
func _run()->void:
	var actor := Actor.new()
	root.add_child(actor)
	var inventory := PanelContainer.new()
	var journal := PanelContainer.new()
	var bar := PanelContainer.new()
	for panel in [inventory,journal,bar]:
		root.add_child(panel)
		panel.position = Vector2(20,20)
		panel.size = Vector2(200,100)
	var bounds := Rect2(0,0,1280,720)
	var panels := {"inventory":inventory,"journal":journal}
	check(_ids(Audit.inspect_host(null,bounds)) == ["host_missing"], "absent host")
	bar.hide()
	journal.hide()
	var old := Audit.evaluate(actor,panels,bar,"I · Mochila 1/60 · Oro 20 · Pendientes 1",{"pending":1,"queued":2},"",bounds)
	check("queued_receipts_not_exposed" in _ids(old),"106A old caption reproduces missing receipts")
	check("modal_input_open" in _ids(old),"open modal without actor gate")
	actor.inventory_open = true
	var now := Audit.evaluate(actor,panels,bar,"I · Mochila 1/60 · Oro 20 · Objetos pendientes 1 · Recibos 2",{"pending":1,"queued":2},"",bounds)
	check(now.findings.is_empty(),"130A.4 caption preserves queue")
	journal.show()
	var bad := Audit.evaluate(actor,panels,bar,"",{},"",bounds)
	check("multiple_modal_panels" in _ids(bad) and "missing_journal_scope" in _ids(bad),"modal conflict and missing notice")
	inventory.hide()
	journal.position=Vector2(1200,600)
	bad=Audit.evaluate(actor,panels,bar,"",{},"Diario local UTC",bounds)
	check("panel_outside_viewport" in _ids(bad) and "rebirth_scope_not_explicit" in _ids(bad),"bounds and preview scope")
	journal.position=Vector2(20,20)
	check(Audit.evaluate(actor,panels,bar,"",{},"Diario local UTC · sin premios ni ejecución de renacer.",bounds).findings.is_empty(),"current notice and bounds")
	bar.show()
	var button := Button.new()
	bar.add_child(button)
	var issues := _ids(Audit.evaluate(actor,panels,bar,"",{},"sin ejecución de renacer",bounds))
	check("skill_contract_invalid" in issues and "canonical_bar_in_legacy_mode" in issues and "passive_hud_focus" in issues,"wrong bar visible and focus")
	bar.hide()
	journal.hide()
	actor.inventory_open = false
	check(Audit.evaluate(actor,panels,bar,"",{},"",bounds).findings.is_empty(),"all closed no stale findings")
	for node in [actor,inventory,journal,bar]:node.free()
	print("GODOT-129D: %d/%d" % [checks-failures,checks])
	quit(1 if failures else 0)
