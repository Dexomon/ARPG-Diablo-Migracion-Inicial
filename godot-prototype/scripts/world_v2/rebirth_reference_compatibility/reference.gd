extends RefCounted
const Rules = preload("res://scripts/rebirth_core/rebirth_rules.gd")
const Activity = preload("res://scripts/activities/activity_rules.gd")
# Compare the identity and progression fields actually present in character-4.
# Do not infer missing revision, ruleset or rebirth count from progression.
static func inspect(profile: Dictionary, authority: Dictionary) -> Dictionary:
	if profile.get("schema")!="edran-character-4" or not profile.get("progression") is Dictionary: return {}
	if not Activity.shape(authority,Rules.FIELDS): return {}
	for key in ["cls","characterId","level","paragonRank"]:
		var scope: Dictionary=profile.progression if key in ["level","paragonRank"] else profile
		if typeof(scope.get(key))!=typeof(authority[key]) or scope.get(key)!=authority[key]: return {}
	var external := []
	for key in ["revision","ruleset","rebirthCount"]:
		if profile.has(key):
			if typeof(profile[key])!=typeof(authority[key]) or profile[key]!=authority[key]: return {}
		else: external.append(key)
	var result := Rules.eligibility(authority)
	if result.reason=="invalid": return {}
	return {"reference":result,"external":external,"runtimeEnabled":false}
