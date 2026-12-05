extends RefCounted

const MAX_SAFE := 9007199254740991
const CLASSES := ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]
const FIELDS := ["characterId","cls","revision","level","paragonRank","rebirthCount","ruleset"]

static func _integer(v: Variant, minimum: int, maximum: int) -> bool:
	return v is int and v >= minimum and v <= maximum

static func eligibility(authority: Dictionary) -> Dictionary:
	var result := {"allowed":false,"reason":"invalid","requiredParagon":null}
	if not authority.get("characterId") is String or authority.characterId.strip_edges().is_empty() or not authority.get("cls") in CLASSES:
		return result
	if not _integer(authority.get("revision"),0,MAX_SAFE) or not _integer(authority.get("level"),1,70) or not _integer(authority.get("paragonRank"),0,MAX_SAFE) or not _integer(authority.get("rebirthCount"),0,20):
		return result
	if authority.get("ruleset") != "legacy-v43":
		result.reason = "unknown_ruleset"
		return result
	result.requiredParagon = 100 + 25 * authority.rebirthCount
	if authority.rebirthCount == 20:
		result.reason = "cap"
	elif authority.level < 70:
		result.reason = "level"
	elif authority.paragonRank < result.requiredParagon:
		result.reason = "paragon"
	else:
		result.allowed = true
		result.reason = "ok"
	return result

static func quote(authority: Dictionary, character_snapshot: Dictionary) -> Dictionary:
	var result := eligibility(authority)
	if not result.allowed:
		return result
	for key in FIELDS:
		if character_snapshot.get(key) != authority[key] or typeof(character_snapshot[key]) != typeof(authority[key]):
			return {"allowed":false,"reason":"snapshot"}
	result["identity"] = {}
	for key in FIELDS:
		result.identity[key] = authority[key]
	var count: int = authority.rebirthCount + 1
	result["reset"] = {"paragonRank":0,"paragonAllocation":{},"xp":0}
	result["retain"] = ["level","equipment","inventory","materials","ordinaryGems","titles","campaign","seasonClaims"]
	result["benefits"] = {"rebirthCount":count,"bloodShardsAdded":100,"seasonPointsAdded":100,"legendaryGemDraw":{"newRank":1,"existingIncrease":2,"maxRank":100},"finalDamageBonus":0.03*count,"finalHealthBonus":0.03*count,"xpBonus":0.06*count,"goldFindBonus":0.06*count,"restoreFullHealth":true}
	return result

static func validate_quote(candidate: Dictionary, authority: Dictionary, character_snapshot: Dictionary) -> bool:
	var expected := quote(authority,character_snapshot)
	return expected.allowed and expected == candidate
