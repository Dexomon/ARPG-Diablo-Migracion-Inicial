extends RefCounted
const Services = preload("res://scripts/world_v2/hub_service_placements/hub_services.gd")
const Waypoint = preload("res://scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd")

## A supplies only approved services and additional protected rectangles.
static func project(hub: String, seed: int, approved: Array, protected: Array=[], arrival_gate: String="") -> Dictionary:
	var plan := Services.project(hub,seed,approved,protected)
	if plan.is_empty(): return {}
	var m := Services.Hubs.generate_hub(hub,seed)
	var blocked := {}
	var targets := {m.waypoint.id:Waypoint._point(m.waypoint),"entry":Waypoint._point(m.entrance)}
	for item in protected+plan.mounts:
		var rect: Rect2i=item.rect if item.has("rect") else item.footprint
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				blocked[Vector2i(x,y)]=true
	for post in plan.mounts:
		targets[post.serviceId]=Waypoint._point(post.interactionCell)
	var source: Vector2i=targets.entry
	var found := arrival_gate.is_empty()
	for gate in m.gates:
		targets[gate.gateId]=Waypoint._point(gate)
		if arrival_gate==gate.gateId:
			source=targets[gate.gateId]
			found=true
	if not found or blocked.has(source): return {}
	var tree := Waypoint._search(m,source,blocked)
	var routes := {}
	for id in targets:
		var path := Waypoint._gate(tree,source,targets[id])
		if path.is_empty(): return {}
		routes[id]={"path":path,"steps":path.size()-1,"arrival":path.back().duplicate()}
	return {"hubId":hub,"seed":seed,"source":{"x":source.x,"y":source.y},"routes":routes,
		"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
