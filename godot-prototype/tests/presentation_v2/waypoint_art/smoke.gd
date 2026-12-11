extends SceneTree
const Art=preload("res://scripts/presentation_v2/waypoint_art/waypoint_art.gd")
const Waypoints=preload("res://scripts/waypoint_core/catalog.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void:
	var kit:=Art.new()
	var floor_rect:=Rect2(-3,-3,6,6)
	for row in Waypoints.list_waypoints():
		for state in Art.STATES:
			for profile in ["standard","low","contrast"]:
				var dto:={"waypointId":row.id,"zoneId":row.zoneId,"position":Vector3.ZERO,"state":state,"placementConfirmed":true,"profile":profile}
				var result:=kit.plan(dto,floor_rect,[])
				check(not result.is_empty(),"plan")
				if result.is_empty(): continue
				check(floor_rect.encloses(result.footprint),"footprint")
				check(kit.plan(dto,floor_rect,[Rect2(-1,-1,2,2)]).is_empty(),"reserved")
				var stage:=kit.build(dto,floor_rect,[])
				check(stage!=null,"stage")
				if stage!=null:
					check(stage.get_child_count()<=12,"node cap")
					for child in stage.get_children(): check(child is MeshInstance3D or child is Sprite3D or child is Label3D,"visual only")
					stage.free()
				dto.placementConfirmed=false
				check(kit.plan(dto,floor_rect,[]).is_empty(),"unconfirmed")
	kit.clear()
	quit(1 if errors else 0)
