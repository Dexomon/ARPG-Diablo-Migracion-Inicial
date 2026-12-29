extends RefCounted
## Present only a confirmed contact from a journal snapshot or hub dialogue.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Portraits = preload("res://scripts/presentation_v2/npc_portraits/portrait_catalog.gd")
const NPC = preload("res://scripts/world_npc_core/catalog.gd")
const Gear = preload("res://scripts/ui/obsidian/gear_art.gd")
const Trade = preload("res://scripts/ui/obsidian/trade_sign.gd")
static var _faces := Portraits.new()

static func greeting(npc: String) -> String:
	var person := NPC.get_character(npc)
	if person.get("status") == "legacy":
		var first := NPC.get_dialogue("ambient/placement/%s/%s/1" % [person.zoneId,npc])
		if first.get("kind") == "ambient_only":
			return first.text
	return "Oficios y consultas"


static func speaker(parent: Control, npc: String, caption: String, fallback: String) -> VBoxContainer:
	var info := _faces.resolve(npc,true,"standard",256)
	var row := HBoxContainer.new()
	parent.add_child(row)
	row.add_theme_constant_override("separation",20)
	if info.get("texture") != null:
		var surround := PanelContainer.new()
		surround.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		surround.add_theme_stylebox_override("panel",Style.box(Style.BACK,Style.ACCENT,8))
		row.add_child(surround)
		var face := TextureRect.new()
		face.texture = info.texture
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2.ONE * 118
		surround.add_child(face)
		surround.draw.connect(Style.Jade.frame.bind(surround))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var line := HBoxContainer.new()
	text.add_child(line)
	if Trade.MOTIFS.has(npc):
		Style.Jade.Signs.illustration(line,Gear.tile(Trade.MOTIFS[npc]),32)
	var title := Style.label(line,info.get("name",fallback),Style.INK,24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color",Style.ACCENT)
	Style.label(text,caption,Style.MUTED,15)
	text.add_child(HSeparator.new())
	return text

static func entry(parent: Control, record: Dictionary) -> VBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",Style.box(Style.Jade.TILE,Style.BORDER,10))
	parent.add_child(card)
	var content := VBoxContainer.new()
	card.add_child(content)
	Style.label(content,record.name,Style.ACCENT,18).add_theme_font_override("font",Style.Jade.DISPLAY)
	Style.label(content,record.description,Style.MUTED,15)
	return content
