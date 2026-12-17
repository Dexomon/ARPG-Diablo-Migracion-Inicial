extends SceneTree
const Readout = preload("res://scripts/presentation_v2/v2_receipt_presentation/receipt_readout.gd")
const View = preload("res://scripts/presentation_v2/v2_receipt_presentation/receipt_label.gd")
class Rewards:
	extends RefCounted
	var data := {"events": 5, "completed": 3, "queued": 2, "pending": 1, "gold": 200, "bag": 4, "level": 9, "pieces": 8, "pendingLimit": 128, "queueLimit": 4096}
	var calls := 0
	func inspection() -> Dictionary:
		calls += 1
		return data
	func activity_receipt(id: String) -> Dictionary:
		return {"id": id, "kind": "contract", "complete": true, "pendingItem": true, "income": true, "loot": true, "rewardKind": "item"} if id == "contract-result/real" else {}
var checks := 0
var failures := 0
func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(msg)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var r := Rewards.new()
	var original := r.data.duplicate(true)
	var view := Readout.inspect(r, "contract-result/real")
	check(view.available and view.counts == original, "canonical counts exact")
	check(view.receipt.id == "contract-result/real" and view.receipt.complete and view.receipt.pendingItem, "confirmed and awaiting item coexist")
	check(view.lines.has("Recibos confirmados: 3/5"), "confirmed count")
	check(view.lines.has("Por resolver: 2") and view.lines.has("Objetos pendientes: 1"), "distinct counters")
	view.counts.gold = 0
	check(r.data == original, "detached data")
	check(not Readout.inspect(null).available, "missing authority")
	check(not Readout.from_snapshot({"pending": -1, "gold": true, "events": "8"}).available, "malformed counts")
	view = Readout.from_snapshot({"gold": 0, "pending": 0})
	check(view.counts.size() == 2 and not view.counts.has("completed"), "partial not fabricated")
	check(Readout.inspect(r, "unknown").receipt.is_empty(), "unknown id never synthesized")
	check(Readout.from_snapshot({"events": 2,"completed": 3}).lines == ["Sin detalles de recompensas disponibles"], "inconsistent total not displayed")
	var panel := View.new()
	root.add_child(panel)
	panel.refresh(r, "contract-result/real")
	var before := panel.text
	for i in range(20):
		panel.refresh(r, "contract-result/real")
	check(panel.refreshes == 1 and panel.text == before, "refresh deduplicated")
	r.data.pending = 0
	panel.refresh(r)
	check(panel.refreshes == 2 and not panel.text.contains("Contrato:"), "updated and stale receipt removed")
	panel.refresh(null)
	check(panel.text.contains("no disponibles") and not panel.text.contains("Oro:"), "detach removes stale")
	panel.clear()
	check(panel.text == "" and panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and panel.focus_mode == Control.FOCUS_NONE, "cleanup, no focus")
	panel.free()
	print("GODOT-127D: %d/%d" % [checks-failures, checks])
	quit(1 if failures else 0)
