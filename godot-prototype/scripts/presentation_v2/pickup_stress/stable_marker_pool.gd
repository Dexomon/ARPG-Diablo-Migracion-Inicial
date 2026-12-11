extends "res://scripts/presentation_v2/loot_services/ground_marker_pool.gd"
## Candidate replacement of 027D. Same snapshot authority, no pickup logic.
const RADII={"low":18.0,"standard":26.0,"high":38.0}
var _shared:Dictionary={}
var _fingerprints:Dictionary={}
var _writes:=0
var _unchanged:=0
func _ready()->void:
	super._ready()
	# Drop inherited per-slot material refs before any rendering; assign immutable shared styles.
	for slot in _pool:
		slot.ring.material_override=null
		slot.material=null
func _material(color:Color)->StandardMaterial3D:
	var key:=color.to_html()
	if not _shared.has(key):
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.albedo_color=color
		_shared[key]=mat
	return _shared[key]
func _render(_prior_plan:Dictionary={})->void:
	_report={}
	if _snapshot.is_empty():
		for slot in _pool: _hide(slot)
		_fingerprints.clear()
		return
	# 027D validated the complete snapshot before this visual-only radius filter.
	var nearby:Array=[]
	var culled:=0
	var collected:=0
	var radius:float=RADII[_settings.quality]
	for raw in _snapshot.entries:
		if raw.state=="collected":
			collected+=1
			continue
		if raw.state!="focused" and raw.position.distance_squared_to(_snapshot.viewOrigin)>radius*radius:
			culled+=1
			continue
		nearby.append(raw)
	var plan:=_catalog.plan(nearby,_snapshot.viewOrigin,_settings.quality)
	if plan.is_empty(): return
	var wanted:Dictionary={}
	for row in plan.rows: wanted[row.id]=row
	var existing:Dictionary={}
	var free:Array[int]=[]
	for i in range(_pool.size()):
		var slot:Dictionary=_pool[i]
		if slot.id!="" and not wanted.has(slot.id):
			_fingerprints.erase(slot.id)
			_hide(slot)
		if slot.id=="": free.append(i)
		else: existing[slot.id]=i
	var active:Array[String]=[]
	for row in plan.rows:
		var i:int=existing.get(row.id,-1)
		if i<0:
			if free.is_empty(): break
			i=free.pop_back()
		var slot:Dictionary=_pool[i]
		var fingerprint:Dictionary={"row":row.duplicate(true),"settings":_settings.duplicate()}
		# Camera-relative distance affects ranking, not the retained marker appearance.
		fingerprint.row.erase("distanceSq")
		if _fingerprints.get(row.id)==fingerprint:
			_unchanged+=1
			active.append(row.id)
			continue
		slot.id=row.id
		slot.node.global_position=row.position+Vector3.UP*.06
		slot.ring.mesh=_meshes[row.sides]
		slot.ring.scale=Vector3.ONE*(1.14 if row.state=="focused" else 1.0)
		var color:=Color.WHITE if _settings.highContrast else Color(row.color)
		slot.ring.material_override=_material(color)
		slot.item.texture=_symbols.icon(row.slot,row.baseId)
		slot.item.visible=slot.item.texture!=null
		if not _icons.has(row.styleKey):
			_icons[row.styleKey]=load(row.rarityIconPath) as Texture2D if ResourceLoader.exists(row.rarityIconPath,"Texture2D") else null
		slot.rarity.texture=_icons[row.styleKey]
		slot.rarity.visible=slot.rarity.texture!=null
		var status:=_catalog.state(row.state)
		var caption:=String(row.rarity)+" · "+String(row.quality)
		if _settings.showNames: caption=row.displayName+"\n"+caption
		if row.state!="available": caption+="\n"+String(status.symbol)+" "+String(status.label)
		slot.label.text=caption
		slot.label.modulate=color
		slot.node.show()
		_fingerprints[row.id]=fingerprint
		_writes+=1
		active.append(row.id)
	_report={"active":active.size(),"ids":active,"omitted":plan.omitted+culled,"radiusCulled":culled,"budgetOmitted":plan.omitted,"collected":collected,"cap":plan.cap,"radius":radius}
func inspection()->Dictionary:
	return super.inspection().merged({"sharedMaterials":_shared.size(),"materialCap":7,"markerWrites":_writes,"retainedUnchanged":_unchanged,"fingerprints":_fingerprints.size()},true)
func clear()->void:
	super.clear()
	_fingerprints.clear()
	# Keep finite style materials across visits; never alter shared material after creation.
