extends SceneTree
const Director=preload("res://scripts/presentation_v2/ambient_sound_expansion/director.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var d:=Director.new()
	d.simulate_playback=true
	root.add_child(d)
	var ids:Array=[]
	for b in Director.BIOMES:
		for e in Director.ENVIRONMENTS: ids.append(b+"_"+e)
	var failed:=0
	var warm:=d.warmup_expansion(ids)
	if warm.get("cached")!=20 or not warm.get("missing",[]).is_empty(): failed+=1
	var now:=0
	for act in range(5):
		for env in Director.ENVIRONMENTS:
			var snap:={"zoneId":"f"+str(act),"biome":Director.BIOMES[act],"mode":"exploration","paused":false,"nowMs":now,"actIndex":act,"ambientEnvironment":env,"environmentConfirmed":true}
			if not d.set_context(snap): failed+=1
			var report:=d.inspection()
			if report.players!=4 or report.target.ambience!="expanded/"+Director.BIOMES[act]+"_"+env: failed+=1
			now+=1000
			d.advance(now)
	d.release_expansion()
	if d.inspection().expandedCached!=0: failed+=1
	d.free()
	print("AMBIENT_EXPANSION failed=",failed)
	quit(0 if failed==0 else 1)
