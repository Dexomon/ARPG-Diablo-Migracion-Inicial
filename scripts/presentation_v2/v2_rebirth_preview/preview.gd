extends VBoxContainer
const Rules=preload("res://scripts/rebirth_core/rebirth_rules.gd")
var _rows:=VBoxContainer.new()
var _ack:=CheckBox.new()
var _quote:Dictionary={}
static func project(authority:Dictionary,snapshot:Dictionary,confirmed:bool)->Dictionary:
	if not confirmed:return {}
	var q:=Rules.quote(authority,snapshot)
	if not q.get("allowed",false):return {"allowed":false,"reason":q.get("reason","invalid"),"requiredParagon":q.get("requiredParagon")}
	return {"allowed":true,"requiredParagon":q.requiredParagon,"retain":q.retain.duplicate(),"reset":q.reset.duplicate(true),"benefits":q.benefits.duplicate(true),"identity":q.identity.duplicate(true)}
func _ready()->void:
	add_child(_rows)
	_ack.text="Entiendo qué se conserva y qué se reinicia"
	add_child(_ack)
	_ack.disabled=true
func refresh(authority:Dictionary,snapshot:Dictionary,confirmed:bool)->void:
	var p:=project(authority,snapshot,confirmed)
	if p!=_quote:_ack.button_pressed=false
	_quote=p
	for n in _rows.get_children():_rows.remove_child(n);n.queue_free()
	_ack.disabled=not p.get("allowed",false)
	if p.is_empty():return
	var reasons={"level":"Nivel 70 requerido","paragon":"Paragon insuficiente","cap":"Límite alcanzado","unknown_ruleset":"Reglas no disponibles","snapshot":"Datos cambiaron","invalid":"Datos inválidos"}
	if not p.allowed:
		_line(str(reasons.get(p.reason,p.reason)))
		if p.requiredParagon!=null:_line("Paragon requerido: "+str(p.requiredParagon))
		return
	_line("Paragon requerido: "+str(p.requiredParagon))
	_line("Conserva: "+", ".join(p.retain))
	_line("Reinicia: Paragon "+str(p.reset.paragonRank)+", asignación vacía, XP "+str(p.reset.xp))
	var b:Dictionary=p.benefits
	_line("Renacer: "+str(b.rebirthCount)+" · Esquirlas: +"+str(b.bloodShardsAdded)+" · Temporada: +"+str(b.seasonPointsAdded))
	_line("Daño y vida final: +%.1f%% / +%.1f%%"%[100*b.finalDamageBonus,100*b.finalHealthBonus])
	_line("XP y oro: +%.1f%% / +%.1f%%"%[100*b.xpBonus,100*b.goldFindBonus])
	_line("Gema legendaria: rango nuevo %d; aumento existente %d; máximo %d"%[b.legendaryGemDraw.newRank,b.legendaryGemDraw.existingIncrease,b.legendaryGemDraw.maxRank])
	_line("Salud completa: "+("Sí" if b.restoreFullHealth else "No"))
	_line("Vista previa: no ejecuta renacer")
func _line(t:String)->void:
	var l:=Label.new();l.text=t;l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;_rows.add_child(l)
## Local acknowledgement only; no request/commit signal.
func acknowledged()->bool:
	return _quote.get("allowed",false) and _ack.button_pressed
