extends SceneTree
const C:=preload("res://scripts/world_npc_core/catalog.gd")
const P:=preload("res://scripts/world_npc_core/planner.gd")
const Campaign:=preload("res://scripts/campaign_core/campaign_catalog.gd")
const Services:=preload("res://scripts/interior_core/service_catalog.gd")
const IG:=preload("res://scripts/interior_core/interior_generator.gd")
const R:=preload("res://scripts/region_core/region_catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
const S:=preload("res://scripts/open_world_content/catalog.gd")
const SP:=preload("res://scripts/open_world_content/planner.gd")
const L:=preload("res://scripts/landmark_core/catalog.gd")
const LP:=preload("res://scripts/landmark_core/planner.gd")
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok: fails+=1;printerr("FAIL ",msg)
func _initialize()->void: call_deferred("run")
func chain(spec:Dictionary)->void:
	var prefix:String="ambient/"+spec.id+"/"
	var first:=C.get_dialogue(prefix+"1")
	var second:=C.get_dialogue(first.nextId)
	check(first.placementId==spec.id and first.speaker==spec.name and not first.text.is_empty() and first.kind=="ambient_only","line")
	check(second.id==prefix+"2" and second.nextId=="" and second.placementId==spec.id and not second.text.is_empty(),"chain")
	check(C.get_dialogue(prefix+"3").is_empty(),"end")
func run()->void:
	var ids:Dictionary={}
	var all_services:Dictionary={}
	for npc in C.list_characters():
		check(not ids.has(npc.id) and Campaign.npc(npc.id).name==npc.name,"identity")
		ids[npc.id]=true
		if npc.status=="legacy":
			check(npc.zoneId==Campaign.npc(npc.id).zoneId,"canonical zone")
			for service in npc.serviceIds:
				check(Services.get_service(service).npcId==npc.id and not all_services.has(service),"SKU")
				all_services[service]=true
		else:
			check(npc.zoneId=="" and npc.serviceIds.is_empty(),"no canon location")
	check(ids.size()==21 and all_services.size()==16,"character coverage")
	check(C.get_character("NPC-002").narrativeState=="deceased_after_evacuation" and C.get_character("NPC-006").narrativeState=="missing_until_rescue","chronology")
	check(C.get_character("NPC-004").narrativeState=="joins_concordia" and C.get_character("NPC-007").narrativeState=="joins_concordia","allegiance")
	var factions:Dictionary={}
	for f in C.list_factions():
		check(not factions.has(f.id) and C.get_faction(f.id)==f,"factions")
		factions[f.id]=true
	check(factions.size()==20,"faction count")
	for i in range(4):
		var zone:="i"+str(i)
		var specs:=C.list_for_zone(zone)
		for spec in specs: chain(spec)
		for seed_ in [0,713,4294967295]:
			var l:=IG.generate(zone,seed_)
			var report:=P.quote_placement(l,[],[])
			check(report.placements.size()==l.services.size() and report.omitted.is_empty(),"existing marker only")
			for j in range(l.services.size()):
				var p:Dictionary=report.placements[j]
				var marker:Dictionary=l.services[j]
				check(p.npcId==marker.id and p.serviceId==marker.serviceId and p.x==marker.x and p.y==marker.y and p.status=="existing_marker","identity position")
			check(P.quote_placement(l,[],[],"fake").is_empty(),"interior preference reject")
	var proposals:=0
	var omitted:=0
	for r in R.list_regions():
		var specs:=C.list_for_zone(r.zoneId)
		check(specs.size()==1 and specs[0].npcId=="" and specs[0].serviceId=="" and specs[0].status=="candidate_only","anonymous")
		var spec:=specs[0]
		chain(spec)
		check(spec.minLevel==r.minLevel and spec.actIndex==r.actIndex and not spec.hours.is_empty(),"descriptive access")
		for d in range(4):
			var l:=G.generate(r.zoneId,713+d*173,r.minLevel,d)
			var sites:=SP.plan(l,S.list_for_zone(r.zoneId))
			var landmarks:Array=LP.plan(l,sites,L.list_for_zone(r.zoneId)).placements
			var copy:=l.duplicate(true)
			var report:=P.quote_placement(l,sites,landmarks)
			check(not report.is_empty() and report.placements.size()+report.omitted.size()==1,"partition")
			check(P.quote_placement(l,sites,landmarks)==report and l==copy,"determinism/copy")
			check(P.quote_placement(l,sites,landmarks,"fake").is_empty(),"unknown preference")
			if not report.placements.is_empty():
				proposals+=1
				var p:Dictionary=report.placements[0]
				check(p.placementId==spec.id and p.npcId=="" and p.serviceId=="" and l.tiles[p.y][p.x]==0,"proposal")
				for row in [l.entrance]+l.gates+l.spawns+l.props+sites:
					check(absi(p.x-row.x)+absi(p.y-row.y)>=4,"distance")
				for row in landmarks:
					for y in range(row.y,row.y+row.height):
						for x in range(row.x,row.x+row.width): check(absi(p.x-x)+absi(p.y-y)>=4,"footprint")
				if not p.siteId.is_empty(): check(S.get_site(p.siteId).kind==spec.preferredKind and P.quote_placement(l,sites,landmarks,p.siteId)==report,"preferred site")
			else:
				omitted+=1;check(report.omitted[0]==spec.id,"omission")
			if d==0 and not landmarks.is_empty():
				var bad:=landmarks.duplicate(true);bad[0].width=999999999
				check(P.quote_placement(l,sites,bad).is_empty(),"bad footprint")
				check(P.quote_placement(l,sites,[landmarks[0],landmarks[0]]).is_empty(),"duplicate")
	check(C.get_character("NPC-009").is_empty() and C.get_faction("FAC-999").is_empty() and C.list_for_zone("fake").is_empty(),"unknown")
	check(P.quote_placement({},[],[]).is_empty(),"bad layout")
	print("WORLD_NPC: ",checks-fails,"/",checks," | 21 characters, 20 factions, 16 service IDs | ",proposals," proposals | ",omitted," omissions")
	quit(int(fails>0))
