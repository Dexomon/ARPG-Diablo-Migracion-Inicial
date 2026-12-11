extends RefCounted
## Five proposed visual styles for existing service mounts, NOT five new travel hubs.
const Interior=preload("res://scripts/presentation_v2/interiors/interior_kit.gd")
const Services=preload("res://scripts/interior_core/service_catalog.gd")
const Portraits=preload("res://scripts/presentation_v2/npc_portraits/portrait_catalog.gd")
const ROOT="res://assets/edran_hub_identity_v2/"
const PROFILES=["standard","low","contrast"]
var _kit:=Interior.new()
var _portraits:=Portraits.new()
var _rows:Dictionary={}
var _textures:Dictionary={}
func _init()->void:
	var m:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if m is Dictionary and m.get("schema")=="edran-hub-art-1":
		for r in m.rows: _rows[r.id]=r
func catalog(act:int)->Array:
	var out:Array=[]
	for r in _rows.values():
		if int(r.act)==act: out.append(r.duplicate(true))
	return out
func describe(act:int,service_id:String,confirmed:bool)->Dictionary:
	if not confirmed or Services.get_service(service_id).is_empty(): return {}
	var id:="hub-art/%d/%s"%[act,service_id]
	if not _rows.has(id): return {}
	return _rows[id].duplicate(true)
func plan(snapshot:Dictionary)->Dictionary:
	if snapshot.get("confirmed")!=true or not snapshot.get("act") is int or snapshot.act<0 or snapshot.act>4 or not snapshot.get("serviceId") is String or not snapshot.get("room") is Rect2 or not snapshot.get("entrances") is Array or not snapshot.get("reserved") is Array or snapshot.get("profile") not in PROFILES or not snapshot.get("signPosition") is Vector3 or not snapshot.signPosition.is_finite(): return {}
	var spec:=describe(snapshot.act,snapshot.serviceId,true)
	if spec.is_empty(): return {}
	var anchor:Vector3=snapshot.signPosition
	# Sign is a nonphysical marker over caller-approved wall anchor, within room.
	if not snapshot.room.has_point(Vector2(anchor.x,anchor.z)) or anchor.y<1.8 or anchor.y>4.0: return {}
	var p:=_kit.plan(spec.biome,spec.theme,snapshot.room,snapshot.entrances,snapshot.reserved,snapshot.profile)
	if p.is_empty(): return {}
	return {"spec":spec,"decor":p,"signPosition":anchor,"profile":snapshot.profile}
func _texture(spec:Dictionary)->Texture2D:
	var key:String=spec.id
	if not _textures.has(key):
		var path:String=ROOT+spec.sign
		_textures[key]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _textures[key]
func build(snapshot:Dictionary)->Node3D:
	var p:=plan(snapshot)
	if p.is_empty(): return null
	var spec:Dictionary=p.spec
	var stage:=_kit.build(spec.biome,spec.theme,snapshot.room,snapshot.entrances,snapshot.reserved,p.profile,false)
	if stage==null: return null
	var sign:=Sprite3D.new()
	sign.texture=_texture(spec)
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.pixel_size=.009
	sign.position=p.signPosition
	stage.add_child(sign)
	var label:=Label3D.new()
	label.text=spec.label
	label.position=p.signPosition+Vector3.UP*.45
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=42 if p.profile=="contrast" else 32
	label.outline_size=8
	label.modulate=Color.WHITE
	stage.add_child(label)
	# Portrait and 044D motion mapping are descriptors only; no duplicate NPC instance.
	var npc:String=Services.get_service(spec.serviceId).npcId
	var portrait:=_portraits.describe(npc,true,"contrast" if p.profile=="contrast" else "standard",128)
	stage.set_meta("hubArt",{"id":spec.id,"serviceId":spec.serviceId,"signAvailable":sign.texture!=null,"portrait":portrait,"motionServiceId":spec.serviceId,"lightAccent":spec.light,"activeLights":0})
	return stage
func clear()->void:
	_kit.clear()
	_portraits.clear()
	_textures.clear()
