extends RefCounted
## Campaign-owned persistent overlay bindings. Canonical region layout is untouched.
const Overlay = preload("res://scripts/campaign_encounter_core/overlay.gd")
const EliteCatalog = preload("res://scripts/campaign_encounter_core/catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Planner = preload("res://scripts/open_world_content/planner.gd")
var bindings: Array = []
func authority(campaign, layout: Dictionary, unavailable: Array = []) -> Dictionary:
	var char_id: String = campaign._state.characterId
	var receipts := {}
	for binding in bindings:
		if binding.receiptId != "": receipts[binding.receiptId] = binding.encounterId
	var enabled := EliteCatalog.list_for_zone(layout.zoneId).map(func(row): return row.creatureId)
	var protected: Array = []
	for site in Planner.plan(layout,Sites.list_for_zone(layout.zoneId)):
		protected.append({"x":site.x,"y":site.y})
	return {"characterId":char_id,"activeCharacterId":char_id,"campaignId":"campaign-1","activeCampaignId":"campaign-1",
		"objectiveId":campaign.current().get("id","complete"),"progress":int(campaign._state.progress.get(Overlay.OBJECTIVE,0)),
		"revision":bindings.size()+receipts.size(),"bindings":bindings.duplicate(true),"defeatReceipts":receipts,
		"unavailableBaseIds":unavailable,"blockedCells":protected,"enabledCreatureIds":enabled}

func frozen(zone: String) -> Dictionary:
	for b in bindings:
		if b.zoneId == zone and b.receiptId == "": return b
	return {}

func offer(campaign, layout: Dictionary, unavailable: Array = []) -> Dictionary:
	if campaign.current().get("id","") != Overlay.OBJECTIVE: return {}
	return Overlay.quote(layout,authority(campaign,layout,unavailable))

func binding_candidate(campaign, layout: Dictionary, quote: Dictionary, unavailable: Array = []) -> Dictionary:
	if quote.is_empty() or not quote.get("allowed",false): return {}
	return Overlay.bind(layout,quote,authority(campaign,layout,unavailable))

func claim(campaign, layout: Dictionary, encounter_id: String, base_id: String, creature_id: String) -> bool:
	var a := authority(campaign,layout)
	var proof := {"characterId":a.characterId,"campaignId":a.campaignId,"encounterId":encounter_id,"baseSpawnId":base_id,"creatureId":creature_id,
		"receiptId":encounter_id,"zoneId":layout.zoneId,"archetype":"élite","seed":layout.seed,"level":layout.level}
	var result := Overlay.record_defeat(layout,a,proof)
	if result.is_empty() or result.progress != a.progress+1: return false
	if not campaign.record("defeat","élite",layout.zoneId,encounter_id): return false
	bindings = result.bindings
	return true

func restore(campaign, raw: Variant) -> bool:
	if not raw is Array or raw.size()>3: return false
	var candidate: Array = []
	for row in raw:
		if not row is Dictionary or row.size()!=8: return false
		var b: Dictionary = row.duplicate(true)
		for k in ["seed","level","difficultyIndex"]:
			if not campaign._integer(b.get(k),0,4294967295): return false
			b[k] = int(b[k])
		for k in ["encounterId","zoneId","baseSpawnId","creatureId","receiptId"]:
			if not b.get(k) is String: return false
		if b.receiptId != "":
			var proof: Dictionary = campaign._ledger.get(b.receiptId,{})
			if b.receiptId != b.encounterId or proof.get("objectiveId") != Overlay.OBJECTIVE or proof.get("zoneId") != b.zoneId: return false
		candidate.append(b)
	bindings = candidate
	if candidate.is_empty(): return int(campaign._state.progress.get(Overlay.OBJECTIVE,0))==0
	for b in candidate:
		var layout := Generator.generate(b.zoneId,b.seed,b.level,b.difficultyIndex)
		if layout.is_empty() or Overlay.quote(layout,authority(campaign,layout)).is_empty(): return false
	return true
