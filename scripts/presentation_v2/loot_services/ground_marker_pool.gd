extends Node3D
## Fixed pool of ground item presentation markers. A owns pickups and inventory.
const Catalog=preload("res://scripts/presentation_v2/loot_services/presentation_catalog.gd")
const Symbols=preload("res://scripts/ui/item_symbols.gd")
const CAP:=64
var _catalog:=Catalog.new()
var _symbols:=Symbols.new()
var _pool:Array[Dictionary]=[]
var _meshes:Dictionary={}
var _icons:Dictionary={}
var _settings:={"quality":"standard","showNames":true,"highContrast":false,"reducedMotion":false}
var _snapshot:Dictionary={}
var _report:Dictionary={}
func _ready()->void:
	for sides in [3,4,5,6,8,10]: _meshes[sides]=_ring(sides)
	for i in range(CAP):
		var node:=Node3D.new()
		var ring:=MeshInstance3D.new()
		ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material:=StandardMaterial3D.new()
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		ring.material_override=material
		node.add_child(ring)
		var item:=Sprite3D.new()
		item.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		item.pixel_size=0.009
		item.position=Vector3(0,0.52,0)
		node.add_child(item)
		var rarity:=Sprite3D.new()
		rarity.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		rarity.pixel_size=0.0045
		rarity.position=Vector3(0,0.98,0)
		node.add_child(rarity)
		var label:=Label3D.new()
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=34
		label.pixel_size=0.005
		label.outline_size=9
		label.position=Vector3(0,1.29,0)
		node.add_child(label)
		add_child(node)
		node.hide()
		_pool.append({"node":node,"ring":ring,"material":material,"item":item,"rarity":rarity,"label":label,"id":""})
func _ring(sides:int)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(sides):
		var a:=TAU*float(i)/float(sides)
		var b:=TAU*float(i+1)/float(sides)
		var p:=Vector3(sin(a),0,cos(a))
		var q:=Vector3(sin(b),0,cos(b))
		for v in [p*0.36,q*0.36,q*0.47,p*0.36,q*0.47,p*0.47]: st.add_vertex(v)
	st.generate_normals()
	return st.commit()
func configure(patch:Dictionary)->bool:
	if not is_node_ready(): return false
	var next:=_settings.duplicate()
	for key in patch:
		if not next.has(key): return false
		if key=="quality":
			if patch[key] not in Catalog.LIMITS: return false
		elif not patch[key] is bool: return false
		next[key]=patch[key]
	_settings=next
	_render()
	return true
func set_snapshot(raw:Dictionary)->bool:
	if not is_node_ready() or not Catalog.valid_id(raw.get("visitId")) or not raw.get("revision") is int or raw.revision<0 or not raw.get("entries") is Array or not raw.get("viewOrigin") is Vector3: return false
	var plan:=_catalog.plan(raw.entries,raw.viewOrigin,_settings.quality)
	if plan.is_empty(): return false
	var next:={"visitId":raw.visitId,"revision":raw.revision,"entries":raw.entries.duplicate(true),"viewOrigin":raw.viewOrigin}
	if next.visitId==_snapshot.get("visitId"):
		if next.revision<int(_snapshot.revision): return false
		if next.revision==_snapshot.revision: return next==_snapshot
	_snapshot=next
	_render(plan)
	return true
func _hide(slot:Dictionary)->void:
	slot.node.hide()
	slot.item.texture=null
	slot.rarity.texture=null
	slot.label.text=""
	slot.id=""
func _render(plan:Dictionary={})->void:
	if plan.is_empty() and not _snapshot.is_empty(): plan=_catalog.plan(_snapshot.entries,_snapshot.viewOrigin,_settings.quality)
	for slot in _pool: _hide(slot)
	_report={}
	if plan.is_empty(): return
	var active:Array[String]=[]
	for i in range(plan.rows.size()):
		var row:Dictionary=plan.rows[i]
		var slot:Dictionary=_pool[i]
		slot.id=row.id
		slot.node.global_position=row.position+Vector3.UP*0.06
		slot.ring.mesh=_meshes[row.sides]
		slot.ring.scale=Vector3.ONE*(1.14 if row.state=="focused" else 1.0)
		slot.material.albedo_color=Color.WHITE if _settings.highContrast else Color(row.color)
		slot.item.texture=_symbols.icon(row.slot,row.baseId)
		slot.item.visible=slot.item.texture!=null
		if not _icons.has(row.styleKey):
			_icons[row.styleKey]=load(row.rarityIconPath) as Texture2D if ResourceLoader.exists(row.rarityIconPath,"Texture2D") else null
		slot.rarity.texture=_icons[row.styleKey]
		slot.rarity.visible=slot.rarity.texture!=null
		var status:=_catalog.state(row.state)
		var caption:String=String(row.rarity)+" · "+String(row.quality)
		if _settings.showNames: caption=row.displayName+"\n"+caption
		if row.state!="available": caption+="\n"+String(status.symbol)+" "+String(status.label)
		slot.label.text=caption
		slot.label.modulate=Color.WHITE if _settings.highContrast else Color(row.color)
		slot.node.show()
		active.append(row.id)
	_report={"active":active.size(),"ids":active,"omitted":plan.omitted,"collected":plan.collected,"cap":plan.cap}
func inspection()->Dictionary:
	return {"pool":_pool.size(),"render":_report.duplicate(true),"settings":_settings.duplicate(),"meshes":_meshes.size(),"rarityIcons":_icons.size(),"particles":0,"lights":0,"audio":0}
func clear()->void:
	for slot in _pool: _hide(slot)
	_snapshot.clear()
	_report.clear()
	_icons.clear()
	_symbols=Symbols.new()
