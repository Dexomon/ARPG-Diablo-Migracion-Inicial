extends VBoxContainer
## View only: applies typed requests to the existing Arena; owns no game state.
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const World=preload("res://scripts/world_core/world_catalog.gd")
var snapshot: Callable
var apply: Callable
var level:=SpinBox.new()
var difficulty:=OptionButton.new()
var unlock:=CheckButton.new()
var all_stops:=CheckButton.new()
var act:=OptionButton.new()
var destination:=OptionButton.new()
var seed:=SpinBox.new()
var reset_world:=CheckBox.new()
var _status:Label
var _where:Label
var _world:Label
var _apply_button:Button
var _travel_button:Button
var _min_hint:Label

func build(back: Callable) -> void:
	name="NormalAdmin"
	_where=Style.label(self,"",Style.ACCENT,17)
	Style.label(self,"Las pruebas usan tu personaje y el mundo normal. Antes del primer cambio se guarda el estado previo; después, esta sesión es temporal hasta volver al título.",Style.MUTED,15)
	var columns:=GridContainer.new()
	add_child(columns)
	columns.resized.connect(func():columns.columns=2 if columns.size.x>=760 else 1)
	var config:=Style.section(columns,"Personaje y acceso")
	Style.label(config,"Nivel (1–70)",Style.MUTED)
	level.min_value=1; level.max_value=70; level.step=1
	level.custom_minimum_size.y=42
	config.add_child(level)
	Style.label(config,"Dificultad de regiones nuevas",Style.MUTED)
	for caption in ["Normal","Difícil","Experto","Maestro"]: difficulty.add_item(caption)
	config.add_child(difficulty)
	unlock.text="Abrir todos los actos, rutas y piedras principales"
	config.add_child(unlock)
	all_stops.text="Teletransportador · todos los destinos"
	all_stops.tooltip_text="Desde una piedra podés viajar a los 25 pueblos, 5 refugios y 35 regiones sin requisitos de nivel o exploración. Solo durante esta sesión."
	config.add_child(all_stops)
	unlock.toggled.connect(func(enabled:bool):all_stops.button_pressed=enabled)
	Style.button(config,"Nivel 70 · abrir todos los mapas",func():
		level.value=70
		unlock.button_pressed=true
		all_stops.button_pressed=true)
	Style.label(config,"Bajar nivel reinicia las asignaciones del Atlas y Paragon, retira runas no válidas y desequipa las piezas que ya no podés usar. No se borra equipo.",Style.MUTED,14)
	_apply_button=Style.button(config,"Aplicar en esta partida",_apply)
	var travel:=Style.section(columns,"Viajar dentro del mundo normal")
	act.add_item("Refugio", -1)
	for i in range(5): act.add_item("Acto %d · %s"%[i+1,World.ACTS[i]],i)
	act.custom_minimum_size.y=42
	destination.custom_minimum_size.y=42
	travel.add_child(act)
	travel.add_child(destination)
	act.item_selected.connect(_choose_act)
	destination.item_selected.connect(_show_hint)
	_min_hint=Style.label(travel,"",Style.MUTED,15)
	_world=Style.label(travel,"",Style.MUTED,14)
	seed.min_value=0; seed.max_value=4294967295; seed.step=1; seed.rounded=true
	seed.prefix="Semilla "
	travel.add_child(seed)
	Style.button(travel,"Otra semilla",func():seed.value=randi())
	reset_world.text="Confirmo regenerar el mundo"
	travel.add_child(reset_world)
	Style.label(travel,"Regenerar descarta la memoria de mapas y el botín del suelo. Sin regenerar se conserva todo. El viaje directo no completa misiones automáticamente.",Style.MUTED,14)
	_travel_button=Style.button(travel,"Viajar al destino",_travel)
	_status=Style.label(self,"",Style.ACCENT,15)
	Style.button(self,"Volver",back)
	_choose_act(0)

func reload() -> void:
	var data:Dictionary=snapshot.call()
	level.value=data.level
	difficulty.select(data.difficulty)
	unlock.set_pressed_no_signal(data.unlock)
	all_stops.set_pressed_no_signal(data.get("allStops",data.unlock))
	seed.value=data.seed
	reset_world.button_pressed=false
	_where.text=data.location+" · Nivel %d"%data.level+(" · ADMIN (sin guardado)" if data.active else "")
	_world.text="Mundo actual · semilla %d"%data.seed if data.hasWorld else "Todavía no hay mundo generado. Elegí una semilla."
	_apply_button.disabled=not data.canApply
	_travel_button.disabled=not data.canTravel
	var current:String=data.zone
	var region:=Regions.get_region(current)
	act.select(0 if region.is_empty() else int(region.actIndex)+1)
	_choose_act(act.selected)
	for i in range(destination.item_count):
		if destination.get_item_metadata(i)==current: destination.select(i)
	_show_hint(destination.selected)
	_status.text="" if data.canApply else "Admin no disponible en este instante."

func _choose_act(index:int) -> void:
	destination.clear()
	var which:=act.get_item_id(index)
	if index==0:
		destination.add_item("Refugio")
		destination.set_item_metadata(0,"town")
	else:
		for r in Regions.list_regions():
			if r.actIndex!=which:continue
			destination.add_item(World.display_name(r.zoneId))
			destination.set_item_metadata(destination.item_count-1,r.zoneId)
	destination.select(0)
	_show_hint(0)

func _show_hint(index:int) -> void:
	if index<0 or index>=destination.item_count:return
	var id:String=destination.get_item_metadata(index)
	_min_hint.text="Refugio normal" if id=="town" else "Nivel recomendado: %d–%d"%[Regions.get_region(id).minLevel,Regions.get_region(id).maxLevel]

func _apply() -> void:
	level.apply()
	var result:Dictionary=apply.call({"kind":"settings","level":int(level.value),"difficulty":difficulty.selected,"unlock":unlock.button_pressed,"allStops":all_stops.button_pressed})
	var text:String=result.get("message","Acción rechazada.")
	if result.get("ok",false): reload()
	Style.set_feedback(_status,text,result.get("ok",false),not result.get("ok",false))

func _travel() -> void:
	seed.apply()
	if destination.selected<0:return
	var result:Dictionary=apply.call({"kind":"travel","zone":destination.get_selected_metadata(),"seed":int(seed.value),"reset":reset_world.button_pressed})
	Style.set_feedback(_status,result.get("message","Viaje rechazado."),result.get("ok",false),not result.get("ok",false))
