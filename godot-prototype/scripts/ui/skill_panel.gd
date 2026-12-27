extends CanvasLayer
const Style = preload("res://scripts/ui/obsidian/compact.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Runtime = preload("res://scripts/integration/skill_runtime.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const KIND_LABELS={"aoe":"Área","dash":"Embestida","proj":"Proyectil","fan":"Abanico","heal":"Curación","shield":"Escudo","zone":"Zona persistente","buff":"Mejora temporal","turret":"Torreta","beam":"Rayo","overload":"Sobrecarga","totem":"Tótem","spiral":"Espiral","absorb":"Barrera explosiva","storm":"Tormenta","pulse":"Pulsos de área","leap":"Salto","rain":"Lluvia de impactos","drain":"Drenaje","blades":"Cuchillas","frostnova":"Nova de escarcha","e_chain":"Cadena","e_barrage":"Aluvión","e_ring":"Anillo","e_meteor":"Meteoro","e_summon":"Invocación","e_blink":"Salto de fase","e_blackhole":"Agujero negro","orbit":"Orbital","mark":"Marca","boomer":"Búmeran","recall":"Retorno","charge":"Carga","contagio":"Contagio"}
const Symbols=preload("res://scripts/ui/skill_symbols.gd")
var _symbols=Symbols.new()
var _name:Label
var _detail_icon:TextureRect
var _rune_detail:Label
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
var _shown_revision := -1
var _id:=""
func _ready()->void:
	layer=23
	process_mode=Node.PROCESS_MODE_ALWAYS
	panel=PanelContainer.new()
	add_child(panel)
	Style.Jade.mount(panel,14,true)
	var body:=VBoxContainer.new()
	body.add_theme_constant_override("separation",7)
	panel.add_child(body)
	var top:=HBoxContainer.new()
	body.add_child(top)
	var title:=Style.label("Habilidades",23,Style.BRONZE)
	Style.Jade.heading(title,30)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var close:=Button.new()
	close.text="Cerrar · Esc"
	Style.Jade.close(close)
	close.pressed.connect(panel.hide)
	top.add_child(close)
	body.add_child(Style.label("BARRA DE COMBATE · elegí una ranura",13,Style.MUTED))
	var bar:=GridContainer.new()
	bar.columns=3
	body.add_child(bar)
	for i in 6:
		var button:=Button.new()
		button.custom_minimum_size.y=34
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.clip_text=true
		button.toggle_mode=true
		button.add_theme_constant_override("icon_max_width",24)
		button.pressed.connect(_pick_slot.bind(i))
		bar.add_child(button)
		slots.append(button)
	var columns:=HBoxContainer.new()
	columns.add_theme_constant_override("separation",12)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	var left:=VBoxContainer.new()
	left.custom_minimum_size.x=240
	columns.add_child(left)
	left.add_child(Style.label("GRIMORIO",14,Style.BRONZE))
	list=ItemList.new()
	list.size_flags_vertical=Control.SIZE_EXPAND_FILL
	list.fixed_icon_size=Vector2i(26,26)
	list.add_theme_constant_override("v_separation",8)
	list.add_theme_stylebox_override("panel",Style.frame(Style.INK))
	list.add_theme_stylebox_override("selected",Style.frame(Style.PANEL,Style.BRONZE,2))
	list.add_theme_stylebox_override("selected_focus",Style.frame(Style.PANEL,Style.BRONZE,2))
	list.item_selected.connect(_pick_skill)
	left.add_child(list)
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation",6)
	columns.add_child(right)
	_name=Style.label("",21,Style.BRONZE)
	_name.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	var skill_heading:=HBoxContainer.new()
	right.add_child(skill_heading)
	_detail_icon=TextureRect.new()
	_detail_icon.custom_minimum_size=Vector2(44,44)
	_detail_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	skill_heading.add_child(_detail_icon)
	_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	skill_heading.add_child(_name)
	detail=Style.label("",14)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(detail)
	right.add_child(HSeparator.new())
	right.add_child(Style.label("RUNAS",14,Style.BRONZE))
	var runes:=GridContainer.new()
	runes.columns=2
	right.add_child(runes)
	remove_button=Button.new()
	remove_button.text="Sin runa"
	remove_button.toggle_mode=true
	remove_button.pressed.connect(_rune.bind(-1))
	runes.add_child(remove_button)
	for i in 5:
		var button:=Button.new()
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.clip_text=true
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.toggle_mode=true
		button.custom_minimum_size.y=32
		button.pressed.connect(_rune.bind(i))
		runes.add_child(button)
		rune_buttons.append(button)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	_rune_detail=Style.label("",13,Style.MUTED)
	_rune_detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_rune_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(_rune_detail)
	var bottom:=HBoxContainer.new()
	body.add_child(bottom)
	message=Style.label("",13,Style.MUTED)
	message.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	bottom.add_child(message)
	assign_button=Button.new()
	Style.Jade.action(assign_button)
	assign_button.custom_minimum_size=Vector2(175,36)
	assign_button.text="Equipar"
	assign_button.pressed.connect(_assign)
	bottom.add_child(assign_button)
	get_viewport().size_changed.connect(_fit)
	_fit()
	panel.hide()
func _fit()->void:
	Style.fit_centered(panel,Vector2(910,590))
func toggle()->bool:
	if panel.visible: panel.hide()
	else:
		_id=authority.snapshot().slots[_slot]
		refresh()
		panel.show()
		list.grab_focus()
	return panel.visible
func _pick_slot(i:int)->void:
	if i < 0 or i >= slots.size(): return
	_slot=i
	_id=authority.snapshot().slots[i]
	refresh()
func _pick_skill(i:int)->void:
	if i < 0 or i >= list.item_count: return
	_id=list.get_item_metadata(i)
	_show_detail()
func refresh()->void:
	var state:Dictionary=authority.snapshot()
	_shown_revision=state.revision
	var level:int=authority.authority().level
	for i in 6:
		var s:=Catalog.get_skill(state.slots[i])
		slots[i].text="%s%d · %s"%(["▸ " if i==_slot else "",i+1,s.name])
		if level < s.unlockLevel: slots[i].text += " · Nv %d" % s.unlockLevel
		slots[i].tooltip_text=slots[i].text + (" · Dos cargas" if i < 2 else "")
		slots[i].set_pressed_no_signal(i==_slot)
		slots[i].icon=_symbols.skill_icon(s.id,str(Spec.compose(s.id,state.runes.get(s.id,-1)).kind))
	list.clear()
	for s in Catalog.list_for_class(state.cls):
		var caption:String=s.name
		var position: int = state.slots.find(s.id)
		if position >= 0: caption = "[%d] %s" % [position+1, caption]
		if not Runtime.supported(s): caption+=" · pendiente"
		if level<s.unlockLevel: caption+=" · Nv %d"%s.unlockLevel
		var i:=list.add_item(caption,_symbols.skill_icon(s.id,str(Spec.compose(s.id,-1).kind)))
		list.set_item_tooltip(i,"%s · Nivel %d"%[s.name,s.unlockLevel])
		if level<s.unlockLevel: list.set_item_custom_fg_color(i,Style.MUTED)
		list.set_item_metadata(i,s.id)
		if s.id==_id: list.select(i)
	_show_detail()
func _show_detail()->void:
	var state:Dictionary=authority.snapshot()
	var level:int=authority.authority().level
	var s:=Catalog.get_skill(_id)
	if s.is_empty(): return
	var edit:bool=can_edit.call()
	var current:int=state.runes.get(_id,-1)
	var supported:=Runtime.supported(s,Catalog.get_rune(_id,current))
	var change: Dictionary = authority.preview_assign(_slot, _id, _shown_revision)
	var plan:=Spec.compose(_id,current)
	var actual:Dictionary=plan.legacyParams
	var type_label:String=KIND_LABELS.get(plan.kind,"Definitiva" if plan.kind.begins_with("ult_") else plan.kind)
	_name.text=s.name
	_detail_icon.texture=_symbols.skill_icon(s.id,str(plan.kind))
	detail.text="%s · Nv. %d  |  Coste %.0f  ·  %.1fs"%[type_label,s.unlockLevel,s.cost*plan.costScale,s.cooldownSeconds*plan.cooldownScale]
	var advanced:="Coeficiente de arma %.2f"%actual.get("m",0.0) if actual.get("m",0)>0 and not actual.has("mx") else ""
	if not actual.has("mx") and actual.has("dur"): advanced+=" · Duración %.1fs"%actual.dur
	if actual.get("ch",0): advanced+="\nMantené la tecla para canalizar."
	if plan.kind=="recall": advanced+="\nPrimera pulsación: baliza (8 s). Segunda: regreso si el camino está libre, sin coste adicional."
	var adaptation:String=plan.operations[0].params.get("adaptation","")
	if adaptation=="heal_over_time_same_total": advanced+="\nCuración en 6 pulsos durante 1,8 s."
	elif adaptation=="fan_explosion_radius_from_six_px": advanced+="\nCada proyectil explota al impactar (radio %.2f m)."%[plan.operations[0].params.legacyDistance/32.0]
	detail.tooltip_text=advanced
	detail.mouse_filter=Control.MOUSE_FILTER_PASS
	_rune_detail.text=("Activa: "+plan.rune.name+" — "+plan.rune.description if current>=0 else "Sin runa. Pasá el cursor por una variante para conocer su efecto.")
	if not advanced.is_empty(): _rune_detail.text+="\n"+advanced
	if not supported: _rune_detail.text+="\nEjecución pendiente."
	assign_button.disabled=not edit or not supported or change.is_empty() or change.kind=="same"
	assign_button.text=change.get("action", "Equipar en %d" % (_slot + 1))
	remove_button.disabled=not edit or current==-1
	remove_button.set_pressed_no_signal(current==-1)
	for i in 5:
		var r:=Catalog.get_rune(_id,i)
		var usable:=Runtime.supported(s,r)
		rune_buttons[i].text=r.name+(" · Nv %d"%r.unlockLevel if level<r.unlockLevel else "")
		rune_buttons[i].tooltip_text="%s · Nv %d\n%s%s"%[r.name,r.unlockLevel,r.description,"" if usable else " · efecto pendiente"]
		rune_buttons[i].set_pressed_no_signal(current==i)
		rune_buttons[i].disabled=not edit or level<r.unlockLevel or not usable
	message.text=change.get("hint", "Elegí una habilidad.")
	if not edit: message.text="Solo consulta · editá en el Refugio o laboratorio."
	elif level<s.unlockLevel: message.text="Se desbloquea al nivel %d."%s.unlockLevel
	elif not supported: message.text="Esa variante aún no se puede usar."
	elif _shown_revision != state.revision: message.text="La barra cambió. Volvé a elegir la ranura."

func _finish_edit(ok: bool)->void:
	refresh()
	if not ok: message.text="No se aplicó el cambio. Revisá la barra actualizada."

func _assign()->void:
	if not can_edit.call() or assign_button.disabled: return
	_finish_edit(authority.assign(_slot, _id, _shown_revision))

func _rune(i:int)->void:
	if not can_edit.call() or i < -1 or i >= rune_buttons.size(): return
	if (i == -1 and remove_button.disabled) or (i >= 0 and rune_buttons[i].disabled): return
	_finish_edit(authority.select_rune(_id, i, _shown_revision))
