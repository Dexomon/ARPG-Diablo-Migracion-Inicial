extends SceneTree
const Authority = preload("res://scripts/integration/skill_authority.gd")
const Runtime = preload("res://scripts/integration/skill_runtime.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const PanelScript = preload("res://scripts/ui/skill_panel.gd")
const Player = preload("res://scripts/player.gd")
const Actions = preload("res://scripts/input_actions.gd")
var errors := 0
var checks := 0
var cases := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(label)

func _initialize() -> void:
	_run.call_deferred()

func _class_cases(cls: String) -> void:
	var progress := Progress.new()
	var a := Authority.new()
	check(a.configure(cls, progress), cls)
	var start := a.snapshot()
	var bar: Array = start.slots
	var wrong := "monje" if cls != "monje" else "guerrero"
	check(not a.configure(wrong, progress), "cannot rebind")
	check(not Authority.new().configure(wrong, progress, start), "cannot restore foreign class")
	var bad := start.duplicate(true)
	bad.slots[1] = bad.slots[0]
	var rejected := Authority.new()
	check(not rejected.configure(cls, progress, bad) and rejected.authority().is_empty(), "atomic duplicate rejection")
	check(not a.assign(1, bar[1], start.revision), "locked")
	check(not a.select_rune(bar[0], 0, start.revision) and a.snapshot() == start, "locked rune")
	progress.enable_test_level()
	progress.set_test_level(70)
	var runtime := Runtime.new()
	check(not runtime.inspection(-1).allowed and not runtime.inspection(6).allowed, "bounds")
	runtime.free()
	var panel := PanelScript.new()
	panel.authority = a
	panel.can_edit = func(): return true
	root.add_child(panel)
	panel.toggle()
	panel._pick_skill(1)
	check("Intercambiar" in panel.assign_button.text, "swap preview")
	check(a.select_rune(bar[0], 0, start.revision), "external change")
	var fresh := a.snapshot()
	panel._assign()
	check(a.snapshot() == fresh and "No se aplicó" in panel.message.text, "stale click")
	panel._assign()
	check(a.snapshot().slots[0] == bar[1] and a.snapshot().slots[1] == bar[0], "swap")
	panel._pick_slot(1)
	panel._rune(-1)
	check(a.snapshot().runes.is_empty(), "clear rune")
	panel._pick_skill(6)
	check("Reemplaza" in panel.message.text, "replace preview")
	var clean := a.snapshot()
	panel.can_edit = func(): return false
	panel._assign()
	check(a.snapshot() == clean, "edit gate rechecked")
	panel.free()
	for skill in Catalog.list_for_class(cls):
		var slot := cases % 6
		var prior := a.snapshot()
		var candidate := a.preview_assign(slot, skill.id, prior.revision)
		check(not candidate.is_empty() and a.snapshot() == prior, "preview " + skill.id)
		check(a.assign(slot, skill.id, prior.revision), "assign " + skill.id)
		var equipped := a.snapshot()
		check(equipped.slots.size() == 6 and equipped.slots[slot] == skill.id, "destination")
		for id in equipped.slots:
			check(equipped.slots.count(id) == 1, "unique")
		check(not a.assign(slot, skill.id, prior.revision), "stale")
		cases += 1
	var p := Player.new()
	p.character_class = cls
	root.add_child(p)
	p.set_physics_process(false)
	p.abilities.resource = 0
	Input.action_press("attack")
	p._physics_process(0.0)
	Input.action_release("attack")
	check(p.attack_timer > 0 and p.abilities.resource == 0, "basic with empty resource")
	p.free()

func _run() -> void:
	Actions.configure()
	await physics_frame
	for cls in Classes.IDS:
		_class_cases(cls)
	check(cases == 140, "catalog")
	print("C119 ", checks - errors, "/", checks, " skill cases=", cases)
	quit(int(errors > 0))
