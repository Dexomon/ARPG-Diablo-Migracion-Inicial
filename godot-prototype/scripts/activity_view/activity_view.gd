extends "../stash_view/authority_panel.gd"
const Catalog = preload("../activities/activity_catalog.gd")
const Contracts = preload("../activities/contract_catalog.gd")
const Endgame = preload("../endgame_core/endgame_catalog.gd")

var latest_clock := -1
var latest_revision := -1

func configure(p: Callable, a: Callable) -> void:
	latest_clock = -1
	latest_revision = -1
	super.configure(p,a)

func read_provider() -> Dictionary:
	var model := super.read_provider()
	if model.is_empty() or model.nowMs < latest_clock or model.revision < latest_revision:
		return {}
	latest_clock = model.nowMs
	latest_revision = model.revision
	return model

func confirmation_valid(current: Dictionary) -> bool:
	var comparable := current.duplicate()
	comparable.nowMs = data.nowMs
	if comparable != data: return false
	for offer in current.offers:
		if offer.context.runId == pending.get("runId"):
			return _intent(current,offer,pending.get("kind","")) == pending
	return false

func setup() -> void:
	heading.text = "Expediciones y contratos"

func valid_model(v: Dictionary) -> bool:
	if not v.get("offers") is Array or v.offers.size()>128 or not v.get("receipts") is Array or not v.get("activeId") is String or not v.get("paused") is bool or not v.get("nowMs") is int or v.nowMs < 0 or v.nowMs > 9007199254740991:
		return false
	var seen := {}
	var receipts := {}
	for id in v.receipts:
		if not id is String or id.is_empty() or receipts.has(id): return false
		receipts[id] = true
	for o in v.offers:
		if not o is Dictionary or not o.get("context") is Dictionary or not o.context.get("runId") is String or seen.has(o.context.runId) or not o.get("progress") is int or o.progress<0 or not o.get("status") in ["offered","active","won","failed","claimed"]:
			return false
		seen[o.context.runId] = true
		if o.status == "active" and o.context.runId != v.activeId: return false
		if not o.context.get("activityType") is String: return false
		if o.has("objectiveId") and (not o.objectiveId is String or Endgame.get_objective(o.objectiveId).is_empty()): return false
		if o.context.activityType == "contract":
			if not o.get("boardId") is String or not o.get("offer") is Dictionary or not o.context.get("seed") is int or not o.context.get("level") is int: return false
			if o.offer not in Contracts.generate_offers(o.context.seed,o.boardId,o.context.level): return false
	return v.activeId.is_empty() or seen.has(v.activeId)

func draw_rows() -> void:
	for o in data.offers:
		var c:Dictionary = o.context
		var meta := Catalog.get_type(str(c.get("activityType","")))
		if meta.is_empty(): continue
		var box := VBoxContainer.new()
		rows.add_child(box)
		var q := Catalog.entry_quote(c)
		var text := "%s · nivel %s · dificultad %s · tier %s" % [meta.name,c.get("level"),c.get("difficultyIndex"),c.get("tier")]
		var goal := "Progreso y Guardián"
		var reward := "Resolución por la autoridad de recompensas"
		if meta.id == "contract":
			goal = "%s × %s" % [o.offer.target,o.offer.goal]
			reward = o.offer.rewardKind
		if o.has("objectiveId"): goal += " · "+str(Endgame.get_objective(o.objectiveId).description)
		text += "\n%s · Progreso %s · %s" % [goal,o.progress,reward]
		if not q.is_empty(): text += " · Piedras %d" % q.stoneCost
		if o.has("deadlineMs") and o.deadlineMs is int: text += " · %d s" % ceili(maxi(0,o.deadlineMs-data.nowMs)/1000.0)
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = text
		box.add_child(label)
		var actions := HBoxContainer.new()
		box.add_child(actions)
		for pair in [["quote","Consultar"],["start","Iniciar"],["abandon","Abandonar"],["claim","Reclamar"]]:
			var cmd := intent(o,pair[0])
			var b := button(actions,pair[1],choose.bind(cmd,text))
			b.disabled = cmd.is_empty()

func intent(o: Dictionary, kind: String) -> Dictionary:
	return _intent(data,o,kind)

func _intent(model: Dictionary, o: Dictionary, kind: String) -> Dictionary:
	var c: Dictionary = o.context
	var q := Catalog.entry_quote(c)
	if q.is_empty() or model.paused: return {}
	var cmd := {"kind":kind,"characterId":owner_id,"revision":model.revision,"runId":c.runId,"receiptId":q.receiptId}
	if c.activityType == "contract": cmd.contractId = o.offer.id
	if kind in ["quote","start"]:
		if o.status != "offered" or not model.activeId.is_empty() or q.receiptId in model.receipts: return {}
	elif kind in ["abandon","claim"]:
		if q.receiptId not in model.receipts: return {}
		if kind == "abandon":
			if o.status != "active" or model.activeId != c.runId: return {}
			if q.timeLimitMs and (not o.get("deadlineMs") is int or model.nowMs >= o.deadlineMs): return {}
		else:
			if o.status != "won": return {}
			var receipt: String = "contract-result/"+str(o.offer.id) if c.activityType=="contract" else "activity-result/"+str(c.runId)
			if o.get("claimReceipt") != receipt or receipt in model.receipts: return {}
			cmd.receiptId = receipt
	else: return {}
	return cmd
