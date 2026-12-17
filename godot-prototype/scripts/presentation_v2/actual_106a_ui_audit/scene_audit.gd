extends RefCounted
const Skills = preload("res://scripts/presentation_v2/v2_canonical_skill_hud/skill_hud_audit.gd")
## Explicit diagnostic for the actual combat_preview host, run after UI refresh.
## Does not change visibility, menu state, layout, progression or saved data.

static func _panel(owner: Variant) -> Control:
	if is_instance_valid(owner):
		var p: Variant = owner.get("panel")
		if p is Control:
			return p
	return null

static func _visible(control: Variant) -> bool:
	return is_instance_valid(control) and control is Control and control.is_visible_in_tree()

static func _label(control: Variant) -> String:
	return control.text if is_instance_valid(control) and control is Label else ""

static func evaluate(actor: Object, panels: Dictionary, skill_bar: Control, reward_text: String, inspection: Dictionary, journal_notice: String, viewport: Rect2) -> Dictionary:
	var findings: Array[Dictionary] = []
	var visible: Array[String] = []
	for name in panels:
		if _visible(panels[name]):
			visible.append(str(name))
			var rect: Rect2 = panels[name].get_global_rect()
			if rect.has_area() and not viewport.encloses(rect):
				findings.append({"id":"panel_outside_viewport","panel":name})
	if visible.size() > 1:
		findings.append({"id":"multiple_modal_panels","panels":visible.duplicate()})
	if not visible.is_empty() and is_instance_valid(actor) and actor.get("inventory_open") != true:
		findings.append({"id":"modal_input_open"})
	if _visible(skill_bar):
		var hud := Skills.inspect(actor)
		if not hud.ready:
			findings.append({"id":"skill_contract_invalid","detail":hud.issues})
		if hud.mode != "canonical":
			findings.append({"id":"canonical_bar_in_legacy_mode"})
		var focus := Skills.focus_capture(skill_bar)
		if not focus.is_empty():
			findings.append({"id":"passive_hud_focus","detail":focus})
		var rect := skill_bar.get_global_rect()
		if rect.has_area() and not viewport.encloses(rect):
			findings.append({"id":"skill_bar_outside_viewport"})
		# Historical 106A/130A pilot label paints from q.allowed alone.
		# Report only a specific runtime-ready slot whose host gate is closed.
		for row in hud.slots:
			if row.allowed and not row.inputReady:
				findings.append({"id":"skill_runtime_ready_host_blocked","slot":row.slot})
	if inspection.get("queued") is int and inspection.queued > 0:
		if not reward_text.to_lower().contains("recibos") and not reward_text.to_lower().contains("por resolver"):
			findings.append({"id":"queued_receipts_not_exposed"})
	if "journal" in visible:
		if journal_notice.strip_edges().is_empty():
			findings.append({"id":"missing_journal_scope"})
		elif not journal_notice.to_lower().contains("renacer"):
			findings.append({"id":"rebirth_scope_not_explicit"})
	return {"findings":findings,"visible":visible}

static func inspect_host(host: Object, viewport: Rect2) -> Dictionary:
	if not is_instance_valid(host):
		return {"findings":[{"id":"host_missing"}],"visible":[]}
	var rewards: Variant = host.get("_rewards")
	var info := {}
	if is_instance_valid(rewards) and rewards.has_method("inspection"):
		var value: Variant = rewards.call("inspection")
		if value is Dictionary:
			info = value
	return evaluate(host.get("_actor"), {"inventory":_panel(host.get("_inventory_panel")), "skills":_panel(host.get("_skill_panel")), "contracts":host.get("_contract_panel"), "journal":host.get("_journal_panel")}, host.get("_skill_bar"), _label(host.get("_reward_status")), info, _label(host.get("_journal_notice")), viewport)
