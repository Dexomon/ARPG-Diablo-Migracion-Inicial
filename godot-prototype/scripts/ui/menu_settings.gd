extends RefCounted
## Preferences are independent from character saves. Invalid values fall back.
const PATH := "user://edran-settings.cfg"
const DEFAULTS := {"volume":80,"fullscreen":false}

static func read(path: String = PATH) -> Dictionary:
	var result := DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK: return result
	var value: Variant = cfg.get_value("audio","master",80)
	var fullscreen: Variant = cfg.get_value("display","fullscreen",false)
	if value is int and value >= 0 and value <= 100: result.volume = value
	if fullscreen is bool: result.fullscreen = fullscreen
	return result

static func apply(settings: Dictionary) -> void:
	var volume: int = clampi(int(settings.get("volume",80)),0,100)
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_mute(bus,volume == 0)
		AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(float(volume)/100.0,0.001)))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.get("fullscreen",false) == true else DisplayServer.WINDOW_MODE_WINDOWED)

static func write(settings: Dictionary, path: String = PATH) -> bool:
	return _write(settings,{},path)

# The title keeps its two-field contract. A single save covers all five values
# when the in-game form is applied. Never overwrite unreadable configuration.
const CAPS := [0,30,60,90,120,144]
const DENSITIES := [0,25,50,100]
const DISPLAY_DEFAULTS := {"fps":0,"vsync":true,"density":100}
const WEATHER_GROUP := &"edran_ambient_veils"

static func read_display(path: String = PATH) -> Dictionary:
	var values := DISPLAY_DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(path) == OK:
		for key in values:
			var value: Variant = cfg.get_value("display",key,values[key])
			if _supported(key,value):
				values[key] = value
	return values

static func _supported(key: String, value: Variant) -> bool:
	match key:
		"fps": return value is int and value in CAPS
		"vsync": return value is bool
		"density": return value is int and value in DENSITIES
	return false

static func write_adventure(settings: Dictionary, display: Dictionary, path: String = PATH) -> bool:
	if display.size() != DISPLAY_DEFAULTS.size():
		return false
	for key in DISPLAY_DEFAULTS:
		if not _supported(key,display.get(key)):
			return false
	return _write(settings,display,path)

static func apply_display(tree: SceneTree, display: Dictionary) -> void:
	if DisplayServer.get_name() != "headless":
		Engine.max_fps = display.fps
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if display.vsync else DisplayServer.VSYNC_DISABLED)
	tree.call_group(WEATHER_GROUP,&"set_ambient_density",display.density)

static func restore_display(tree: SceneTree) -> void:
	# Leave project defaults / command-line overrides alone until first use.
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK and _supported("fps",cfg.get_value("display","fps",-1)):
		apply(read())
		apply_display(tree,read_display())

static func _write(settings: Dictionary, display: Dictionary, path: String) -> bool:
	var volume: Variant = settings.get("volume")
	var fullscreen: Variant = settings.get("fullscreen")
	if settings.size() != 2 or not volume is int or volume < 0 or volume > 100 or not fullscreen is bool: return false
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK and err != ERR_FILE_NOT_FOUND: return false
	for key in display:
		cfg.set_value("display",key,display[key])
	cfg.set_value("audio","master",volume)
	cfg.set_value("display","fullscreen",fullscreen)
	if cfg.save(path) != OK: return false
	return read(path) == settings and (display.is_empty() or read_display(path) == display)


static func read_combat_mode(path:String=PATH)->int:
	var cfg:=ConfigFile.new()
	if cfg.load(path)!=OK:return 1
	var mode:Variant=cfg.get_value("controls","combat_mode",1)
	return mode if mode is int and mode>=0 and mode<=2 else 1

static func write_combat_mode(mode:int,path:String=PATH)->bool:
	if mode<0 or mode>2:return false
	var cfg:=ConfigFile.new()
	cfg.load(path)
	cfg.set_value("controls","combat_mode",mode)
	return cfg.save(path)==OK and read_combat_mode(path)==mode
