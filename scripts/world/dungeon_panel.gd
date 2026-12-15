extends CanvasLayer
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
var panel: PanelContainer
var options: ItemList
var button: Button
var info: Label
var prepare: Callable
var leave: Callable
var report_provider: Callable
var report_label: Label
var active_id := ""
var level := 1
var difficulty := 0
var _pending := ""

func _ready() -> void:
	layer = 10
	panel = Style.panel(self)
	var stack := Style.stack(panel, "Expediciones de Edran", "M · cerrar", "Elegí un destino, revisá sus requisitos y confirmá antes de viajar.")
	var columns := HBoxContainer.new()
	stack.add_child(columns)
	var cards := Style.section(columns, "Destinos")
	options = Style.list(cards, 1, 244, 330)
	options.item_selected.connect(func(_index): _pending = ""; refresh_info())
	var detail := Style.section(columns, "Detalles de expedición")
	detail.custom_minimum_size.x = 360
	info = Style.label(detail, "", Style.INK, 18)
	button = Style.button(detail, "Entrar en mazmorra", confirm)
	Style.Jade.action(button)
	report_label = Style.label(stack,"",Style.MUTED,16)
	report_label.hide()
	panel.visibility_changed.connect(func():
		_pending = ""
		refresh_info()
	)
	Style.focus_when_open(panel, options)
	panel.hide()

func configure(player_level: int, next_difficulty: int, current_id: String) -> void:
	level = player_level
	difficulty = next_difficulty
	active_id = current_id
	_pending = ""
	options.clear()
	for choice in Catalog.list_activities():
		var locked: bool = level < choice.minLevel or not active_id.is_empty()
		var reason := "Expedición activa" if not active_id.is_empty() else ("Requiere nivel %d" % choice.minLevel if locked else "Disponible")
		var index := options.add_item("%s · Nv. %d · %s" % [choice.name,choice.minLevel,reason])
		Style.decorate(options, index, reason + "\n%d salas" % choice.roomCount)
		Style.marker(options, index, Style.MUTED if locked else Style.ACCENT)
		options.set_item_metadata(index,choice.id)
		options.set_item_disabled(index,locked)
	if active_id.is_empty():
		for i in range(options.item_count):
			if not options.is_item_disabled(i):
				options.select(i)
				break
	refresh_info()

func refresh_info() -> void:
	_refresh_report()
	if not active_id.is_empty():
		info.text = "Expedición activa. Abandonar vuelve a la arena, conserva lo recogido y no entrega premio de finalización."
		button.text = "Abandonar expedición"
		button.disabled = false
		return
	button.text = "Entrar en mazmorra"
	var chosen := options.get_selected_items()
	button.disabled = chosen.is_empty() or options.is_item_disabled(chosen[0])
	if button.disabled:
		info.text = "No hay expediciones disponibles para tu nivel."
		return
	var activity := Catalog.get_activity(options.get_item_metadata(chosen[0]))
	info.text = "%s\n\nNivel requerido: %d · Tu nivel: %d\nSalas: %d · Dificultad próxima: %d\n\nSe descarta el escenario actual y el botín que no recogiste. Conservás tu personaje y equipo." % [activity.name,activity.minLevel,level,activity.roomCount,difficulty+1]

func confirm() -> void:
	var chosen := options.get_selected_items()
	if active_id.is_empty() and (chosen.is_empty() or options.is_item_disabled(chosen[0])): return
	var action := "leave" if not active_id.is_empty() else (str(options.get_item_metadata(chosen[0])) if not chosen.is_empty() else "")
	if action.is_empty(): return
	if _pending != action:
		_pending = action
		button.text = "Confirmar abandono" if action == "leave" else "Confirmar entrada"
		info.text += "\n\nConfirmá otra vez para %s." % ("abandonar" if action == "leave" else "entrar")
		return
	_pending = ""
	var ok: bool = false
	if action == "leave":
		if leave.is_valid(): ok = leave.call()
	elif prepare.is_valid(): ok = prepare.call(action)
	refresh_info()
	if not ok: info.text = "No se pudo cambiar de expedición. Se conservó el estado actual."

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = ""
	return panel.visible

func _refresh_report() -> void:
	if not is_instance_valid(report_label): return
	var r: Dictionary=report_provider.call() if report_provider.is_valid() else {}
	report_label.visible=not r.is_empty()
	if r.is_empty(): return
	var activity:=Catalog.get_activity(r.activityId)
	var status: String={"active":"En curso","completed":"Completada","abandoned":"Abandonada","defeated":"Derrotado"}.get(r.status,"")
	var seconds:=floori(r.elapsedSeconds)
	var materials:=PackedStringArray()
	var names: Dictionary={"metal":"Metal","essence":"Esencia","shards":"Fragmentos","dust":"Polvo"}
	for key in names:
		var n: int=r.materials.get(key,0)
		if n>0: materials.append("%s %d"%[names[key],n])
	report_label.text="%s · %s · %s\nEnemigos: %d/%d · Tiempo activo: %d:%02d · Nv. %d → %d\nXP: %s · Oro obtenido: %d · Piezas recogidas: %d\n%s\nRecompensas de bajas ya acreditadas. Sin premio extra por finalizar."%[
		"Expedición actual" if r.status=="active" else "Última expedición",activity.get("name",r.activityId),status,r.defeated,r.total,seconds/60,seconds%60,r.startLevel,r.endLevel,String.num(r.xp,2),r.gold,r.collected," · ".join(materials)]
