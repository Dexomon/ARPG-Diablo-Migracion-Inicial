extends RefCounted
## Fog ownership remains A: only supplied explored cells are projected.
static func project(projection:Dictionary,explored:Dictionary,markers:Array,confirmed_ids:Array,player_world:Vector3,viewport:Vector2)->Dictionary:
	var layout=projection.get("layout")
	var origin=projection.get("origin")
	var tile=projection.get("tileSize")
	if not layout is Dictionary or not origin is Dictionary or not (tile is int or tile is float) or float(tile)<=0.0 or not is_finite(float(tile)):return {}
	if not layout.get("width") is int or not layout.get("height") is int:return {}
	var w:int=layout.width
	var h:int=layout.height
	if w<1 or h<1 or w>512 or h>512 or not viewport.is_finite() or viewport.x<64 or viewport.y<64 or not player_world.is_finite():return {}
	var ox=origin.get("x")
	var oz=origin.get("z")
	if not (ox is int or ox is float) or not (oz is int or oz is float) or not is_finite(float(ox)) or not is_finite(float(oz)):return {}
	if not layout.get("tiles") is Array or layout.tiles.size()!=h:return {}
	var scale:=minf((viewport.x-12.0)/float(w),(viewport.y-12.0)/float(h))
	var offset:=(viewport-Vector2(w,h)*scale)*0.5
	var cells:Array[Dictionary]=[]
	var visible:Dictionary={}
	for c in explored:
		if not c is Vector2i or c.x<0 or c.y<0 or c.x>=w or c.y>=h:return {}
		if not layout.tiles[c.y] is Array or layout.tiles[c.y].size()!=w:return {}
		var t=layout.tiles[c.y][c.x]
		if t!=0 and t!=1:return {}
		if explored[c]!=true:continue
		visible[c]=t
		cells.append({"cell":c,"point":offset+Vector2(c)*scale,"wall":t==1})
	var pins:Array[Dictionary]=[]
	for m in markers:
		if not m is Dictionary or not m.get("cell") is Vector2i:continue
		var id=str(m.get("id",""))
		if id.is_empty() or not id in confirmed_ids or not visible.has(m.cell):continue
		pins.append({"id":id,"kind":str(m.get("kind","poi")),"status":str(m.get("status","confirmed")),"point":offset+(Vector2(m.cell)+Vector2(0.5,0.5))*scale})
	var current:=Vector2i(floori((player_world.x-float(ox))/float(tile)),floori((player_world.z-float(oz))/float(tile)))
	var has_current:bool=visible.get(current,-1)==0
	return {"cells":cells,"markers":pins,"scale":scale,"offset":offset,"has_current":has_current,"current":offset+(Vector2(current)+Vector2(0.5,0.5))*scale if has_current else Vector2.ZERO,"size":viewport,"zone":str(layout.get("zoneId",""))}
