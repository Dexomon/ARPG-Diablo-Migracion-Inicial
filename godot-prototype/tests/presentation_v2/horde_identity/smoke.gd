extends SceneTree
const Kit=preload("res://scripts/presentation_v2/horde_identity/horde_identity.gd")
const Catalog=preload("res://scripts/encounter_core/creature_catalog.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var kit:=Kit.new()
	var host:=Node3D.new()
	root.add_child(host)
	var failed:=0
	for group in kit.groups():
		for count in [5,9,16]:
			var members:Array=[]
			var c:=Catalog.get_creature(group.representative)
			for i in range(count): members.append({"id":"fixture/"+str(i),"creatureId":c.id,"role":c.role,"position":Vector3(i%4*2,0,floori(float(i)/4)*2)})
			var dto:={"confirmed":true,"groupId":"fixture","faction":int(group.index),"members":members}
			var p:=kit.plan(dto)
			if p.is_empty() or p.members.size()!=count or p!=kit.plan(dto): failed+=1
			var v:=kit.mount_preview(host,dto,1,true)
			if v==null: failed+=1
			else:
				if v.get_child_count()!=count: failed+=1
				v.free()
			if not kit.plan(dto.merged({"faction":(int(group.index)+1)%8},true)).is_empty(): failed+=1
	host.free()
	print("HORDE_IDENTITY failed=",failed)
	quit(0 if failed==0 else 1)
