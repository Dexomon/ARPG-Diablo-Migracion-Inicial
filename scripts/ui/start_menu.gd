extends Control
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Summary = preload("res://scripts/ui/profile_summary.gd")
const Settings = preload("res://scripts/ui/menu_settings.gd")
const STORE = preload("res://scripts/character/profile_store.gd")
const ADMIN_SCENE := "res://scenes/admin_training.tscn"
const PLAY_SCENE := "res://scenes/refuge_start.tscn"
const CLASS_SETTING := "edran/session_class"
const DIFFICULTIES := ["Normal","Difícil","Experto","Maestro"]
var profile_root: String = STORE.new().directory
var settings_path := Settings.PATH
var summaries: Dictionary
var _legacy_mode := false
var selected := Classes.DEFAULT
var settings: Dictionary
var _cards: Dictionary = {}
var _hero: Label
var _description: Label
var _checkpoint: Label
var _launch: Button
var _tabs: TabContainer
var _status: Label
var _volume: HSlider
var _fullscreen: CheckButton
var _apply_settings: Button
var _launching := false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var from_game: bool = ProjectSettings.get_setting("edran/title_from_game",false)
	ProjectSettings.set_setting("edran/title_from_game",false)
	if not from_game and ("--demo" in args or "--training" in args or "--direct" in args):
		get_tree().call_deferred("change_scene_to_file",ADMIN_SCENE if "--training" in args else PLAY_SCENE)
		return
	theme = Style.theme()
	settings = Settings.read(settings_path)
	Settings.apply(settings)
	_legacy_mode = "--demo" in args or "--training" in args
	summaries = Summary.inspect(profile_root,"--no-save" not in args and not _legacy_mode,not _legacy_mode and (ProjectSettings.get_setting("edran/calibrated_combat",false) or "--calibrated" in args))
	var remembered: Variant = ProjectSettings.get_setting(CLASS_SETTING,Classes.DEFAULT)
	if Classes.valid(remembered): selected = remembered
	if not from_game and summaries[selected].status != "saved":
		for cls in Classes.IDS:
			if summaries[cls].status == "saved":
				selected = cls
				break
	if _legacy_mode: selected = Classes.DEFAULT
	var background := ColorRect.new()
	background.color = Color("#11161b")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margins := MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margins.add_theme_constant_override("margin_"+side,24)
	var frame := VBoxContainer.new()
	margins.add_child(frame)
	var header := HBoxContainer.new()
	frame.add_child(header)
	var logo := VBoxContainer.new()
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(logo)
	var brand := HBoxContainer.new()
	logo.add_child(brand)
	var emblem := TextureRect.new()
	var image := Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="56" height="56" viewBox="0 0 56 56"><path d="M28 3L50 14V33L28 53L6 33V14Z" fill="#25313a" stroke="#c9aa75" stroke-width="2"/><path d="M15 35V23Q28 9 41 23V35L28 45Z" fill="#111820" stroke="#c9aa75" stroke-width="2"/><path d="M23 35V26L28 21L33 26V35M12 15L28 7L44 15" fill="none" stroke="#c9aa75" stroke-width="2"/></svg>')
	emblem.texture = ImageTexture.create_from_image(image)
	emblem.custom_minimum_size = Vector2(56,56)
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand.add_child(emblem)
	Style.label(brand,"E D R A N",Style.ACCENT,36)
	Style.label(logo,"CRÓNICAS DEL REFUGIO  ·  PREALFA",Style.MUTED,15)
	var exit := Style.button(header,"Salir",_quit)
	exit.size_flags_horizontal = Control.SIZE_SHRINK_END
	exit.custom_minimum_size = Vector2(120,44)
	frame.add_child(HSeparator.new())
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_tabs)
	var play := _page("Personajes")
	Style.label(play,"Elegí a tu aventurero",Style.ACCENT,23)
	Style.label(play,"Un perfil independiente por clase · No se borran partidas al cambiar de personaje.",Style.MUTED)
	var columns := HBoxContainer.new()
	play.add_child(columns)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	var grid := GridContainer.new()
	grid.columns = 2
	left.add_child(grid)
	for cls in Classes.IDS:
		var info := Classes.definition(cls)
		var card := Style.button(grid,"",func(): _select(cls))
		card.toggle_mode = true
		card.custom_minimum_size = Vector2(190,70)
		card.add_theme_color_override("font_color",Color(info.color).lightened(.16))
		_cards[cls] = card
	var detail := Style.section(columns,"PERSONAJE SELECCIONADO")
	detail.custom_minimum_size.x = 270
	_hero = Style.label(detail,"",Style.ACCENT,28)
	_description = Style.label(detail)
	_checkpoint = Style.label(detail,"",Style.MUTED)
	_launch = Style.button(detail,"Entrar al Refugio",func(): launch())
	_launch.custom_minimum_size.y = 60
	_status = Style.label(detail,"",Style.MUTED)
	Style.label(play,"Los personajes guardan nivel, equipo, recursos y puntos. La expedición y el botín sin recoger son temporales.",Style.MUTED,14)
	var setup := _page("Opciones")
	var box := Style.section(setup,"Sonido y pantalla")
	var volume_text := Style.label(box,"Volumen general: %d %%" % settings.volume,Style.MUTED)
	_volume = HSlider.new()
	_volume.min_value = 0
	_volume.max_value = 100
	_volume.step = 1
	_volume.value = settings.volume
	_volume.custom_minimum_size.y = 40
	box.add_child(_volume)
	_volume.value_changed.connect(func(v): volume_text.text = "Volumen general: %d %%" % int(v))
	_fullscreen = CheckButton.new()
	_fullscreen.text = "Pantalla completa"
	_fullscreen.button_pressed = settings.fullscreen
	_fullscreen.custom_minimum_size.y = 44
	box.add_child(_fullscreen)
	var feedback := Style.label(box,"Los ajustes no modifican los personajes.",Style.MUTED)
	_apply_settings = Style.button(box,"Aplicar y guardar opciones",func():
		settings = {"volume":int(_volume.value),"fullscreen":_fullscreen.button_pressed}
		Settings.apply(settings)
		feedback.text = "Opciones guardadas." if Settings.write(settings,settings_path) else "Opciones aplicadas; no pudieron guardarse.")
	Style.button(box,"Restaurar valores iniciales",func():
		_volume.value = Settings.DEFAULTS.volume
		_fullscreen.button_pressed = Settings.DEFAULTS.fullscreen
		feedback.text = "Valores iniciales; presioná Aplicar para confirmar.")
	var admin := Style.section(setup,"Administración · desarrollo")
	Style.label(admin,"Laboratorio de combate. Usa un personaje temporal; no lee ni guarda perfiles.",Style.MUTED,14)
	Style.button(admin,"Abrir laboratorio de combate",func(): launch_training())
	var help := _page("Cómo jugar")
	for line in ["WASD · desplazamiento | Shift · correr | Espacio · esquivar","F o clic izquierdo · ataque básico | 1–6 · habilidades · K grimorio | Q · poción","E · interacción, botín y puertas","I · inventario | T · taller | C · Cubo | P · Paragon","N · personaje | M · expediciones | G · mapa | L · disciplinas | F1 · ficha de personaje | Esc · menú/pausa","J · diario piloto (progreso de sesión) | Tab · mapa local","F6 · guardar | F9 · cargar | F7/F8 · dificultad próxima | R · reiniciar expedición"]:
		Style.label(help,line)
	Style.label(frame,"Versión de desarrollo • 7 clases / 3 mazmorras • 35 zonas procedurales · Atlas piloto",Style.MUTED,14)
	_select(selected)
	_cards[selected].grab_focus()

