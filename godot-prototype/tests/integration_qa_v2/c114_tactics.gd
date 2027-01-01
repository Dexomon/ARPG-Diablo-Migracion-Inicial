extends SceneTree
const Tactics = preload("res://scripts/integration_c/c114_pack_tactics.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	for row in Tactics.Ecology.DATA.variants.values():
		var original: Dictionary = row.duplicate(true)
		var lanes := {}
		for slot in 32:
			var id := "f0/base/roam/007/"+str(slot)
			var move := Tactics.new()
			check(move.configure(id,row,false),id)
			check(move.role==row.formationRole,"role")
			if slot%2==1: check(move.side!=lanes[slot-1],"opposite lanes")
			lanes[slot]=move.side
			move.tick(.1,11)
			var path := move.direction(Vector3.FORWARD*14,Vector3.LEFT*5,2)
			check(path.is_normalized() and path.dot(Vector3.FORWARD)>.63,"forward")
			check(move.direction(Vector3.FORWARD*2.1,Vector3.RIGHT,2).is_equal_approx(Vector3.FORWARD),"reach")
			move.tick(4.0,11)
			if move.role in ["acechador","hostigador"]:
				check(move.direction(Vector3.FORWARD*14,Vector3.ZERO,2).is_equal_approx(Vector3.FORWARD),"close arc")
			move.tick(.1,12)
			check(move.direction(Vector3.FORWARD*14,Vector3.LEFT*5,2).is_equal_approx(path),"change target")
			move.reset()
			check(move.recovery()==Vector3.ZERO,"no residual motion")
			var leader := Tactics.new()
			check(leader.configure(id,row,true) and leader.angle<=move.angle,"leader")
		for id in ["", "pack-v2/a/roam/1/3", "summon/f0/001","abc/roam/1/-1","abc/roam/1/512","abc/wing/2"]:
			check(not Tactics.new().configure(id,row,false),"excluded "+id)
		check(row==original,"immutable")
	check(not Tactics.new().configure("f0/a/roam/0/0",{},false),"unknown")
	print("C114 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
