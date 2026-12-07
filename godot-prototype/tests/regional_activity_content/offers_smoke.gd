extends SceneTree
const C := preload("res://scripts/regional_activity_content/catalog.gd")
const O := preload("res://scripts/regional_activity_content/offers.gd")
const R := preload("res://scripts/region_core/region_catalog.gd")
const G := preload("res://scripts/region_core/region_generator.gd")
const S := preload("res://scripts/open_world_content/catalog.gd")
const P := preload("res://scripts/open_world_content/planner.gd")
const E := preload("res://scripts/regional_event_core/event_state.gd")
var checks:=0
var failed:=0
var selected_count:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=40: printerr("FAIL ",label)
func model(layout:Dictionary, all_caps:bool=false)->Dictionary:
	var caps:Array=["event/roaming","event/clear","event/defend","event/relic"]
	if all_caps:
		for t in C.list_templates():
			var key:String="event/"+t.eventSuffix if t.eventSuffix!="" else "proposal/"+t.id
			if not key in caps: caps.append(key)
	var available:Dictionary={}
	# Synthetic QA evidence: actual placed sites and canonical non-boss base
	# IDs, restricted to distance <=12 cells (not real scene actors).
	for p in P.plan(layout,S.list_for_zone(layout.zoneId)):
		var ids:Array=[]
		for spawn in layout.spawns:
			if spawn.archetype not in ["jefe","jefe de acto"] and absi(spawn.x-p.x)+absi(spawn.y-p.y)<=12:
				ids.append(spawn.id)
		available[p.siteId]=ids
	return {"visitId":"qa/"+layout.zoneId,"revision":7,"characterLevel":layout.level,
		"siteAvailability":available,"capabilities":caps,"blockedSiteIds":[],
		"excludedCandidateIds":[],"recentTemplateIds":[]}

func check_projection(layout:Dictionary,a:Dictionary)->void:
	var s:=O.select(layout,a)
	check(not s.is_empty() and s.offers.size()<=6,"valid bounded projection")
	if s.is_empty(): return
	check(s.visitId==a.visitId and s.revision==a.revision and s.zoneId==layout.zoneId,"context")
	var family:Dictionary={}
	var site:Dictionary={}
	var ids:Dictionary={}
	for offer in s.offers:
		selected_count+=1
		var row:Dictionary=offer.candidate
		check(not family.has(row.family) and not site.has(row.siteId) and not ids.has(offer.offerId),"diversity")
		family[row.family]=true
		site[row.siteId]=true
		ids[offer.offerId]=true
		check(row.capability in a.capabilities and a.siteAvailability.has(row.siteId),"available")
		check(row.siteId not in a.blockedSiteIds and row.id not in a.excludedCandidateIds and row.templateId not in a.recentTemplateIds,"excluded")
		check(row==C.get_candidate(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,row.id),"canonical candidate")
		var demand:=0
		for step in row.steps:
			if step.kind=="defeat": demand+=step.count
		check(demand<=a.siteAvailability[row.siteId].size(),"enough distinct bases")
		for step in row.steps:
			if step.archetype!="":
				var match_count:=0
				for spawn in layout.spawns:
					if spawn.id in a.siteAvailability[row.siteId] and spawn.archetype==step.archetype: match_count+=1
				check(match_count>=step.count,"required archetypes")
		for i in range(row.steps.size()):
			var phase:Dictionary=row.steps[i]
			var view:=O.objective_view(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,row.id,phase.id,phase.count-1)
			check(view.primary==phase and view.progress==phase.count-1 and view.chain.size()==row.steps.size(),"one primary objective")
			check(view.chain[i].after==("" if i==0 else row.steps[i-1].id) and view.nextObjectiveId==("" if i+1==row.steps.size() else row.steps[i+1].id),"chain order")
		if row.eventId!="":
			var state:=E.empty(row.eventId,a.visitId,row.siteId)
			check(not state.is_empty() and state.phaseIndex==0 and state.progress==0,"existing EventState compatible")
	check(O.validate_selection(layout,a,s),"canonical selection")
	var changed:=a.duplicate(true);changed.revision+=1
	var fresh:=O.select(layout,changed)
	check(fresh.offers==s.offers and not O.validate_selection(layout,changed,s),"revision stale, no reorder")
	var permuted:=a.duplicate(true)
	permuted.capabilities.reverse()
	for key in permuted.siteAvailability: permuted.siteAvailability[key].reverse()
	check(O.select(layout,permuted)==s,"input order independent")
	if not s.offers.is_empty():
		var row:Dictionary=s.offers[0].candidate
		var block:=a.duplicate(true);block.blockedSiteIds.append(row.siteId)
		for other in O.select(layout,block).offers: check(other.candidate.siteId!=row.siteId,"site block")
		var exclude:=a.duplicate(true);exclude.excludedCandidateIds.append(row.id)
		for other in O.select(layout,exclude).offers: check(other.candidate.id!=row.id,"candidate exclusion")
		var history:=a.duplicate(true);history.recentTemplateIds.append(row.templateId)
		for other in O.select(layout,history).offers: check(other.candidate.templateId!=row.templateId,"recent variation exclusion")
		var altered:=s.duplicate(true);altered.offers[0].candidate.steps[0].count+=1
		check(not O.validate_selection(layout,a,altered),"tampered count")
		altered=s.duplicate(true);altered.offers[0].candidate.seed=float(layout.seed)
		check(not O.validate_selection(layout,a,altered),"strict number")
		check(O.objective_view(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,row.id,"unknown",0).is_empty(),"bad phase")
		check(O.objective_view(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,row.id,row.steps[0].id,row.steps[0].count+1).is_empty(),"bad progress")
		var copy:=s.duplicate(true);s.offers[0].candidate.title="bad"
		check(O.select(layout,a)==copy,"copy independence")

