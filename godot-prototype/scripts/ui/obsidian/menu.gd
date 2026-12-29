extends RefCounted
## In-game presentation. Keep the original layout helpers for navigation,
## metadata, focus restoration and scroll structure shared with older panels.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Base = preload("res://scripts/ui/secondary_menu_style.gd")
const BACK := Jade.INK
const CARD := Jade.GLASS
const BORDER := Jade.LINE
const ACCENT := Jade.GOLD
const INK := Jade.WHITE
const MUTED := Jade.SOFT
const GOOD := Jade.JADE
const ERROR := Jade.RED

static func theme() -> Theme:
	return Jade.theme()

static func box(color: Color, border: Color = BORDER, padding: int = 12, width: int = 1) -> StyleBoxFlat:
	return Jade.box(color,border,padding,width)

static func panel(owner: CanvasLayer) -> PanelContainer:
	var p := Base.panel(owner)
	Jade.mount(p)
	return p

# Conversaciones secundarias dejan visible el entorno. El cuerpo conserva
# el scroll de stack y la salida permanece fuera del área desplazable.
static func dialogue(owner: CanvasLayer) -> PanelContainer:
	var p := panel(owner)
	var fit := _fit_dialogue.bind(p)
	owner.get_viewport().size_changed.connect(fit)
	fit.call()
	return p

static func _fit_dialogue(p: PanelContainer) -> void:
	var screen := p.get_viewport_rect().size
	var inset := maxf(14,(screen.x-940)*.5)
	p.offset_left = inset
	p.offset_right = -inset
	p.offset_bottom = -18
	p.offset_top = maxf(18,screen.y-clampf(screen.y*.62,465,600)-18)

static func speech(parent: Control, words: String) -> Label:
	var line := label(parent,"«%s»"%words,INK,20)
	line.add_theme_font_override("font",Jade.DISPLAY)
	line.add_theme_constant_override("line_spacing",3)
	return line

static func stack(p: PanelContainer, heading: String, shortcut: String, subtitle: String) -> VBoxContainer:
	var content := Base.stack(p,heading,shortcut,subtitle)
	var frame := content.get_parent().get_parent()
	var header := frame.get_child(0)
	var title := header.get_child(0) as Label
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.tooltip_text = heading
	title.name = "MenuTitle"
	Jade.plaque(title,32)
	var key: String = {"Cubo de resonancias":"cube","Mapa de Edran":"world","Paragon":"paragon",
		"Taller de Edran":"workshop","Herrero":"workshop","Gemas legendarias":"atlas",
		"Alijo del Refugio":"inventory","Expediciones de Edran":"activities","Mazmorras de Edran":"activities","Menú de aventura":"resume"}.get(heading,"")
	Jade.close(header.get_child(1) as Button)
	header.get_child(1).name = "Dismiss"
	if not key.is_empty():
		var art := Jade.Signs.emblem(title,key,32)
		art.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT,Control.PRESET_MODE_MINSIZE)
		art.position.x = 84
		title.resized.connect(_fit_emblem.bind(title,art))
		_fit_emblem(title,art)
	if not subtitle.is_empty():
		(frame.get_child(1) as Label).add_theme_color_override("font_color",MUTED)
	return content

static func _fit_emblem(title: Label, art: TextureRect) -> void:
	art.visible = title.size.x >= 650

static func label(parent: Control, value: String = "", color: Color = INK, size: int = 16) -> Label:
	var l := Base.label(parent,value,color,size)
	if size >= 22:
		Jade.heading(l,30)
	elif size >= 18:
		l.add_theme_font_override("font",Jade.BOLD)
	return l

static func section(parent: Control, heading: String, expand: bool = true) -> VBoxContainer:
	var content := Base.section(parent,heading,expand)
	var shell := content.get_parent() as PanelContainer
	shell.add_theme_stylebox_override("panel",box(Color("#071511dc"),Color("#8f8055a8"),13))
	var caption := content.get_child(0) as Label
	caption.add_theme_color_override("font_color",ACCENT)
	caption.add_theme_font_override("font",Jade.DISPLAY)
	return content

static func button(parent: Control, caption: String, callback: Callable) -> Button:
	var b := Base.button(parent,caption,callback)
	if caption.begins_with("Cerrar"):
		Jade.close(b)
	return b

static func list(parent: Control, columns: int, height: int, width: int = 218) -> ItemList:
	return Base.list(parent,columns,height,width)

static func decorate(items: ItemList, index: int, tooltip: String, tint: Color = CARD) -> void:
	Base.decorate(items,index,tooltip,tint)

static func set_feedback(l: Label, value: String, success: bool = false, error: bool = false) -> void:
	l.text = value
	l.add_theme_color_override("font_color",ERROR if error else (GOOD if success else INK))

static func focus_when_open(p: PanelContainer, target: Control) -> void:
	Base.focus_when_open(p,target)

static func tab(tabs: TabContainer, caption: String) -> VBoxContainer:
	return Base.tab(tabs,caption)

static func marker(items: ItemList, index: int, tint: Color) -> void:
	Base.marker(items,index,tint)

static func pin(body: VBoxContainer, value: String, color: Color = INK, size: int = 16) -> Label:
	return Base.pin(body,value,color,size)
