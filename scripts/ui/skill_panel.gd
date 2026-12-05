extends CanvasLayer
const Style = preload("res://scripts/ui/hud_theme.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Runtime = preload("res://scripts/integration/skill_runtime.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const KIND_LABELS={"aoe":"Área","dash":"Embestida","proj":"Proyectil","fan":"Abanico","heal":"Curación","shield":"Escudo","zone":"Zona persistente","buff":"Mejora temporal","turret":"Torreta","beam":"Rayo","overload":"Sobrecarga","totem":"Tótem","spiral":"Espiral","absorb":"Barrera explosiva","storm":"Tormenta","pulse":"Pulsos de área","leap":"Salto","rain":"Lluvia de impactos","drain":"Drenaje","blades":"Cuchillas","frostnova":"Nova de escarcha","e_chain":"Cadena","e_barrage":"Aluvión","e_ring":"Anillo","e_meteor":"Meteoro","e_summon":"Invocación","e_blink":"Salto de fase","e_blackhole":"Agujero negro","orbit":"Orbital","mark":"Marca","boomer":"Búmeran","recall":"Retorno","charge":"Carga","contagio":"Contagio"}
var authority
var can_edit: Callable
var panel: PanelContainer
var slots: Array[Button]=[]
var list: ItemList
var detail: Label
var rune_buttons:Array[Button]=[]
var assign_button:Button
var remove_button:Button
var message:Label
var _slot:=0
var _id:=""
func _ready()->void:
	layer=23
	process_mode=Node.PROCESS_MODE_ALWAYS
	panel=PanelContainer.new()
	add_child(panel)
	panel.theme=Style.theme()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var body:=VBoxContainer.new()
	panel.add_child(body)
	var top:=HBoxContainer.new()
	body.add_child(top)
	var title:=Style.label("GRIMORIO · Habilidades y runas",22,Style.BRONZE)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var close:=Button.new()
	close.text="Cerrar · Esc"
	close.pressed.connect(panel.hide)
	top.add_child(close)
	var bar:=GridContainer.new()
	bar.columns=3
	body.add_child(bar)
	for i in 6:
		var button:=Button.new()
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.pressed.connect(_pick_slot.bind(i))
		bar.add_child(button)
		slots.append(button)
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	list=ItemList.new()
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	list.size_flags_stretch_ratio=0.85
	list.custom_minimum_size.x=225
	list.item_selected.connect(_pick_skill)
	columns.add_child(list)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	columns.add_child(scroll)
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(right)
	detail=Style.label("",15)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(detail)
	assign_button=Button.new()
	assign_button.text="Equipar en ranura seleccionada"
	assign_button.pressed.connect(_assign)
	right.add_child(assign_button)
	right.add_child(Style.label("RUNAS · una por habilidad",15,Style.BRONZE))
	remove_button=Button.new()
	remove_button.text="Sin runa"
	remove_button.pressed.connect(_rune.bind(-1))
	right.add_child(remove_button)
	for i in 5:
		var button:=Button.new()
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_rune.bind(i))
		right.add_child(button)
		rune_buttons.append(button)
	message=Style.label("",13,Style.MUTED)
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_child(message)
	get_viewport().size_changed.connect(_fit)
	_fit()
	panel.hide()
func _fit()->void:
	var screen:=get_viewport().get_visible_rect().size
	var w:=minf(880,screen.x-32)
	var h:=minf(600,screen.y-32)
	panel.offset_left=-w/2
	panel.offset_right=w/2
	panel.offset_top=-h/2
	panel.offset_bottom=h/2
func toggle()->bool:
	if panel.visible: panel.hide()
	else:
		_id=authority.snapshot().slots[_slot]
		refresh()
		panel.show()
		list.grab_focus()
	return panel.visible
func _pick_slot(i:int)->void:
	_slot=i
	_id=authority.snapshot().slots[i]
	refresh()
func _pick_skill(i:int)->void:
	_id=list.get_item_metadata(i)
	_show_detail()
