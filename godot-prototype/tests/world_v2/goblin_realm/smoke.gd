extends SceneTree
const Realm = preload("res://scripts/world_v2/goblin_realm/goblin_realm.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Data = preload("res://scripts/world_v2/goblin_realm/realm_data.gd")
func _initialize()->void:
	for row in Data.DATA:
		var m:=Fixture.layout(row.zoneId,17,row.act*14+1,1)
		if m.is_empty() or not Realm.project(m,{},[]).is_empty():
			quit(1)
			return
		var evidence: Dictionary={"characterId":"fixture","activeCharacterId":"fixture","realmEligible":true,"accessibleZones":[row.zoneId],"discoveredSiteIds":[row.siteId]}
		var result:=Realm.project(m,evidence,[])
		if not result.is_empty() and (result.runtimeEnabled or result.travelAllowed or result.members.size()!=6):
			quit(1)
			return
		evidence.discoveredSiteIds=[]
		if not Realm.project(m,evidence,[]).is_empty():
			quit(1)
			return
	quit(0)
