extends RefCounted
## Ambient conversations use the approved, physically reachable service posts.
## Never grant quests, rewards, services or campaign state.
const Directory=preload("res://scripts/expeditions_c/hub_directory.gd")
const View=preload("res://scripts/world/region_v2_view.gd")
const NPC=preload("res://scripts/world_npc_core/catalog.gd")
const Services=preload("res://scripts/interior_core/service_catalog.gd")

static func project(directory: Directory, view: View, origin: Vector3) -> Dictionary:
	if not is_instance_valid(view) or directory == null:
		return {}
	var id := directory.contact(view,origin)
	if id.is_empty():
		return {}
	var post: Dictionary=directory.posts[id]
	var npc_id: String=post.get("npcId","")
	var zone: String=post.get("legacyZoneId","")
	if npc_id.is_empty() or zone.is_empty():
		return {}
	var service:=Services.get_service(id)
	var person:=NPC.get_character(npc_id)
	if service.get("npcId")!=npc_id or person.get("zoneId")!=zone or person.get("status")!="legacy":
		return {}
	var placement:=NPC.get_placement("placement/"+zone+"/"+npc_id)
	if placement.get("serviceId")!=id or placement.get("status")!="existing_marker":
		return {}
	var first:=NPC.get_dialogue("ambient/"+placement.id+"/1")
	var second:=NPC.get_dialogue(first.get("nextId",""))
	if first.get("kind")!="ambient_only" or second.get("kind")!="ambient_only" or second.get("placementId")!=placement.id:
		return {}
	return {"post":id,"npcId":npc_id,"speaker":person.name,"lines":[first.text,second.text],"service":service.name}
