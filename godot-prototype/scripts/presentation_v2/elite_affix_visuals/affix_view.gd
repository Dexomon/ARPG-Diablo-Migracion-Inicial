extends Node3D
## Read-only, bounded affix presentation. Never schedules affix effects.
const Catalog=preload("res://scripts/boss_core/affix_catalog.gd")
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const ROOT="res://assets/edran_elite_affix_visuals_v2/"
const CAP=8
const STATES=["passive","warning","active","ended"]
var _rows:Dictionary={}
var _cache:Dictionary={}
var _nodes:Dictionary={}
var _access:=Access.new()
var _visit:=""
var _revision:=-1
var _ring:Mesh
var _warn:StandardMaterial3D
var _active:StandardMaterial3D
func _init()->void:
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if data is Dictionary and data.get("schema")=="edran-affix-art-1":
		for r in data.rows: _rows[r.id]=r
func catalog()->Array:
	return _rows.values().duplicate(true)
func icon(id:String)->Texture2D:
	if not _rows.has(id): return null
	if not _cache.has(id):
		var path:String=ROOT+_rows[id].icon
		_cache[id]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _cache[id]
func preset(id:String)->bool:
	return _access.preset(id)
static func _text(v:Variant)->bool:
	return v is String and not v.is_empty() and v.length()<=128
static func _num(v:Variant)->bool:
	return (v is int or v is float) and is_finite(float(v))
func describe(row:Dictionary)->Dictionary:
	if row.get("confirmed")!=true or not _text(row.get("id")) or not _text(row.get("affixId")) or not _rows.has(row.affixId) or row.get("state") not in STATES or not row.get("position") is Vector3 or not row.position.is_finite(): return {}
	var meta:=Catalog.get_affix(row.affixId)
	if meta.is_empty() or meta.shape!=_rows[row.affixId].shape: return {}
	var out:Dictionary=_rows[row.affixId].duplicate(true)
	out.merge({"eventId":row.id,"state":row.state,"position":row.position,"durationKnown":false,"remainingMs":0,"radiusKnown":false},true)
	if row.has("remainingMs"):
		if not row.remainingMs is int or row.remainingMs<0 or row.remainingMs>600000: return {}
		out.durationKnown=true
		out.remainingMs=row.remainingMs
	if row.has("radius"):
		# Never translate legacy units or draw geometry for unspecified shape.
		if meta.shape!="circle" or not _num(row.radius) or row.radius<.05 or row.radius>64 or row.state not in ["warning","active"]: return {}
		out.radiusKnown=true
		out["radius"]=float(row.radius)
	return out
func _mat(color:Color)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=color
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m
func _ensure()->void:
	if _ring==null:
		var mesh:=TorusMesh.new()
		mesh.inner_radius=.94
		mesh.outer_radius=1.0
		mesh.rings=32
		mesh.ring_segments=6
		_ring=mesh
		_warn=_mat(Color("#ffce84"))
		_active=_mat(Color("#ffe9bf"))
func consume(snapshot:Dictionary)->bool:
	var visit:Variant=snapshot.get("visitId")
	var rev:Variant=snapshot.get("revision")
	var entries:Variant=snapshot.get("entries")
	if not _text(visit) or not rev is int or rev<0 or not entries is Array or entries.size()>CAP or snapshot.get("confirmed")!=true: return false
	if visit==_visit and rev<=_revision: return false
	var planned:Dictionary={}
	for row in entries:
		if not row is Dictionary: return false
		var d:=describe(row)
		if d.is_empty() or planned.has(d.eventId): return false
		planned[d.eventId]=d
	if visit!=_visit: clear()
	_visit=visit
	_revision=rev
	_ensure()
	for key in _nodes.keys():
		if not planned.has(key) or planned[key].state=="ended":
			_nodes[key].free()
			_nodes.erase(key)
	for key in planned:
		var d:Dictionary=planned[key]
		if d.state=="ended": continue
		if not _nodes.has(key):
			var root:=Node3D.new()
			add_child(root)
			var ring:=MeshInstance3D.new()
			ring.name="Ring"
			ring.mesh=_ring
			ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(ring)
			var label:=Label3D.new()
			label.name="Status"
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.position=Vector3(0,1.8,0)
			label.font_size=36
			label.outline_size=8
			root.add_child(label)
			_nodes[key]=root
		var root:Node3D=_nodes[key]
		root.position=d.position
		var ring:MeshInstance3D=root.get_node("Ring")
		ring.visible=d.radiusKnown
		if d.radiusKnown: ring.scale=Vector3(d.radius,.15,d.radius)
		ring.material_override=_warn if d.state=="warning" else _active
		var label:Label3D=root.get_node("Status")
		var state:String={"passive":"PASIVO","warning":"AVISO","active":"ACTIVO"}.get(d.state,"")
		label.text=d.symbol+" "+d.label+" · "+state+(" · %.1f s"%(float(d.remainingMs)/1000.0) if d.durationKnown else "")
		label.modulate=Color.WHITE if _access.settings().highContrast else Color("#f4e2bf")
		label.font_size=roundi(36*float(_access.settings().textScale))
	return true
func inspection()->Dictionary:
	return {"visitId":_visit,"revision":_revision,"active":_nodes.size(),"cap":CAP,"icons":_cache.size()}
func clear()->void:
	for root in _nodes.values(): root.free()
	_nodes.clear()
	_visit=""
	_revision=-1
func release()->void:
	clear()
	_cache.clear()
	_ring=null
	_warn=null
	_active=null
