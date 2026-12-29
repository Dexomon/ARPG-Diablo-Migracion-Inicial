extends CanvasLayer
## Read-only modal of actual effective values. No stat rules or writes here.
const Style = preload("res://scripts/ui/obsidian/compact.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const GROUPS := [
	["ATRIBUTOS",[["str","Fuerza",false],["dex","Destreza",false],["int","Inteligencia",false],["vit","Vitalidad",false]]],
	["OFENSIVA",[["weapon","Daño de arma",false],["attacksPerSecond","Ataques / s",false],["critChance","Prob. de crítico",true],["critExtra","Daño crítico adicional",true],["additive","Bono de daño aditivo",true],["skillDamage","Daño de habilidad adicional",true]]],
	["DEFENSA",[["armor","Armadura",false],["resistance","Resistencia",false],["health","Vida máxima evaluada",false],["physicalMitigation","Mitigación física (evaluador)",true],["elementalMitigation","Mitigación elemental (evaluador)",true],["dodge","Esquiva",true],["block","Prob. de bloqueo",true],["reduction","Reducción adicional",true]]],
	["UTILIDAD",[["cooldown","Reducción de recarga",true],["resourceCost","Reducción de coste",true],["resourceGeneration","Generación adicional",true]]]
]
var panel: PanelContainer
var heading: Label
var disclaimer: Label
var grid: GridContainer
var scroll: ScrollContainer
var close_button: Button
var cards: Dictionary = {}
var values: Dictionary = {}
var breakdown: Label
var _tabs: TabContainer
var _overview: Label
var _player
var _inventory
var _context: Callable

func _ready() -> void:
	layer = 22
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = PanelContainer.new()
	add_child(panel)
	Style.Jade.mount(panel,14,true)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	panel.add_child(stack)
	var top := HBoxContainer.new()
	stack.add_child(top)
	heading = Style.label("FICHA DEL PERSONAJE",21,Style.BRONZE)
	Style.Jade.plaque(heading,28)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	close_button = Button.new()
	Style.Jade.close(close_button)
	close_button.text = "Cerrar · Esc"
	close_button.pressed.connect(panel.hide)
	top.add_child(close_button)
	disclaimer = Style.label("",13,Style.MUTED)
	disclaimer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(disclaimer)
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation",8)
	stack.add_child(summary)
	for row in [["dps","DAÑO / S EST."],["hp","VIDA ACTUAL"],["armor","ARMADURA"],["resistance","RESISTENCIA"]]:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel",Style.frame(Color("#091b17ed"),Color("#977a4e"),8))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		summary.add_child(card)
		var body := VBoxContainer.new()
		card.add_child(body)
		var caption := Style.label(row[1],13,Style.BRONZE)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_font_override("font",Style.Jade.DISPLAY)
		body.add_child(caption)
		var value := Style.label("—",21,Style.TEXT)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.add_theme_color_override("font_color",Style.Jade.JADE if row[0]=="hp" else Style.TEXT)
		body.add_child(value)
		cards[row[0]] = value
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus=true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(scroll)
	_tabs=TabContainer.new()
	_tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_tabs.use_hidden_tabs_for_min_size=false
	scroll.add_child(_tabs)
	_tabs.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var content := VBoxContainer.new()
	content.name="Resumen"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.add_child(content)
	grid = GridContainer.new()
	grid.columns = 1
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	content.add_child(grid)
	_overview=Style.label("",14,Style.MUTED)
	_overview.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_overview)
	for group in GROUPS:
		var section := PanelContainer.new()
		section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		section.add_theme_stylebox_override("panel",Style.frame(Style.INK,Style.Jade.LINE,8))
		if group[0]=="ATRIBUTOS":
			grid.add_child(section)
		else:
			var page:=VBoxContainer.new()
			page.name=group[0].capitalize()
			_tabs.add_child(page)
			page.add_child(section)
		var rows := VBoxContainer.new()
		section.add_child(rows)
		var subtitle := Style.label(group[0],17,Style.BRONZE)
		subtitle.add_theme_font_override("font",Style.Jade.DISPLAY)
		rows.add_child(subtitle)
		rows.add_child(HSeparator.new())
		for row in group[1]:
			var line := HBoxContainer.new()
			rows.add_child(line)
			if rows.get_child_count() % 2 == 1:
				line.draw.connect(_stripe.bind(line))
			var label := Style.label(row[1],13)
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			line.add_child(label)
			var value := Style.label("—",14,Style.Jade.JADE)
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			line.add_child(value)
			values[row[0]] = value
	breakdown = Style.label("",13,Style.MUTED)
	breakdown.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var technical:=VBoxContainer.new()
	technical.name="Detalles"
	_tabs.add_child(technical)
	technical.add_child(breakdown)
	panel.hide()
	get_viewport().size_changed.connect(_fit)
	_fit()

