extends HBoxContainer
## D 055D original glyphs, selected subset. No effect scheduling, no extra
## world markers or misleading equivalence between armor and shield.
const ROOT="res://assets/edran_elite_affix_visuals_v2/"
const LABELS={"veloz":"Veloz","blindado":"Blindado","furioso":"Furioso","vamp":"Vampírico","lider":"Líder"}
var _ids:Array[String]=[]
var _textures:Dictionary={}
var _icons:Array[TextureRect]=[]
var _caption:Label
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation",3)
	for i in range(3):
		var icon:=TextureRect.new()
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size=Vector2(18,18)
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(icon)
		icon.hide()
		_icons.append(icon)
	_caption=Label.new()
	_caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_caption.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_caption.add_theme_font_size_override("font_size",12)
	_caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	hide()

func set_ids(values:Variant)->void:
	var next:Array[String]=[]
	if values is Array:
		for id in values:
			if id is String and LABELS.has(id) and id not in next and next.size()<3:next.append(id)
	if next==_ids:return
	_ids=next
	var names:PackedStringArray=[]
	for i in range(_icons.size()):
		var icon:=_icons[i]
		icon.texture=null
		icon.hide()
		if i>=_ids.size():continue
		var id:String=_ids[i]
		names.append(LABELS[id])
		if not _textures.has(id):
			var path:=ROOT+id+".svg"
			_textures[id]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
		icon.texture=_textures[id]
		icon.visible=icon.texture!=null
	_caption.text=" · ".join(names)
	tooltip_text=_caption.text
	visible=not _ids.is_empty()

func inspection()->Dictionary:
	var loaded:=0
	for icon in _icons:
		if icon.visible and icon.texture!=null:loaded+=1
	return {"ids":_ids.duplicate(),"caption":_caption.text,"loaded":loaded,"cached":_textures.size()}
