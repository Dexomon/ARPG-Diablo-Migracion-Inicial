extends SceneTree
const Enemy = preload("res://scripts/enemy.gd")
const Catalog = preload("res://scripts/encounter_core/creature_catalog.gd")
const Registry = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")

func _initialize():
	call_deferred("run")

func run():
	var registry := Registry.new()
	var failures := []
	var instances := 0
	for creature in Catalog.list_creatures():
		for lod in [0,1]:
			var expected := registry.resolve(creature.id,lod)
			if expected.is_empty() or not str(expected.resourcePath).contains("/edran_creatures_v2/"): continue
			var enemy := Enemy.new()
			enemy.creature_content = creature.duplicate(true)
			enemy.creature_content.creatureId = creature.id
			enemy.set_meta("region_spawn_id","qa/roam/1" if lod else "qa/1")
			root.add_child(enemy)
			if enemy.visual.model == null or enemy.visual.model.scene_file_path != expected.resourcePath:
				failures.append([creature.id,lod])
			instances += 1
			enemy.free()
	print("Instancias con arte 049A: ",instances,"; discrepancias: ",failures)
	quit(int(instances == 0 or not failures.is_empty()))
