extends RefCounted
const Catalog:=preload("catalog.gd")
const V:=preload("res://scripts/region_core/region_validator.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
const Content:=preload("res://scripts/encounter_core/encounter_content.gd")
const VERSION:="edran-campaign-encounters-1"
const OBJECTIVE:="camp-0-elites"
static func encounter_ids(character_id:String,campaign_id:String)->Array[String]:
	var result:Array[String]=[]
	if not _id(character_id) or not _id(campaign_id): return result
	var key:=JSON.stringify([character_id,campaign_id]).sha256_text()
	for i in range(1,4): result.append("campaign-elite/"+key+"/"+str(i))
	return result
static func quote(layout:Dictionary,authority:Dictionary)->Dictionary:
	if not V.validate(layout) or not _authority(authority,layout): return {}
	var a:=authority
	var ids:=encounter_ids(a.characterId,a.campaignId)
	var out:={"version":VERSION,"allowed":false,"reason":"objective_inactive","zoneId":layout.zoneId,"seed":layout.seed,"level":layout.level,"difficultyIndex":layout.difficultyIndex,"objectiveId":OBJECTIVE,"placements":[],"omitted":ids.duplicate(),"revision":a.revision}
	var used:Dictionary={}
	var receipts:Dictionary={}
	var defeated:=0
	for b in a.bindings:
		if not _binding(b,ids) or used.has(b.encounterId): return {}
		used[b.encounterId]=b
		var original:=G.generate(b.zoneId,b.seed,b.level,b.difficultyIndex)
		if original.is_empty() or not _eligible_binding(b,original): return {}
		for other in a.bindings:
			if other is Dictionary and other.get("encounterId")!=b.encounterId and other.get("zoneId")==b.zoneId and other.get("baseSpawnId")==b.baseSpawnId: return {}
		if b.receiptId!="":
			if receipts.has(b.receiptId) or not a.defeatReceipts.has(b.receiptId) or a.defeatReceipts[b.receiptId]!=b.encounterId: return {}
			receipts[b.receiptId]=true;defeated+=1
	if defeated!=a.progress or receipts.size()!=a.defeatReceipts.size(): return {}
	if a.objectiveId!=OBJECTIVE or a.progress==3: return out
	if not layout.zoneId.ends_with("0"):
		out.reason="wrong_act";return out
	var unavailable:Dictionary={}
	for id in a.unavailableBaseIds: unavailable[id]=true
	var taken:Dictionary={}
	for b in a.bindings:
		if b.zoneId==layout.zoneId: taken[b.baseSpawnId]=true
	var candidates:Array[Dictionary]=[]
	for spawn in layout.spawns:
		if spawn.archetype=="jefe" or unavailable.has(spawn.id) or taken.has(spawn.id) or _near_blocked(spawn,a.blockedCells): continue
		var c:=Content.resolve(layout.zoneId,spawn,layout.seed)
		if c.is_empty() or c.creatureId not in a.enabledCreatureIds or Catalog.get_elite(layout.zoneId,c.creatureId).is_empty(): continue
		candidates.append({"baseSpawnId":spawn.id,"creatureId":c.creatureId})
	var slots:Array[String]=[]
	for id in ids:
		if used.has(id):
			var b:Dictionary=used[id]
			if b.receiptId!="" or b.zoneId!=layout.zoneId: continue
			if b.seed!=layout.seed or b.level!=layout.level or b.difficultyIndex!=layout.difficultyIndex:
				out.reason="binding_layout_mismatch";out.placements=[];out.omitted=ids.duplicate();return out
			var spawn:Dictionary=_find(layout,b.baseSpawnId)
			if unavailable.has(b.baseSpawnId) or _near_blocked(spawn,a.blockedCells) or b.creatureId not in a.enabledCreatureIds:
				out.reason="binding_unavailable";out.placements=[];out.omitted=ids.duplicate();return out
			out.placements.append(_placement(b.encounterId,b.baseSpawnId,b.creatureId))
			out.omitted.erase(id)
		else: slots.append(id)
	# All slots not already bound elsewhere may be reserved in this zone, at most 3.
	for id in slots:
		if candidates.is_empty(): break
		var c:Dictionary=candidates.pop_front()
		out.placements.append(_placement(id,c.baseSpawnId,c.creatureId))
		out.omitted.erase(id)
	out.allowed=not out.placements.is_empty()
	out.reason="ready" if out.allowed else "no_eligible_member"
	return out
static func _placement(id:String,base:String,creature:String)->Dictionary:
	return {"encounterId":id,"baseSpawnId":base,"archetype":"élite","creatureId":creature}
static func _find(l:Dictionary,id:String)->Dictionary:
	for s in l.spawns:
		if s.id==id: return s
	return {}
static func _eligible_binding(b:Dictionary,l:Dictionary)->bool:
	var s:=_find(l,b.baseSpawnId)
	if s.is_empty() or s.archetype=="jefe": return false
	var c:=Content.resolve(l.zoneId,s,l.seed)
	return c.get("creatureId")==b.creatureId and not Catalog.get_elite(l.zoneId,b.creatureId).is_empty()
static func _near_blocked(s:Dictionary,blocked:Array)->bool:
	for p in blocked:
		if absi(p.x-s.x)+absi(p.y-s.y)<3: return true
	return false
static func _binding(b:Variant,ids:Array)->bool:
	if typeof(b)!=TYPE_DICTIONARY or b.size()!=8: return false
	for key in ["encounterId","zoneId","baseSpawnId","creatureId"]:
		if not _id(b.get(key)): return false
	if b.encounterId not in ids or not b.zoneId.ends_with("0") or not _int(b.get("seed"),0,4294967295) or not _int(b.get("level"),1,14) or not _int(b.get("difficultyIndex"),0,3): return false
	return typeof(b.get("receiptId"))==TYPE_STRING and (b.receiptId=="" or _id(b.receiptId))
static func _authority(a:Dictionary,l:Dictionary)->bool:
	if a.size()!=12: return false
	for key in ["characterId","activeCharacterId","campaignId","activeCampaignId","objectiveId"]:
		if not _id(a.get(key)): return false
	if a.characterId!=a.activeCharacterId or a.campaignId!=a.activeCampaignId or not _int(a.get("progress"),0,3) or not _int(a.get("revision"),0,9007199254740991): return false
	for key in ["bindings","unavailableBaseIds","blockedCells","enabledCreatureIds"]:
		if typeof(a.get(key))!=TYPE_ARRAY: return false
	if a.bindings.size()>3 or a.unavailableBaseIds.size()>48 or a.blockedCells.size()>256 or a.enabledCreatureIds.size()>32 or typeof(a.get("defeatReceipts"))!=TYPE_DICTIONARY or a.defeatReceipts.size()>3: return false
	var seen:Dictionary={}
	for id in a.unavailableBaseIds:
		if not _id(id) or seen.has(id) or _find(l,id).is_empty(): return false
		seen[id]=true
	seen.clear()
	for id in a.enabledCreatureIds:
		if not _id(id) or seen.has(id): return false
		seen[id]=true
	for p in a.blockedCells:
		if typeof(p)!=TYPE_DICTIONARY or p.size()!=2 or not _int(p.get("x"),0,l.width-1) or not _int(p.get("y"),0,l.height-1): return false
	for id in a.defeatReceipts:
		if not _id(id) or not _id(a.defeatReceipts[id]): return false
	return true
static func _int(v:Variant,lo:int,hi:int)->bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi
static func _id(v:Variant)->bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>128: return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:/_-": return false
	return true

# A commits the reservation against the current authoritative revision before materialization.
static func bind(layout:Dictionary,offer:Dictionary,authority:Dictionary)->Dictionary:
	var fresh:=quote(layout,authority)
	if fresh.is_empty() or not fresh.allowed or fresh!=offer: return {}
	var result:=authority.duplicate(true)
	for p in fresh.placements:
		if result.bindings.any(func(b): return b.encounterId==p.encounterId): continue
		result.bindings.append({"encounterId":p.encounterId,"zoneId":layout.zoneId,"seed":layout.seed,"level":layout.level,"difficultyIndex":layout.difficultyIndex,"baseSpawnId":p.baseSpawnId,"creatureId":p.creatureId,"receiptId":""})
	if result.bindings.size()!=authority.bindings.size():
		if result.revision>=9007199254740991: return {}
		result.revision+=1
	return result

# Only A calls with proof from an actual defeated elite actor (never UI).
# The returned copy must be committed together with real CampaignProgress.
static func record_defeat(layout:Dictionary,authority:Dictionary,proof:Dictionary)->Dictionary:
	if quote(layout,authority).is_empty() or proof.size()!=10: return {}
	for key in ["characterId","campaignId","encounterId","baseSpawnId","creatureId","receiptId","zoneId","archetype"]:
		if key!="archetype" and not _id(proof.get(key)): return {}
	if proof.get("archetype")!="élite" or typeof(proof.get("archetype"))!=TYPE_STRING or proof.characterId!=authority.characterId or proof.campaignId!=authority.campaignId or proof.zoneId!=layout.zoneId or not _int(proof.get("seed"),layout.seed,layout.seed) or not _int(proof.get("level"),layout.level,layout.level): return {}
	for i in range(authority.bindings.size()):
		var b:Dictionary=authority.bindings[i]
		if b.encounterId!=proof.encounterId: continue
		if b.zoneId!=layout.zoneId or b.seed!=layout.seed or b.level!=layout.level or b.difficultyIndex!=layout.difficultyIndex or b.baseSpawnId!=proof.baseSpawnId or b.creatureId!=proof.creatureId: return {}
		if b.receiptId!="":
			return authority.duplicate(true) if b.receiptId==proof.receiptId else {}
		if authority.objectiveId!=OBJECTIVE or authority.progress>=3 or authority.defeatReceipts.has(proof.receiptId) or authority.revision>=9007199254740991: return {}
		var result:=authority.duplicate(true)
		result.bindings[i].receiptId=proof.receiptId
		result.defeatReceipts[proof.receiptId]=proof.encounterId
		result.progress+=1;result.revision+=1
		return result
	return {}
