extends Control
## Receives only provider-confirmed map disclosure. Never reads layout/site catalogs.
const ROOT="res://assets/edran_map_presentation_v2/"
const KINDS=["gate","waypoint","event","poi","player","region"]
const ZOOMS=[1.0,1.5,2.0,3.0]
var _model:Dictionary={}
var _cache:Dictionary={}
var _zoom:=1.0
var _contrast:=false
var _center:=Vector2(.5,.5)
static func _valid_id(v:Variant)->bool:
	return v is String and not v.is_empty() and v.length()<=128
static func _point(v:Variant)->bool:
	return v is Vector2 and v.is_finite() and v.x>=0 and v.y>=0 and v.x<=1 and v.y<=1
static func project(s:Dictionary)->Dictionary:
	if s.get("confirmed")!=true or not _valid_id(s.get("visitId")) or not s.get("revision") is int or s.revision<0 or s.get("mode") not in ["minimap","world"] or not s.get("markers") is Array or s.markers.size()>512 or not s.get("routes") is Array or s.routes.size()>1024: return {}
	var shown:Dictionary={}
	var all:Dictionary={}
	for r in s.markers:
		if not r is Dictionary or not _valid_id(r.get("id")) or all.has(r.id) or not r.get("discovered") is bool or not r.get("secret",false) is bool: return {}
		all[r.id]=true
		# Unconfirmed discoveries never enter output, even as placeholders.
		if not r.discovered or r.get("secret",false): continue
		if r.get("kind") not in KINDS or not _point(r.get("position")) or not r.get("label") is String or r.label.is_empty() or r.label.length()>180: return {}
		shown[r.id]={"id":r.id,"kind":r.kind,"position":r.position,"label":r.label}
	var routes:Array=[]
	for r in s.routes:
		if not r is Dictionary or not r.get("discovered") is bool or not _valid_id(r.get("from")) or not _valid_id(r.get("to")) or not all.has(r.from) or not all.has(r.to): return {}
		if not r.discovered or not shown.has(r.from) or not shown.has(r.to): continue
		if not r.get("points") is Array or r.points.size()<2 or r.points.size()>128: return {}
		for p in r.points:
			if not _point(p): return {}
		if r.points[0]!=shown[r.from].position or r.points[-1]!=shown[r.to].position: return {}
		routes.append({"from":r.from,"to":r.to,"points":r.points.duplicate()})
	return {"visitId":s.visitId,"revision":s.revision,"mode":s.mode,"markers":shown.values(),"routes":routes}
func configure(s:Dictionary)->bool:
	var p:=project(s)
	if p.is_empty() or (p.visitId==_model.get("visitId") and p.revision<=_model.get("revision",-1)): return false
	_model=p
	queue_redraw()
	return true
func set_view(zoom:float,center:Vector2,contrast:bool=false)->bool:
	if zoom not in ZOOMS or not _point(center): return false
	_zoom=zoom
	_center=center
	_contrast=contrast
	queue_redraw()
	return true
func _pos(p:Vector2)->Vector2:
	return (p-_center)*minf(size.x,size.y-36)*_zoom+Vector2(size.x*.5,(size.y-36)*.5)
func _icon(kind:String)->Texture2D:
	if not _cache.has(kind):
		var path:=ROOT+kind+".svg"
		_cache[kind]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _cache[kind]
func _ready()->void:
	clip_contents=true
	custom_minimum_size=Vector2(240,180)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw()->void:
	var fg:=Color.WHITE if _contrast else Color("#d7c4a0")
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101010") if _contrast else Color("#182126"))
	for r in _model.get("routes",[]):
		var points:=PackedVector2Array()
		for p in r.points: points.append(_pos(p))
		draw_polyline(points,fg,2.0,true)
	for r in _model.get("markers",[]):
		var p:=_pos(r.position)
		if not Rect2(Vector2(12,12),size-Vector2(24,60)).has_point(p): continue
		var tex:=_icon(r.kind)
		if tex!=null: draw_texture_rect(tex,Rect2(p-Vector2(12,12),Vector2(24,24)),false)
		else: draw_circle(p,7,fg)
		if _model.mode=="world": draw_string(ThemeDB.fallback_font,p+Vector2(-45,26),r.label,HORIZONTAL_ALIGNMENT_CENTER,90,12,fg)
	draw_rect(Rect2(0,size.y-36,size.x,36),Color("#101010"))
	draw_string(ThemeDB.fallback_font,Vector2(8,size.y-20),"Puerta · Paso · Evento · Lugar · Jugador · Región",HORIZONTAL_ALIGNMENT_LEFT,-1,12,fg)
func inspection()->Dictionary:
	return {"model":_model.duplicate(true),"zoom":_zoom,"contrast":_contrast,"cache":_cache.size()}
func clear()->void:
	_model.clear()
	_cache.clear()
	queue_redraw()
