extends SceneTree
const Local=preload("res://scripts/presentation_v2/action_feedback_pool/local_feedback.gd")
const Audio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
const Effects=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_effects.gd")
var failures:=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error(message)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var local:=Local.new()
	var audio:=Audio.new()
	var fx:=Effects.new()
	audio.simulate_playback=true
	root.add_child(local)
	local.set_process(false)
	root.add_child(audio)
	root.add_child(fx)
	var nodes:=local.get_child_count()
	var voices:=audio.get_child_count()
	local.flash(Color.WHITE,1)
	var stale:Dictionary=local.inspection().active[0]
	local.clear()
	local.flash(Color.WHITE,1)
	check(not local.release_lease(stale.index,stale.lease),"stale handle")
	check(local.inspection().active.size()==1,"new slot preserved")
	for frame in range(600):
		for hit in range(48):
			local.damage_number(hit+1,Color.WHITE,1.0)
			local.flash(Color.GOLD,1.0)
		local.advance_delta(.016)
		var t:=frame*16
		audio.consume({"id":"impact:%d"%frame,"kind":"impact","nowMs":t,"position":Vector3.ZERO})
		audio.consume({"id":"loot:%d"%frame,"kind":"loot_common","nowMs":t})
		fx.consume({"id":"fx:%d"%frame,"kind":"impact","nowMs":t,"position":Vector3.ZERO})
		check(local.inspection().active.size()<=8 and local.get_child_count()==nodes,"bounded local")
		var report:=audio.inspection()
		check(report.voices<=16 and report.free2D+report.free3D+report.voices==32 and audio.get_child_count()==voices,"bounded audio")
		check(fx.inspection().active<=24,"bounded existing fx")
	paused=true
	var before: int = local.inspection().active.size()
	local.advance_delta(10)
	check(local.inspection().active.size()==before,"pause local")
	paused=false
	local.clear()
	audio.clear()
	fx.clear()
	check(local.inspection().active.is_empty() and audio.inspection().voices==0 and fx.inspection().active==0,"clear")
	check(audio.inspection().cachedCues>0,"warm cache preserved")
	local.queue_free()
	audio.queue_free()
	fx.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
