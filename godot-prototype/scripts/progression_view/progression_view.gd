extends "../stash_view/authority_panel.gd"
const Rebirth = preload("../rebirth_core/rebirth_rules.gd")
const Report = preload("../stat_inspection_core/stat_report.gd")

func setup()->void:
	heading.text="Progresión del personaje"

func valid_model(v:Dictionary)->bool:
	for key in ["progression","preview","authority","snapshot"]:
		if not v.get(key) is Dictionary:return false
	return true

func _value(v:Variant)->String:
	if (v is int or v is float) and is_finite(v) and v>=0:return str(v)
	return "desconocido"

func _line(text:String)->void:
	var label:=Label.new()
	label.text=text
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(label)

func _quote()->Dictionary:
	var a:Dictionary=data.authority
	if a.get("characterId")!=owner_id or a.get("revision")!=data.revision or not a.get("level") is int or not a.get("paragonRank") is int or data.progression.get("level")!=a.level or data.progression.get("paragonRank")!=a.paragonRank:
		return {"allowed":false,"reason":"identidad, progreso o revisión sin verificar"}
	return Rebirth.quote(a,data.snapshot)

func draw_rows()->void:
	var p:Dictionary=data.progression
	_line("Nivel %s · Paragon %s" % [_value(p.get("level")),_value(p.get("paragonRank"))])
	var target:="Próximo ascenso"
	if p.get("level")==70:target="Próximo rango Paragon"
	_line("%s · XP %s / %s" % [target,_value(p.get("xp")),_value(p.get("required"))])
	for group in Report.report(data.preview,p).groups:
		if group.id not in ["Ataque","Defensa"]:continue
		for row in group.rows:
			_line("%s · %s %s" % [row.label,_value(row.value),row.unit])
	var quote:=_quote()
	_line("Renacer · Paragon requerido: "+_value(quote.get("requiredParagon")))
	var b:=button(rows,"Revisar propuesta de Renacer",prepare)
	b.disabled=not quote.allowed
	if b.disabled:_line("No disponible · "+str(quote.reason))

func prepare()->void:
	clear_selection()
	if data.is_empty():return
	var q:=_quote()
	if not q.allowed:return
	var text:="Se reinician Paragon, su asignación y la XP del rango.\nSe conservan: "+", ".join(q.retain)
	text+="\nBeneficios previstos: "+JSON.stringify(q.benefits)
	choose({"kind":"request_rebirth_review","characterId":owner_id,"revision":data.revision,"quote":q},text)
