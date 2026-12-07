extends "../stash_view/authority_panel.gd"
const Plan = preload("build_plan.gd")

func setup()->void:
	heading.text="Comparar configuraciones"
	confirm.hide()
	cancel.text="Limpiar comparación"
	cancel.pressed.connect(refresh)

func valid_model(v:Dictionary)->bool:
	if not v.get("authority") is Dictionary or v.authority.get("characterId")!=v.characterId or not v.get("presets") is Array or v.presets.size()>8:return false
	var ids:={}
	for row in v.presets:
		if not row is Dictionary or not row.get("id") is String or row.id.is_empty() or ids.has(row.id) or not row.get("name") is String:return false
		ids[row.id]=true
	return true

func draw_rows()->void:
	for row in data.presets:
		button(rows,row.name,inspect_preset.bind(row.id))

func inspect_preset(id:String)->void:
	refresh()
	for row in data.get("presets",[]):
		if row.id!=id:continue
		var plan:=Plan.compare(data,row)
		# Put long lists in the scrollable body, not the fixed footer.
		var lines:Array[String]=[]
		for key in plan.missing:lines.append("Falta la pieza "+key)
		for reason in plan.illegal:lines.append(str(reason))
		for delta in plan.changes:
			lines.append("%s · %s → %s" % [delta.field,JSON.stringify(delta.before),JSON.stringify(delta.after)])
		if plan.allowed and lines.is_empty():lines.append("Coincide con la configuración actual")
		var description:=Label.new()
		description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		description.text="\n".join(lines)
		rows.add_child(description)
		detail.text="Comparación válida" if plan.allowed else "Configuración bloqueada"
		cancel.grab_focus()
		return
