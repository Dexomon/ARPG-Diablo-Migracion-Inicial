extends RefCounted
const Look = preload("res://scripts/character/appearance.gd")
## Validate the plan's value-only view model before replacing the current snapshot.
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
const STATES := ["saved","blocked","unavailable"]
const MAX_ROWS := 12

static func text_value(value:Variant,limit:int,allow_empty:bool=false) -> bool:
	if not value is String or value.length()>limit or (not allow_empty and value.strip_edges().is_empty()): return false
	for i in value.length():
		var cp:int=value.unicode_at(i)
		if cp<32 or cp==127: return false
	return true

static func values_only(value:Variant,depth:int=0) -> bool:
	if depth>8: return false
	match typeof(value):
		TYPE_NIL,TYPE_BOOL,TYPE_INT,TYPE_STRING: return true
		TYPE_FLOAT: return is_finite(value)
		TYPE_ARRAY:
			if value.size()>1024: return false
			for item in value:
				if not values_only(item,depth+1): return false
			return true
		TYPE_DICTIONARY:
			if value.size()>1024: return false
			for key in value:
				if not (key is String or key is StringName) or not values_only(value[key],depth+1): return false
			return true
	return false

static func ready_status(status:String) -> bool:
	return status in ["ready","ok","empty"]

static func max_characters(model:Dictionary) -> int:
	return model.get("capabilities",{}).get("maxCharacters",MAX_ROWS)

static func creation_allowed(model:Dictionary) -> bool:
	return model.get("capabilities",{}).get("canCreate",true) and model.get("characters",[]).size()<max_characters(model)

static func validate(model:Dictionary) -> bool:
	if not values_only(model): return false
	if not model.get("revision") is int or model.revision<0: return false
	if model.get("mode") not in ["select","create"]: return false
	if not model.get("characters") is Array or model.characters.size()>MAX_ROWS: return false
	if not model.get("classes") is Array or model.classes.size()>7: return false
	if not model.get("capabilities") is Dictionary or not text_value(model.get("status"),220): return false
	if not text_value(model.get("selectedId"),128,true): return false
	if model.has("message") and not text_value(model.message,220,true): return false
	var caps:Dictionary=model.capabilities
	for key in ["preview3d","reducedMotion","canCreate","canEnter","multiplePerClass","canDelete","canEditAppearance"]:
		if caps.has(key) and not caps[key] is bool: return false
	if caps.has("maxCharacters") and (not caps.maxCharacters is int or caps.maxCharacters<1 or caps.maxCharacters>MAX_ROWS): return false
	if model.characters.size()>max_characters(model): return false
	for key in ["creatableClassIds","difficultyIndices"]:
		if not caps.has(key): continue
		if not caps[key] is Array: return false
		var seen:Dictionary={}
		for value in caps[key]:
			if key=="creatableClassIds":
				if not Catalog.Classes.valid(value): return false
			elif not value is int or value<0 or value>3: return false
			if seen.has(value): return false
			seen[value]=true
	var ids:Dictionary={}
	for row in model.characters:
		if not row is Dictionary: return false
		if not text_value(row.get("id"),128) or ids.has(row.id): return false
		if not text_value(row.get("name"),96) or not Catalog.Classes.valid(row.get("classId")): return false
		if not row.get("level") is int or row.level<0 or not row.get("paragon") is int or row.paragon<0: return false
		if not text_value(row.get("difficultyLabel"),80,true) or row.get("status") not in STATES or not Look.valid(row.classId,row.get("appearance")) or not row.get("worn",[]) is Array: return false
		if row.status=="saved" and row.level<1: return false
		ids[row.id]=true
	if not model.selectedId.is_empty() and not ids.has(model.selectedId): return false
	var class_ids:Dictionary={}
	for row in model.classes:
		if not row is Dictionary or not Catalog.Classes.valid(row.get("id")) or class_ids.has(row.id): return false
		var trusted:=Catalog.describe(row.id)
		for field in ["portraitPath","emblemPath","referenceModelPath"]:
			if row.get(field)!=trusted[field]: return false
		for field in ["name","roleLabel","description"]:
			if not text_value(row.get(field),160): return false
		class_ids[row.id]=true
	return true