func adversarial()->void:
	var m:=G.generate("f1",42,15,3)
	var a:=model(m,true)
	var variants:Array=[]
	var b:=a.duplicate(true);b.revision=7.0;variants.append(b)
	b=a.duplicate(true);b.characterLevel=0;variants.append(b)
	b=a.duplicate(true);b.visitId="";variants.append(b)
	b=a.duplicate(true);b.siteAvailability["site/f0/camp"]=[];variants.append(b)
	b=a.duplicate(true);b.capabilities.append("unknown");variants.append(b)
	b=a.duplicate(true);b.blockedSiteIds=["site/f1/camp","site/f1/camp"];variants.append(b)
	b=a.duplicate(true);b.recentTemplateIds=["bad"];variants.append(b)
	b=a.duplicate(true);b.excludedCandidateIds=["bogus"];variants.append(b)
	b=a.duplicate(true);b.siteAvailability["site/f1/camp"]=["not-a-spawn"];variants.append(b)
	b=a.duplicate(true);b.siteAvailability["site/f1/camp"]=[m.spawns[0].id,m.spawns[0].id];variants.append(b)
	b=a.duplicate(true);b.siteAvailability["site/f1/camp"]=[];b.siteAvailability["site/f1/camp"].resize(10000);variants.append(b)
	b=a.duplicate(true);b["extra"]=true;variants.append(b)
	for v in variants: check(O.select(m,v).is_empty(),"invalid authority")
	check(O.select(m,a,0).is_empty() and O.select(m,a,7).is_empty(),"limit")
	var t:=m.duplicate(true);t.width=10000000;check(O.select(t,a).is_empty(),"invalid layout")
	b=a.duplicate(true);b.capabilities=[]
	check(O.select(m,b).offers.is_empty(),"no enabled capability")
	b=a.duplicate(true);b.characterLevel=1
	check(O.select(m,b).offers.is_empty(),"underlevel")
	b=a.duplicate(true);b.siteAvailability={}
	check(O.select(m,b).offers.is_empty(),"no placed sites")
	b=a.duplicate(true);b.recentTemplateIds=[]
	for template in C.list_templates(): b.recentTemplateIds.append(template.id)
	check(O.select(m,b).offers.is_empty(),"history exhausted: no repeat fallback")
	b=a.duplicate(true);b.capabilities=["proposal/elite-camp","event/clear"]
	for key in b.siteAvailability: b.siteAvailability[key]=[]
	check(O.select(m,b).offers.is_empty(),"no available enemies")
	var pristine:=O.select(m,a)
	var cycle:Dictionary={};cycle["version"]=cycle
	check(not O.validate_selection(m,a,cycle),"cyclic invalid")
	cycle.clear()
	var other:=a.duplicate(true);other.visitId="qa/another"
	var other_selection:=O.select(m,other)
	for offer in other_selection.offers:
		for old in pristine.offers: check(offer.offerId!=old.offerId,"visit-bound identity")

func fixtures(write_path:String)->void:
	for zone in ["f0","c0","f1"]:
		var r:=R.get_region(zone)
		var layout:=G.generate(zone,42,r.minLevel,3)
		var a:=model(layout,zone=="f1")
		var selection:=O.select(layout,a)
		var path:="regional-offers-%s-42.json"%zone
		var fixture:Dictionary={"inputs":{"zoneId":zone,"seed":42,"level":r.minLevel,"difficultyIndex":3},"authority":a,"selection":selection}
		if write_path!="":
			var file:=FileAccess.open(write_path.path_join(path),FileAccess.WRITE)
			check(file!=null,"write fixture")
			if file!=null: file.store_string(JSON.stringify(fixture,"\t")+"\n");file.close()
		else:
			var raw:=FileAccess.get_file_as_string("res://tests/regional_activity_content/fixtures/"+path)
			check(raw==JSON.stringify(fixture,"\t")+"\n","exact fixture regeneration")
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()==1 and DirAccess.dir_exists_absolute(args[0]):
		fixtures(args[0]);quit(0 if failed==0 else 1);return
	for r in R.list_regions():
		for seed_value in [0,42,713,4294967295]:
			for difficulty in range(4):
				var m:=G.generate(r.zoneId,seed_value,r.minLevel,difficulty)
				check_projection(m,model(m,true))
	adversarial()
	fixtures("")
	print("REGIONAL_OFFERS ",checks-failed,"/",checks," | 560 layouts | ",selected_count," selected | ",failed," failures")
	quit(0 if failed==0 else 1)
