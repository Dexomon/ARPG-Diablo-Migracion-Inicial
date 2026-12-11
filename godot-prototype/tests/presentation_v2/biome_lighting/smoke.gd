extends SceneTree
const Kit=preload("res://scripts/presentation_v2/biome_lighting/lighting.gd")
func _initialize()->void:
	var kit:=Kit.new()
	var failed:=0
	for biome in ["forest","ash","frost","citadel","abyss"]:
		for variant in Kit.VARIANTS:
			for profile in Kit.PROFILES:
				var r:=kit.describe(biome,variant,profile)
				var e:=kit.environment(biome,variant,profile)
				var e2:=kit.environment(biome,variant,profile)
				var anchors:Array=[]
				for i in range(int(r.get("localLights",0))): anchors.append(Vector3(i*3,2,0))
				var stage:=kit.build_lights(biome,variant,profile,anchors)
				if e==null or e==e2 or stage==null: failed+=1
				if stage!=null:
					if stage.get_child_count()!=anchors.size()+1: failed+=1
					stage.free()
				if kit.terrain(biome,"ground",profile).is_empty(): failed+=1
	if kit.environment("invalid")!=null: failed+=1
	if kit.build_lights("forest","clear","low",[Vector3.ZERO])!=null: failed+=1
	kit.clear()
	print("BIOME_LIGHTING failed=",failed)
	quit(0 if failed==0 else 1)
