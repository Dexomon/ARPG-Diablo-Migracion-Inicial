extends RefCounted
const Bundle = preload("res://scripts/world_v2/minimal_import_bundle/bundle.gd")
const STAGES := ["dependencies","geometry","population","services","activities","save_compatibility","visual_playtest"]
const PRESERVE := {
	"scripts/activities/activity_rules.gd":"verify_region_location",
	"scripts/world_v2/integration_fixtures/world_fixture.gd":"verify_density_expansion"
}

static func review(root: String, act: int) -> Dictionary:
	var diff := Bundle.compare(act,root)
	if diff.is_empty(): return {}
	var checks := []
	for file in diff.conflicts:
		checks.append({"path":file,"reason":PRESERVE.get(file,"manual_review"),
			"observed":FileAccess.get_sha256(root.path_join(file))})
	var steps := []
	for stage in STAGES:
		var state := "pending"
		if stage=="dependencies":
			state="review" if not checks.is_empty() or not diff.missing.is_empty() else "matched"
		steps.append({"stage":stage,"status":state})
	return {"act":act,"entry":diff.entry,"steps":steps,"review":checks,"missing":diff.missing,
		"matched":diff.reuse.size(),"automaticImportAllowed":false,"runtimeEnabled":false}

# Run only in a test tree with the destination's scripts, without replacing
# a differing dependency. The result describes one sample, not act acceptance.
static func sample(act: int) -> Dictionary:
	if act<1 or act>5: return {}
	var spec: Dictionary=Bundle.snapshot().acts[act-1]
	if not ResourceLoader.exists("res://"+spec.entry): return {}
	var provider := load("res://"+spec.entry)
	var result: Dictionary=provider.call(spec.method,spec.zone,42,int(spec.level),0)
	if not result.get("ok",false) or result.get("runtimeEnabled",true): return {}
	var count: int=result.newMemberCount if act==1 else result.members.size()
	return {"zone":spec.zone,"act":act,"members":count,"runtimeEnabled":false}
