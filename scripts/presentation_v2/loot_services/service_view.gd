extends Node3D
## Read-only contact state from A. Never registers interactables.
const Catalog=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
const Decor=preload("res://scripts/presentation_v2/loot_services/service_decor.gd")
var _catalog:=Catalog.new()
var _decor:=Decor.new()
var _geometry:Node3D
var _marker:Sprite3D
var _label:Label3D
var _snapshot:Dictionary={}
func _ready()->void:
	_marker=Sprite3D.new()
	_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_marker.pixel_size=0.012
	_marker.position=Vector3(0,3.48,0)
	add_child(_marker)
	_label=Label3D.new()
	_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size=40
	_label.pixel_size=0.006
	_label.outline_size=10
	_label.position=Vector3(0,3.0,0)
	add_child(_label)
	hide()
func configure(raw:Dictionary)->bool:
	if not is_node_ready() or not Catalog.valid_id(raw.get("targetId")) or not raw.get("revision") is int or raw.revision<0: return false
	if not raw.get("visualKey") is String or not raw.get("biome") is String or not raw.get("state") is String: return false
	if not raw.get("reducedMotion",false) is bool or not raw.get("highContrast",false) is bool: return false
	var descriptor:=_catalog.service(raw.visualKey,raw.biome)
	var state:=_catalog.state(raw.state)
	if descriptor.is_empty() or state.is_empty(): return false
	var next:={"targetId":raw.targetId,"revision":raw.revision,"visualKey":raw.visualKey,"biome":raw.biome,"state":raw.state,"reducedMotion":raw.get("reducedMotion",false),"highContrast":raw.get("highContrast",false)}
	if next.targetId==_snapshot.get("targetId"):
		if next.revision<int(_snapshot.revision): return false
		if next.revision==_snapshot.revision: return next==_snapshot
	var rebuild: bool = not is_instance_valid(_geometry) or next.visualKey!=_snapshot.get("visualKey") or next.biome!=_snapshot.get("biome") or next.reducedMotion!=_snapshot.get("reducedMotion")
	if rebuild:
		var node:=_decor.build(next.visualKey,next.biome,next.reducedMotion)
		if node==null: return false
		if is_instance_valid(_geometry): _geometry.free()
		_geometry=node
		add_child(_geometry)
	_snapshot=next
	_marker.texture=load(state.iconPath) as Texture2D if ResourceLoader.exists(state.iconPath,"Texture2D") else null
	_marker.visible=_marker.texture!=null
	_label.text=state.symbol+" "+state.label
	_label.modulate=Color.WHITE if next.highContrast else Color("#ece2c6")
	show()
	return true
func inspection()->Dictionary:
	return {"snapshot":_snapshot.duplicate(true),"geometry":is_instance_valid(_geometry),"iconAvailable":is_instance_valid(_marker) and _marker.texture!=null,
		"children":get_child_count(),"decorativeOnly":true,"visible":visible}
func clear()->void:
	if is_instance_valid(_geometry): _geometry.free()
	_geometry=null
	_snapshot.clear()
	if is_instance_valid(_marker): _marker.texture=null
	if is_instance_valid(_label): _label.text=""
	_decor.clear()
	hide()
