extends RefCounted
# Projection only: never creates a node for a dormant or pending actor.
const FAMILY_FACTION := {"goblin":0,"ogre":0,"archer":0,"cultist":0,"mage":0,"wolf":1,"wolfdark":1,"frostwolf":1,"spider":2,"scorp":2,"skeleton":3,"archerS":3,"ghoul":3,"ghost":3,"wraith":3,"knight":3,"imp":4,"lavaImp":4,"treant":5,"golem":5,"bat":6,"slime":7}
const GROUPS := [{"id":"hostiles","color":"#8b785b"},{"id":"manada","color":"#91867c"},{"id":"artropodos","color":"#907963"},{"id":"no_muertos","color":"#a2a29a"},{"id":"demonios","color":"#9c6c58"},{"id":"constructos","color":"#777b63"},{"id":"voladores","color":"#82768e"},{"id":"viscosos","color":"#728b72"}]
static func project(snapshot: Dictionary) -> Dictionary:
	if snapshot.get("confirmed") != true or not snapshot.get("packId") is String or snapshot.packId.is_empty():
		return {}
	var members = snapshot.get("members")
	if not members is Array or members.size()>30:
		return {}
	var seen := {}
	var rows: Array[Dictionary] = []
	for r in members:
		if not r is Dictionary or r.get("confirmed") != true or not r.get("id") is String or r.id.is_empty() or seen.has(r.id):
			return {}
		if not r.get("family") is String or not FAMILY_FACTION.has(r.family):
			return {}
		if not r.get("active") is bool or not r.get("leader") is bool or not r.get("summoner") is bool:
			return {}
		seen[r.id]=true
		if not r.active:
			continue
		var faction: int = FAMILY_FACTION[r.family]
		var mark := "Líder · Invocador" if r.leader and r.summoner else ("Líder" if r.leader else ("Invocador" if r.summoner else ""))
		rows.append({"id":r.id,"family":r.family,"faction":faction,"palette":GROUPS[faction].color,"mark":mark,"leader":r.leader,"summoner":r.summoner})
	return {"packId":snapshot.packId,"rows":rows,"activeCount":rows.size(),"hiddenCount":members.size()-rows.size()}
