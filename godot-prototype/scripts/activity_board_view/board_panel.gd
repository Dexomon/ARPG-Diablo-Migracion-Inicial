extends "../activity_view/activity_view.gd"
## Reuse canonical contract validation, quote/intent and fresh-clock confirmation.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Waymark=preload("waymark.gd")
var request_back: Callable

func setup()->void:
	panel.theme=Style.theme()
	heading.text="Tablero de expediciones"
	heading.add_theme_font_size_override("font_size",26)
	confirm.text="Confirmar solicitud"

func valid_model(v:Dictionary)->bool:
	if not super.valid_model(v) or not v.get("capabilities") is Dictionary or not v.get("error","") is String:return false
	for key in ["start","quote","abandon","claim"]:
		if not v.capabilities.get(key,false) is bool:return false
	for o in v.offers:
		if Catalog.get_type(o.context.activityType).is_empty():return false
		for key in ["level","tier","difficultyIndex"]:
			if not o.context.get(key) is int:return false
		if o.get("availability","available") not in ["available","blocked","pending"]:return false
		for key in ["reason","rewardText"]:
			if not o.get(key,"") is String or o.get(key,"").length()>256:return false
	return true

func _intent(model:Dictionary,o:Dictionary,kind:String)->Dictionary:
	if not model.capabilities.get(kind,false) or not model.get("error","").is_empty():return {}
	if kind in ["start","quote"] and o.get("availability","available")!="available":return {}
	return super._intent(model,o,kind)

func toggle()->void:
	if request_back.is_valid():request_back.call()

func objective(o:Dictionary)->String:
	if o.context.activityType=="contract":return "%s × %d" % [o.offer.target,o.offer.goal]
	if o.has("objectiveId"):return Endgame.get_objective(o.objectiveId).description
	return "Llenar la barra y derrotar al Guardián"

func card_status(o:Dictionary)->String:
	if o.status=="active":return "En curso"
	if o.status!="offered":return {"won":"Completada","failed":"Finalizada","claimed":"Reclamada"}.get(o.status,"Pendiente")
	if o.get("availability")=="pending":return "Pendiente"
	return "Disponible" if not intent(o,"start").is_empty() else "Bloqueada"

func describe(o:Dictionary)->String:
	var q:=Catalog.entry_quote(o.context)
	var cost:="Sin cotización" if q.is_empty() else "%d piedras" % q.stoneCost
	var reward:String=o.get("rewardText","")
	if reward.is_empty() and o.context.activityType=="contract":reward=o.offer.rewardKind
	if reward.is_empty():reward="Pendiente de confirmación"
	var difficulty:int=o.context.difficultyIndex
	var difficulty_text:="No disponible"
	if difficulty in range(4):difficulty_text=["Normal","Difícil","Experto","Maestro"][difficulty]
	elif difficulty>=4 and difficulty<=23:difficulty_text="Tormento %d" % (difficulty-3)
	return "%s · %s · Nivel mínimo %d · Tier %d\nEntrada: %s · Premio: %s\n%s" % [card_status(o),difficulty_text,Catalog.get_type(o.context.activityType).minLevel,o.context.tier,cost,reward,o.get("reason","")]

func draw_rows()->void:
	if data.offers.is_empty():detail.text="Sin ofertas."
	for o in data.offers:
		var card:=PanelContainer.new()
		card.add_theme_stylebox_override("panel",Style.box(Style.CARD,Style.BORDER,12))
		rows.add_child(card)
		var col:=VBoxContainer.new()
		card.add_child(col)
		var header:=HBoxContainer.new()
		col.add_child(header)
		var seal:=Waymark.new()
		seal.activity_type=o.context.activityType
		seal.custom_minimum_size=Vector2(32,32)
		header.add_child(seal)
		var name:=Label.new()
		name.text="%s · %s" % [Catalog.get_type(o.context.activityType).name,card_status(o)]
		header.add_child(name)
		var goal:=Label.new()
		goal.text=objective(o)
		col.add_child(goal)
		var bar:=HBoxContainer.new()
		col.add_child(bar)
		var info:=describe(o)
		button(bar,"Detalles",choose.bind({},info)).tooltip_text=info
		for pair in [["quote","Consultar"],["start","Iniciar"]]:
			var cmd:=intent(o,pair[0])
			var b:=button(bar,pair[1],choose.bind(cmd,info))
			b.tooltip_text=info
			b.disabled=cmd.is_empty()
	if not data.get("error","").is_empty():detail.text=data.error

func submit()->void:
	var previous:=sent.duplicate()
	super.submit()
	if previous!=sent:
		detail.text=data.get("error","")
		if detail.text.is_empty():detail.text="Solicitud enviada."
