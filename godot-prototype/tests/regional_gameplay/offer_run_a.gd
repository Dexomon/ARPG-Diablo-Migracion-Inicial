extends SceneTree
const Run = preload("res://scripts/integration/regional/offer_run_a.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Offers = preload("res://scripts/regional_activity_content/offers.gd")
const Catalog = preload("res://scripts/regional_activity_content/catalog.gd")
var errors := 0
var checks := 0
var covered := {}

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(message)

func _initialize() -> void:
	var layouts := 0
	for zone in Regions.list_regions():
		for difficulty in [0,1,2,3]:
			var layout := Generator.generate(zone.zoneId,713,zone.minLevel,difficulty)
			check(not layout.is_empty(),zone.zoneId)
			if layout.is_empty(): continue
			layouts += 1
			var alive := []
			var types := {}
			for s in layout.spawns:
				if s.archetype in ["jefe","jefe de acto"]: continue
				types[s.id] = s.archetype
				if alive.size() < 48: alive.append(s.id)
			var authority := {"visitId":"qa/713","revision":4,"characterLevel":zone.minLevel,
				"siteAvailability":{},"capabilities":[],"blockedSiteIds":[],
				"excludedCandidateIds":[],"recentTemplateIds":[]}
			for site in Sites.list_for_zone(zone.zoneId):
				authority.siteAvailability[site.id] = alive
			var empty := Offers.select(layout,authority)
			check(not empty.is_empty() and empty.offers.is_empty(),"no capability "+zone.zoneId)
			for t in Catalog.list_templates():
				if t.eventSuffix != "" or covered.has(t.id): continue
				authority.capabilities = ["proposal/"+t.id]
				var selection := Offers.select(layout,authority)
				if selection.is_empty() or selection.offers.is_empty(): continue
				check(difficulty >= t.minDifficultyIndex,"difficulty")
				_exercise(layout,authority,selection,types)
				covered[t.id] = true
	print("Regional proposals layouts=",layouts," covered=",covered.keys()," checks=",checks," errors=",errors)
	quit(0 if errors == 0 and covered.size() == 7 and layouts == 140 else 1)

func _exercise(layout: Dictionary, auth: Dictionary, sel: Dictionary, types: Dictionary) -> void:
	var offer: String = sel.offers[0].offerId
	var row: Dictionary = sel.offers[0].candidate
	var targets := {}
	for step in row.steps:
		var ids := []
		if step.kind == "defeat":
			for id in auth.siteAvailability[row.siteId]:
				if step.archetype == "" or types[id] == step.archetype: ids.append(id)
				if ids.size() == step.count: break
		elif step.kind == "interact":
			ids.append(row.siteId)
		else:
			for i in step.count: ids.append(step.id+str(i))
		targets[step.id] = ids
	var run := Run.new()
	var changed := sel.duplicate(true)
	changed.offers[0].candidate.steps[0].timeoutSeconds += 1
	check(not run.start(layout,auth,changed,offer,targets),"altered clock")
	for step in row.steps:
		if step.count > 1:
			var repeated := targets.duplicate(true)
			repeated[step.id][1] = repeated[step.id][0]
			check(not run.start(layout,auth,sel,offer,repeated),"repeated reservation")
		if step.kind == "defeat":
			var foreign := targets.duplicate(true)
			foreign[step.id][0] = "absent"
			check(not run.start(layout,auth,sel,offer,foreign),"unavailable spawn")
			if step.archetype != "":
				for id in auth.siteAvailability[row.siteId]:
					if types[id] == step.archetype: continue
					foreign[step.id][0] = id
					check(not run.start(layout,auth,sel,offer,foreign),"wrong archetype")
					break
	var stale := auth.duplicate(true)
	stale.revision += 1
	check(not run.start(layout,stale,sel,offer,targets),"stale")
	stale = auth.duplicate(true)
	stale.blockedSiteIds.append(row.siteId)
	check(not run.start(layout,stale,sel,offer,targets),"occupied")
	var bad := targets.duplicate(true)
	bad[row.steps[0].id].clear()
	check(not run.start(layout,auth,sel,offer,bad),"missing")
	var copy := targets.duplicate(true)
	check(run.start(layout,auth,sel,offer,copy),"start "+row.templateId)
	if run.snapshot().is_empty(): return
	copy[row.steps[0].id].clear()
	for step in row.steps:
		var ms: int = step.timeoutSeconds * 1000
		var first: String = targets[step.id][0]
		run.set_paused(true)
		run.advance_ms(ms)
		check(not run.record(auth.visitId,4,offer,step.id,step.kind,first),"paused input")
		check(run.snapshot().remainingMs == ms,"clock")
		run.set_paused(false)
		run.advance_ms(ms-1)
		check(not run.record(auth.visitId,4,"other",step.id,step.kind,first),"offer")
		check(not run.record(auth.visitId,4,offer,step.id,"invalid",first),"kind")
		check(not run.record("old",4,offer,step.id,step.kind,first),"visit")
		check(not run.record(auth.visitId,3,offer,step.id,step.kind,first),"revision")
		check(not run.record(auth.visitId,4,offer,step.id,step.kind,"wrong"),"foreign")
		check(not run.record(auth.visitId,4,offer,"other",step.kind,first),"order")
		for id in targets[step.id]:
			check(run.record(auth.visitId,4,offer,step.id,step.kind,id),"valid")
			check(not run.record(auth.visitId,4,offer,step.id,step.kind,id),"duplicate")
	check(run.snapshot().state == "completed" and not run.cancel("travel"),"terminal")
	for reason in ["timeout","travel","death","exit","abandon","invalidated"]:
		var other := Run.new()
		check(other.start(layout,auth,sel,offer,targets),"restart")
		if reason == "timeout": other.advance_ms(row.steps[0].timeoutSeconds*1000)
		else: check(other.cancel(reason),"cancel")
		check(other.snapshot().state == reason and not other.cancel("travel"),"locked")