static func _stripe(line: Control) -> void:
	line.draw_rect(Rect2(Vector2(-4,-2),line.size+Vector2(8,4)),Color("#91edbf10"))

func _fit() -> void:
	Style.fit_centered(panel,Vector2(850,510))

func configure(player, inventory, context: Callable) -> void:
	_player = player
	_inventory = inventory
	_context = context

func toggle() -> bool:
	if panel.visible:
		panel.hide()
	else:
		refresh()
		_tabs.current_tab=0
		scroll.scroll_vertical = 0
		panel.show()
		close_button.grab_focus()
	return panel.visible

static func _number(value: Variant, percent: bool) -> String:
	if not (value is int or value is float) or not is_finite(value): return "—"
	return "%.1f%%" % (value*100.0) if percent else "%.2f" % value

func refresh() -> void:
	if not is_instance_valid(_player): return
	var progress: Dictionary = _player.progression.snapshot()
	var stats: Dictionary = _player.stat_preview.get("effective",{})
	heading.text = "%s · NIVEL %d%s" % [Classes.definition(_player.character_class).name.to_upper(),progress.level," · Paragon %d" % progress.paragonRank if progress.level == 70 else ""]
	disclaimer.text = "Estadísticas efectivas · daño básico estimado" if _player.calibrated else "Vista previa · no aplicada al combate"
	disclaimer.tooltip_text="DPS de ataque básico, sin condiciones de combate. No representa el daño real de todas las habilidades."
	disclaimer.mouse_filter=Control.MOUSE_FILTER_PASS
	cards.dps.text = _number(_player.estimated_dps,false) if _player.calibrated else "—"
	cards.hp.text = "%d / %d" % [_player.health.current,_player.health.maximum]
	cards.armor.text=_number(stats.get("armor"),false)
	cards.resistance.text=_number(stats.get("resistance"),false)
	_overview.text="Recurso: %.0f / %.0f  ·  XP %.0f / %.0f"%[_player.abilities.resource,_player.abilities.maximum,progress.xp,progress.required]
	var raw: Dictionary = _player.stat_preview.get("raw",{})
	for group in GROUPS:
		for row in group[1]:
			var label: Label = values[row[0]]
			label.text = _number(stats.get(row[0]),row[2])
			var capped: bool = raw.has(row[0]) and stats.has(row[0]) and raw[row[0]] > stats[row[0]] + .00001
			label.add_theme_color_override("font_color",Style.BRONZE if capped else Style.TEXT)
			label.tooltip_text = "Antes del límite: "+_number(raw[row[0]],row[2]) if capped else ("Dato no disponible" if not stats.has(row[0]) else "Valor efectivo del evaluador")
			label.mouse_filter = Control.MOUSE_FILTER_PASS
			if capped: label.text += " (límite)"
	var sources: Dictionary = {}
	for contribution in _player.stat_preview.get("contributions",[]):
		var category: String = str(contribution.get("category",""))
		sources[category] = sources.get(category,0)+1
	var parts: Array[String] = []
	for key in sources: parts.append("%s: %d" % [key,sources[key]])
	breakdown.text = "Fuentes de equipo: "+(" · ".join(parts) if not parts.is_empty() else "ninguna registrada")+".\nAtlas de Disciplinas: efectos de combate todavía pendientes.\n"+str(_context.call() if _context.is_valid() else "")