func refresh()->void:
	var state:Dictionary=authority.snapshot()
	var level:int=authority.authority().level
	for i in 6:
		var s:=Catalog.get_skill(state.slots[i])
		slots[i].text="%s%d · %s"%(["▸ " if i==_slot else "",i+1,s.name])
		slots[i].tooltip_text=s.name
	list.clear()
	for s in Catalog.list_for_class(state.cls):
		var caption:String=s.name+" · Nv %d"%s.unlockLevel
		if not Runtime.supported(s): caption+=" · pendiente"
		if level<s.unlockLevel: caption="🔒 "+caption
		var i:=list.add_item(caption)
		list.set_item_metadata(i,s.id)
		if s.id==_id: list.select(i)
	_show_detail()
func _show_detail()->void:
	var state:Dictionary=authority.snapshot()
	var level:int=authority.authority().level
	var s:=Catalog.get_skill(_id)
	if s.is_empty(): return
	var edit:bool=can_edit.call()
	var supported:=Runtime.supported(s)
	var current:int=state.runes.get(_id,-1)
	var plan:=Spec.compose(_id,current)
	var actual:Dictionary=plan.legacyParams
	var type_label:String=KIND_LABELS.get(plan.kind,"Definitiva" if plan.kind.begins_with("ult_") else plan.kind)
	detail.text="%s\nNivel %d · %s\nCoste base %.0f · Recarga %.1fs"%[s.name,s.unlockLevel,type_label,s.cost*plan.costScale,s.cooldownSeconds*plan.cooldownScale]
	if not actual.has("mx") and actual.get("m",0)>0: detail.text+="\nCoeficiente de arma %.2f"%actual.m
	if not actual.has("mx") and actual.has("dur"): detail.text+=" · Duración %.1fs"%actual.dur
	if actual.get("ch",0): detail.text+="\nMantené pulsada la tecla para canalizar; consume recurso cada 0,3 s."
	if plan.kind=="recall": detail.text+="\nPrimera pulsación: baliza (8 s). Segunda: regreso si el camino está libre, sin coste adicional."
	if current>=0: detail.text+="\nRuna activa: "+plan.rune.name
	var adaptation:String=plan.operations[0].params.get("adaptation","")
	if adaptation=="heal_over_time_same_total": detail.text+="\nAdaptación: reparte la curación total en 6 pulsos durante 1,8 s."
	elif adaptation=="fan_explosion_radius_from_six_px": detail.text+="\nAdaptación: cada proyectil explota al impactar (radio %.2f m)."%[plan.operations[0].params.legacyDistance/32.0]
	detail.text+="\n"+("Disponible en combate (piloto)" if plan.status=="ready_for_adapter" else "Catálogo migrado: ejecución pendiente")
	assign_button.disabled=not edit or level<s.unlockLevel or not supported
	assign_button.text="Equipar en ranura %d"%(_slot+1)
	remove_button.disabled=not edit or current==-1
	for i in 5:
		var r:=Catalog.get_rune(_id,i)
		var usable:=Runtime.supported(s,r)
		rune_buttons[i].text="%s%s · Nv %d\n%s%s"%["✓ " if current==i else "",r.name,r.unlockLevel,r.description,"" if usable else " · efecto pendiente"]
		rune_buttons[i].disabled=not edit or level<r.unlockLevel or not usable
	message.text="Seleccioná una ranura y una habilidad. Ranuras 1–2: dos cargas recuperables. Las variantes tienen efectos y costes propios." if edit else "Consultá el grimorio; modificá la build en el Refugio para evitar reiniciar enfriamientos."
func _assign()->void:
	if not can_edit.call() or not Runtime.supported(Catalog.get_skill(_id)): return
	authority.assign(_slot,_id,authority.snapshot().revision)
	refresh()
func _rune(i:int)->void:
	if not can_edit.call() or (i>=0 and not Runtime.supported(Catalog.get_skill(_id),Catalog.get_rune(_id,i))): return
	authority.select_rune(_id,i,authority.snapshot().revision)
	_show_detail()
