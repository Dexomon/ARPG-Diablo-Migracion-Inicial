extends RefCounted
## A separate per-character ledger. Never write to the immutable item payload.
const LIMIT := 100
const COST := 10
const FORMAT := "edran-repair-1"
const MAX_BYTES := 4194304
var _values := {}
var _path := ""
var _owner := ""
var blocked := false

func configure(directory: String, owner: String) -> void:
	_values.clear()
	_owner = owner
	_path = ""
	blocked = false
	if directory.is_empty():
		return
	if not directory.begins_with("user://") or owner.is_empty():
		blocked = true
		return
	_path = directory.path_join("item_condition.json")
	if FileAccess.file_exists(_path):
		var saved := _read(_path)
		blocked = saved.is_empty()
		if not blocked:
			_values = saved.valuesById

func detach_for_test() -> void:
	_path = ""

func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path,FileAccess.READ)
	if file==null or file.get_length()>MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text())!=OK or typeof(parser.data)!=TYPE_DICTIONARY:
		return {}
	var data: Dictionary = parser.data
	if data.get("format")!=FORMAT or data.get("owner")!=_owner or typeof(data.get("valuesById"))!=TYPE_DICTIONARY:
		return {}
	for id in data.valuesById:
		var n: Variant = data.valuesById[id]
		if typeof(id)!=TYPE_STRING or id.is_empty() or not (n is int or n is float):
			return {}
		if not is_finite(n) or n!=floor(n) or n<0 or n>=LIMIT or int(n)%COST!=0:
			return {}
		data.valuesById[id] = int(n)
	return data

func _commit(next: Dictionary) -> bool:
	if blocked:
		return false
	if not _path.is_empty():
		var folder := ProjectSettings.globalize_path(_path.get_base_dir())
		if DirAccess.make_dir_recursive_absolute(folder)!=OK:
			return false
		var temp := _path+".new"
		var file := FileAccess.open(temp,FileAccess.WRITE)
		if file==null:
			return false
		file.store_string(JSON.stringify({"format":FORMAT,"owner":_owner,"valuesById":next}))
		file.flush()
		file.close()
		var saved := _read(temp)
		if saved.is_empty() or saved.valuesById!=next:
			return false
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(_path))!=OK:
			return false
	_values = next
	return true

func condition(id: String) -> int:
	return int(_values.get(id,LIMIT))

func describe(item: Dictionary) -> String:
	if blocked:
		return "Durabilidad no disponible"
	return "Durabilidad %d/%d · Reparación gratuita en la herrería"%[condition(item.id),LIMIT]

func quote(equipment: Dictionary) -> Dictionary:
	if blocked:
		return {"reason":"No se pudo leer la durabilidad. El registro se conservó."}
	if equipment.is_empty():
		return {"reason":"Necesitás equipar al menos una pieza para volver aquí."}
	var minimum := LIMIT
	var after := {}
	for slot in equipment:
		var item: Variant = equipment[slot]
		if not item is Dictionary or typeof(item.get("id"))!=TYPE_STRING or item.id.is_empty() or after.has(item.id):
			return {"reason":"No se pudo verificar el equipo."}
		var current := condition(item.id)
		if current<COST:
			return {"reason":"Equipo agotado. Volvé al Refugio y hablá con el herrero."}
		minimum = mini(minimum,current)
		after[item.id] = current-COST
	return {"after":after,"minimum":minimum,"count":after.size(),"cost":COST}

func pay(equipment: Dictionary, offer: Dictionary) -> bool:
	var verified := quote(equipment)
	if not verified.has("after") or verified!=offer:
		return false
	return _commit(_values.merged(verified.after,true))

func worn(inventory) -> bool:
	if _values.is_empty():
		return false
	# Sold items can be bought back, but should not trigger a repair prompt.
	for item in inventory.equipment().values()+inventory.bag()+inventory.stash():
		if _values.has(item.id):
			return true
	return false

func repair(inventory) -> bool:
	if blocked:
		return false
	var next := _values.duplicate()
	for item in inventory.equipment().values()+inventory.bag()+inventory.stash():
		next.erase(item.id)
	return next==_values or _commit(next)
