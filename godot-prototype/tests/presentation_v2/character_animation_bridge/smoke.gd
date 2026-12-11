extends SceneTree
const Bridge=preload("res://scripts/presentation_v2/character_animation_bridge/animation_bridge.gd")
var errors:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		errors+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var b:=Bridge.new()
	root.add_child(b)
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		var dto:={"profileId":"qa/"+cls,"revision":0,"classId":cls,"equipment":{},"reducedMotion":false}
		check(b.configure(dto,0),"configure "+cls)
		check(b.inspection().view.mode=="skin_candidate","actual skin "+cls)
		for i in range(Bridge.ALL.size()):
			var event:={"profileId":dto.profileId,"revision":0,"sequence":i,"semantic":Bridge.ALL[i],"confirmed":true}
			check(b.consume(event),"clip "+cls+"/"+str(event.semantic))
			check(not b.consume(event),"duplicate")
			await process_frame
		dto.revision=1
		check(b.configure(dto,1),"lod")
		check(not b.consume({"profileId":dto.profileId,"revision":0,"sequence":9,"semantic":"attack","confirmed":true}),"stale revision")
		check(not b.consume({"profileId":dto.profileId,"revision":1,"sequence":9,"semantic":"attack","confirmed":false}),"unconfirmed")
		dto.revision=2
		dto.reducedMotion=true
		check(b.configure(dto,1),"reduced")
		check(b.consume({"profileId":dto.profileId,"revision":2,"sequence":10,"semantic":"attack","confirmed":true}),"reduced accepted without playback")
		check(b.inspection().actualClip.is_empty(),"no playback")
		b.clear()
	b.queue_free()
	await process_frame
	quit(0 if errors==0 else 1)
