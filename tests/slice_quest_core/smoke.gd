extends SceneTree
const Q := preload("res://scripts/slice_quest_core/catalog.gd")
const Campaign := preload("res://scripts/campaign_core/campaign_catalog.gd")
var checks := 0
var pass_count := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if ok: pass_count += 1
	else: printerr("FAIL ",label)
func _initialize() -> void:
	check(Q.validate_chain(),"canonical refs, DAG and branches")
	check(Q.list_types().size()==9,"nine types")
	check(Q.list_types().filter(func(t): return t.implemented).size()==6,"six represented types")
	check(Q.get_quest("unknown").is_empty() and Q.list_for_zone("x").is_empty(),"unknown")
	var q := Q.get_quest("slice-first-return")
	check(q.steps.size()==Campaign.objectives(0).size(),"all main steps")
	for i in range(q.steps.size()):
		check(q.steps[i].referenceId==Campaign.objectives(0)[i].id,"same authority")
	var a := {"characterId":"p1","activeCharacterId":"p1","completedQuestIds":[],"completedCampaignIds":[],"discoveredSiteIds":[],"visibleStepIds":[],"choices":{}}
	var all := {}
	for z in ["town","i0","i1","i2","i3","f0","c0","r0","l0"]:
		for row in Q.list_for_zone(z):
			check(z in row.zoneIds,"zone reference")
			all[row.id]=row
	check(all.size()==5,"five missions")
	for row in all.values():
		for s in row.steps:
			check(Q.describe_step(row.id,s.id).is_empty(),"no authority")
			check(Q.describe_step(row.id,s.id,a).is_empty(),"hidden by default")
			a.visibleStepIds.append(row.id+"/"+s.id)
		a.completedQuestIds.append(row.id)
	a.completedCampaignIds=["camp-0-brief","camp-0-field"]
	for row in all.values():
		for s in row.steps:
			var expected: bool = row.discoverySiteId.is_empty() and s.requiresChoice.is_empty()
			check(not Q.describe_step(row.id,s.id,a).is_empty()==expected,"gated step")
	var r := Q.describe_step(Q.TRACE_QUEST,Q.TRACE_STEP,a)
	check(r.choices.size()==2,"choice available")
	r.choices[0].label="tampered"
	check(Q.describe_step(Q.TRACE_QUEST,Q.TRACE_STEP,a).choices[0].label!="tampered","deep copy")
	for choice in Q.TRACE_CHOICES:
		a.choices[Q.TRACE_QUEST]=choice
		check(not Q.describe_step(Q.TRACE_QUEST,"archive",a).is_empty()==(choice=="preserve"),"archive branch")
		check(not Q.describe_step(Q.TRACE_QUEST,"board",a).is_empty()==(choice=="share"),"board branch")
		check(not Q.describe_step(Q.TRACE_QUEST,Q.TRACE_STEP,a).has("choices"),"choice spent")
	a.choices.clear()
	a.discoveredSiteIds=["site/f0/secret"]
	check(not Q.describe_step("slice-hidden-mark","inspect",a).is_empty(),"secret discovered")
	a.completedQuestIds=[]
	check(Q.describe_step(Q.TRACE_QUEST,Q.TRACE_STEP,a).is_empty(),"prerequisite")
	a.completedCampaignIds=[]
	check(Q.describe_step("slice-hidden-mark","inspect",a).is_empty(),"campaign prerequisite")
	a.activeCharacterId="p2"
	check(Q.describe_step("slice-first-return","camp-0-arrival",a).is_empty(),"foreign profile")
	a.activeCharacterId="p1"
	a.visibleStepIds.append(a.visibleStepIds[0])
	check(Q.describe_step("slice-first-return","camp-0-arrival",a).is_empty(),"duplicate visibility")
	q.steps[0].journal="tampered"
	check(Q.get_quest(q.id).steps[0].journal!="tampered","catalog defensive")
	print("SLICE_QUEST: %d/%d"%[pass_count,checks])
	quit(0 if pass_count==checks else 1)
