extends RefCounted
const Mapper = preload("res://scripts/combat_feedback_view/skill_visual_map.gd")
const TABLE := "res://assets/edran_skill_fx_v2/table.json"
const ROOT := "res://assets/edran_skill_fx_v2/"
const CLASSES := ["guerrero","cazador","arcanista","paladin","asesino","nigromante","monje"]
var _data: Dictionary = {}
func _init() -> void:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if raw is Dictionary and raw.get("schema")=="edran-skill-presentation-2": _data=raw
func lookup(skill_id: String, rune_index: int=-1) -> Dictionary:
	if rune_index < -1 or rune_index > 4: return {}
	var row: Dictionary=_data.get("entries",{}).get(skill_id+"|"+str(rune_index),{})
	if row.is_empty(): return {}
	var real:=Mapper.describe(skill_id,rune_index)
	if real.is_empty() or real.operations.size()!=row.operations.size(): return {}
	for i in range(real.operations.size()):
		var op:Dictionary=real.operations[i]
		for key in ["kind","family","trigger"]:
			if op[key]!=row.operations[i][key]: return {}
	var element:String=real.element if not real.element.is_empty() else "physical"
	if element!=row.element: return {}
	var result:=row.duplicate(true)
	result["status"]=real.status
	result["sigilPath"]=ROOT+String(row.classId)+".svg" if row.classId in CLASSES else ""
	return result
func stats() -> Dictionary:
	return _data.get("stats",{}).duplicate(true)
