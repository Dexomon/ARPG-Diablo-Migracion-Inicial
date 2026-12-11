extends SceneTree
const Portraits=preload("res://scripts/presentation_v2/npc_portraits/portrait_catalog.gd")
const NpcCatalog=preload("res://scripts/world_npc_core/catalog.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void:
	var p:=Portraits.new()
	for npc in NpcCatalog.list_characters():
		check(p.describe(npc.id,false).is_empty(),"no unconfirmed identity")
		for variant in Portraits.VARIANTS:
			for size in Portraits.SIZES:
				var row:=p.resolve(npc.id,true,variant,size)
				check(not row.is_empty(),"known "+npc.id)
				if row.is_empty(): continue
				check(row.name==npc.name and row.size==size,"identity")
				check(row.texture!=null and not row.fallback,"import "+npc.id)
				for key in ["narrativeState","placementHint","status"]: check(not row.has(key),"no spoiler "+key)
		for service in npc.serviceIds: check(p.describe_service(service,true).npcId==npc.id,"service identity")
	check(p.resolve("unknown",true).is_empty(),"unknown")
	check(p.resolve("herrero",true,"standard",99).is_empty(),"size")
	check(p.inspection().cache<=43,"cap")
	p.clear()
	check(p.inspection().cache==0,"clear")
	quit(1 if errors else 0)
