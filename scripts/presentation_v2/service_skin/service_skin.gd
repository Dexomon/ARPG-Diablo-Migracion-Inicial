extends RefCounted
## Isolated style adapter; no actions, menus or authorities.
const ROOT="res://assets/edran_service_ui_v2/"
const ICONS=["buy","sell","buyback","craft","salvage","upgrade","insert","combine","remove","socket","stash","cube","gold","dust","weapon","armor","jewelry","universal","favorite","protected"]
const FRAMES=["normal","hover","pressed","disabled","focus","panel","slot"]
const FOREGROUND=Color("#f0e2c9")
const MUTED=Color("#bcb0a3")
var _textures:Dictionary={}
var _themes:Dictionary={}
func warmup()->bool:
	var ok:=true
	for name in ICONS+FRAMES:
		var texture:=load(ROOT+name+".svg") as Texture2D if ResourceLoader.exists(ROOT+name+".svg","Texture2D") else null
		_textures[name]=texture
		ok=ok and texture!=null
	for i in range(6):
		var path:="res://assets/edran_loot_services_v2/rarity_%d.svg"%i
		_textures["rarity_%d"%i]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return ok
func icon(id:String)->Texture2D:
	return _textures.get(id) as Texture2D
func _frame(id:String,scale_factor:float)->StyleBox:
	var texture:=icon(id)
	if texture==null:
		var flat:=StyleBoxFlat.new()
		flat.bg_color=Color.TRANSPARENT if id=="focus" else Color("#241c17")
		flat.border_color=Color("#fff0bf") if id=="focus" else Color("#83684a")
		flat.set_border_width_all(2)
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: flat.set_content_margin(side,12*scale_factor)
		return flat
	var box:=StyleBoxTexture.new()
	box.texture=texture
	box.draw_center=id!="focus"
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
		box.set_texture_margin(side,22)
		box.set_content_margin(side,12*scale_factor)
	return box
func theme(scale_factor:float=1.0)->Theme:
	var factor:=clampf(scale_factor,1.0,1.5)
	var key:=int(round(factor*100))
	if _themes.has(key): return _themes[key]
	if _textures.is_empty(): warmup()
	var t:=Theme.new()
	t.default_font_size=roundi(16*factor)
	for type in ["Button","OptionButton","CheckButton"]:
		for state in ["normal","hover","pressed","disabled","focus"]:
			t.set_stylebox(state,type,_frame(state,factor))
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			t.set_color(state,type,FOREGROUND)
		t.set_color("font_disabled_color",type,MUTED)
		t.set_constant("h_separation",type,roundi(8*factor))
	t.set_stylebox("panel","PanelContainer",_frame("panel",factor))
	t.set_stylebox("panel","ItemList",_frame("slot",factor))
	t.set_stylebox("selected","ItemList",_frame("pressed",factor))
	t.set_stylebox("selected_focus","ItemList",_frame("focus",factor))
	t.set_color("font_color","ItemList",FOREGROUND)
	t.set_color("font_selected_color","ItemList",FOREGROUND)
	t.set_color("font_color","Label",FOREGROUND)
	t.set_constant("separation","VBoxContainer",roundi(8*factor))
	t.set_constant("separation","HBoxContainer",roundi(8*factor))
	_themes[key]=t
	return t
