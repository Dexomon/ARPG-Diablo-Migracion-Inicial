extends RefCounted
const Atlas = preload("../passives/passive_atlas.gd")
const Progress = preload("../passives/passive_progress.gd")
const STATE_KEYS := ["version","atlas","hash","characterId","cls","revision","allocated","earned","masteries","jewels","plan"]

static func _reject(reason: String)->Dictionary:
	return {"allowed":false,"reason":reason,"canonical":{}}

static func _strings(value: Variant, limit: int)->bool:
	if not value is Array or value.size()>limit: return false
	for entry in value:
		if not entry is String or entry.is_empty() or entry.length()>256: return false
	return true

static func _authority(a:Variant)->bool:
	if not a is Dictionary or a.size() != (4 if a.has("jewels") else 3): return false
	return a.get("characterId") is String and a.characterId.length()<=128 and Progress.identity(a.characterId) and a.get("cls") is String and Progress.atlas_class(a.cls)!="" and _strings(a.get("earned"),120) and _strings(a.get("jewels",[]),120)

static func _state(s:Variant)->bool:
	if not s is Dictionary or s.size()!=STATE_KEYS.size() or not s.has_all(STATE_KEYS):return false
	for key in ["atlas","hash","characterId","cls"]:
		if not s[key] is String or s[key].length()>256:return false
	if not Progress.natural(s.revision) or not Progress.natural(s.version): return false
	for key in ["earned","allocated","plan"]:
		if not _strings(s[key],120): return false
	for key in ["masteries","jewels"]:
		if not s[key] is Array or s[key].size()>120:return false
		for pair in s[key]:
			if not _strings(pair,2) or pair.size()!=2:return false
	return true

static func normalize_candidate(input: Variant)->Dictionary:
	if not input is Dictionary or input.size()!=2 or not input.get("args") is Array or not input.get("op") is String: return _reject("envelope")
	var args:Array=input.args
	var state:Dictionary
	var atlas=Atlas.pilot()
	match input.op:
		"empty":
			if args.size()!=2 or not args[0] is String or not _authority(args[1]):return _reject("authority")
			state=atlas.empty(args[0],args[1])
		"deserialize":
			if args.size() not in [2,3] or not _authority(args[1]):return _reject("authority")
			if args.size()==3 and not Progress.natural(args[2]):return _reject("revision")
			if not args[0] is String or args[0].length()>65536:return _reject("wire")
			# Only the compact wire representation emitted by the pilot is accepted.
			# Bound nesting before invoking Godot's permissive parser.
			var depth:=0
			var quoted:=false
			var escape:=false
			for ch in args[0]:
				if quoted:
					if escape: escape=false
					elif ch=="\\":escape=true
					elif ch=='"':quoted=false
				elif ch=='"':quoted=true
				elif ch in ["[","{"]:depth+=1
				elif ch in ["]","}"]:depth-=1
				if depth<0 or depth>4:return _reject("wire")
			if quoted or depth!=0:return _reject("wire")
			var parsed:Variant=JSON.parse_string(args[0])
			if not _state(parsed):return _reject("shape")
			state=atlas.deserialize(args[0],args[1],args[2] if args.size()==3 else null)
			if state.is_empty() or atlas.serialize(state,args[1])!=args[0]:return _reject("wire_or_state")
		"mastery":
			if args.size()!=4 or not _state(args[0]) or not _authority(args[3]) or not args[1] is String or args[1].is_empty() or args[1].length()>256 or not (args[2]==null or args[2] is String):return _reject("mastery")
			state=atlas.mastery(args[0],args[1],args[2],args[3])
		_:return _reject("operation")
	return _reject("core") if state.is_empty() else {"allowed":true,"reason":"ok","canonical":state.duplicate(true)}
