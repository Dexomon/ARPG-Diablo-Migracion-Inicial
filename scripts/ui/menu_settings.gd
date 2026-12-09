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
	var volume: Variant = settings.get("volume")
	var fullscreen: Variant = settings.get("fullscreen")
	if not volume is int or volume < 0 or volume > 100 or not fullscreen is bool: return false
	var cfg := ConfigFile.new()
	cfg.load(path) # Preserve independent combat preferences.
	cfg.set_value("audio","master",volume)
	cfg.set_value("display","fullscreen",fullscreen)
	if cfg.save(path) != OK: return false
	return read(path) == settings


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
