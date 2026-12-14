extends SceneTree
const Report = preload("res://scripts/expeditions_c/rift_report.gd")
const Guide = preload("res://scripts/expeditions_c/exit_guide.gd")
const Run = preload("res://scripts/activities/rift_run.gd")
const Catalog = preload("res://scripts/activities/activity_catalog.gd")
const Generator = preload("res://scripts/dungeons/dungeon_generator.gd")
const View = preload("res://scripts/world/dungeon_view.gd")
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr(label)

func _initialize() -> void:
	for extreme in [false,true]:
		for end in ["guardian","abandon","player_defeated","timeout"]:
			if not extreme and end == "timeout":
				continue
			_report(extreme,end)
	for key in ["crypt","ruins","caverns"]:
		for seed in [0,42,4294967295]:
			_navigation(key,seed)
	print("RIFT_REPORT ", checks-failures,"/",checks)
	quit(1 if failures else 0)

func _report(extreme: bool, end: String) -> void:
	var ctx := {"activityType":"extreme_rift" if extreme else "rift","cls":"guerrero",
		"level":70,"difficultyIndex":3,"unlockedTorment":0,"highestRift":0,"tier":1 if extreme else 0,
		"stones":1,"seed":41,"runId":"result-test/1"}
	var entry := Catalog.entry_quote(ctx)
	var run := Run.new()
	check(run.configure(ctx,entry.receiptId,0),"entry")
	check(Report.describe(run.result(),{}).is_empty(),"no premature result")
	if end == "guardian":
		for i in range(40):
			var id := "mob/"+str(i)
			check(run.register_spawn(id,"normal",false) and run.record_defeat(id,100+i),"wave")
		check(run.register_spawn("g","jefe",true) and run.record_defeat("g",61234),"guardian")
	elif end == "timeout":
		check(run.advance(entry.timeLimitMs),"deadline")
	else:
		check(run.abandon(61234,end),"abandon")
	var result := run.result()
	var saved := result.duplicate(true)
	var proof := {"kind":"rift","id":result.receiptId,"source":result.source,
		"income":true,"loot":true,"complete":true,"pendingItem":false}
	var row := Report.describe(result,proof)
	if row.is_empty():
		check(false,"terminal projection "+end)
		return
	check(row.cost == entry.stoneCost,"stone cost")
	check(row.duration == ("15:00" if end == "timeout" else "01:01"),"timer")
	if end != "guardian":
		check(not row.won and row.status=="failed" and row.item=="","failure has no final grant")
		return
	check(row.won and row.status=="paid","paid")
	check(Report.describe(result,{}).status=="unknown","missing proof")
	proof.pendingItem = true
	check(Report.describe(result,proof).status=="pending","receipt complete but backpack full")
	proof.pendingItem = false
	proof.loot = false
	check(Report.describe(result,proof).status=="unknown","contradictory receipt")
	proof.complete = false
	check(Report.describe(result,proof).status=="queued","partial")
	proof.id = "another"
	check(Report.describe(result,proof).status=="unknown","foreign receipt")
	check(saved == result and saved == run.result(),"pure projection")
	result.runId = "swapped"
	check(Report.describe(result,proof).is_empty(),"invalid result")

func _navigation(key: String, seed: int) -> void:
	var layout := Generator.generate(key,seed,70,3)
	var view := View.new()
	if not view.configure(layout):
		check(false,"layout "+key)
		view.free()
		return
	var guide := Guide.new()
	guide.bind(layout)
	for back in [false,true]:
		var pos := view.position_for(layout.exit if back else layout.entrance)
		var cell := view.cell_at(pos)
		var caption := guide.caption(cell,pos,back)
		check("~" in caption and guide._steps.has(cell),"path "+key)
		var count := 0
		while cell != guide._goal and guide._steps.has(cell) and count < guide._steps.size():
			var next: Vector2i = guide._steps[cell].next
			check(view.walkable(next) and cell.distance_squared_to(next)==1,"legal step")
			count += 1
			cell = next
		check(cell == guide._goal and count > 0,"arrive")
	view.free()
