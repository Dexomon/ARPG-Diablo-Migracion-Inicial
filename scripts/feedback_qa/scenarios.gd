extends RefCounted
const World=preload("res://scripts/world_core/world_catalog.gd")
const Region=preload("res://scripts/region_core/region_catalog.gd")
const ZONES=["f0","f1","f2","f3","f4","c4"]
const LEVELS=[20,50,100]
const SEED:=20261205
const WARMUP:=60
const STEPS:=180
const STEP_MS:=16
const KINDS=["melee","projectile","impact","fire","ice","critical","dodge","boss_warning"]
static func make(count:int,seed:int=SEED,steps:int=STEPS)->Array[Dictionary]:
	if count not in LEVELS or seed<0 or steps<1 or steps>10000: return []
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed+count
	var frames:Array[Dictionary]=[]
	for i in range(steps):
		var zone_id:String=ZONES[int(i/30.0)%ZONES.size()]
		var idx:=rng.randi_range(0,count-1)
		var kind:String=KINDS[rng.randi_range(0,KINDS.size()-1)]
		frames.append({"step":i,"zoneId":zone_id,"biome":Region.get_region(zone_id).biome,"actor":idx,"kind":kind,"position":Vector3(rng.randf_range(-7,7),0,rng.randf_range(-5,5))})
	return frames
