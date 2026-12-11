extends SceneTree
const Kit=preload("res://scripts/presentation_v2/hub_identity/hub_art.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for act in range(5):
		for r in kit.catalog(act):
			for profile in Kit.PROFILES:
				var dto:={"confirmed":true,"act":act,"serviceId":r.serviceId,"room":Rect2(-6,-6,12,12),"entrances":[Rect2(-1,-6,2,3)],"reserved":[Rect2(-1,-3,2,9)],"profile":profile,"signPosition":Vector3(0,2.5,5)}
				var p:=kit.plan(dto)
				if p.is_empty(): failed+=1; continue
				for prop in p.decor.props:
					for reserved in dto.entrances+dto.reserved:
						if prop.footprint.intersects(reserved): failed+=1
				var stage:=kit.build(dto)
				if stage==null: failed+=1
				else:
					if stage.get_meta("hubArt").activeLights!=0: failed+=1
					stage.free()
				if not kit.plan(dto.merged({"confirmed":false},true)).is_empty(): failed+=1
	kit.clear()
	print("HUB_IDENTITY failed=",failed)
	quit(0 if failed==0 else 1)
