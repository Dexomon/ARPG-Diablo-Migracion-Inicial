extends SceneTree
const D=preload("res://scripts/presentation_v2/v2_audio_ambience_regions/director.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var d:=D.new();d.simulate_playback=true;root.add_child(d)
	var ids:Array=[]
	for b in D.BIOMES:
		for e in D.ENVIRONMENTS:ids.append(b+"_"+e)
	assert(d.warmup_expansion(ids).get("cached")==20)
	assert(d.configure({"muted":true}))
	var now:=0
	for a in range(5):
		for s in [{"zoneId":"f"+str(a),"biome":D.BIOMES[a],"ambientEnvironment":"open"},{"zoneId":D.hub_id(a),"biome":"refuge","ambientEnvironment":"settlement"}]:
			s.merge({"confirmed":true,"actIndex":a,"mode":"exploration","nowMs":now,"paused":false})
			assert(d.set_context(s))
			assert(d.inspection().players==4)
			for ch in d.inspection().channels.values():
				for slot in ch:assert(slot.db<=-79.9)
			now+=1000
			assert(d.advance(now))
	d.stop_region()
	assert(d.inspection().expandedCached==0 and d.inspection().target.ambience=="")
	d.free()
	quit()
