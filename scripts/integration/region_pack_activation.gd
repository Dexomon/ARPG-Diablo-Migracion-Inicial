extends RefCounted
## Pure selection over pending members; no nodes, rewards or mutation.
static func pack_key(id:String)->String:
	var split:=id.rfind("/")
	if "/roam/" not in id or split<0:return id
	return id.substr(0,split)

static func select(pending:Array[Dictionary],origin:Vector3,radius:float,budget:int)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if budget<=0 or radius<0.0 or not is_finite(radius) or not origin.is_finite():return result
	var groups:Dictionary={}
	for row in pending:
		var id:String=row.spawn.id
		var key:=pack_key(id)
		var distance:float=origin.distance_squared_to(row.pos)
		if not groups.has(key):groups[key]={"key":key,"distance":distance,"rows":[],"event":row.spawn.has("eventId")}
		var group:Dictionary=groups[key]
		group.distance=minf(group.distance,distance)
		group.rows.append(row)
	var nearby:Array[Dictionary]=[]
	for group in groups.values():
		var activation_radius:=minf(radius,12.0) if group.event else radius
		if group.distance<=activation_radius*activation_radius and group.rows.size()<=budget:nearby.append(group)
	nearby.sort_custom(func(a,b):return a.distance<b.distance if a.distance!=b.distance else a.key<b.key)
	for group in nearby:
		if result.size()+group.rows.size()>budget:continue
		# Source order is not authoritative; stable member ordering aids replay.
		var members:Array=group.rows
		members.sort_custom(func(a,b):return a.spawn.id<b.spawn.id)
		for row in members:result.append(row)
		if result.size()==budget:break
	return result
