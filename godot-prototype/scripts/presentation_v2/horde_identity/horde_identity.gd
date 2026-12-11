extends RefCounted
## Cosmetic plan for confirmed members only; no species or role selection.
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Motion=preload("res://scripts/presentation_v2/creature_motion/motion_preview.gd")
const Catalog=preload("res://scripts/encounter_core/creature_catalog.gd")
const ROOT="res://assets/edran_horde_identity_v2/"
var _registry:=Registry.new()
var _data:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-horde-identity-1": _data=raw
func groups()->Array:
	return _data.get("groups",[]).duplicate(true)
func _group(family:String)->Dictionary:
	for g in _data.get("groups",[]):
		if family in g.families: return g
	return {}
static func _variant(id:String)->int:
	var h:=2166136261
	for b in id.to_utf8_buffer(): h=((h^b)*16777619)&4294967295
	return h%3
func plan(snapshot:Dictionary)->Dictionary:
	var faction:Variant=snapshot.get("faction")
	var id:Variant=snapshot.get("groupId")
	var members:Variant=snapshot.get("members")
	if snapshot.get("confirmed")!=true or not id is String or id.is_empty() or id.length()>128 or not faction is int or faction<0 or faction>=8 or not members is Array or members.is_empty() or members.size()>16: return {}
	var out:Array[Dictionary]=[]
	var seen:Dictionary={}
	for m in members:
		if not m is Dictionary or not m.get("id") is String or m.id.is_empty() or m.id.length()>128 or seen.has(m.id) or not m.get("creatureId") is String or not m.get("position") is Vector3 or not m.position.is_finite(): return {}
		var record:=_registry.lookup(m.creatureId,0)
		var creature:=Catalog.get_creature(m.creatureId)
		if record.is_empty() or creature.is_empty() or record.boss or m.get("role")!=creature.role: return {}
		var group:=_group(record.family)
		if group.is_empty() or group.index!=faction: return {}
		seen[m.id]=true
		var index:=_variant(m.id)
		var variant:Dictionary=group.variants[index]
		out.append({"id":m.id,"creatureId":m.creatureId,"role":m.role,"position":m.position,"variantId":variant.id,
			"scale":Vector3(variant.scale[0],variant.scale[1],variant.scale[2]),"accent":variant.color,"faction":faction})
	return {"groupId":id,"faction":faction,"members":out}
func mount_preview(parent:Node3D,snapshot:Dictionary,lod:int=1,reduced_motion:bool=false,labels:bool=false)->Node3D:
	if parent==null or not parent.is_inside_tree() or lod not in [0,1]: return null
	var p:=plan(snapshot)
	if p.is_empty(): return null
	var stage:=Node3D.new()
	parent.add_child(stage)
	var fallback:=0
	for m in p.members:
		var v:=Motion.new()
		stage.add_child(v)
		if not v.configure(m.creatureId,lod,reduced_motion):
			stage.free()
			return null
		v.position=m.position
		# Scale only this owned art copy, not colliders, motion or live actors.
		v.scale=m.scale
		if v.inspection().mode=="placeholder": fallback+=1
		if labels:
			var label:=Label3D.new()
			v.add_child(label)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.position=Vector3(0,2.6,0)
			label.modulate=Color(m.accent).lightened(.28)
			label.text={"melee":"CERCANO","ranged":"RANGO","support":"APOYO"}.get(m.role,m.role)+" / "+m.variantId.get_file()
	stage.set_meta("report",{"plan":p,"fallbacks":fallback,"count":p.members.size(),"lod":lod})
	return stage
