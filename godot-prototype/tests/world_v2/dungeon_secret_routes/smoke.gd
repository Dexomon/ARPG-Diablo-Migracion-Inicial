extends SceneTree
const Secrets = preload("res://scripts/world_v2/dungeon_secret_routes/dungeon_secret_routes.gd")
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Data = preload("res://scripts/world_v2/dungeon_layout_variants/layout_data.gd")
func _initialize()->void:
	for row in Data.DATA:
		for seed in range(10):
			var c:=Layouts.generate(row.id,seed,row.minLevel,1)
			if c.is_empty() or not Secrets.project(c,{}).is_empty():
				quit(1)
				return
			var e: Dictionary={"characterId":"fixture","activeCharacterId":"fixture","accessConfirmed":true,"variantId":row.id,"seed":seed,"level":row.minLevel,"difficultyIndex":1,"clueConfirmed":true,"discoveryConfirmed":true}
			var before:=c.duplicate(true)
			var p:=Secrets.project(c,e)
			if c!=before or not Secrets.project(c,e,[c.layout.entrance]).is_empty():
				quit(1)
				return
			if not p.is_empty() and (p.route.front()!=c.layout.entrance or p.returnRoute.back()!=c.layout.entrance or p.runtimeEnabled):
				quit(1)
				return
			e.discoveryConfirmed=false
			if not Secrets.project(c,e).is_empty():
				quit(1)
				return
	print("092B candidate smoke OK")
	quit(0)
