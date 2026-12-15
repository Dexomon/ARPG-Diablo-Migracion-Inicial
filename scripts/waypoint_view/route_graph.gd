extends Control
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
	resized.connect(_arrange)
	for key in POINTS:
		var button:=Button.new()
		button.name="Map_"+key
		button.toggle_mode=true
		button.add_theme_font_size_override("font_size",13)
		button.clip_text=true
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
	var w:=minf(110.0,maxf(72.0,size.x*.225))
	var h:=minf(50.0,maxf(38.0,size.y*.19))
	for k in _buttons:
		var b:Button=_buttons[k]
		b.position=Vector2(size.x*POINTS[k].x,size.y*POINTS[k].y)-Vector2(w,h)/2.0
		b.size=Vector2(w,h)
	queue_redraw()

func render(act:int, rows:Dictionary, selection:String)->void:
	_act=clampi(act,0,4)
	for k in _buttons:
		var b:Button=_buttons[k];var id:=_id(k)
		var r:Dictionary=rows.get(id,{})
		var label:String=World.display_name(id.trim_prefix("waypoint/"),true)
		var state:="Sin datos"
		if not r.is_empty():
			if not r.waypoint.destinationSupported: state="Sin tránsito"
			elif r.allowed: state="Disponible"
			elif r.unlocked: state="Activado"
			elif r.discovered: state="Inactivo"
			else: state="Sin descubrir"
		b.text=label+"\n"+state
		b.disabled=r.is_empty()
		b.tooltip_text=("%s — %s"%[World.display_name(r.waypoint.zoneId),r.reason if not r.allowed else "Disponible"]) if not r.is_empty() else state
		b.set_pressed_no_signal(id==selection)
		b.modulate=Color("#a9e3d8") if r.get("allowed",false) else Color("#b1b9c5")
		if id==selection: b.modulate=Color("#f3d59c")
	_arrange()

func _draw()->void:
	# Original compass-like route diagram; edges are gate topology, not available travel.
	var center:=size*.5
	draw_circle(center,minf(size.x,size.y)*.44,Color("#061612d0"),true)
	draw_arc(center,minf(size.x,size.y)*.44,0,TAU,72,Color("#826e48"),1.4,true)
	for edge in EDGES:
		var a:Vector2=POINTS[edge[0]]*size;var b:Vector2=POINTS[edge[1]]*size
		draw_line(a,b,Color("#b19c6a"),2.0,true)
	for x in range(1,4):
		var a:=Vector2(size.x*x/4.0,0);var b:=Vector2(a.x,size.y)
		draw_dashed_line(a,b,Color("#394c43"),1.0,5.0)
