extends Control
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Chart = preload("res://scripts/ui/obsidian/cartography.gd")
const Guide = preload("res://scripts/integration_c/c136_transit_guide.gd")
var _route: Array[String] = []
var _chosen := ""
var _discovered := {}
## Schematic of the catalog topology, NOT a physical map nor travel authority.
signal waypoint_selected(id: String)
const POINTS := {"town":Vector2(.5,.13),"f":Vector2(.5,.41),"c":Vector2(.15,.41),
	"h":Vector2(.85,.41),"m":Vector2(.13,.80),"r":Vector2(.38,.80),
	"l":Vector2(.62,.80),"s":Vector2(.87,.80)}
const World := preload("res://scripts/world_core/world_catalog.gd")
const EDGES := [["town","f"],["f","c"],["f","h"],["f","r"],["f","l"],["c","m"],["h","s"]]
var _buttons:Dictionary={}
var _act:=0

func _ready()->void:
	clip_contents = true
	resized.connect(_arrange)
	for key in POINTS:
		var button:=Button.new()
		button.name="Map_"+key
		button.toggle_mode=true
		button.add_theme_font_size_override("font_size",13)
		button.add_theme_stylebox_override("pressed",Jade.box(Jade.SELECTED,Jade.GOLD,2,2))
		button.add_theme_stylebox_override("hover_pressed",Jade.box(Jade.SELECTED,Jade.WHITE,2,2))
		button.add_theme_stylebox_override("hover",Jade.box(Color("#234239"),Jade.WHITE,2))
		button.add_theme_stylebox_override("focus",Jade.box(Color.TRANSPARENT,Jade.GOLD,2,2))
		button.clip_text=true
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		button.pressed.connect(_pick.bind(key))
		add_child(button)
		_buttons[key]=button
	_arrange()

func _id(key:String)->String:
	return "waypoint/"+(key if key=="town" else key+str(_act))

func _pick(key:String)->void:
	waypoint_selected.emit(_id(key))

func _arrange()->void:
	var w:=minf(136.0,maxf(72.0,size.x*.225))
	var h:=minf(50.0,maxf(38.0,size.y*.19))
	for k in _buttons:
		var b:Button=_buttons[k]
		b.position=Vector2(size.x*POINTS[k].x,size.y*POINTS[k].y)-Vector2(w,h)/2.0
		b.size=Vector2(w,h)
	queue_redraw()

func render(act:int, rows:Dictionary, selection:String, current:String="", path:Array[String]=[])->void:
	_route = path.duplicate()
	_act=clampi(act,0,4)
	_chosen = selection
	_discovered.clear()
	for k in _buttons:
		var b:Button=_buttons[k];var id:=_id(k)
		var r:Dictionary=rows.get(id,{})
		var label:String=World.display_name(id.trim_prefix("waypoint/"),true)
		var state := Guide.stone(r,current)
		if state=="Estás aquí": state="Aquí"
		elif state=="Sin descubrir": state="Sin visitar"
		b.text=label+"\n"+state
		b.disabled=r.is_empty()
		b.tooltip_text=("%s — %s"%[World.display_name(r.waypoint.zoneId),r.reason if not r.allowed else "Disponible"]) if not r.is_empty() else state
		b.set_pressed_no_signal(id==selection)
		var active: bool = r.get("allowed",false)
		_discovered[k] = r.get("discovered",false) or r.get("unlocked",false)
		var ink := Jade.JADE if active else (Jade.WHITE if _discovered[k] else Jade.SOFT)
		var edge := Jade.GOLD if id=="waypoint/"+current else (Jade.JADE if active else Jade.LINE)
		b.add_theme_stylebox_override("normal",Jade.box(Color("#102a23") if active else Jade.INK,edge,2))
		b.add_theme_color_override("font_color",ink)
	_arrange()

# Engraved contour lines are decorative. Only the seven catalog edges
# below connect destinations. No per-frame redraw, random rolls or fog reveal.
func _draw() -> void:
	Chart.engrave(self,_act)
	var tint: Color = Chart.TINT[_act]
	for edge in EDGES:
		var a: Vector2 = POINTS[edge[0]]*size
		var b: Vector2 = POINTS[edge[1]]*size
		var known: bool = _discovered.get(edge[0],false) and _discovered.get(edge[1],false)
		var first := _route.find(_id(edge[0]).trim_prefix("waypoint/"))
		var last := _route.find(_id(edge[1]).trim_prefix("waypoint/"))
		var on_path := known and first>=0 and last>=0 and absi(last-first)==1
		var ink := Jade.GOLD if on_path else (tint if known else Jade.SOFT)
		draw_line(a,b,Jade.INK,5.0,true)
		if known:
			draw_line(a,b,ink,4.0 if on_path else 2.0,true)
		else:
			draw_dashed_line(a,b,Color(ink,.65),1.6,4.0)
		var midpoint := a.lerp(b,.5)
		if on_path:
			var direction := a.direction_to(b)*(1.0 if first<last else -1.0)
			var lateral := direction.orthogonal()*5.0
			draw_colored_polygon(PackedVector2Array([midpoint+direction*7,midpoint-direction*4+lateral,midpoint-direction*4-lateral]),Jade.GOLD)
			continue
		draw_circle(midpoint,3.6,Jade.INK)
		draw_circle(midpoint,2.0,ink)
	for k in _buttons:
		if _id(k)==_chosen:
			var tile: Button = _buttons[k]
			var rect := tile.get_rect().grow(3)
			draw_rect(rect,Color(Jade.GOLD,.54),false,1.0)
			var tip := rect.get_center()+Vector2.DOWN*rect.size.y*.5
			draw_colored_polygon(PackedVector2Array([tip+Vector2.LEFT*5,tip+Vector2.DOWN*5,tip+Vector2.RIGHT*5]),Jade.GOLD)
