extends SceneTree
const Director=preload("res://scripts/presentation_v2/region_audio/region_director.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var director:=Director.new()
	director.simulate_playback=true
	root.add_child(director)
	var ids:Array=[]
	for r in Regions.list_regions(): ids.append(r.zoneId)
	var prewarm:=director.warmup(ids)
	check(prewarm.requested==10 and prewarm.missing.is_empty(),"all 10 WAV imported")
	var now:=0
	for r in Regions.list_regions():
		var dto:={"zoneId":r.zoneId,"biome":r.biome,"mode":"exploration","paused":false,"nowMs":now}
		check(director.set_context(dto),"context "+r.zoneId)
		var report:=director.inspection()
		check(report.target.ambience.begins_with("region/"),"regional")
		check(report.players==4 and report.cached<=20,"caps")
		var starts:int=report.starts
		check(director.set_context(dto),"idempotent")
		check(director.inspection().starts==starts,"no replay")
		check(director.advance(now+800),"fade")
		now+=800
		dto.nowMs=now
		dto.paused=true
		check(director.set_context(dto),"pause")
		check(not director.advance(now+50),"paused clock")
		dto.paused=false
		check(director.set_context(dto),"resume")
	check(director.set_context({"zoneId":"town","biome":"refuge","mode":"exploration","paused":false,"nowMs":now}),"refuge fallback original")
	check(director.inspection().target.ambience=="refuge","hub")
	director.clear()
	check(director.inspection().players==4 and director.inspection().target.ambience=="","cleanup")
	director.queue_free()
	await process_frame
	quit(1 if errors else 0)
