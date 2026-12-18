extends RefCounted
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Roles = preload("res://scripts/world_v2/encounter_role_distribution/role_distribution.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")

## Existing 006A spawn budget stays intact. Species assignment is optional;
## no cross-faction substitution or campaign guardian replacement.
static func project(candidate: Dictionary,mode: String="balanced")->Dictionary:
	if not Roles.MODES.has(mode) or not Layouts.validate(candidate):
		return {}
	var m: Dictionary=candidate.layout
	var meta:=Catalog.get_activity(m.activityId)
	var local:=Factions.describe(candidate.returnZone)
	var rooms: Array[Dictionary]=[]
	var all_ids: Dictionary={}
	var total:=0
	for i in range(m.rooms.size()):
		var room: Dictionary=m.rooms[i]
		var rect:=Rect2i(room.x,room.y,room.width,room.height)
		var slots: Array[Dictionary]=[]
		for s in m.spawns:
			if rect.has_point(Vector2i(s.x,s.y)):
				if all_ids.has(s.id):
					return {}
				all_ids[s.id]=true
				slots.append(s.duplicate(true))
		total+=slots.size()
		var row: Dictionary={"roomId":room.id,"slots":slots,"memberCount":slots.size(),"kind":"rest" if i==0 else ("guardian" if i==m.rooms.size()-1 else ("small" if slots.size()<=3 else "large")),"speciesBound":false,"fallback":"canonical_archetypes"}
		if i==0:
			if not slots.is_empty():
				return {}
			row["restCell"]=m.entrance.duplicate(true)
		elif i==m.rooms.size()-1:
			if slots.size()!=1 or not slots[0].boss or slots[0].archetype!=meta.bossArchetype:
				return {}
			row["guardianSpawnId"]=slots[0].id
			row["exitCell"]=m.exit.duplicate(true)
		else:
			if slots.size()!=2+m.difficultyIndex:
				return {}
			var groups: Array[Dictionary]=[]
			for group in local.get("groups",[]):
				var legal:=true
				for s in slots:
					var possible:=false
					for v in group.profiles.get(s.archetype,[]):
						if v.role!="support":
							possible=true
					if not possible:
						legal=false
				if legal:
					groups.append(group)
			if not groups.is_empty():
				var group: Dictionary=groups[Factions._rank(m.seed,room.id)%groups.size()]
				var assigned: Array[Dictionary]=[]
				var used: Dictionary={}
				var pattern: Array=Roles.MODES[mode]
				for j in range(slots.size()):
					var slot: Dictionary=slots[j]
					var pool: Array=group.profiles.get(slot.archetype,[])
					var selected:=Roles._select(pool,pattern[j%pattern.size()],used,m.seed,slot.id)
					if selected.is_empty():
						for role in ["melee","ranged"]:
							selected=Roles._select(pool,role,used,m.seed,slot.id)
							if not selected.is_empty():
								break
					if selected.is_empty():
						return {}
					used[selected.familyKey]=int(used.get(selected.familyKey,0))+1
					assigned.append({"spawnId":slot.id,"creatureId":selected.creatureId,"familyKey":selected.familyKey,"role":selected.role,"archetype":slot.archetype})
				# Guarantee at least one non-support assignment by selecting a
				# legal alternative for the first slot if necessary.
				if assigned.all(func(v):return v.role=="support"):
					var first: Dictionary=slots.front()
					var pool: Array=group.profiles.get(first.archetype,[])
					var choice:=Roles._select(pool,"melee",{},m.seed,first.id)
					if choice.is_empty():
						choice=Roles._select(pool,"ranged",{},m.seed,first.id)
					if choice.is_empty():
						return {}
					assigned[0]={"spawnId":first.id,"creatureId":choice.creatureId,"familyKey":choice.familyKey,"role":choice.role,"archetype":first.archetype}
				row["speciesBound"]=true
				row["fallback"]=""
				row["factionIndex"]=group.factionIndex
				row["creatureReferences"]=assigned
		rooms.append(row)
	if total!=m.spawns.size() or total>36:
		return {}
	var required: Array[String]=[]
	for s in m.spawns:
		required.append(s.id)
	return {"variantId":candidate.variantId,"rooms":rooms,"memberCount":total,"requiredDefeatIds":required,"exitCell":m.exit.duplicate(true),"returnPath":candidate.returnPath.duplicate(true),"returnZone":candidate.returnZone,"requiresAuthority":true,"runtimeEnabled":false}
