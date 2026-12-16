extends SceneTree
const Scatter = preload("res://scripts/expeditions_c/pack_scatter.gd")
const Formation = preload("res://scripts/expeditions_c/formation.gd")
var failures := 0
var checks := 0

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		if failures<=8: push_error(label)

func _initialize() -> void:
	var cells := {Vector2i.ZERO:true,Vector2i.RIGHT:true,Vector2i.DOWN:true}
	for tile: float in [6.0,9.0]:
		for n in range(5,16 if tile==6.0 else 31):
			for seed in range(24):
				var key := "pack-v2/f0/%d"%n
				var floor_cells := {Vector2i.ZERO:true} if seed%2 else cells
				var points := Scatter.new(seed,key).scatter(n,tile,floor_cells)
				check(points.size()==n,"lost members")
				check(points==Scatter.new(seed,key).scatter(n,tile,floor_cells),"different replay")
				for i in points.size():
					check(Scatter.inside(points[i],tile,floor_cells) and points[i].length()<=10.00001,"outside reserved floor")
					for j in i:
						check(points[i].distance_to(points[j])>=1.01999,"overlap")
	var key := "pack-v2/f0/7"
	var rows := []
	var occupied: Array[Vector3] = [Vector3.ZERO,Vector3(1,0,0)]
	for i in 12:
		rows.append({"spawn":{"id":key+"/"+str(i),"archetype":"normal"},
			"pos":Vector3((i%4)*6,.1,floori(i/4.0)*6),"creature":{"patternId":"wide-sweep"}})
	var copy := rows.duplicate(true)
	var backwards := rows.duplicate(true)
	backwards.reverse()
	var plan := Formation.arrange(key,rows,44,6,{},occupied)
	check(not plan.is_empty() and Formation.arrange(key,backwards,44,6,{},occupied)==plan,"stable lanes")
	backwards.reverse()
	check(rows==backwards,"positions changed with input order")
	for i in rows.size():
		check(rows[i].pos.distance_to(rows[0].pos)<20.001 and rows[i].pos.length()<10.001,"dispersion")
		for point in occupied: check(rows[i].pos.distance_to(point)>=1.38,"occupied point")
		check(rows[i].spawn==copy[i].spawn,"identity")
	var blocked: Array[Vector3]=[]
	for x in range(-10,11):
		for z in range(-10,11): blocked.append(Vector3(x,0,z))
	var untouched := copy.duplicate(true)
	check(Formation.arrange(key,copy,44,6,{},blocked).is_empty() and copy==untouched,"partial activation")
	var restored := {copy[0].spawn.id:true}
	copy[0].pos=Vector3(12,.1,16)
	var mixed := Formation.arrange(key,copy,44,6,restored)
	check(copy[0].pos==Vector3(12,.1,16) and mixed.lanes[copy[0].spawn.id].patrol==Vector3.ZERO,"displaced save")
	print("PACK_SCATTER ",checks-failures,"/",checks)
	quit(1 if failures else 0)
