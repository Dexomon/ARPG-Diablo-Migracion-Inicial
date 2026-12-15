extends Control
## Presentation only. The streak is local and never issues rewards.
signal menu_requested
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Symbols = preload("res://scripts/ui/skill_symbols.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const INK := Color("#f9ecd4")
const GOLD := Color("#d5ae70")
const TEAL := Color("#87ddc8")
const BLACK := Color("#0a0f17ed")
const Streak = preload("res://scripts/integration/kill_streak.gd")
var _symbols := Symbols.new()
var _actor
var _hint := ""
var _trail := ""
var _region := ""
var _info := ""
var _notice := ""
var _notice_left := 0.0
var streak := Streak.new()
var foe := {}
var warning := {}
var station := {}
var objective := {}
var _skills: Array[Dictionary] = []
var _progress := {}
var _font: Font
var _skill_key := ""
## Campaign uses this exact combat bar; its own quest/return panels remain.
var combat_only := false
var _button := Button.new()
var rift_mount := VBoxContainer.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	_button.text = "Menú   ·   Esc"
	_button.theme = Style.theme()
	_button.custom_minimum_size = Vector2(138,40)
	_button.position = Vector2(18,16)
	_button.pressed.connect(func(): menu_requested.emit())
	add_child(_button)
	_button.visible = not combat_only
	add_child(rift_mount)
	rift_mount.visible = not combat_only
	rift_mount.position = Vector2(20,135)
	rift_mount.custom_minimum_size.x = 320
	rift_mount.mouse_filter = Control.MOUSE_FILTER_IGNORE

func reset_stage() -> void:
	streak.reset()
	foe.clear()
	warning = {}
	station = {}
	objective = {}
	_notice_left = 0
	_hint = ""
	_trail = ""

func announce(title: String, hint: String, count: int) -> void:
	_notice = "%s    /    %d enemigos    ·    %s" % [title,count,hint]
	_notice_left = 2.65

func cleared(title: String, count: int) -> void:
	_notice = "%s   ·   Grupo derrotado   ·   %d bajas" % [title,count]
	_notice_left = 1.9

func kill(_event: Dictionary) -> void:
	streak.record_defeat()

func update_state(actor, region: String, trail: String, hint: String, info: String, elapsed: float) -> void:
	_actor = actor
	_region = region
	_hint = hint
	_trail = trail
	_info = info
	_notice_left = maxf(0,_notice_left-elapsed)
	streak.advance(elapsed)
	_progress = actor.progression.snapshot()
	if actor.skill_runtime != null:
		var state: Dictionary = actor.skill_authority.snapshot()
		var key := str(state.slots)
		if _skill_key != key:
			_skill_key = key
			_skills.clear()
			for id in state.slots:
				var skill := Catalog.get_skill(id)
				_skills.append({"glyph":_symbols.skill_icon(id), "unlock":skill.unlockLevel,"name":skill.name})
		for i in _skills.size():
			var status: Dictionary = actor.skill_runtime.inspection(i)
			var busy: bool = actor.attack_timer>0 or actor.dodge_timer>0 or actor.skill_timer>0 or not actor.active or actor.inventory_open
			_skills[i].ready = status.allowed and not busy
			var caption := ""
			match status.reason:
				"locked": caption = "Nv %d" % _skills[i].unlock
				"resource": caption = "Sin recurso"
				"pending": caption = "Pendiente"
				"return": caption = "Volver"
				"channel": caption = "Canal"
				_: caption = "%.1f" % status.remaining if status.remaining > 0 else ("Espera" if busy else "")
			if status.get("charges",-1)>=0 and status.reason not in ["locked","pending","return","channel"]:
				caption = "%d/2" % status.charges + (" · "+caption if not caption.is_empty() else "")
			_skills[i].status = caption
	else:
		_skill_key = ""
		_skills.clear()
	queue_redraw()

func _text(pos: Vector2, width: float, value: String, color: Color, px: int = 15, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(_font,pos,value,align,width,px,color)

func _bar(x: float, y: float, width: float, value: float, tint: Color, height: float) -> void:
	draw_rect(Rect2(x,y,width,height),Color("#293342"))
	draw_rect(Rect2(x,y,width * clampf(value,0,1),height),tint)

func _vial(center: Vector2, fraction: float, tint: Color, label: String, amount: String) -> void:
	# Faceted crystal with a clipped waterline and a halo at its rim.
	var frame := PackedVector2Array()
	for i in range(8):
		var angle: float = TAU * (i + 0.5) / 8.0
		frame.append(center + Vector2(cos(angle),sin(angle)) * 45)
	draw_colored_polygon(frame, BLACK)
	frame.append(frame[0])
	draw_polyline(frame,GOLD,1.6,true)
	draw_arc(center,37,0,TAU,48,Color("#705c46"),2,true)
	var ratio := clampf(fraction,0,1)
	if ratio >= 0.99999:
		draw_circle(center,34,tint)
	elif ratio > 0.00001:
		var arc := acos(1.0-2.0*ratio)
		var pool := PackedVector2Array()
		for i in range(41):
			var a: float = PI/2 - arc + (2.0*arc*i/40.0)
			pool.append(center + Vector2(cos(a),sin(a)) * 34)
		draw_colored_polygon(pool,tint)
		draw_line(pool[0],pool[40],tint.lightened(0.48),1.5,true)
	draw_rect(Rect2(center.x-36,center.y-13,72,26),Color("#090e18a8"))
	_text(center+Vector2(-40,5),80,amount,INK,15)
	_text(center+Vector2(-52,61),104,label,GOLD,12)

func _danger_hint(mid: float, bottom: float) -> void:
	var title := "Alejate del círculo"
	match warning.shape:
		"arc": title = "Salí del abanico frontal"
		"line": title = "Salí de la línea hacia un lado"
		"circle": title = "Salí del área marcada"
	if warning.pulse:
		title = "Pulso del jefe · Alejate"
	var evade := "Espacio · Esquivar"
	if _actor.dodge_timer > 0:
		evade = "Esquivando"
	elif _actor.stamina < _actor.DODGE_COST:
		evade = "Sin aguante"
	elif _actor.skill_timer > 0 or _actor.attack_timer > 0:
		evade = "En acción"
	var width := minf(size.x-24, 528)
	var top := bottom-112
	var left := mid-width*.5
	var accent := Color("#ffb785")
	draw_rect(Rect2(left,top,width,62),BLACK)
	draw_rect(Rect2(left,top,width,62),accent,false,1)
	_text(Vector2(left+10,top+21),width-20,"!   " + title + "   ·   %.1f s" % (ceilf(warning.remaining*10)*.1),accent,16)
	_text(Vector2(left+10,top+43),width-20,str(warning.source) + "    /    " + evade,INK,14)
	_bar(left+10,top+50,width-20,1.0-warning.remaining/maxf(.001,warning.duration),accent,5)

func _draw() -> void:
	if not is_instance_valid(_actor) or _progress.is_empty():
		return
	var mid := size.x/2
	var bottom := size.y-72
	if combat_only:
		_draw_combat_bar(mid,bottom)
		return
	var stats := "Nv %d" % _progress.level
	if _progress.level == 70:
		stats += " · P%d" % _progress.paragonRank
	draw_rect(Rect2(166,16,340,40), BLACK)
	_text(Vector2(175,42),324,_region + "   ·   " + stats, GOLD,16,HORIZONTAL_ALIGNMENT_LEFT)
	draw_rect(Rect2(18,62,395,60),BLACK)
	_text(Vector2(30,86),374,_trail,TEAL,17,HORIZONTAL_ALIGNMENT_LEFT)
	_text(Vector2(30,110),374,_info,INK,14,HORIZONTAL_ALIGNMENT_LEFT)
	if not objective.is_empty():
		var objective_width := minf(352.0,mid-264.0)
		var top := 132.0
		if objective_width < 276.0:
			top = 224.0
			objective_width = minf(336.0,size.x-40)
		draw_rect(Rect2(18,top,objective_width,53),BLACK)
		var heading := "Para cobrar" if objective.ready else "Contrato"
		_text(Vector2(28,top+18),objective_width-20,"%s   ·   %d / %d" % [
			heading,objective.count,objective.goal],GOLD,14,HORIZONTAL_ALIGNMENT_LEFT)
		_text(Vector2(28,top+38),objective_width-20,objective.label,INK,15,HORIZONTAL_ALIGNMENT_LEFT)
		_bar(28,top+45,objective_width-20,float(objective.count)/objective.goal,TEAL,3)
	if _notice_left > 0:
		draw_rect(Rect2(mid-238,134,476,35),BLACK)
		_text(Vector2(mid-232,157),464,_notice,GOLD,15)
	elif foe.has("pack"):
		var pack: Dictionary = foe.pack
		draw_rect(Rect2(mid-160,134,320,33),BLACK)
		_text(Vector2(mid-154,155),308,"%s    ·    Quedan %d/%d" % [pack.title,pack.remaining,pack.initial],INK,15)
		_bar(mid-151,162,302,float(pack.remaining)/pack.initial,GOLD,3)
	if not foe.is_empty():
		var caption: String = foe.name
		if foe.windup:
			caption += "  ·  " + str(foe.attack)
		elif not str(foe.affixes).is_empty():
			caption += "  ·  " + str(foe.affixes)
		draw_rect(Rect2(mid-164,68,328,42),BLACK)
		_text(Vector2(mid-156,89),312,caption,GOLD if foe.windup else INK,14)
		_bar(mid-154,96,308,float(foe.hp)/maxf(1,foe.maxHp),Color("#c84c4b"),6)
		if foe.shieldMax > 0:
			_bar(mid-154,103,308,float(foe.shield)/foe.shieldMax,TEAL,3)
	var chain := streak.snapshot()
	if chain.count > 1:
		draw_rect(Rect2(mid-97,178,194,40),BLACK)
		_text(Vector2(mid-97,203),194,"%d   ·   EN RACHA" % chain.count,GOLD,18)
		_bar(mid-97,214,194,chain.remaining/Streak.WINDOW,GOLD,3)
	if not warning.is_empty():
		_danger_hint(mid,bottom)
	elif not station.is_empty():
		var width := minf(448.0,size.x-24.0)
		var x := mid-width*.5
		draw_rect(Rect2(x,bottom-126,width,68),BLACK)
		draw_rect(Rect2(x,bottom-126,width,68),GOLD,false,1)
		if station.icon is Texture2D:
			draw_texture_rect(station.icon,Rect2(x+6,bottom-120,56,56),false)
			x += 60
			width -= 60
		_text(Vector2(x+8,bottom-98),width-16,"E   ·   "+str(station.title),GOLD,18)
		_text(Vector2(x+8,bottom-73),width-16,station.detail,INK,15)
	elif not _hint.is_empty():
		draw_rect(Rect2(mid-285,bottom-96,570,34),BLACK)
		_text(Vector2(mid-280,bottom-73),560,_hint,INK,16)
	_draw_combat_bar(mid,bottom)

func _draw_combat_bar(mid: float,bottom: float) -> void:
	var scale_factor := minf(1.0,size.x/850.0)
	draw_set_transform(Vector2(mid,bottom),0,Vector2.ONE*scale_factor)
	draw_rect(Rect2(-293,-40,586,87),BLACK)
	draw_line(Vector2(-280,-40),Vector2(280,-40),GOLD,1)
	var hp: float = _actor.health.current
	_vial(Vector2(-307,0),hp/_actor.health.maximum,Color("#ac3346"),"VIDA",str(int(hp)))
	_vial(Vector2(307,0),_actor.abilities.resource/_actor.abilities.maximum,Color("#196f93"),"RECURSO",str(int(_actor.abilities.resource)))
	for i in _skills.size():
		var slot: Dictionary = _skills[i]
		var x: float = -228.0+i*76.0
		var tint := GOLD if slot.ready else Color("#686a75")
		draw_rect(Rect2(x+4,-34,68,59),Color("#192530"))
		draw_rect(Rect2(x+4,-34,68,59),tint,1.0)
		if slot.glyph:
			draw_texture_rect(slot.glyph,Rect2(x+20,-32,36,36),false,Color.WHITE if slot.ready else Color("#656973"))
		_text(Vector2(x+4,19),68,str(i+1)+" "+slot.status,tint,13)
	_bar(-223,32,446,float(_progress.xp)/maxf(1.0,_progress.required),GOLD,4)
	_bar(-223,39,446,_actor.stamina/_actor.STAMINA_MAX,TEAL,3)
	for count in range(1,4):
		var tick: float = -223.0+446.0*count*_actor.DODGE_COST/_actor.STAMINA_MAX
		draw_line(Vector2(tick,38),Vector2(tick,44),BLACK,2)
	_text(Vector2(-275,-6),46,"Q",GOLD,16)
	_text(Vector2(-275,16),46,"Lista" if _actor.potion_cooldown<=0 else "%ds"%ceili(_actor.potion_cooldown),INK,12)
	_text(Vector2(227,-6),48,"F",GOLD,14)
	_text(Vector2(227,16),48,"%.1fs"%_actor.cooldown if _actor.cooldown>0 else "Ataque",INK,12)
