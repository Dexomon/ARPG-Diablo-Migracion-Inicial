extends RefCounted
const Shared = preload("res://scripts/world_v2/act2_adapter/shared_act_adapter.gd")
const Manifest = preload("import_manifest.gd")
const ACT := 2
static func project(zone: String,seed: int,level: int,difficulty: int,from_zone: String="")->Dictionary:
	return Shared.region(ACT,zone,seed,level,difficulty,from_zone)
static func fixture(seed: int,level: int,difficulty: int)->Dictionary:
	return Shared.build(ACT,seed,level,difficulty)
static func import_manifest()->Dictionary:
	return Manifest.DATA.duplicate(true)
