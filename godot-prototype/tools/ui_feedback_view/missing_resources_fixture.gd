extends SceneTree
const F=preload("res://scripts/ui_feedback_view/ui_feedback.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var manager:=F.new()
	manager.simulate_playback=true
	root.add_child(manager)
	# Run ONLY in fixture created by tools/ui_feedback_view/check_missing.py.
	if ResourceLoader.exists(F.ROOT+"confirm.wav"):
		push_error("Fixture requires new cues absent; do not rename assets.")
		quit(1)
		return
	var ok:bool=manager.consume({"id":"a","kind":"confirm","nowMs":0}) and manager.inspection().fallback==1 and manager.inspection().played==1
	ok=ok and manager.consume({"id":"b","kind":"deny","nowMs":300}) and manager.inspection().fallback==2 and manager.inspection().played==2
	ok=ok and manager.consume({"id":"c","kind":"open","nowMs":2000}) and manager.inspection().missing==1 and manager.notice().kind=="open" and manager.inspection().voices==0
	manager.clear()
	manager.queue_free()
	await process_frame
	print("MISSING_RESOURCES ",3 if ok else 0,"/3")
	quit(0 if ok else 1)
