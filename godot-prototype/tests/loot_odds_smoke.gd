extends SceneTree
const Odds = preload("res://scripts/items/loot_odds.gd")

func _initialize() -> void:
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/loot-odds.json"))
	var failed := 0
	for entry in cases:
		var c: Dictionary = entry.context
		# Godot JSON parses integral numbers as floats. Only normalize known fixture fields.
		for field in ["encounterLevel","playerLevel","difficultyIndex","unlockedTorment","highestRift"]:
			c[field] = int(c[field])
		var actual := Odds.probabilities(c)
		var ancestor := Odds.ancestral(c)
		var match_ok: bool = true
		if entry.expected == null:
			match_ok = actual.is_empty() and ancestor == -1.0
		else:
			match_ok = actual.size() == 6 and absf(ancestor - entry.expected.ancestral) < 1e-12
			var sum := 0.0
			for rarity in Odds.RARITIES:
				var p: float = actual.get(rarity, -1.0)
				sum += p
				match_ok = match_ok and absf(p - entry.expected.probabilities[rarity]) < 1e-12
			match_ok = match_ok and absf(sum - 1.0) < 1e-12
		if not match_ok:
			failed += 1
			push_error("Parity failed: " + str(c))
	print("LOOT_ODDS_PARITY: ", cases.size()-failed, "/", cases.size())
	quit(1 if failed else 0)
