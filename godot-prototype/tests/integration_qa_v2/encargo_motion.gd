extends SceneTree
const Motion=preload("res://scripts/integration_c/encargo_motion.gd")
var checks:=0
var failures:=0
func verify(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func unchanged(src:Animation,dst:Animation,t:int)->bool:
	if src.track_get_key_count(t)!=dst.track_get_key_count(t) or src.track_get_path(t)!=dst.track_get_path(t):
		return false
	for k in src.track_get_key_count(t):
		if not is_equal_approx(src.track_get_key_time(t,k),dst.track_get_key_time(t,k)) or not src.track_get_key_value(t,k).is_equal_approx(dst.track_get_key_value(t,k)) or not is_equal_approx(src.track_get_key_transition(t,k),dst.track_get_key_transition(t,k)):
			return false
	return true

func _initialize()->void:
	var src:=Animation.new()
	src.length=1
	for bone in ["root","legL","shinL","footL","thigh_R","ankle_R","pelvis","head","armR","wingL","tail","unknown"]:
		var t:=src.add_track(Animation.TYPE_ROTATION_3D)
		src.track_set_path(t,NodePath("Skeleton:"+bone))
		src.rotation_track_insert_key(t,0,Quaternion.IDENTITY)
		src.rotation_track_insert_key(t,.4,Quaternion(Vector3.RIGHT,.4))
		src.rotation_track_insert_key(t,1,Quaternion.IDENTITY)
	for style in Motion.GROUPS:
		for run in [true,false]:
			var dst:=Motion._build(src,style,run)
			verify(dst!=src,"independent clip")
			for t in range(7):
				verify(unchanged(src,dst,t),"locomotion track "+str(t))
			verify(unchanged(src,dst,11),"unaccented track")
			verify(dst.track_get_key_count(7)==25,"head style")
			for t in range(7,11):
				var bone:=str(src.track_get_path(t).get_subname(0))
				var animated:=false
				for k in 25:
					if not Motion.accent(bone,style,run,float(k)/24.0).is_zero_approx(): animated=true
				if animated:
					verify(dst.track_get_key_count(t)==25,"derived keys")
					for k in 25:
						var q:Quaternion=dst.track_get_key_value(t,k)
						verify(q.is_normalized(),"normalized quaternion")
				else:
					verify(unchanged(src,dst,t),"no gratuitous resampling")
	for t in src.get_track_count():
		verify(src.track_get_key_count(t)==3,"source remains unchanged")
	print("MOTION TRACK INTEGRITY ",checks-failures,"/",checks)
	quit(int(failures>0))
