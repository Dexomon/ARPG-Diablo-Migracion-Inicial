extends SceneTree
const Adapter=preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:
	var regions:=World.list_regions()
	check(regions.size()==35,"35 canonical regions")
	for region in regions:
		var level:int=region.actIndex*14+1
		var m:=Fixture.layout(region.id,42,level,0)
		check(not m.is_empty(),"layout "+region.id)
		if m.is_empty():continue
		var p:=Adapter.project(m,"")
		check(p.get("ok",false),"projection "+region.id+" "+str(p.get("reason","")))
		if not p.get("ok",false):continue
		check(not p.runtimeEnabled and p.requiresNewExpedition and p.requiresV2Consumers,"candidate only")
		check(p.members.size()==p.creatures.size() and p.members.size()==p.layout.spawns.size(),"one population")
		check(p.profiles.is_empty(),"no invented profiles")
		check(not Adapter.project(m,"invalid-zone").get("ok",false),"reject unknown arrival")
		check(p.layout.version==Adapter.VERSION,"explicit distinct schema")
	print("WORLD_V2_IMPORT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
