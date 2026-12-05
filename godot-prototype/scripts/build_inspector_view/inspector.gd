extends "../stash_view/authority_panel.gd"
const Classes = preload("../character/class_catalog.gd")
const Filter = preload("../stash_core/filter_rules.gd")
const METRICS := ["DPS básico","Vida máxima","Resistencia","Armadura"]

func setup()->void:
	heading.text="Inspector de equipamiento"

func _number(v:Variant)->bool:
	return (v is int or v is float) and is_finite(v) and v>=0

func valid_model(v:Dictionary)->bool:
	if v.get("cls") not in Classes.IDS or not v.get("candidateId") is String or v.candidateId.is_empty() or v.get("slot") not in Filter.SLOTS or not v.get("targetSlot") is String or not v.get("twoHandVerified") is bool or not v.get("twoHand") is bool:return false
	var result:Variant=v.get("comparison")
	if not result is Dictionary or not result.get("available") is bool:return false
	if result.available:
		if not result.get("metrics") is Array or result.metrics.size()>METRICS.size():return false
		var seen:={}
		for row in result.metrics:
			if not row is Dictionary or row.get("name") not in METRICS or seen.has(row.name):return false
			for key in ["old","new"]:
				if row.get(key)!=null and not _number(row[key]):return false
			seen[row.name]=true
	elif not result.get("reason") is String:return false
	for field in ["before","after"]:
		if not v.get(field) is Array or v[field].size()>512:return false
		var ids:={}
		for source in v[field]:
			if not source is Dictionary or not source.get("id") is String or source.id.is_empty() or ids.has(source.id) or not source.get("source") is String or not source.get("category") is String or not source.get("stat") is String or not _number(source.get("value")):return false
			ids[source.id]=true
	return true

func snapshot()->Dictionary:
	return data.duplicate(true)

func _line(text:String,color:=Color.WHITE)->void:
	var label:=Label.new()
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.text=text
	label.add_theme_color_override("font_color",color)
	rows.add_child(label)

func reason()->String:
	if data.slot!=data.targetSlot:return "Ranuras incompatibles"
	if data.twoHand and (data.slot!="arma" or not data.twoHandVerified):return "Compatibilidad a dos manos sin verificar"
	return "" if data.comparison.available else str(data.comparison.reason)

func draw_rows()->void:
	_line("%s · %s · %s" % [data.cls,data.candidateId,data.slot])
	var blocked:=reason()
	if not blocked.is_empty() or not data.comparison.available:
		_line("Sin comparación · "+blocked)
	else:
		var metrics:Dictionary={}
		for row in data.comparison.metrics:metrics[row.name]=row
		for name in METRICS:
			var row:Dictionary=metrics.get(name,{})
			if row.get("old")==null or row.get("new")==null:
				_line(name+" · desconocido")
				continue
			var delta:=float(row.new)-float(row.old)
			var direction:="Igual"
			var color:=Color.WHITE
			if delta>0:direction="Aumenta";color=Color.LIGHT_GREEN
			elif delta<0:direction="Disminuye";color=Color.LIGHT_SALMON
			_line("%s · %s → %s · %s (%+.4f)" % [name,row.old,row.new,direction,delta],color)
		button(rows,"Solicitar cotización",choose.bind({"kind":"quote","characterId":owner_id,"revision":data.revision,"itemId":data.candidateId},"Consultar este reemplazo"))
	for field in ["before","after"]:
		_line("Fuentes actuales" if field=="before" else "Fuentes con el reemplazo")
		if data[field].is_empty():_line("Sin fuentes informadas")
		for source in data[field]:
			_line("%s · %s · %s %s · %s" % [source.category,source.source,source.stat,source.value,source.id])
