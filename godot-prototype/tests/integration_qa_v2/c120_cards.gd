extends SceneTree
const Cards = preload("res://scripts/integration_c/c120_skill_card.gd")
const PanelScript = preload("res://scripts/ui/skill_panel.gd")
const Authority = preload("res://scripts/integration/skill_authority.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Spec = preload("res://scripts/skill_execution_core/execution_spec.gd")
var failures := 0
var cases := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		if failures < 8: push_error(what)

func verify_class(cls: String) -> void:
	var p := Progress.new()
	p.enable_test_level()
	p.set_test_level(70)
	var auth := Authority.new()
	check(auth.configure(cls, p), cls)
	var book := PanelScript.new()
	book.authority = auth
	book.can_edit = func(): return true
	book.read_effective = func(): return {"resourceCost":.20, "cooldown":.15}
	root.add_child(book)
	book.toggle()
	for size in [Vector2i(960,540), Vector2i(1280,720), Vector2i(1920,1080)]:
		root.size = size
		await process_frame
		await process_frame
		check(root.get_visible_rect().encloses(book.panel.get_global_rect()), "layout " + str(size))
		for index in book.list.item_count:
			book.list.select(index)
			book.list.item_selected.emit(index)
			check(book.detail.text in book.list.get_item_tooltip(index) and "Recarga" in book.detail.text, "detail")
	for skill in Catalog.list_for_class(cls):
		check(auth.assign(0, skill.id, auth.snapshot().revision), skill.id)
		for index in range(-1,5):
			check(auth.select_rune(skill.id, index, auth.snapshot().revision), skill.id)
			var plan := Spec.compose(skill.id, index)
			for pair in [Vector2.ZERO, Vector2(.2,.15), Vector2(.35,.4)]:
				var stats := {"resourceCost":pair.x, "cooldown":pair.y}
				var view := Cards.describe(plan, stats, plan.kind)
				var q := auth.quote(0, {"resource":100, "cooldownRemaining":0,
					"costReduction":pair.x,"cooldownReduction":pair.y})
				check(view.terms.cost == q.cost and view.terms.cooldownSeconds == q.cooldownSeconds, skill.id)
				check(not view.body.is_empty() and Catalog.resource(cls).name in view.label, "description " + skill.id)
				cases += 1
	book.free()

func _run() -> void:
	for cls in ["guerrero","cazador"]:
		await verify_class(cls)
	check(cases == 720, "coverage")
	print("C120 ", cases, " cases, errors ", failures)
	quit(int(failures > 0))
