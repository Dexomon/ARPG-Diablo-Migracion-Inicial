extends SceneTree
const Formation = preload("res://scripts/expeditions_c/formation.gd")
const Rhythm = preload("res://scripts/expeditions_c/encounter_rhythm.gd")
const Member = preload("res://scripts/expeditions_c/pack_member.gd")
var errors := 0
var checks := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		if errors <= 8:
			printerr(text)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var seen := {}
	for kind in ["melee","mixed","elite"]:
		for size in range(6,16):
			for seed in range(48):
				_plan(kind,size,seed,seen)
	check(seen.size() == Rhythm.PATTERNS.size(),"all movement patterns selectable")
	check(Rhythm.delay_seconds(2450,true) == 2.8, "overlap capped")
	check(Rhythm.delay_seconds(0,true) == 0.0, "immediate vanguard")
	check(Formation.arrange("guardian-v2/f0",[{}],1,6,{}).is_empty(),"skip guardian")
	_breach()
	print("ENCOUNTER_RHYTHM ",checks-errors,"/",checks," patterns ",seen.size())
	quit(1 if errors else 0)

func _plan(kind: String, size: int, seed: int, seen: Dictionary) -> void:
	var key := "pack-v2/f0/3"
	var rows := []
	for i in size:
		var elite := kind == "elite" and i == 0
		var far := kind == "mixed" and i%3 == 0
		rows.append({"spawn":{"id":key+"/"+str(i),"archetype":"élite" if elite else "normal"},
			"pos":Vector3((i%4)*6,0,floori(i/4.0)*6),
			"creature":{"patternId":"aimed-line" if far else "close-strike"}})
	var initial := rows.duplicate(true)
	var reversed := rows.duplicate(true)
	reversed.reverse()
	var restored := {}
	restored[rows[1].spawn.id] = true
	var plan := Formation.arrange(key,rows,seed,6,restored)
	var alt := Formation.arrange(key,reversed,seed,6,restored)
	check(alt == plan and plan.lanes.size() == size,"order, count and determinism")
	seen[plan.title] = true
	check((kind == "elite") == (plan.title in ["Ruptura de élite","Escolta de élite"]),"elite eligibility")
	check(kind == "mixed" or plan.title != "Cortina","range eligibility")
	for i in size:
		var lane: Dictionary = plan.lanes[rows[i].spawn.id]
		var offset: Vector3 = rows[i].pos - initial[i].pos
		check(rows[i].spawn == initial[i].spawn and rows[i].creature == initial[i].creature,"identity")
		check(offset.length() <= 1.86 and (offset+lane.patrol).length() <= 1.86,"inside tile")
		check(i != 1 or (offset.is_zero_approx() and lane.patrol.is_zero_approx()),"restore")
		check(Rhythm.delay_seconds(lane.delayMs,true) <= 2.8,"bounded")
		if plan.title == "Cortina":
			check((lane.delayMs >= 1500) == Rhythm.ranged(rows[i].creature),"firing order")

func _breach() -> void:
	var member := Member.new()
	member.set_meta("region_spawn_id","pack-v2/f0/0/3")
	member.squad = {"awake":true,"losses":0,"clock":{"time":0.0},"contactAt":0.0,"overlap":false}
	member.delay_ms = 1800
	check(not member.regional_pursuit(14.0),"wait before approach")
	member.target = CharacterBody3D.new()
	root.add_child(member.target)
	root.add_child(member)
	member.target.position = Vector3.RIGHT*14
	member.squad.losses = 2
	check(member.regional_pursuit(14.0),"losses bring reserve forward")
	check(not member.regional_pursuit(30.0),"retention radius")
	member.target.free()
	member.free()
