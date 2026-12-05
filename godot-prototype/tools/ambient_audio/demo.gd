extends SceneTree
const A=preload("res://scripts/ambient_audio/ambient_director.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var a:=A.new()
	root.add_child(a)
	var t:=0
	for entry in [["town","refuge","exploration"],["f0","forest","exploration"],["f1","ash","combat"],["f2","frost","exploration"],["f3","citadel","combat"],["f4","abyss","boss"],["c4","abyss","boss"]]:
		print(entry)
		a.set_context({"zoneId":entry[0],"biome":entry[1],"mode":entry[2],"nowMs":t,"paused":false})
		for i in range(60):
			await create_timer(.1).timeout
			t+=100
			a.advance(t)
	a.clear()
	await create_timer(.15).timeout
	quit()
