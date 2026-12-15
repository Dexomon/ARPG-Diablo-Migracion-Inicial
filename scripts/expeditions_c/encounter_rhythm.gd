extends RefCounted
## Movement intents, not new combat profiles. Read only the members assigned
## to this canonical pack. Unknown and support patterns retain melee behaviour.
const PATTERNS := {
	"rush":{"name":"Avalancha","hint":"Frente compacto","beats":[0,90,180,270],"arc":0.0},
	"pincer":{"name":"Pinza","hint":"Dos alas escalonadas","beats":[0,650],"arc":0.75},
	"reserve":{"name":"Segunda línea","hint":"La retaguardia espera","beats":[0,0,2450],"arc":0.38},
	"escort":{"name":"Escolta de élite","hint":"La guardia se adelanta","beats":[0,850,1200],"arc":0.55},
	"crescent":{"name":"Media luna","hint":"Los extremos cierran el paso","beats":[0,200,1050,1800],"arc":0.90},
	"relay":{"name":"Relevos","hint":"Presión en tres tiempos","beats":[0,1050,2150],"arc":0.45},
	"screen":{"name":"Cortina","hint":"Avance y apoyo a distancia","beats":[0,450,1500,2100],"arc":0.62},
	"breakout":{"name":"Ruptura de élite","hint":"El élite abre paso","beats":[0,650,1600],"arc":0.68}
}
const MAX_DELAY_MS := 2800
const OVERLAP_MS := 700
const OVERLAP_WINDOW := 1.6

static func ranged(creature: Dictionary) -> bool:
	return creature.get("patternId","") in ["aimed-line","ground-ring"]

static func select_pattern(key: String, seed: int, rows: Array) -> String:
	var has_elite := false
	var distance_count := 0
	for row in rows:
		if row.spawn.archetype == "élite":
			has_elite = true
		if ranged(row.creature):
			distance_count += 1
	var options := ["rush","pincer","reserve","crescent","relay"]
	if has_elite:
		options = ["escort","breakout"]
	elif distance_count > 0 and distance_count < rows.size():
		options.append("screen")
	# Hash the full ID, not only the last digit of consecutive pack IDs.
	var digest := ("%s/%d/formation" % [key,seed]).sha256_text()
	return options[digest.substr(0,6).hex_to_int() % options.size()]

static func lane(pattern: String, row: Dictionary, index: int) -> Dictionary:
	var timing: Dictionary = PATTERNS[pattern]
	var slot: int = index % timing.beats.size()
	var tough: bool = row.spawn.archetype == "resistente"
	var elite: bool = row.spawn.archetype == "élite"
	var far := ranged(row.creature)
	var side := 1.0 if index % 2 == 0 else -1.0
	var arc: float = timing.arc * side
	match pattern:
		"pincer":
			if tough:
				arc = side*.20
		"reserve":
			slot = 2 if tough or slot == 2 else 0
			if slot == 0:
				arc = 0.0
		"escort":
			slot = 2 if elite else (0 if tough or index%3 == 0 else 1)
			if elite or tough:
				arc = 0.0
		"crescent":
			# Open with the two outer files. The middle follows.
			slot = 3 - slot
			if slot >= 2:
				arc *= .18
		"relay":
			arc *= .4 if slot == 0 else 1.0
		"screen":
			slot = (2 if far else 0) + index%2
		"breakout":
			slot = 0 if elite else 1 + index%2
			if elite:
				arc = 0.0
	if far:
		arc *= .42
	return {"delayMs":int(timing.beats[slot]),"side":arc}

static func delay_seconds(delay_ms: int, overlap: bool) -> float:
	var extra := OVERLAP_MS if overlap and delay_ms > 0 else 0
	return clampi(delay_ms+extra,0,MAX_DELAY_MS)/1000.0
