extends SceneTree
const O:=preload("res://scripts/campaign_encounter_core/overlay.gd")
const C:=preload("res://scripts/campaign_encounter_core/catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
const V:=preload("res://scripts/region_core/region_validator.gd")
const R:=preload("res://scripts/region_core/region_catalog.gd")
const Creatures:=preload("res://scripts/encounter_core/creature_catalog.gd")
const Campaign:=preload("res://scripts/campaign_core/campaign_catalog.gd")
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok: fails+=1;printerr("FAIL ",msg)
func _initialize()->void: call_deferred("run")
func auth(zone:String)->Dictionary:
	var enabled:Array[String]=[]
	for row in C.list_for_zone(zone): enabled.append(row.creatureId)
	return {"characterId":"hero-A","activeCharacterId":"hero-A","campaignId":"story-1","activeCampaignId":"story-1","objectiveId":"camp-0-elites","progress":0,"revision":0,"bindings":[],"unavailableBaseIds":[],"blockedCells":[],"enabledCreatureIds":enabled,"defeatReceipts":{}}
func proof(l:Dictionary,p:Dictionary,i:int)->Dictionary:
	return {"characterId":"hero-A","campaignId":"story-1","encounterId":p.encounterId,"baseSpawnId":p.baseSpawnId,"creatureId":p.creatureId,"receiptId":"receipt/"+str(i),"zoneId":l.zoneId,"archetype":"élite","seed":l.seed,"level":l.level}
func run()->void:
	var maps:=0
	var eligible:=0
	for obj in Campaign.objectives(0):
		if obj.id==O.OBJECTIVE: check(obj.count==3 and obj.targetId=="élite","objective")
	for r in R.list_regions():
		if r.actIndex!=0: continue
		check(Creatures.list_for_zone(r.zoneId,"élite").is_empty() and C.list_for_zone(r.zoneId).size()>0,"v1 unchanged/context permitted")
		for seed_ in [0,1,713,4294967295]:
			for d in range(4):
				var l:=G.generate(r.zoneId,seed_,r.minLevel,d)
				var copy:=l.duplicate(true)
				var a:=auth(r.zoneId)
				var prev:=a.duplicate(true)
				var q:=O.quote(l,a)
				check(q.allowed and q.placements.size()==3 and q.omitted.is_empty(),"3 slots")
				check(O.quote(l,a)==q and l==copy and a==prev,"determinism/immutable")
				maps+=1
				var ids:Dictionary={};var base_ids:Dictionary={}
				for p in q.placements:
					check(not ids.has(p.encounterId) and not base_ids.has(p.baseSpawnId),"unique")
					ids[p.encounterId]=true;base_ids[p.baseSpawnId]=true
					var base:Dictionary={}
					for s in l.spawns:
						if s.id==p.baseSpawnId: base=s
					check(not base.is_empty() and base.archetype!="jefe" and p.archetype=="élite" and not C.get_elite(r.zoneId,p.creatureId).is_empty(),"replacement")
					eligible+=1
				var bound:=O.bind(l,q,a)
				check(bound.bindings.size()==3 and bound.revision==1 and a==prev,"bind")
				check(O.bind(l,q,bound).is_empty(),"stale quote")
				var next:=O.quote(l,bound)
				check(next.placements==q.placements,"same reservation")
				var forged:=proof(l,q.placements[0],0);forged.archetype="normal"
				check(O.record_defeat(l,bound,forged).is_empty(),"normal rejected")
				for i in range(3):
					var evidence:=proof(l,q.placements[i],i)
					var updated:=O.record_defeat(l,bound,evidence)
					check(not updated.is_empty() and updated.progress==i+1,"verified claim")
					check(O.record_defeat(l,updated,evidence)==updated,"idempotent")
					var bad:=evidence.duplicate(true);bad.receiptId="different"
					check(O.record_defeat(l,updated,bad).is_empty(),"duplicate encounter")
					bad=evidence.duplicate(true);bad.characterId="hero-B"
					check(O.record_defeat(l,updated,bad).is_empty(),"foreign profile")
					bound=updated
					check(O.quote(l,bound).placements.size()==2-i,"revisit no respawn")
				check(not O.quote(l,bound).allowed,"complete")
				var b:=a.duplicate(true);b.enabledCreatureIds=[]
				check(not O.quote(l,b).allowed,"no family")
				b=a.duplicate(true);b.objectiveId="camp-0-boss"
				check(not O.quote(l,b).allowed,"inactive")
				b=a.duplicate(true);b.activeCharacterId="other"
				check(O.quote(l,b).is_empty(),"isolate")
				b=a.duplicate(true);b.activeCampaignId="other"
				check(O.quote(l,b).is_empty(),"campaign isolation")
				b=a.duplicate(true);b.progress=1
				check(O.quote(l,b).is_empty(),"progress proof required")
				b=a.duplicate(true)
				for s in l.spawns: b.unavailableBaseIds.append(s.id)
				check(not O.quote(l,b).allowed,"no living members")
				check(V.validate(l),"layout unchanged")
	check(O.encounter_ids("a/b","c")!=O.encounter_ids("a","b/c"),"unambiguous")
	var l:=G.generate("f0",713,1,0)
	var a:=auth("f0");var q:=O.quote(l,a)
	var b:=O.bind(l,q,a)
	var other:=G.generate("c0",713,1,0)
	b.enabledCreatureIds=auth("c0").enabledCreatureIds
	check(not O.quote(other,b).allowed,"bound elsewhere no duplicates")
	b.bindings.append(b.bindings[0]);check(O.quote(other,b).is_empty(),"duplicate")
	b=O.bind(l,q,a);b.bindings[1].baseSpawnId=b.bindings[0].baseSpawnId
	check(O.quote(l,b).is_empty(),"duplicate base")
	b=O.bind(l,q,a);b.bindings[0].receiptId="fake";b.progress=1
	check(O.quote(l,b).is_empty(),"forged claim")
	b=a.duplicate(true);b.blockedCells=[{"x":l.spawns[0].x,"y":l.spawns[0].y}]
	var blocked:=O.quote(l,b)
	for p in blocked.placements: check(p.baseSpawnId!=l.spawns[0].id,"NPC clearance")
	print("CAMPAIGN_OVERLAY: ",checks-fails,"/",checks," | ",maps," maps | ",eligible," replacements")
	quit(int(fails>0))
