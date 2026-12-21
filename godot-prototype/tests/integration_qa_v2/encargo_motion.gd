extends SceneTree
const Motion = preload("res://scripts/integration_c/encargo_motion.gd")

func _initialize() -> void:
	var src := Animation.new()
	var track := src.add_track(Animation.TYPE_ROTATION_3D)
	src.track_set_path(track,NodePath("armR"))
	src.rotation_track_insert_key(track,0,Quaternion.IDENTITY)
	src.rotation_track_insert_key(track,1,Quaternion.IDENTITY)
	for style in Motion.GROUPS:
		for run in [true,false]:
			var clip := Motion._build(src,style,run)
			if clip==src or clip.track_get_key_count(track)!=25 or src.track_get_key_count(track)!=2:
				quit(1)
				return
			for i in 25:
				var q: Quaternion = clip.track_get_key_value(track,i)
				if not q.is_normalized():
					quit(1)
					return
	quit(0)
