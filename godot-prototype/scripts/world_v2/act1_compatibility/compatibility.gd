extends RefCounted
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner = preload("res://scripts/open_world_content/planner.gd")
const Waypoint = preload("res://scripts/waypoint_core/projection.gd")
const SOURCE_B := "4db68b1c8ed30af95052c5d992cb4fa477f6e243"
const TARGET_A := "74e02b7220154195b3a0aef1ddf30b36b8fd63b9"
const BLOBS := [
  {
    "path": "scripts/region_core/region_generator.gd",
    "source": "f5cd1db3a2bbd135e06d35148654030c31050b13",
    "target": "f5cd1db3a2bbd135e06d35148654030c31050b13",
    "identical": true
  },
  {
    "path": "scripts/region_core/region_validator.gd",
    "source": "014a6d07f65abb9690ee181b4aefabaf35b8741e",
    "target": "014a6d07f65abb9690ee181b4aefabaf35b8741e",
    "identical": true
  },
  {
    "path": "scripts/region_core/encounter_director.gd",
    "source": "b5fc21835cbfd520ce2c16700c621d6aa0d1f270",
    "target": "b5fc21835cbfd520ce2c16700c621d6aa0d1f270",
    "identical": true
  },
  {
    "path": "scripts/region_core/region_catalog.gd",
    "source": "e2550aff9c40f39ca1fd9e48fe58a6c16048eae0",
    "target": "e2550aff9c40f39ca1fd9e48fe58a6c16048eae0",
    "identical": true
  },
  {
    "path": "scripts/world_core/world_catalog.gd",
    "source": "b29b5e72b7bc909f5d8be0a60e7b48778e618e0b",
    "target": "b29b5e72b7bc909f5d8be0a60e7b48778e618e0b",
    "identical": true
  },
  {
    "path": "scripts/open_world_content/planner.gd",
    "source": "4389aac3eda6d978bb8cc409eb143b4c4c0b269b",
    "target": "4389aac3eda6d978bb8cc409eb143b4c4c0b269b",
    "identical": true
  },
  {
    "path": "scripts/waypoint_core/projection.gd",
    "source": "4b99f7148f71c0e52c2dfa58e7c43849df5fea2b",
    "target": "4b99f7148f71c0e52c2dfa58e7c43849df5fea2b",
    "identical": true
  },
  {
    "path": "scripts/integration/region_population.gd",
    "source": "8ec5719234080d77b39aead13b50e4b944ecf090",
    "target": "3fd8fb1e23dabd91cf2b9732e5ae182495ae6748",
    "identical": false
  }
]

## Compare exact V1 and V2 generation; never mix identities or retain receipts.
static func compare(zone: String,seed: int,level: int,difficulty: int)->Dictionary:
	var meta:=Regions.get_region(zone)
	if meta.get("actIndex",-1)!=0:
		return {}
	var old:=Generator.generate(zone,seed,level,difficulty)
	if old.is_empty() or not Validator.validate(old):
		return {"ok":false,"reason":"legacy_generation","zoneId":zone}
	var current:=Fixture.layout(zone,seed,level,difficulty)
	var candidate:=Adapter.project(current,"")
	if not candidate.get("ok",false):
		return {"ok":false,"reason":candidate.get("reason","candidate_generation"),"zoneId":zone}
	var old_ids: Dictionary={}
	var new_ids: Dictionary={}
	var old_neighbors: Array[String]=[]
	var new_neighbors: Array[String]=[]
	for s in old.spawns:
		old_ids[s.id]=true
	for s in candidate.members:
		new_ids[s.id]=true
	for g in old.gates:
		old_neighbors.append(g.toZone)
	for g in candidate.layout.gates:
		new_neighbors.append(g.toZone)
	var reused: Array[String]=[]
	for id in new_ids:
		if old_ids.has(id):
			reused.append(id)
	var added: Array[String]=[]
	var removed: Array[String]=[]
	for id in new_neighbors:
		if id not in old_neighbors:
			added.append(id)
	for id in old_neighbors:
		if id not in new_neighbors:
			removed.append(id)
	var old_sites:=SitePlanner.plan(old,Sites.list_for_zone(zone))
	var old_stone:=Waypoint.project_region(old,old_sites) if meta.kind=="field" else {}
	return {"ok":true,"zoneId":zone,"seed":seed,"level":level,"difficultyIndex":difficulty,"legacyDimensions":[old.width,old.height],"candidateDimensions":[current.width,current.height],"oldSpawnCount":old.spawns.size(),"newMemberCount":candidate.members.size(),"legacySiteCount":old_sites.size(),"candidateSiteCount":candidate.sitePlacements.size(),"legacyWaypoint":old_stone,"candidateWaypoint":candidate.waypoint,"addedDestinations":added,"removedDestinations":removed,"reusedSpawnIds":reused,"legacyValidatorAcceptsCandidate":Validator.validate(candidate.layout),"squareReservationConflicts":candidate.squareReservationConflicts,"expandedRosterMembers":candidate.expandedRosterMembers,"freshExpeditionOnly":true,"runtimeEnabled":false}
