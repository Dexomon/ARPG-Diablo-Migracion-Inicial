extends RefCounted
const Detail=preload("res://scripts/presentation_v2/v2_exploration_detail/detail.gd")
const Scenic=preload("res://scripts/presentation_v2/world_v2_scenic_adapter/adapter.gd")
## A supplies actual physical projection, visible site IDs, approved cells and B query.
## No authority or automatic runtime placement. Check actual tiles as well as canonical reservation query.
static func plan(projection:Dictionary,visible_sites:Array,approved_cells:Dictionary,props:Array,surfaces:Array,query:Callable)->Dictionary:
	if projection.get("ok")!=true or projection.get("runtimeEnabled")!=false or not query.is_valid() or not projection.get("layout") is Dictionary or not projection.get("origin") is Dictionary or not projection.get("sitePlacements") is Array:return {}
	var layout:Dictionary=projection.layout
	var zone:=str(layout.get("zoneId",""))
	if not Scenic.ZONES.has(zone):return {}
	var origin:Dictionary=projection.origin
	for k in ["x","y","z"]:
		if not (origin.get(k) is int or origin.get(k) is float) or not is_finite(float(origin[k])):return {}
	var tile=projection.get("tileSize")
	if not (tile is int or tile is float) or not is_finite(float(tile)) or tile<0.5 or tile>16:return {}
	var by_site:Dictionary={}
	for row in projection.sitePlacements:
		if not row is Dictionary or not row.get("siteId") is String or not row.get("x") is int or not row.get("y") is int:return {}
		if row.siteId in visible_sites:by_site[row.siteId]=Vector2i(row.x,row.y)
	var accepted:Array=[]
	for p in props:
		if not p is Dictionary or not by_site.has(p.get("siteId")):continue
		if p.get("siteCell")!=by_site[p.siteId] or p.get("siteVisible")!=true:return {}
		accepted.append(p)
	var q:=func(rect:Rect2i)->Dictionary:
		if rect.size.x<1 or rect.size.y<1 or rect.position.x<1 or rect.position.y<1 or rect.end.x>=int(layout.width) or rect.end.y>=int(layout.height):return {"ok":false}
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				if layout.tiles[y][x]!=0 or approved_cells.get(Vector2i(x,y))!=true:return {"ok":false}
		var result=query.call(rect)
		return {"ok":result is Dictionary and result.get("ok")==true}
	var context:Dictionary={"confirmed":true,"includesMembers":true,"zoneId":zone,"biome":Scenic.ZONES[zone],"origin":Vector3(float(origin.x),float(origin.y),float(origin.z)),"tileSize":float(tile)}
	return Detail.plan(context,accepted,surfaces,q)
static func build(p:Dictionary)->Node3D:
	if p.is_empty():return null
	return Detail.build(p)
