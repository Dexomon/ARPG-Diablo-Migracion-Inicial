extends SceneTree
const Widget=preload("res://scripts/presentation_v2/kill_streak_view/streak_view.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=Widget.new()
	root.add_child(v)
	var failed:=0
	for preset in ["standard","reduced","large_text","high_contrast"]:
		v.clear()
		v.preset(preset)
		v.set_sound_opt_in(true)
		var counts:=[0,1,9,10,25,50,100,150,151,0]
		for i in range(counts.size()):
			var n:int=counts[i]
			var dto:={"visitId":"fixture","sequence":i,"confirmed":true,"count":n,"remaining":0.0 if n==0 else 4.5,"multiplier":1.0 if n==0 else 1.7}
			if not v.consume(dto) or v.consume(dto): failed+=1
			if v.inspection().count!=n or v.inspection().visible!=(n>0): failed+=1
			if v.inspection().multiplier!=dto.multiplier: failed+=1
		if v.inspection().cueRequests!=5: failed+=1
		v.set_paused(true)
		if not v.inspection().paused: failed+=1
	v.free()
	print("STREAK_VIEW failed=",failed)
	quit(0 if failed==0 else 1)
