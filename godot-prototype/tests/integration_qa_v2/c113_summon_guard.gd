extends SceneTree
const Ledger = preload("res://scripts/integration/region_summon_ledger.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
var failures := 0
var checks := 0
var dead: Dictionary = {}

func check(valid: bool, label: String) -> void:
	checks += 1
	if not valid:
		failures += 1
		push_error(label)

func defeated(id: String) -> bool:
	return dead.has(id)

func _initialize() -> void:
	var book := Ledger.new()
	var parent := "spawn/f0/01/roam/003/1"
	for row in Creatures.list_creatures():
		var family := str(row.id).get_slice("-",1)
		for n in 32:
			var owner := "owner/%d"%n
			var expected := family=="cultist" or (family in ["mage","ghost"] and posmod(owner.hash(),10)<3)
			check(Ledger.eligible(owner,row.id)==expected,"unchanged ecology "+row.id)
	for invalid in ["forest-cultist-extra","lost-cultist","forest-ghost-fake",""]:
		check(not Ledger.eligible(parent,invalid),"invalid creature")
	for invalid in ["","summon/f0/001","spawn/h0/00"]:
		check(book.due("f0",invalid,4,defeated).is_empty(),"invalid owner")
	for dt: float in [-1.0, NAN, INF]:
		check(book.due("f0",parent,dt,defeated).is_empty(),"invalid delta")
	check(book.due("f0",parent,1,Callable()).is_empty(),"invalid callback")
	check(book.due("town",parent,0,defeated).is_empty(),"safe hub")
	check(book.due("f0",parent,0,defeated)==[0],"first slot")
	check(book.next_id("h0",parent,0).is_empty(),"cross zone")
	check(not book.commit("h0",parent,0,"summon/h0/001"),"foreign write")
	var first := book.next_id("f0",parent,0)
	check(book.commit("f0",parent,0,first),"first commit")
	check(not book.commit("f0",parent,0,first),"no replay")
	for tick in range(1,21):
		var due := book.due("f0",parent,.2,defeated)
		if tick==10 or tick==20:
			var slot := 1 if tick==10 else 2
			check(due==[slot],"exact initial tick")
			check(book.commit("f0",parent,slot,book.next_id("f0",parent,slot)),"initial")
		else: check(due.is_empty(),"not early")
	dead[first] = true
	check(book.due("f0",parent,.2,defeated).is_empty(),"confirmed death")
	for i in 74:
		check(book.due("f0",parent,.2,defeated).is_empty(),"15s wait")
	check(book.due("f0",parent,.2,defeated)==[0],"tick 75")
	var pending := book.next_id("f0",parent,0)
	dead[parent] = true
	check(book.due("f0",parent,.2,defeated).is_empty(),"owner defeated")
	check(not book.commit("f0",parent,0,pending),"revoked")
	dead.clear()
	var journey := Ledger.new()
	for region in Regions.list_regions():
		var zone: String = region.zoneId
		for n in 16:
			var owner := "owner/%d"%n
			check(journey.due(zone,owner,4,defeated)==[0,1,2],"new region "+zone)
			for slot in 3:
				var id := "summon/%s/%03d"%[zone,n*3+slot+1]
				check(journey.commit(zone,owner,slot,id),"identity "+id)
		check(journey.due(zone,"other",4,defeated).is_empty(),"cap "+zone)
		check(journey.next_id(zone,"other",0).is_empty(),"no overflow")
	check(journey.due("f0","owner/0",120,defeated).is_empty(),"revisit")
	print("C113 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
