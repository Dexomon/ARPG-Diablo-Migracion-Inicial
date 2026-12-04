extends RefCounted
const Catalog = preload("res://scripts/items/catalog.gd")

# Direct port of 007D.1 eligibility and rarity/ancestral probability only.
# No RNG, affixes, item budget, sockets or production item generation.
const RARITIES = ["común", "poco común", "épico", "legendario", "mítico", "primordial"]
const SOURCES = ["normal", "élite", "minijefe", "jefe", "contrato", "alijo", "fisura", "fisura-extrema"]
const TABLES = [
	[0,[60,30,9,1,0,0]], [1,[50,32,14,3.8,0.2,0]],
	[2,[42,34,18,5.5,0.5,0]], [3,[35,35,22,7,1,0]],
	[8,[20,30,35,12,2.9,0.1]], [13,[10,25,40,20,4.8,0.2]],
	[23,[5,15,45,28,6.6,0.4]]
]

static func _integer(value: Variant, lo: int, hi: int) -> bool:
	return value is int and value >= lo and value <= hi

static func valid_context(c: Dictionary) -> bool:
	for key in ["encounterId", "rewardId"]:
		var value = c.get(key)
		if not value is String or value.strip_edges().is_empty() or value.length() > 128:
			return false
	if not c.get("source") in SOURCES or not c.get("cls") in Catalog.CLASSES:
		return false
	if not _integer(c.get("encounterLevel"), 1, 70) or not _integer(c.get("playerLevel"), 1, 70):
		return false
	if not _integer(c.get("difficultyIndex"), 0, 23) or not _integer(c.get("unlockedTorment", 0), 0, 20) or not _integer(c.get("highestRift", 0), 0, 100):
		return false
	if c.difficultyIndex >= 4 and (c.encounterLevel != 70 or c.playerLevel != 70 or c.get("unlockedTorment", 0) < c.difficultyIndex - 3):
		return false
	return true

static func probabilities(c: Dictionary) -> Dictionary:
	if not valid_context(c):
		return {}
	var difficulty: int = c.difficultyIndex
	var lower: Array = TABLES[0]
	var upper: Array = TABLES[-1]
	for row in TABLES:
		if row[0] <= difficulty:
			lower = row
		if row[0] >= difficulty:
			upper = row
			break
	var f: float = 0.0 if lower[0] == upper[0] else float(difficulty - lower[0]) / float(upper[0] - lower[0])
	var weights: Array[float] = []
	for i in range(RARITIES.size()):
		weights.append(lerpf(float(lower[1][i]), float(upper[1][i]), f))
	var level: int = mini(c.playerLevel, c.encounterLevel)
	if level < 20:
		weights[3] = 0.0
	if level < 45:
		weights[4] = 0.0
	if level != 70 or difficulty - 3 < 5 or c.get("unlockedTorment", 0) < 5 or c.get("highestRift", 0) < 25:
		weights[5] = 0.0
	var total := 0.0
	for weight in weights:
		total += weight
	var result := {}
	for i in range(RARITIES.size()):
		result[RARITIES[i]] = weights[i] / total
	return result

static func ancestral(c: Dictionary) -> float:
	if not valid_context(c):
		return -1.0
	var torment: int = c.difficultyIndex - 3
	return 0.10 + 0.005 * maxi(0, torment - 5) if torment >= 1 and c.playerLevel == 70 and c.encounterLevel == 70 else 0.0
