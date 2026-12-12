extends VBoxContainer
const Catalog=preload("res://scripts/activities/activity_catalog.gd")
const STATES={"offered":"Ofrecida","active":"En curso","won":"Completada","failed":"Finalizada","claimed":"Reclamada"}
var _rows:Array[Dictionary]=[]
var _type:=OptionButton.new()
var _act:=OptionButton.new()
var _list:=VBoxContainer.new()
static func project(model:Dictionary,confirmed_acts:Dictionary)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	if model.get("confirmed")!=true or not model.get("offers") is Array or model.offers.size()>128:return out
	var ids:Dictionary={}
	for o in model.offers:
		if not o is Dictionary or not o.get("context") is Dictionary or not STATES.has(o.get("status")) or not o.get("progress") is int or o.progress<0:return []
		var c:Dictionary=o.context
		var meta:=Catalog.get_type(str(c.get("activityType","")))
		if meta.is_empty() or not c.get("runId") is String or ids.has(c.runId):return []
		ids[c.runId]=true
		var act=confirmed_acts.get(c.runId)
		if act!=null and (not act is int or act<0 or act>4):return []
		var q:=Catalog.entry_quote(c)
		var objective:="Progreso y guardián"
		if c.activityType=="contract":
			var offer=o.get("offer")
			if not offer is Dictionary or not offer.get("target") is String or not offer.get("goal") is int or offer.goal<1 or o.progress>offer.goal:return []
			objective="%s × %d"%[offer.target,offer.goal]
		var reward=o.get("rewardText","")
		if not reward is String or reward.length()>256:return []
		var result=STATES[o.status]
		var availability=o.get("availability","pending")
		if availability not in ["available","blocked","pending"]:return []
		out.append({"id":c.runId,"type":meta.id,"name":meta.name,"act":act,"state":result,"availability":availability,"minimum":meta.minLevel,"objective":objective,"progress":o.progress,"cost":q.get("stoneCost"),"reward":reward if not reward.is_empty() else "Sin premio confirmado"})
	return out
static func filter(rows:Array[Dictionary],type:String,act:int)->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	for r in rows:
		if (type=="all" or r.type==type) and (act==-1 or r.act==act):out.append(r)
	return out
func _ready()->void:
	var header:=HBoxContainer.new();add_child(header)
	for s in ["Todas","Contratos","Fisuras","Extremas"]:_type.add_item(s)
	for s in ["Todos los actos","I","II","III","IV","V"]:_act.add_item(s)
	header.add_child(_type);header.add_child(_act)
	var scroll:=ScrollContainer.new();scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;add_child(scroll)
	scroll.add_child(_list)
	_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_type.item_selected.connect(func(_i):_draw())
	_act.item_selected.connect(func(_i):_draw())
	_draw()
func refresh(model:Dictionary,confirmed_acts:Dictionary)->void:
	_rows=project(model,confirmed_acts)
	if is_node_ready():_draw()
func _draw()->void:
	for n in _list.get_children():_list.remove_child(n);n.queue_free()
	var rows:=filter(_rows,["all","contract","rift","extreme_rift"][_type.selected],_act.selected-1)
	if rows.is_empty():
		var empty:=Label.new();empty.text="Sin ofertas confirmadas";_list.add_child(empty)
	for r in rows:
		var l:=Label.new()
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.text="%s · %s · %s\n%s · Progreso: %d · Nivel mínimo: %d\nPiedras: %s · %s"%[r.name,r.state,r.availability,r.objective,r.progress,r.minimum,"Sin cotización" if r.cost==null else str(r.cost),r.reward]
		_list.add_child(l)
