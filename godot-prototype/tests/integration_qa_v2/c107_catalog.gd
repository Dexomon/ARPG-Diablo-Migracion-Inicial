extends SceneTree
const Catalog = preload("res://scripts/integration_c/c107_catalog.gd")
const Combat = preload("res://scripts/integration/combat_bridge.gd")
var errors := 0
var visits := 0

func check(ok: bool, why: String) -> void:
	if not ok:
		errors += 1
		push_error(why)

func _initialize() -> void:
	var battle := Combat.new()
	var rows := Catalog.catalog()
	if rows.size()!=15 or not battle.enable():
		push_error("Assembled manifest and Balance required")
		quit(1)
		return
	check(not Catalog._assets("unknown"),"unknown biome")
	check(Catalog.inspect("unknown","hub/act-0",0,70,0).is_empty(),"unknown entry")
	for row in rows:
		var id: String = row.variantId
		check(not row.promoted,"unreviewed")
		check(row.reason==("relic_protocol" if row.objective=="relic" else "native_smoke_pending"),"catalog reason "+id)
		check(Catalog.inspect(id,"hub/act-9",0,70,0).is_empty(),"origin")
		check(Catalog.inspect(id,row.origin,0,row.minLevel-1,0).is_empty(),"level")
		check(Catalog.inspect(id,row.origin,0,70,4).is_empty(),"difficulty")
		var bad := row.duplicate(true)
		bad.returnZone = "unknown"
		check(Catalog._row(bad).is_empty(),"return")
		for i in 30:
			var seed := i if i<29 else 4294967295
			var level: int = row.minLevel if i%2==0 else 70
			var result := Catalog.prepare(id,row.origin,seed,level,seed%4,"qa-"+str(seed),battle)
			if result.is_empty():
				check(false,"missing visit "+id)
				continue
			check(result.reason==row.reason and not result.projected,"expected fallback "+id)
			check(result.layout==result.run.snapshot().layout and result.layout.version==Catalog.Bridge.Generator.VERSION,"real V1")
			check(result.profiles.size()==result.layout.spawns.size(),"Balance population")
			visits += 1
	check(visits==450,"complete matrix")
	print("107C visits ",visits," failures ",errors)
	quit(1 if errors else 0)
