extends RefCounted
## Persist only cosmetic choices. Geometry, worn slots and materials are derived.
const Lineages = preload("res://scripts/integration_c/encargo_lineages.gd")
const VERSION := "edran-look-1"
const LINEAGE_VERSION := "edran-look-2"
const SEX_VERSION := "edran-look-3"
const ATTIRE_VERSION := "edran-look-4"
const ATTIRE_LABELS := {"classic":"Clásico","arena":"Arena · Arnés","sun":"Solsticio · Bandas","vesper":"Víspera"}
const SEX_LABELS := {"m":"Masculino","f":"Femenino"}
const SHAPES := {
	"face":[0,1,2,3,4,5], "haircut":[0,1,2,3,4,5,6],
	"build":[0,1,2], "top":[0,3,4,6], "lower":[0,1,4,5], "shoe":[0,1,3]
}
const CHANNELS := ["skin","hair","cloth","trim","pants","armor","gloves","boots","shoes"]
# face, hair, build, top, hem, sleeve, leg, calf, shoe, accessory, height, then CHANNELS
const STYLES := {
	"guerrero":[1,1,1,0,0,1,1,0,1,7,1.03,"b57b58","402c27","933b32","df9b43","3a3037","657185","683a26","653a28","392529"],
	"cazador":[2,3,0,4,5,0,1,0,1,8,1.0,"a56d4c","412a23","355e48","b48e45","43342a","496c66","70452e","79533d","432d2a"],
	"arcanista":[3,2,2,6,4,3,0,0,3,5,1.0,"d7a179","352243","544483","a488bd","302947","555c98","5d3a68","644465","372738"],
	"paladín":[4,0,1,6,1,0,1,0,3,2,1.04,"90593b","241f22","31558a","e7c277","313d55","b4b6ae","7c5733","977746","463839"],
	"asesino":[0,3,2,3,0,0,1,0,0,7,0.98,"bb8763","24212d","46334d","ad4358","272337","4c495e","462e3e","573442","28232e"],
	"nigromante":[5,1,2,4,4,3,0,0,3,2,1.02,"b88e7a","dad5c3","34394f","51948b","272539","556574","3d4053","324146","252632"],
	"monje":[0,0,0,0,5,1,0,0,0,1,0.98,"935a40","332322","bd642a","f0b653","592e2e","8d6646","855034","b07b49","472b1e"]
}
# Headgear, breastplate, pauldrons, leg, greave, sabaton, amulet.
const EQUIPPED := {
	"guerrero":[8,2,2,2,2,2,1], "cazador":[5,5,0,1,1,1,0],
	"arcanista":[9,5,3,0,3,3,0], "paladín":[8,5,2,2,2,2,3],
	"asesino":[5,2,0,1,1,1,1], "nigromante":[5,5,2,0,2,3,0],
	"monje":[6,2,3,0,3,0,3]
}
const PREVIEW := ["casco","pecho","guantes","botas","amuleto","anillo"]

static func defaults(cls: String) -> Dictionary:
	if not STYLES.has(cls): return {}
	var p: Array = STYLES[cls]
	var colors := {}
	for i in CHANNELS.size():
		colors[CHANNELS[i]] = p[11+i]
	return {"version":VERSION,"cls":cls,"face":p[0],"haircut":p[1],"build":p[2],
		"top":p[3],"lower":p[4],"shoe":p[8],"helmet":true,"colors":colors}

static func lineage(look: Dictionary) -> String:
	return look.get("lineage","human")

static func for_lineage(cls: String, key: String) -> Dictionary:
	if not Lineages.LOOKS.has(key) or not STYLES.has(cls):
		return {}
	var result := defaults(cls)
	if key=="human":
		return result
	var style: Dictionary = Lineages.LOOKS[key]
	result.version = LINEAGE_VERSION
	result.lineage = key
	result.face = 0
	result.haircut = 0
	result.build = style.build
	result.colors.skin = style.skin[0]
	result.colors.hair = style.hair[0]
	return result

static func sex(look: Dictionary) -> String:
	return look.get("sex","m")

