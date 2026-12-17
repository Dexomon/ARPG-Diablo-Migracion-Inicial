extends SceneTree
const Audit = preload("res://scripts/presentation_v2/v2_canonical_skill_hud/skill_hud_audit.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Authority = preload("res://scripts/integration/skill_authority.gd")
const Legacy = preload("res://scripts/abilities/catalog.gd")
const Controller = preload("res://scripts/abilities/controller.gd")
class Progress:
	extends RefCounted
	var level := 70
	func snapshot() -> Dictionary: return {"level": level}
class RuntimeQuote:
	extends RefCounted
	var authority
	var resource := 100.0
	var left := 0.0
	func inspection(slot: int) -> Dictionary:
		var q: Dictionary = authority.quote(slot, {"resource": resource, "cooldownRemaining": left, "costReduction": 0.0, "cooldownReduction": 0.0})
		q.remaining = left
		q.charges = 2 if slot < 2 else -1
		q.rechargeRemaining = 0.0
		return q
class PlayerFixture:
	extends Node
	var skill_runtime
	var skill_authority
	var skill_ids: Array = []
	var abilities = Controller.new()
	var active := true
	var inventory_open := false
	var attack_timer := 0.0
	var dodge_timer := 0.0
	var skill_timer := 0.0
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
	var p := PlayerFixture.new()
	root.add_child(p)
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		var progress := Progress.new()
		var auth := Authority.new()
		check(auth.configure(cls, progress), "real authority config " + cls)
		p.skill_authority = auth
		var runtime := RuntimeQuote.new()
		runtime.authority = auth
		p.skill_runtime = runtime
		p.abilities.character_class = cls
		p.skill_ids.clear()
		for skill in Legacy.for_class(cls):
			p.skill_ids.append(skill.id)
		var id: String = auth.snapshot().slots[0]
		check(auth.select_rune(id, 0, auth.snapshot().revision), "actual rune selection")
		var original := auth.snapshot()
		var hud := Audit.inspect(p)
		check(hud.ready and hud.slots.size() == 6, "six canonical slots " + cls)
		check(hud.slots[0].rune == Catalog.get_rune(id, 0).name, "rune from catalog")
		check(hud.slots[0].inputReady, "ready without gate")
		p.inventory_open = true
		hud = Audit.inspect(p)
		check(not hud.slots[0].inputReady and hud.slots[0].allowed, "menu gate not mutated")
		p.inventory_open = false
		runtime.left = 2.4
		hud = Audit.inspect(p)
		check(hud.slots[0].reason == "cooldown" and is_equal_approx(hud.slots[0].remaining, 2.4), "cooldown quote")
		runtime.left = 0.0
		runtime.resource = 0.0
		hud = Audit.inspect(p)
		check(hud.slots[0].reason == "resource", "resource quote")
		check(auth.snapshot() == original, "read-only authority")
		p.skill_runtime = null
		hud = Audit.inspect(p)
		check(hud.ready and hud.mode == "legacy" and hud.slots.size() == 2, "actual two-slot fallback")
	var low := Progress.new()
	low.level = 1
	var low_auth := Authority.new()
	check(low_auth.configure("guerrero", low), "level one authority")
	var rt := RuntimeQuote.new()
	rt.authority = low_auth
	p.skill_authority = low_auth
	p.skill_runtime = rt
	var quotes: Array = []
	for i in range(6):
		quotes.append(rt.inspection(i))
	var locked := Audit.inspect(p)
	check(locked.slots.any(func(row): return row.reason == "locked" and not row.inputReady), "real unlock gate")
	quotes[0].reason = "return"
	quotes[0].allowed = true
	quotes[0].beaconRemaining = 4.1
	check(Audit.canonical(low_auth.snapshot(), quotes, false).slots[0].inputReady, "return fixture")
	quotes[0].reason = "channel"
	quotes[0].allowed = false
	check(not Audit.canonical(low_auth.snapshot(), quotes, false).slots[0].inputReady, "channel fixture")
	quotes[0].skillId = "invalid"
	check(not Audit.canonical(low_auth.snapshot(), quotes, false).ready, "reject quote identity mismatch")
	# A canonical partial authority must not masquerade as legacy.
	p.skill_runtime = RuntimeQuote.new()
	p.skill_authority = null
	check(not Audit.inspect(p).ready and Audit.inspect(p).mode == "canonical", "missing authority")
	check(Audit.inspect(null).mode == "absent", "missing actor")
	var host := HBoxContainer.new()
	root.add_child(host)
	var label := Label.new()
	host.add_child(label)
	check(Audit.focus_capture(host).is_empty(), "passive labels no focus")
	var button := Button.new()
	host.add_child(button)
	check(Audit.focus_capture(host).size() == 1, "focus audit finds unintended button")
	button.hide()
	check(Audit.focus_capture(host).is_empty(), "hidden control excluded")
	host.free()
	p.free()
	print("GODOT-128D: %d/%d" % [checks-failures, checks])
	quit(1 if failures else 0)
