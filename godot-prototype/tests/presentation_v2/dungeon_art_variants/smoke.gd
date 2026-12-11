extends SceneTree
const Kit=preload("res://scripts/presentation_v2/dungeon_art_variants/dungeon_art.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for r in kit.catalog():
		var points:Array=[]
		for i in range(6):
			var x:=float(i)*5
			points.append({"id":"fixture/"+str(i),"kind":Kit.KINDS[i],"position":Vector3(x,0,0),"mount":Rect2(x-2,-2,4,4),"quarterTurns":i%4,"confirmed":true})
		for profile in ["standard","low","contrast"]:
			var p:=kit.plan(r.id,points,[Rect2(-2,-2,4,4)],profile)
			if p.is_empty() or p.accepted.size()!=5 or p.omitted.size()!=1: failed+=1
			for lod in [0,1]:
				var stage:=kit.build(r.id,points,[],profile,lod)
				if stage==null: failed+=1
				else:
					if stage.get_child_count()>12: failed+=1
					stage.free()
		if not kit.plan(r.id,[points[0],points[0]],[]).is_empty(): failed+=1
	kit.clear()
	print("DUNGEON_ART failed=",failed)
	quit(0 if failed==0 else 1)
