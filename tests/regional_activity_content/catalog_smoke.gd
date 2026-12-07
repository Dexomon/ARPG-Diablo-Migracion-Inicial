extends SceneTree
const C := preload("res://scripts/regional_activity_content/catalog.gd")
const R := preload("res://scripts/region_core/region_catalog.gd")
const S := preload("res://scripts/open_world_content/catalog.gd")
const E := preload("res://scripts/regional_event_core/event_catalog.gd")
const A := preload("res://scripts/activities/activity_catalog.gd")
const B := preload("res://scripts/activities/contract_catalog.gd")
const Q := preload("res://scripts/quest_core/quest_catalog.gd")
var tests := 0
var failures := 0
func check(test: bool, label: String) -> void:
	tests += 1
	if not test:
		failures += 1
		if failures <= 30: printerr("FAIL ", label)

func _initialize() -> void:
	var templates := C.list_templates()
	var families := {}
	var ids := {}
	for t in templates:
		check(not ids.has(t.id) and C.get_template(t.id)==t,"template ID")
		ids[t.id]=true
		families[t.family]=families.get(t.family,0)+1
		check(t.title.length()<=32 and t.minDifficultyIndex>=0 and t.minDifficultyIndex<=3,"readable")
	check(templates.size()==12 and families.size()==6,"six families")
	for family in C.FAMILIES: check(families.get(family,0)==2,"two variants")
	var candidates := 0
	var selected_cases := 0
	for r in R.list_regions():
		for seed_value in [0,42,713,4294967295]:
			for diff in range(4):
				var level: int = r.minLevel if diff%2==0 else r.maxLevel
				var rows := C.list_for_zone(r.zoneId,seed_value,level,diff)
				selected_cases+=1
				check(not rows.is_empty() and rows.size()<=24,"bounded candidate pool")
				var known := {}
				for row in rows:
					candidates+=1
					var site:=S.get_site(row.siteId)
					var t:=C.get_template(row.templateId)
					check(not known.has(row.id) and row.id=="regional/%s/%s"%[t.id,site.id],"unique identity")
					known[row.id]=true
					check(row.version==C.VERSION and row.zoneId==r.zoneId and row.level==level and row.seed==seed_value and row.difficultyIndex==diff,"context")
					check(site.zoneId==r.zoneId and site.kind==t.siteKind and row.siteName==site.name,"real site")
					check(row.minLevel==r.minLevel and level>=row.minLevel and diff>=row.minDifficultyIndex,"requirements")
					check(row.steps.size()>=1 and row.steps.size()<=3 and row.primaryObjectiveId==row.steps[0].id,"one primary")
					var steps:Dictionary={}
					for step in row.steps:
						check(not steps.has(step.id) and step.count>=1 and step.count<=8 and step.timeoutSeconds>=1 and step.timeoutSeconds<=120,"bounded objective")
						steps[step.id]=true
						check(step.targetId==site.id and step.kind in ["inspect","defeat","rescue","interact"] and not step.text.is_empty(),"objective reference")
						check(step.archetype=="" or (step.kind=="defeat" and step.archetype in r.enemyArchetypes),"real target")
					if row.eventId!="":
						var event:=E.get_event(row.eventId)
						check(row.source=="existing-event" and r.zoneId in event.zoneIds and event.phases.size()==row.steps.size(),"exact event reference")
						for i in range(event.phases.size()):
							var p:Dictionary=event.phases[i]
							var s:Dictionary=row.steps[i]
							check(p.id==s.id and p.kind==s.kind and p.targetCount==s.count and p.timeoutSeconds==s.timeoutSeconds,"same authority phase")
					else: check(row.source=="proposal" and row.capability=="proposal/"+t.id,"candidate requires capability")
					if row.family=="elite": check(r.actIndex>0 and "élite" in r.enemyArchetypes,"do not appropriate campaign elites")
					check(not row.has("rewardKind") and not row.has("receiptId"),"no reward/receipt authority")
				check(rows==C.list_for_zone(r.zoneId,seed_value,level,diff),"determinism")
				if diff==3 and seed_value==42:
					check(C.get_candidate(r.zoneId,seed_value,level,diff,rows[0].id)==rows[0],"lookup")
	var a:=C.list_for_zone("f0",42,1,3)
	var b:=C.list_for_zone("f0",713,1,3)
	check(a!=b,"seed order/context changes")
	var copy:=a.duplicate(true)
	a[0].steps[0].text="mutation"
	check(copy==C.list_for_zone("f0",42,1,3),"copy isolation")
	templates[0].title="mutation"
	check(C.get_template("trail-hunt").title!="mutation","template copy")
	for zone in ["","town","i0","f5","bogus"]: check(C.list_for_zone(zone,0,1,0).is_empty(),"unsupported")
	for seed_value in [-1,4294967296]: check(C.list_for_zone("f0",seed_value,1,0).is_empty(),"bad seed")
	for level in [0,15,71]: check(C.list_for_zone("f0",0,level,0).is_empty(),"band")
	for diff in [-1,4,23]: check(C.list_for_zone("f0",0,1,diff).is_empty(),"basic difficulties only")
	check(C.get_candidate("f0",42,1,0,"unknown").is_empty() and C.get_template("bad").is_empty(),"unknown IDs")
	seed(153)
	var first:=randi()
	var next:=randi()
	seed(153)
	check(randi()==first,"RNG baseline")
	C.list_for_zone("f0",42,1,3)
	check(randi()==next,"global RNG untouched")
	check(A.list_types().size()==3 and B.generate_offers(42,"board",1).size()==5 and Q.validate_catalog(),"existing authorities")
	print("REGIONAL_ACTIVITY_CATALOG ",tests-failures,"/",tests," | ",selected_cases," projections | ",candidates," candidates | ",failures," failures")
	quit(0 if failures==0 else 1)
