extends SceneTree
const View:=preload("res://scripts/interior_entrance_view/view.gd")
const Catalog:=preload("res://scripts/interior_entrance_view/catalog.gd")
const World:=preload("res://scripts/world_core/world_catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
var count:=0
var failed:=0
func check(ok:bool,label:String)->void:
	count+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var v:=View.new()
	root.add_child(v)
	var unrelated:=Node3D.new()
	v.add_child(unrelated)
	var ids:Dictionary={}
	var variants:Dictionary={}
	var regional:=0
	var specs:=Catalog.list_variants()
	check(specs.size()==15,"variant count")
	for spec in specs:
		check(not variants.has(spec.id),"unique variant")
		variants[spec.id]=false
	specs[0].id="altered"
	check(Catalog.list_variants()[0].id!="altered","catalog copy")
	for zone in World.list_zones():
		if not zone.safe:
			regional+=1
		for target in World.list_neighbors(zone.id):
			var gate:=World.get_gate(zone.id,target)
			var biome:=Catalog.biome_for_gate(gate)
			var spec:=Catalog.get_variant(gate,biome)
			check(not spec.is_empty() and spec.kind==World.get_zone(target).kind,"canonical destination")
			variants[spec.id]=true
			check(not ids.has(gate.id),"unique gate")
			ids[gate.id]=true
			for tile in [3.0,6.0,9.0]:
				var pos:=Vector3(-11,1.2,18)
				check(v.build(gate,biome,tile,pos),"build")
				var r:=v.inspection()
				check(r.gateId==gate.id and r.variantId==spec.id and r.position==pos and r.tileSize==tile,"identity transform")
				check(not r.allowed and r.reason=="closed","starts closed")
				var content:Node3D=v.get_child(1)
				check(content.position==pos,"root transform")
				var mesh_count:=0
				var labels:=0
				for node in content.get_children():
					check(node is MeshInstance3D or node is Label3D,"visual only")
					if node is MeshInstance3D:
						mesh_count+=1
						var bounds:AABB=node.transform*node.mesh.get_aabb()
						check(bounds.is_finite(),"finite")
						check(bounds.position.x>=-0.5*tile and bounds.end.x<=0.5*tile and bounds.position.z>=-0.5*tile and bounds.end.z<=0.5*tile,"inside cell")
						check(bounds.end.x<=-0.20*tile or bounds.position.x>=0.20*tile,"arrival corridor clear")
						check(bounds.position.y>=-0.0001 and bounds.end.y<=tile*0.37,"height")
					if node is Label3D:
						labels+=1
						check(node.text=="Cerrado","initial label")
				check(mesh_count>=6 and mesh_count<=12 and labels==1,"geometry limits")
				var label:Label3D=content.get_child(content.get_child_count()-1)
				v.set_available(false,"level_required")
				check(v.inspection().reason=="level_required" and not v.inspection().allowed and label.text=="Nivel insuficiente" and label.modulate==View.STATUS_COLORS.level_required,"level state")
				v.set_available(true,"ok")
				check(v.inspection().allowed and v.inspection().reason=="accessible" and label.text=="Acceso disponible" and label.modulate==View.STATUS_COLORS.accessible,"available")
				v.set_available(false,"unknown")
				check(v.inspection()==r and label.modulate==View.STATUS_COLORS.closed,"unknown fail closed")
				var forged:=gate.duplicate(true)
				forged.id="fake"
				check(not v.build(forged,biome,tile,pos) and v.inspection()==r,"forged atomic")
				var wrong:="ash" if biome=="forest" else "forest"
				check(not v.build(gate,wrong,tile,pos),"wrong biome")
				var copied:=v.inspection();copied.gateId="fake"
				check(v.inspection().gateId==gate.id,"copy")
				check(v.build(gate,biome,tile,pos) and v.inspection()==r and v.get_child_count()==2,"rebuild")
				v.clear()
				check(v.inspection().is_empty() and v.get_child_count()==1 and v.get_child(0)==unrelated,"clear own only")
	check(regional==35,"all regions")
	check(ids.size()==86,"all gates")
	for variant in variants:
		check(variants[variant],"used variant "+variant)
	var gate:=World.get_gate("f0","c0")
	check(not v.build({}, "forest",3,Vector3.ZERO),"empty")
	check(not v.build(gate,"forest",0,Vector3.ZERO),"zero size")
	check(not v.build(gate,"forest",INF,Vector3.ZERO),"infinite size")
	check(not v.build(gate,"forest",17,Vector3.ZERO),"max size")
	check(not v.build(gate,"forest",3,Vector3(NAN,0,0)),"bad position")
	v.set_available(true,"ok")
	check(v.inspection().is_empty(),"status before build")
	v.free()
	print("INTERIOR_ENTRANCE_VIEW: ",count-failed,"/",count,"; ",ids.size()," gates; ",variants.size()," variants; ",regional," regions")
	quit(int(failed>0))
