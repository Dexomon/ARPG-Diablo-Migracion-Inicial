extends SceneTree
const Kit=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void:
	var kit:=Kit.new()
	for profile in Kit.PROFILES:
		check(kit.warmup(profile),"warmup "+profile)
		for b in ["forest","ash","frost","citadel","abyss"]:
			for s in ["ground","wall","path","water"]:
				for v in ["base","weathered"]:
					var r:=kit.resolve(b,s,v,profile)
					check(not r.is_empty(),"row")
					if r.is_empty(): continue
					check(r.material==kit.resolve(b,s,v,profile).material,"shared")
					check(r.decorativeOnly==(s=="water"),"decorative")
					check(r.material.texture_repeat,"repeat")
	check(kit.inspection().materials==120,"cap")
	check(kit.inspection().textures<=10,"texture cap")
	check(kit.resolve("bad","ground").is_empty(),"reject")
	kit.clear()
	check(kit.inspection().materials==0,"clear")
	quit(0 if errors==0 else 1)
