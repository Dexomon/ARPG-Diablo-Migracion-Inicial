extends RefCounted
const MANIFEST:="res://assets/edran_v2_world_atlas_view/catalog.json"
static func project(discovered:Array,allowed:Array,confirmed_edges:Array,route:Array)->Dictionary:
	var catalog=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not catalog is Dictionary:return {}
	var by_id:Dictionary={}
	var slots:Dictionary={}
	var visible:Array[Dictionary]=[]
	for row in catalog.nodes:
		var id:String=row.id
		var act:=int(row.act)
		var index:int=slots.get(act,0)
		slots[act]=index+1
		var seen:bool=id in discovered
		var item:Dictionary={"key":id,"act":act,"slot":index,"kind":row.kind,"title":str(row.name) if seen else "No descubierto","known":seen,"allowed":seen and id in allowed}
		by_id[id]=item
		visible.append(item)
	var allowed_edges:Dictionary={}
	for pair in catalog.edges:
		allowed_edges[_key(str(pair[0]),str(pair[1]))]=true
	var connections:Array[Dictionary]=[]
	var confirmed:Dictionary={}
	for pair in confirmed_edges:
		if not pair is Array or pair.size()!=2:continue
		var a=str(pair[0]);var b=str(pair[1]);var k:=_key(a,b)
		if not allowed_edges.has(k) or confirmed.has(k) or not by_id.has(a) or not by_id.has(b):continue
		if not by_id[a].known or not by_id[b].known:continue
		confirmed[k]=true
		connections.append({"from":a,"to":b})
	var route_valid:=not route.is_empty()
	for i in range(route.size()):
		var id=str(route[i])
		if not by_id.has(id) or not by_id[id].known or not by_id[id].allowed:route_valid=false;break
		if i>0 and not confirmed.has(_key(str(route[i-1]),id)):route_valid=false;break
	return {"nodes":visible,"edges":connections,"route":route.duplicate() if route_valid else [],"route_confirmed":route_valid,"travel_enabled":false}
static func _key(a:String,b:String)->String:
	return a+"|"+b if a<b else b+"|"+a
