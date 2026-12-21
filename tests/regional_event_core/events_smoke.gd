extends SceneTree
const Cat:=preload("res://scripts/regional_event_core/event_catalog.gd")
const State:=preload("res://scripts/regional_event_core/event_state.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
var checks:=0
var failed:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func authority(s:Dictionary,level:int)->Dictionary:
	return {"eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"level":level,"nowMs":0,"occurrences":{}}
func make_event(s:Dictionary,a:Dictionary,kind:String,count:int,now:int)->Dictionary:
	var phase:Dictionary=Cat.get_event(s.eventId).phases[s.phaseIndex]
	var e:Dictionary={"id":"receipt-"+str(s.revision),"kind":kind,"phaseId":phase.id,"targetId":s.siteId,"count":count,"nowMs":now}
	a.nowMs=now
	a.occurrences[e.id]={"event":e.duplicate(true),"eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"occurrenceId":"occ-"+str(s.revision)}
	return e
func step(s:Dictionary,a:Dictionary,e:Dictionary)->Dictionary:
	var before:=s.duplicate(true)
	var ac:=a.duplicate(true)
	var ec:=e.duplicate(true)
	var next:=State.apply(s,e,a)
	check(not next.is_empty(),"accepted")
	check(s==before and a==ac and e==ec,"pure")
	check(State.validate(next,a),"validate")
	check(State.apply(next,e,a)==next,"idempotence")
	return next
func _initialize()->void:
	var ids:={}
	for region in Regions.list_regions():
		var events:=Cat.list_for_zone(region.zoneId)
		check(events.size()==8,"families")
		for spec in events:
			ids[spec.id]=true
			check(spec==Cat.get_event(spec.id) and spec.minLevel==region.minLevel,"lookup")
			var site:Dictionary={}
			for candidate in Sites.list_for_zone(region.zoneId):
				if candidate.kind==spec.siteKind:
					site=candidate
					break
			var s:=State.empty(spec.id,"visit/"+region.zoneId,site.id)
			var a:=authority(s,spec.minLevel)
			check(State.validate(s,a),"initial")
			var e:=make_event(s,a,"accept",0,100)
			var no_proof:=a.duplicate(true);no_proof.occurrences.clear()
			check(State.apply(s,e,no_proof).is_empty(),"proof required")
			var bad:=a.duplicate(true);bad.level=spec.minLevel-1
			check(State.apply(s,e,bad).is_empty(),"level")
			bad=a.duplicate(true);bad.visitId="other"
			check(State.apply(s,e,bad).is_empty(),"visit isolation")
			bad=a.duplicate(true);bad.occurrences[e.id].siteId="site/f0/unknown"
			check(State.apply(s,e,bad).is_empty(),"proof site")
			s=step(s,a,e)
			check(s.status=="active","active")
			var t:int=100
			for p in spec.phases:
				check(s.deadlineMs==t+p.timeoutSeconds*1000,"deadline")
				var original:=s.duplicate(true)
				e=make_event(s,a,"timeout",0,s.deadlineMs-1)
				check(State.apply(s,e,a).is_empty(),"no early timeout")
				e=make_event(s,a,p.kind,p.targetCount,s.deadlineMs)
				check(State.apply(s,e,a).is_empty(),"deadline excludes progress")
				e=make_event(s,a,p.kind,p.targetCount,t)
				var forged:=e.duplicate(true);forged.count=1.0
				check(State.apply(s,forged,a).is_empty(),"float")
				forged=e.duplicate(true);forged.phaseId="later"
				check(State.apply(s,forged,a).is_empty(),"phase")
				check(s==original,"rejections pure")
				if p.targetCount>1:
					e=make_event(s,a,p.kind,1,t)
					s=step(s,a,e)
					check(s.progress==1,"partial")
					e=make_event(s,a,p.kind,p.targetCount-1,t)
					var duplicate_occ:=a.duplicate(true)
					duplicate_occ.occurrences[e.id].occurrenceId="occ-"+str(s.revision-1)
					check(State.apply(s,e,duplicate_occ).is_empty(),"duplicate occurrence")
				else:
					e=make_event(s,a,p.kind,1,t)
				s=step(s,a,e)
				check(s.lastMs==t,"pause external same clock")
			check(s.status=="success" and s.deadlineMs==-1,"success")
			e=make_event(s,a,"abandon",0,t)
			check(State.apply(s,e,a).is_empty(),"terminal")
			var corrupt:=s.duplicate(true);corrupt.progress=0
			check(not State.validate(corrupt,a),"tamper")
			s=State.empty(spec.id,"visit/"+region.zoneId,site.id);a=authority(s,spec.minLevel)
			e=make_event(s,a,"accept",0,100);s=step(s,a,e)
			e=make_event(s,a,"timeout",0,s.deadlineMs);s=step(s,a,e)
			check(s.status=="failure","timeout")
			s=State.empty(spec.id,"visit/"+region.zoneId,site.id);a=authority(s,spec.minLevel)
			e=make_event(s,a,"accept",0,100);s=step(s,a,e)
			e=make_event(s,a,"abandon",0,99)
			check(State.apply(s,e,a).is_empty(),"clock rewind")
			e=make_event(s,a,"abandon",0,100);s=step(s,a,e)
			check(s.status=="failure","exit cancellation")
	check(ids.size()==40 and Cat.list_for_zone("town").is_empty(),"40 events")
	check(State.empty("fake","visit","site/f0/camp").is_empty(),"unknown")
	check(State.empty("event/forest/clear","visit","site/f1/camp").is_empty(),"cross biome")
	print("REGIONAL_EVENTS: ",checks-failed,"/",checks," | ",ids.size()," events")
	quit(int(failed>0))
