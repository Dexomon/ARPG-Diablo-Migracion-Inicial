extends SceneTree
const Crypt = preload("res://scripts/world_v2/sealed_crypts/sealed_crypts.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Data = preload("res://scripts/world_v2/sealed_crypts/crypt_data.gd")
func _initialize()->void:
	for row in Data.DATA:
		var m:=Fixture.layout(row.zoneId,17,row.minLevel,1)
		if m.is_empty() or not Crypt.project(m,{},[]).is_empty():
			quit(1)
			return
		var e: Dictionary={"characterId":"fixture","activeCharacterId":"fixture","guardianId":row.guardianId,"guardianDefeatConfirmed":true,"entryEligible":true,"accessibleZones":[],"discoveredSiteIds":[row.siteId]}
		for prefix in ["f","c","h","r","m","s","l"]:
			e.accessibleZones.append(prefix+str(row.act))
		var result:=Crypt.project(m,e,[])
		if not result.is_empty() and (result.travelAllowed or result.dungeon.returnZone!=row.zoneId):
			quit(1)
			return
		e.guardianDefeatConfirmed=false
		if not Crypt.project(m,e,[]).is_empty():
			quit(1)
			return
	quit(0)