func _page(caption: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = caption
	scroll.follow_focus = true
	_tabs.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	return content

func _select(cls: String) -> void:
	if not Classes.valid(cls) or not summaries.has(cls): return
	selected = cls
	for key in _cards:
		var state: Dictionary = summaries[key]
		var subtitle: String = "Nv. %d · continuar" % state.level if state.status == "saved" else {"new":"Nuevo personaje","disposable":"Sin guardado","blocked":"Guardado bloqueado","unavailable":"Núcleo ausente"}.get(state.status,"")
		_cards[key].text = Classes.definition(key).name+"\n"+subtitle
		_cards[key].set_pressed_no_signal(key == cls)
	var info := Classes.definition(cls)
	var summary: Dictionary = summaries[cls]
	_hero.text = info.name
	_description.text = info.description+"\nAtributo: "+{"str":"Fuerza","dex":"Destreza","int":"Inteligencia"}.get(info.attribute,"")
	_checkpoint.text = "Nivel %d · %s" % [summary.level,DIFFICULTIES[summary.difficulty]] if summary.status == "saved" else {"new":"Sin partida: comenzás en nivel 1.","disposable":"Modo descartable: no se guardará.","blocked":"Partida incompatible/dañada. No se sobrescribirá.","unavailable":"El modo calibrado requiere ensamblar el núcleo 002E."}.get(summary.status,"")
	_launch.text = "Continuar aventura" if summary.status == "saved" else "Comenzar aventura"
	_launch.disabled = summary.status in ["blocked","unavailable"]
	if _legacy_mode:
		_checkpoint.text = "Modo de pruebas; sólo Guerrero, sin perfiles."
		_launch.text = "Iniciar entrenamiento"
		_launch.disabled = cls != Classes.DEFAULT
	_status.text = ""

func launch() -> bool:
	if _launching or not Classes.valid(selected) or _launch.disabled: return false
	_launching = true
	ProjectSettings.set_setting(CLASS_SETTING,selected)
	if get_tree().change_scene_to_file(ADMIN_SCENE if _legacy_mode else PLAY_SCENE) != OK:
		_status.text = "No se pudo abrir el Refugio."
		_launching = false
		return false
	return true

func launch_training() -> bool:
	if _launching or not Classes.valid(selected): return false
	_launching=true
	ProjectSettings.set_setting(CLASS_SETTING,selected)
	if get_tree().change_scene_to_file(ADMIN_SCENE)!=OK:
		_launching=false
		_status.text="No se pudo abrir el laboratorio."
		return false
	return true

func _quit() -> void:
	get_tree().quit()
