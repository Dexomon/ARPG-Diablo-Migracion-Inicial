extends RefCounted
## Tema local para los cinco menús; no altera el Theme global ni el árbol.
const BACK := Color("#111820")
const CARD := Color("#1c2731")
const BORDER := Color("#665b46")
const ACCENT := Color("#c9aa75")
const INK := Color("#e4e4df")
const MUTED := Color("#a0aeb5")
const GOOD := Color("#77c9a0")
const ERROR := Color("#e39a90")

static func box(color: Color, border: Color = BORDER, padding: int = 12, width: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(6)
	s.content_margin_left = padding
	s.content_margin_right = padding
	s.content_margin_top = padding
	s.content_margin_bottom = padding
	return s

static func theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16
	t.set_stylebox("panel", "PanelContainer", box(BACK, BORDER, 18))
	t.set_stylebox("panel", "ItemList", box(BACK, BORDER, 8))
	t.set_stylebox("selected", "ItemList", box(Color("#35434a"), ACCENT, 4, 2))
	t.set_stylebox("selected_focus", "ItemList", box(Color("#35434a"), ACCENT, 4, 2))
	t.set_stylebox("focus", "ItemList", box(Color.TRANSPARENT, ACCENT, 4, 2))
	t.set_color("font_color", "ItemList", INK)
	t.set_color("font_selected_color", "ItemList", INK)
	t.set_constant("v_separation", "ItemList", 24)
	t.set_constant("h_separation", "ItemList", 8)
	t.set_color("font_color", "Label", INK)
	for kind in ["Button", "OptionButton"]:
		t.set_stylebox("normal", kind, box(CARD, BORDER, 10))
		t.set_stylebox("hover", kind, box(Color("#2c3942"), ACCENT, 10))
		t.set_stylebox("pressed", kind, box(Color("#3c443f"), ACCENT, 10, 2))
		t.set_stylebox("disabled", kind, box(BACK, Color("#424b52"), 10))
		t.set_stylebox("focus", kind, box(Color.TRANSPARENT, ACCENT, 10, 2))
		t.set_color("font_color", kind, INK)
		t.set_color("font_hover_color", kind, ACCENT)
		t.set_color("font_pressed_color", kind, ACCENT)
		t.set_color("font_disabled_color", kind, MUTED)
	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 10)
	t.set_constant("h_separation", "GridContainer", 10)
	t.set_constant("v_separation", "GridContainer", 10)
	t.set_stylebox("panel", "TabContainer", box(CARD, BORDER, 12))
	for state in ["tab_selected", "tab_unselected", "tab_hovered"]:
		t.set_stylebox(state, "TabContainer", box(CARD if state != "tab_selected" else Color("#35434a"), ACCENT if state == "tab_selected" else BORDER, 10))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", INK)
	return t

static func panel(owner: CanvasLayer) -> PanelContainer:
	owner.process_mode = Node.PROCESS_MODE_ALWAYS
	var p := PanelContainer.new()
	p.theme = theme()
	owner.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.offset_left = 32
	p.offset_right = -32
	p.offset_top = 28
	p.offset_bottom = -28
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.focus_mode = Control.FOCUS_ALL
	return p

static func stack(p: PanelContainer, heading: String, shortcut: String, subtitle: String) -> VBoxContainer:
	# Cabecera fija: nunca desaparecen el título ni la tecla de cierre.
	# El cuerpo tiene scroll en ambos ejes para escalas/resoluciones pequeñas.
	var frame := VBoxContainer.new()
	p.add_child(frame)
	var header := HBoxContainer.new()
	frame.add_child(header)
	var title := label(header, heading, ACCENT, 24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	var close:=Button.new()
	close.text="Cerrar · Esc"
	close.custom_minimum_size.y=44
	close.tooltip_text=shortcut
	close.pressed.connect(p.hide)
	header.add_child(close)
	if not subtitle.is_empty(): label(frame, subtitle, MUTED, 14)
	frame.add_child(HSeparator.new())
	var scroll := ScrollContainer.new()
	scroll.clip_contents = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.add_child(content)
	return content

static func label(parent: Control, value: String = "", color: Color = INK, size: int = 16) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_size_override("font_size", size)
	parent.add_child(l)
	return l

static func section(parent: Control, heading: String, expand: bool = true) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(CARD, BORDER, 14))
	if expand: p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(p)
	var content := VBoxContainer.new()
	p.add_child(content)
	label(content, heading, ACCENT, 20)
	return content

static func button(parent: Control, caption: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size.y = 44
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = caption
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

static func list(parent: Control, columns: int, height: int, width: int = 218) -> ItemList:
	var items := ItemList.new()
	items.max_columns = columns
	items.same_column_width = true
	items.fixed_column_width = width if columns > 1 else 0
	items.custom_minimum_size = Vector2(width * columns + 26, height)
	items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items.allow_reselect = true
	parent.add_child(items)
	return items

static func decorate(items: ItemList, index: int, tooltip: String, tint: Color = CARD) -> void:
	items.set_item_custom_bg_color(index, tint)
	items.set_item_tooltip(index, tooltip)

static func set_feedback(l: Label, value: String, success: bool = false, error: bool = false) -> void:
	l.text = value
	l.add_theme_color_override("font_color", ERROR if error else (GOOD if success else INK))

static func focus_when_open(p: PanelContainer, target: Control) -> void:
	p.visibility_changed.connect(func():
		if p.visible:
			(func():
				if not is_instance_valid(p) or not p.is_inside_tree() or not p.is_visible_in_tree(): return
				if is_instance_valid(target) and target.is_visible_in_tree() and not (target is BaseButton and target.disabled): target.grab_focus()
				else: p.grab_focus()).call_deferred()
		else:
			if not is_instance_valid(p) or not p.is_inside_tree(): return
			var viewport := p.get_viewport()
			if viewport == null: return
			var focus := viewport.gui_get_focus_owner()
			if is_instance_valid(focus) and p.is_ancestor_of(focus): focus.release_focus())

static func tab(tabs: TabContainer, caption: String) -> VBoxContainer:
	tabs.use_hidden_tabs_for_min_size = false
	var page := VBoxContainer.new()
	page.name = caption
	tabs.add_child(page)
	return page

static func marker(items: ItemList, index: int, tint: Color) -> void:
	var image := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	image.fill(tint.darkened(0.52))
	image.fill_rect(Rect2i(3, 3, 18, 18), tint)
	image.fill_rect(Rect2i(7, 7, 10, 10), tint.lightened(0.22))
	items.set_item_icon(index, ImageTexture.create_from_image(image))

static func pin(body: VBoxContainer, value: String, color: Color = INK, size: int = 16) -> Label:
	var scroll := body.get_parent() as ScrollContainer
	var frame := scroll.get_parent() as VBoxContainer
	var pinned := label(frame, value, color, size)
	frame.move_child(pinned, scroll.get_index())
	return pinned
