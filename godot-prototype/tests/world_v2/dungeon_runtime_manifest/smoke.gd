extends SceneTree
const Manifest = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Bridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
const Combat = preload("res://scripts/integration/combat_bridge.gd")
const Run = preload("res://scripts/dungeons/dungeon_run.gd")
const View = preload("res://scripts/world/dungeon_view.gd")
var checks := 0
var errors := 0
var prepared_count := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(message)

func _reject(layout: Dictionary, reason: String) -> void:
	var view := View.new()
	var run := Run.new()
	check(not view.configure(layout) and view.map_snapshot().is_empty(),reason+" View")
	check(not run.configure(layout,"rejected") and run.snapshot().is_empty(),reason+" Run")
	view.free()

func _exercise(row: Dictionary, battle: Variant) -> void:
	var id: String = row.variantId
	var level: int = row.minLevel
	var c := Manifest.generate(id,42,level,2)
	check(not c.is_empty(),id)
	if c.is_empty():
		return
	var accepted := Manifest.import_preview(c,id,42,level,2)
	check(accepted==c and not c.runtimeEnabled,"exact preview")
	check(Manifest.generate(id,-1,level,2).is_empty(),"negative seed")
	check(Manifest.canonical(id,42,level-1,2).is_empty(),"below regional level")
	check(Manifest.generate(id,4294967296,level,2).is_empty(),"oversized seed")
	check(Manifest.generate(id,42,71,2).is_empty(),"level")
	check(Manifest.generate(id,42,level,4).is_empty(),"difficulty")
	check(Manifest.import_preview(c,id,43,level,2).is_empty(),"other seed")
	check(Manifest.import_preview(c,id,42,level,1).is_empty(),"other difficulty")
	_reject(c.layout,"preview")
	var forged: Dictionary = c.layout.duplicate(true)
	forged.version = Bridge.Generator.VERSION
	_reject(forged,"retagged")
	var canonical := Manifest.canonical(id,42,level,2)
	check(not canonical.is_empty() and canonical.tiles!=c.layout.tiles,"canonical source")
	var pristine := c.duplicate(true)
	c.layout.spawns[0].level = float(c.layout.spawns[0].level)
	check(Manifest.import_preview(c,id,42,level,2).is_empty(),"numeric type")
	c.layout.tiles[0][0] = 0
	check(accepted==pristine,"no alias")
	check(Manifest.import_preview(c,id,42,level,2).is_empty(),"broken border")
	var run := Run.new()
	var view := View.new()
	check(run.configure(canonical,id) and view.configure(canonical),"V1 consumers")
	check(Manifest.consumers_match(id,42,level,2,canonical,run.snapshot(),view.map_snapshot()),"handshake")
	check(not Manifest.consumers_match(id,42,level,2,canonical,run.snapshot(),pristine.layout),"mixed versions")
	check(run.record_defeat(canonical.spawns[0].id),"first defeat")
	check(not Manifest.consumers_match(id,42,level,2,canonical,run.snapshot(),view.map_snapshot()),"live state")
	view.free()
	if not battle.ready():
		return
	var prepared := Bridge.prepare(row.activityId,42,level,2,id,battle)
	check(not prepared.is_empty(),"bridge "+id)
	if prepared.is_empty():
		return
	var mounted := View.new()
	check(mounted.configure(prepared.layout),"view accepts Bridge")
	check(Manifest.consumers_match(id,42,level,2,prepared.layout,prepared.run.snapshot(),mounted.map_snapshot()),"real bridge")
	check(prepared.profiles.size()==canonical.spawns.size(),"profile count")
	for spawn in canonical.spawns:
		check(prepared.profiles.has(spawn.id),"profile "+spawn.id)
	mounted.free()
	prepared_count += 1

func _initialize() -> void:
	var doc := Manifest.catalog()
	check(Manifest.validate_catalog(doc) and doc.variants.size()==15,"registry")
	if doc.is_empty():
		quit(1)
		return
	var battle := Combat.new()
	if not battle.enable():
		print("SKIP Bridge.prepare: assembled Balance not found or invalid")
		check("--require-balance" not in OS.get_cmdline_user_args(),"missing Balance")
	for row in doc.variants:
		_exercise(row,battle)
	if battle.ready():
		check(prepared_count==15,"all consumers")
	doc.variants[0] = doc.variants[1].duplicate(true)
	check(not Manifest.validate_catalog(doc),"duplicated variant")
	doc = Manifest.catalog()
	doc.variants.pop_back()
	check(not Manifest.validate_catalog(doc),"incomplete")
	doc = Manifest.catalog()
	doc.runtimeEnabled = true
	check(not Manifest.validate_catalog(doc),"activation")
	check(Manifest.generate("dungeon-variant/5/crypt",42,70,2).is_empty(),"unknown")
	print("152B checks=",checks," errors=",errors," Bridge.prepare=",prepared_count)
	quit(1 if errors else 0)
