extends "../stash_view/authority_panel.gd"
const Rules = preload("../build_core/preset_rules.gd")
const Skills = preload("../skill_core/skill_catalog.gd")
const Stats = preload("../stat_inspection_core/stat_report.gd")
var name_input := LineEdit.new()

func setup() -> void:
	heading.text = "Configuraciones de personaje"
	name_input.placeholder_text = "Nombre de la configuración"
	name_input.max_length = 48
	controls.add_child(name_input)
	name_input.text_changed.connect(func(_s): clear_selection())
	button(controls,"Capturar",prepare.bind("capture",""))

func valid_model(v: Dictionary) -> bool:
	if not v.get("authority") is Dictionary or v.authority.get("characterId") != v.characterId or not v.authority.get("cls") is String or not v.get("presets") is Array or v.presets.size() > 8 or not v.get("ownedIds") is Array or not v.get("current") is Dictionary or not v.get("preview") is Dictionary:
		return false
	var ids := {}
	for row in v.presets:
		if not row is Dictionary or not row.get("id") is String or row.id.is_empty() or ids.has(row.id) or not row.get("name") is String or not row.get("preset") is Dictionary or row.preset.get("characterId") != v.characterId or not row.get("gearIds") is Array or not row.get("preview") is Dictionary:
			return false
		ids[row.id] = true
	return true

func draw_rows() -> void:
	for row in data.presets:
		var line := HBoxContainer.new()
		rows.add_child(line)
		var label := Label.new()
		label.text = row.name
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(label)
		for pair in [["quote","Comparar"],["apply","Aplicar"],["rename","Renombrar"],["delete","Eliminar"]]:
			button(line,pair[1],prepare.bind(pair[0],row.id))

func prepare(kind: String, id: String) -> void:
	clear_selection()
	if data.is_empty(): return
	var command := {"kind":kind,"presetId":id,"characterId":owner_id,"revision":data.revision}
	if kind in ["capture","rename"]:
		command.name = name_input.text.strip_edges()
		if command.name.is_empty(): return
	if kind == "capture":
		if data.presets.size() >= 8 or not Rules.validate(data.current,data.authority): return
		choose(command,"Guardar la configuración actual como "+command.name)
		return
	for row in data.presets:
		if row.id != id: continue
		if kind in ["rename","delete"]:
			choose(command,"Confirmar cambio en "+row.name)
			return
		if not kind in ["quote","apply"]: return
		var q := Rules.quote(row.preset,data.authority)
		if not q.allowed:
			detail.text = q.reason
			return
		var names: Array[String] = []
		for skill in row.preset.slots:
			names.append(str(Skills.get_skill(skill).name)+" [runa "+str(row.preset.runes.get(skill,-1))+"]")
		var summary := "%s · Atlas %d · Paragon %s" % [", ".join(names),row.preset.allocated.size(),JSON.stringify(row.preset.paragon)]
		for change in Stats.compare(data.preview,row.preview):
			if change.delta != null and change.delta != 0: summary += " · %s %+.2f" % [change.id,change.delta]
		for key in ["slots","runes","allocated","masteries","jewels","paragon","plan"]:
			if row.preset.get(key) != data.current.get(key): summary += " · cambia "+key
		var seen := {}
		for gear_id in row.gearIds:
			if not gear_id is String or gear_id not in data.ownedIds or seen.has(gear_id):
				detail.text = summary+" · Referencia de equipo inválida"
				return
			seen[gear_id] = true
		choose(command,summary+" · Equipo referenciado: "+", ".join(row.gearIds)+" · Coste sin cotizar")
		return