static func with_sex(look: Dictionary, choice: String) -> Dictionary:
	if not SEX_LABELS.has(choice) or not look.get("cls") is String or not valid(look.cls,look): return {}
	var copy := look.duplicate(true)
	copy.version = ATTIRE_VERSION if look.has("attire") else SEX_VERSION
	copy.sex = choice
	if not allows_attire(choice,attire(copy)):
		copy.erase("attire")
		copy.version = SEX_VERSION
	return copy

static func allows_attire(choice: String, style: String) -> bool:
	return SEX_LABELS.has(choice) and ATTIRE_LABELS.has(style) and (style!="vesper" or choice=="f")

static func attire(look: Dictionary) -> String:
	return look.get("attire","classic")

static func with_attire(look: Dictionary, choice: String) -> Dictionary:
	if not look.get("cls") is String or not valid(look.cls,look): return {}
	if not allows_attire(sex(look),choice): return {}
	if attire(look)==choice: return look.duplicate(true)
	var copy := with_sex(look,sex(look))
	if choice=="classic":
		copy.erase("attire")
		copy.version = SEX_VERSION
	else:
		copy.version = ATTIRE_VERSION
		copy.attire = choice
	return copy

static func valid(cls: String, value: Variant) -> bool:
	if not STYLES.has(cls) or not value is Dictionary: return false
	if value.is_empty(): return true # pre-077C character
	if value.get("cls")!=cls: return false
	if value.get("version")==ATTIRE_VERSION:
		if not value.get("attire") is String or not value.get("sex") is String: return false
		if value.attire=="classic" or not allows_attire(value.sex,value.attire): return false
		var previous: Dictionary = value.duplicate()
		previous.erase("attire")
		previous.version = SEX_VERSION
		return valid(cls,previous)
	if value.get("version")==SEX_VERSION:
		# Strip the extension and validate against the exact older contract.
		if not value.get("sex") is String or not SEX_LABELS.has(value.sex): return false
		var base: Dictionary = value.duplicate()
		base.erase("sex")
		base.version = LINEAGE_VERSION if base.has("lineage") else VERSION
		return valid(cls,base)
	if value.get("version")==LINEAGE_VERSION:
		var key: Variant = value.get("lineage")
		if not key is String or key=="human" or not Lineages.LOOKS.has(key): return false
		if value.size()!=SHAPES.size()+5: return false
	elif value.get("version")!=VERSION or value.size()!=SHAPES.size()+4:
		return false
	if not value.get("helmet") is bool or not value.get("colors") is Dictionary: return false
	if value.colors.size()!=CHANNELS.size(): return false
	for channel in CHANNELS:
		var hex: Variant = value.colors.get(channel)
		if not hex is String or hex.length()!=6: return false
		for digit in hex:
			if digit not in "0123456789abcdefABCDEF": return false
	for key in SHAPES:
		var n: Variant = value.get(key)
		if not (n is int or n is float) or not is_finite(n) or n<0 or n>9 or floor(n)!=n or not SHAPES[key].has(int(n)): return false
	if value.version==LINEAGE_VERSION and (value.face>1 or value.haircut>2): return false
	return true

static func normalized(cls: String, value: Variant) -> Dictionary:
	if not valid(cls,value) or value.is_empty(): return {}
	var result: Dictionary = value.duplicate(true)
	for key in SHAPES: result[key] = int(result[key])
	return result

static func outfit(look: Dictionary, worn: Array) -> Dictionary:
	var p: Array = STYLES[look.cls]
	var kit: Array = EQUIPPED[look.cls]
	var chest := worn.has("pecho")
	var boots := worn.has("botas")
	return {"face":look.face,"haircut":kit[0] if look.helmet and worn.has("casco") else look.haircut,
		"body":look.build,"top":kit[1] if chest else look.top,"lower":look.lower,
		"arm":kit[2] if chest else p[5],"wrist":2 if worn.has("guantes") else p[5],
		"leg":kit[3] if boots else p[6],"calf":kit[4] if boots else p[7],
		"shoe":kit[5] if boots else look.shoe,"accessory":kit[6] if worn.has("amuleto") else p[9]}
