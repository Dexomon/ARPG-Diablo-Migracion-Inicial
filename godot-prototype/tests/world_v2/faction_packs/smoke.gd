extends SceneTree
const Packs = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
func _initialize() -> void:
	var errors:=0
	var count:=0
	var matrix:=Packs.matrix()
	if matrix.size()!=35:
		errors+=1
	for row in matrix:
		for seed in range(30):
			for n in [10,20,30]:
				for elite in [false,true]:
					var p:=Packs.compose(row.zoneId,seed,"pack",n,-1,elite)
					if p.is_empty():
						if not elite or row.groups.any(func(g):return not g.eliteOptions.is_empty()):
							errors+=1
						continue
					count+=1
					if p.members.size()!=n or p!=Packs.compose(row.zoneId,seed,"pack",n,-1,elite):
						errors+=1
					for member in p.members:
						if Packs.faction_for(member.familyKey)!=p.factionIndex or not Creatures.list_for_zone(row.zoneId,member.archetype).any(func(c):return c.id==member.creatureId):
							errors+=1
	print("067B plans=",count," errors=",errors)
	quit(0 if errors==0 else 1)
