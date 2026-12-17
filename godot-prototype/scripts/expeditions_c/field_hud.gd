extends Control
## Presentation only. The streak is local and never issues rewards.
signal menu_requested
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Symbols = preload("res://scripts/ui/skill_symbols.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Readout = preload("res://scripts/expeditions_c/hud_readout.gd")
const FRAME = preload("res://assets/edran_obsidian_c/hud/spine.svg")
const BEZEL = preload("res://assets/edran_obsidian_c/hud/bezel.svg")
const GLASS = preload("res://assets/edran_obsidian_c/hud/glass.svg")
const SLOT = preload("res://assets/edran_obsidian_c/hud/socket.svg")
const POTION = preload("res://assets/edran_obsidian_c/hud/elixir.svg")
const ATTACK = preload("res://assets/edran_obsidian_c/hud/strike.svg")
const LETTER = preload("res://assets/edran_obsidian_c/LiberationSans-Bold.ttf")
const DIM := Color("#c0c9cb")
const JADE := Color("#93e9c2")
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
	Style.Jade.Signs.mark(_button,"resume",20)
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
		var busy: bool = actor.attack_timer>0 or actor.dodge_timer>0 or actor.skill_timer>0 or not actor.active or actor.inventory_open
		for i in _skills.size():
			Readout.skill(_skills[i],actor.skill_runtime.inspection(i),busy)
	else:
		_skill_key = ""
		_skills.clear()
	queue_redraw()

func _text(pos: Vector2, width: float, value: String, color: Color, px: int = 15, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(_font,pos,value,align,width,px,color)

func _bar(x: float, y: float, width: float, value: float, tint: Color, height: float) -> void:
	draw_rect(Rect2(x,y,width,height),Color("#293342"))
	draw_rect(Rect2(x,y,width * clampf(value,0,1),height),tint)

func _engrave(pos: Vector2, width: float, value: String, color: Color, px: int) -> void:
	# Preserve full counts and timer text when values grow late in the game.
	var measured := LETTER.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if measured > width:
		px = maxi(8,floori(px*width/measured))
	draw_string(LETTER,pos+Vector2.DOWN,value,HORIZONTAL_ALIGNMENT_CENTER,width,px,Color.BLACK)
	draw_string(LETTER,pos,value,HORIZONTAL_ALIGNMENT_CENTER,width,px,color)

func _vial(x: float, current: float, maximum: float, tint: Color, caption: String, shield: int = 0) -> void:
	var center := Vector2(x,0)
	var fraction := Readout.ratio(current,maximum)
	if fraction >= .99999:
		draw_circle(center,34,tint)
	elif fraction > .00001:
		var arc := acos(1.0-2.0*fraction)
		var pool := PackedVector2Array()
		for i in range(41):
			var a := PI*.5-arc+2.0*arc*i/40.0
			pool.append(center+Vector2(cos(a),sin(a))*34)
		draw_colored_polygon(pool,tint)
		draw_line(pool[0],pool[40],tint.lightened(.52),1.5,true)
	draw_texture_rect(GLASS,Rect2(x-36,-36,72,72),false)
	draw_rect(Rect2(x-33,-13,66,27),Color("#090e18b5"))
	_engrave(Vector2(x-32,2),64,str(int(current)),Color.WHITE,17)
	_engrave(Vector2(x-30,13),60,"/ %d" % int(maximum),INK,11)
	draw_rect(Rect2(x-43,48,86,18),BLACK)
	_engrave(Vector2(x-42,61),84,caption,GOLD,12)
	if shield>0:
		draw_arc(center,38,PI*1.15,PI*1.85,28,TEAL,2.8,true)
		draw_rect(Rect2(x-32,-36,64,15),Color("#092624f5"))
		_engrave(Vector2(x-31,-24),62,"+%d" % shield,JADE,12)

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
	var top := bottom-120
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

func _draw_combat_bar(mid: float, bottom: float) -> void:
	var factor := Readout.bar_scale(size.x,combat_only)
	if factor <= 0: return
	var origin := Vector2(mid,bottom)
	draw_set_transform(origin,0,Vector2.ONE*factor)
	draw_texture_rect(FRAME,Rect2(-324,-54,648,108),false)
	var rim := Rect2(-396,-54,124,108)
	draw_texture_rect(BEZEL,rim,false)
	draw_set_transform(origin,0,Vector2(-factor,factor))
	draw_texture_rect(BEZEL,rim,false)
	draw_set_transform(origin,0,Vector2.ONE*factor)
	var shield: int = _actor.skill_runtime.shield if _actor.skill_runtime!=null else 0
	_vial(-320,_actor.health.current,_actor.health.maximum,Color("#c83244"),"VIDA",shield)
	var cls: String = _actor.character_class
	var hue := Color(Readout.RESOURCE_COLORS.get(cls,"#196f93"))
	var title: String = Readout.RESOURCE_NAMES.get(cls,"Recurso")
	_vial(320,_actor.abilities.resource,_actor.abilities.maximum,hue,title.to_upper())
	for i in _skills.size():
		_draw_socket(-190.0+i*76.0,i+1,_skills[i])
	_draw_action(-251,POTION,"Q","Lista" if _actor.potion_cooldown<=0 else "%ds"%ceili(_actor.potion_cooldown),_actor.potion_cooldown<=0)
	_draw_action(251,ATTACK,"F","Ataque" if _actor.cooldown<=0 else Readout.seconds(_actor.cooldown),_actor.cooldown<=0)
	_draw_tracks()
	_draw_inspection(origin,factor,title)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func _draw_socket(x: float, number: int, slot: Dictionary) -> void:
	var rim := Color.WHITE if slot.ready else Color("#909eac")
	draw_texture_rect(SLOT,Rect2(x-34,-36,68,62),false,rim)
	var light := JADE if slot.ready else DIM
	_engrave(Vector2(x-32,-21),14,str(number),INK,14)
	if slot.glyph:
		draw_texture_rect(slot.glyph,Rect2(x-16,-32,38,38),false,Color.WHITE if slot.ready else Color("#92979e"))
	if slot.charges >= 0:
		for i in 2:
			var point := Vector2(x+27,-22+i*10)
			draw_circle(point,3.2,Color("#18342e"),true,-1,true)
			draw_circle(point,3.2,GOLD,false,1,true)
			if i<slot.charges: draw_circle(point,2.4,JADE,true,-1,true)
	if slot.refill >= 0:
		_bar(x-28,5,56,slot.refill,TEAL if slot.charges>0 else GOLD,2)
	if slot.status.is_empty():
		draw_line(Vector2(x-15,15),Vector2(x+15,15),Color("#477961"),1)
		draw_circle(Vector2(x,15),3,JADE,true,-1,true)
	else:
		if slot.reason=="resource": light = Color("#ffb5a1")
		_engrave(Vector2(x-31,19),62,slot.status,light,12)

func _draw_action(x: float, symbol: Texture2D, key: String, caption: String, available: bool) -> void:
	draw_texture_rect(symbol,Rect2(x-12,-32,24,24),false,Color.WHITE if available else Color("#b6afb4"))
	if symbol==POTION and not available:
		var remaining := Readout.ratio(_actor.potion_cooldown,_actor.POTION_RECHARGE_SECONDS)
		draw_arc(Vector2(x,-20),14,-PI*.5,TAU*remaining-PI*.5,32,GOLD,1.6,true)
	_engrave(Vector2(x-18,5),36,key,GOLD,15)
	_engrave(Vector2(x-21,20),42,caption,INK if available else DIM,12)

func _draw_tracks() -> void:
	var xp := Readout.ratio(_progress.xp,_progress.required)
	_bar(-226,30,452,xp,GOLD,4)
	_bar(-226,36,452,Readout.ratio(_actor.stamina,_actor.STAMINA_MAX),TEAL,4)
	for tick in range(1,10):
		var pos := -226+45.2*tick
		draw_line(Vector2(pos,30),Vector2(pos,34),BLACK,1)
	var step := Readout.ratio(_actor.DODGE_COST,_actor.STAMINA_MAX)
	if step>0:
		for count in range(1,ceili(1.0/step)):
			var cut := -226+452.0*count*step
			draw_line(Vector2(cut,35),Vector2(cut,41),BLACK,2)
	var kind := "P" if _progress.phase=="paragon" else "XP"
	_engrave(Vector2(-277,39),49,"%s %d%%"%[kind,floori(xp*100)],INK,11)
	var reserves := floori(_actor.stamina/_actor.DODGE_COST)
	# One chevron per side of the movement glyph. Count measures energy only.
	var accent := TEAL if reserves>0 else DIM
	for x in [239,244]:
		draw_line(Vector2(x,31),Vector2(x+3,35),accent,1.6,true)
		draw_line(Vector2(x+3,35),Vector2(x,39),accent,1.6,true)
	_engrave(Vector2(248,39),22,"×%d"%reserves,accent,12)

func _draw_inspection(origin: Vector2, factor: float, resource: String) -> void:
	# This canvas ignores mouse input, so aiming and clicks still reach the world.
	if _actor.inventory_open or get_tree().paused or not _actor.active: return
	if not warning.is_empty() or not station.is_empty() or not _hint.is_empty(): return
	var point := (get_local_mouse_position()-origin)/factor
	var lines := PackedStringArray()
	var index := Readout.hover_index(point,_skills.size())
	if index>=0:
		lines = Readout.description(_skills[index],resource)
	elif Rect2(-276,28,552,16).has_point(point):
		var label := "Paragon" if _progress.phase=="paragon" else "Experiencia"
		lines.append("%s   ·   %d / %d" % [label,_progress.xp,_progress.required])
		lines.append("Aguante %d / %d   ·   %d por esquiva" % [_actor.stamina,_actor.STAMINA_MAX,_actor.DODGE_COST])
	else:
		return
	var x := clampf(point.x,-104,104)-188
	var panel := Rect2(x,-112,376,51)
	draw_rect(panel,BLACK)
	draw_rect(panel,GOLD,false,1)
	_engrave(Vector2(x+6,-92),364,lines[0],GOLD,15)
	_engrave(Vector2(x+6,-73),364,lines[1],INK,14)
