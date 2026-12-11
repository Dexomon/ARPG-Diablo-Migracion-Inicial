extends RefCounted
## Legacy v14 basic elite modifiers. Identity selection is stable per spawn.
const BASE_IDS:=["fast","armored","furious"]
const LABELS:={"fast":"Veloz","armored":"Blindado","furious":"Furioso"}

static func select(id:String,profile:Dictionary)->Dictionary:
	if id.is_empty() or id.begins_with("summon/") or profile.get("archetype","")!="élite":return {}
	var key:String=BASE_IDS[posmod(("elite/"+id).sha256_text().substr(0,8).hex_to_int(),BASE_IDS.size())]
	# Pilot for one of the eight v27 advanced affixes, not full v27 parity.
	return {"base":key,"vampiric":posmod(("vamp/"+id).sha256_text().substr(0,8).hex_to_int(),100)<25}

static func factors(affixes:Dictionary)->Dictionary:
	var key:String=str(affixes.get("base",""))
	return {"health":1.8 if key=="armored" else 1.0,"damage":1.7 if key=="furious" else 1.0,"speed":1.6 if key=="fast" else 1.0}

static func label(affixes:Dictionary)->String:
	var base_label:String=LABELS.get(str(affixes.get("base","")),"")
	if base_label.is_empty():return ""
	return base_label+(" · Vampírico" if affixes.get("vampiric",false) else "")
