extends SceneTree
const Kit=preload("res://scripts/presentation_v2/interiors/interior_kit.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var kit:=Kit.new()
	for biome in ["forest","ash","frost","citadel","abyss"]:
		for theme in ["smith","merchant","jeweler","poi"]:
			for span in [6.0,10.0,18.0]:
				var room:=Rect2(0,0,span,span)
				var entry:=Rect2(span*.5-1,span-2,2,2)
				var route:=Rect2(span*.5-.9,0,1.8,span)
				var plan:=kit.plan(biome,theme,room,[entry],[route])
				check(not plan.is_empty(),"plan")
				for prop in plan.props:
					check(room.encloses(prop.footprint),"bounds")
					check(not prop.footprint.intersects(entry) and not prop.footprint.intersects(route),"reserve")
				var node:=kit.build(biome,theme,room,[entry],[route],"standard",true)
				check(node!=null,"build")
				if node!=null:
					root.add_child(node)
					var report:Dictionary=node.get_meta("report")
					check(report.lights<=2 and report.props.size()<=12,"budget")
					for child in node.get_children(): check(child is MultiMeshInstance3D or child is OmniLight3D,"only visual")
					node.free()
	check(kit.plan("forest","poi",Rect2(0,0,8,8),[],[]).is_empty(),"entrance required")
	kit.clear()
	quit(0 if errors==0 else 1)
