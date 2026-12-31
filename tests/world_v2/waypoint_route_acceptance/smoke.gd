extends SceneTree
const Acceptance = preload("res://scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
var cases := 0
var searches := 0
var layouts := 0
var accepted := 0

func _initialize()->void:
	var started := Time.get_ticks_msec()
	# Patrols from 088C occupy additional cells. Frozen references generated
	# with the pre-171B route implementation (38d3a8f9) on each population.
	var density=Fixture.new().get_script().get_script_constant_map().get("Density")
	var variant:="original"
	if density!=null:
		variant="patrols" if density.get_script_constant_map().has("PATROL_FRACTION") else "expanded"
	var file := "res://tests/world_v2/waypoint_route_acceptance/%s.json"%variant
	var reference: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(file))
	if reference.size()!=40:
		quit(1)
		return
	for z in World.list_regions()+World.list_hubs():
		var level: int=z.actIndex*14+1
		var context := {z.id:{"level":level,"difficultyIndex":2}}
		var a := Acceptance.project(z.id,7,level,context,[z.id],[],[])
		if JSON.stringify(a).sha256_text()!=reference.get(z.id):
			printerr("095B parity ",z.id," ",variant)
			quit(1)
			return
	print("171B parity ",variant," 40/40")
	for z in World.list_regions():
		for seed in range(30):
			if not _case(z,seed):
				printerr("095B ",z.id,"/",seed)
				quit(1)
				return
	print("095B candidate smoke OK cases=",cases," layouts=",layouts," searches=",searches,
		" accepted=",accepted," blocked=",cases," ms=",Time.get_ticks_msec()-started)
	quit(0 if cases==1050 and layouts==cases and searches<=cases and accepted>0 else 1)

func _case(z: Dictionary, seed: int) -> bool:
	var level: int=z.actIndex*14+1
	var ctx := {z.id:{"level":level,"difficultyIndex":seed%4}}
	var trial := Acceptance.probe(z.id,seed,level,ctx)
	if trial.is_empty() or trial.occupied!=Acceptance._fail("waypoint_occupied"): return false
	layouts+=trial.stats.layouts
	searches+=trial.stats.searches
	cases+=1
	var a: Dictionary=trial.normal
	if not a.ok: return a.reason in ["no_clear_contact","entry_path","return_path"]
	accepted+=1
	return not a.travelAllowed and not a.confirmedDiscovered and not a.v2CapabilityConfirmed and a.legacyDestinationSupported==(z.kind=="field")
