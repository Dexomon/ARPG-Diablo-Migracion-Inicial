extends PanelContainer
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const Icons=preload("res://scripts/presentation_v2/item_icon_readability/readable_icons.gd")
const Items=preload("res://scripts/items/catalog.gd")
const Filter=preload("res://scripts/stash_core/filter_rules.gd")
var _access:=Access.new()
var _icons:=Icons.new()
var _card:Dictionary={}
var _revision:=-1
var _profile:=""
var _heading:Label
var _art:TextureRect
var _body:VBoxContainer
var _footer:Label
var _scroll:ScrollContainer
static func _text(v:Variant,cap:int=240)->bool:
	return v is String and not v.strip_edges().is_empty() and v.length()<=cap and not v.contains("\n")
static func describe(d:Dictionary)->Dictionary:
	if d.get("confirmed")!=true or not _text(d.get("profileId"),128) or not d.get("revision") is int or d.revision<0 or not _text(d.get("id"),128) or not _text(d.get("name")) or not d.get("baseId") is String: return {}
	var base:=Items.base(d.baseId)
	if base.is_empty() or base.slot!=d.get("slot") or d.get("rarity") not in Filter.RARITIES or d.get("quality") not in Filter.QUALITIES: return {}
	for key in ["equipped","favorite","eligible","fixture"]:
		if not d.get(key) is bool: return {}
	for key in ["requiredLevel","ilvl"]:
		if not d.get(key) is int or d[key]<0: return {}
	if not d.get("identity") is Dictionary or not d.get("affixes") is Array or d.affixes.size()>64 or not d.get("sockets") is Array or not d.get("maxSockets") is int or d.maxSockets<d.sockets.size() or d.maxSockets>3: return {}
	var lines:PackedStringArray=[d.slot+" · "+d.rarity+" · "+d.quality,"Nv. requerido %d · iLvl %d"%[d.requiredLevel,d.ilvl],"EQUIPADO" if d.equipped else "MOCHILA","★ Favorito · protegido" if d.favorite else "Sin favorito","Requisitos cumplidos" if d.eligible else "Requisitos no cumplidos"]
	var price:Variant=d.get("price")
	if price!=null:
		if not price is Dictionary or not price.get("amount") is int or price.amount<0 or not _text(price.get("currency"),32): return {}
		lines.append("Precio confirmado: %d %s"%[price.amount,price.currency])
	else: lines.append("Precio no informado")
	lines.append("AFIJOS")
	for a in d.affixes:
		if not a is Dictionary or not _text(a.get("label"),100) or not _text(a.get("value"),100): return {}
		lines.append(a.label+": "+a.value)
	if d.affixes.is_empty(): lines.append("Sin afijos informados")
	lines.append("ENGARCES %d / %d"%[d.sockets.size(),d.maxSockets])
	for i in range(d.sockets.size()):
		var s:Variant=d.sockets[i]
		if s==null: lines.append("%d · Vacío"%(i+1))
		elif s is Dictionary and _text(s.get("name"),100) and s.get("rank") is int and s.rank>=0: lines.append("%d · %s · R%d"%[i+1,s.name,s.rank])
		else: return {}
	var comp:Dictionary={}
	if d.has("comparison"):
		if not d.comparison is Dictionary: return {}
		comp=UX.comparison(d.comparison)
		if comp.is_empty(): return {}
	if d.fixture: lines.append("DATOS ILUSTRATIVOS")
	return {"dto":d.duplicate(true),"lines":lines,"comparison":comp}
func _ready()->void:
	theme=_access.service_theme()
	var frame:=VBoxContainer.new()
	add_child(frame)
	var header:=HBoxContainer.new()
	frame.add_child(header)
	_art=TextureRect.new()
	_art.custom_minimum_size=Vector2(48,48)
	_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(_art)
	_heading=Label.new()
	_heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(_heading)
	_scroll=ScrollContainer.new()
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_scroll.follow_focus=true
	_scroll.focus_mode=Control.FOCUS_ALL
	frame.add_child(_scroll)
	_body=VBoxContainer.new()
	_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_scroll.add_child(_body)
	_footer=Label.new()
	_footer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(_footer)
	_paint()
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	if is_node_ready(): _paint()
	return true
func configure(dto:Dictionary)->bool:
	if not is_node_ready(): return false
	var parsed:=describe(dto)
	if parsed.is_empty() or (dto.profileId==_profile and dto.revision<_revision): return false
	_profile=dto.profileId
	_revision=dto.revision
	_card=parsed
	_paint()
	return true
func _line(t:String)->void:
	var l:=Label.new()
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.text=t
	_body.add_child(l)
func _paint()->void:
	for n in _body.get_children(): n.free()
	if _card.is_empty():
		_heading.text="Elegí una pieza"
		_art.texture=null
		_footer.text="Vista de sólo lectura"
		return
	var dto:Dictionary=_card.dto
	_heading.text=dto.name
	_art.texture=_icons.item_icon(dto,dto.identity,"contrast" if _access.settings().highContrast else "standard",48)
	for t in _card.lines: _line(t)
	_line("COMPARACIÓN CONFIRMADA")
	var c:Dictionary=_card.comparison
	if not c.get("available",false): _line(str(c.get("reason","No disponible")))
	else:
		_line("Referencia: "+str(c.current))
		for m in c.rows: _line("%s · %s → %s (%s)"%[m.name,m.oldText,m.newText,m.changeText])
	_footer.text="Sin operaciones · "+("Ejemplo" if dto.fixture else "Lectura confirmada")
func tooltip_text_for(dto:Dictionary)->String:
	var d:=describe(dto)
	if d.is_empty(): return ""
	var lines:=PackedStringArray([dto.name])
	lines.append_array(d.lines)
	var c:Dictionary=d.comparison
	if c.get("available",false):
		lines.append("Referencia: "+str(c.current))
		for m in c.rows: lines.append("%s · %s → %s (%s)"%[m.name,m.oldText,m.newText,m.changeText])
	else: lines.append(str(c.get("reason","Comparación no disponible")))
	return "\n".join(lines)
func inspection()->Dictionary:
	return {"profileId":_profile,"revision":_revision,"id":_card.get("dto",{}).get("id",""),"lineCount":_body.get_child_count() if is_instance_valid(_body) else 0,"scrollRect":_scroll.get_global_rect() if is_instance_valid(_scroll) else Rect2(),"footerRect":_footer.get_global_rect() if is_instance_valid(_footer) else Rect2(),"card":get_global_rect()}
func clear()->void:
	_card.clear()
	_profile=""
	_revision=-1
	_icons.clear()
	if is_node_ready(): _paint()
