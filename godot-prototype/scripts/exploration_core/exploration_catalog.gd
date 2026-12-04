extends RefCounted
## Datos del navegador; no ejecuta funciones ni autoriza premios.
const FISH := [
	{"id":"Sardina","weight":46}, {"id":"Trucha","weight":28},
	{"id":"Carpa dorada","weight":14}, {"id":"Bota vieja","weight":6},
	{"id":"Pez Luna","weight":4.5}, {"id":"Pez de Sangre","weight":1.5}]
const FEATURES := [
	{"id":"fast-travel","kind":"travel","name":"Viaje rápido",
		"requirements":{"worldContract":"edran-world-1","discoveredDestination":true,"activatedWaypoint":true},
		"source":"js/main.js: travel,mapP,WPT",
		"legacyParams":{"descriptive_only":false,"activationRadiusLegacy":40,"legacyHub":"town","legacyMapIncludesD0":true,"legacyWaypointPrefixes":"fcrmlhs"}},
	{"id":"mount","kind":"travel","name":"Montura",
		"requirements":{"minLevel":20,"actorAlive":true,"paused":false},
		"source":"js/main.js: 99 Montura,G,C.mnt",
		"legacyParams":{"descriptive_only":false,"movementPct":60,"blocksAttack":true,"damageDismounts":true,"legacyKey":"G"}},
	{"id":"boat","kind":"travel","name":"Barco",
		"requirements":{"descriptive_only":true,"departureZone":"town"},
		"source":"js/main.js: seaBuild,loadZone,ca42,st44",
		"legacyParams":{"descriptive_only":true,"seaZoneLegacy":"w0","movementPct":60,"excludesMount":true,"dockTargetsLegacy":["town","w1","w2","w3","w4","w5","w6"]}},
	{"id":"archipelago","kind":"exploration","name":"Archipiélago",
		"requirements":{"descriptive_only":true},
		"source":"js/main.js: ISN,SQT,seaLayout,seaMission,seaBuild,startIsle",
		"legacyParams":{"descriptive_only":true,"maxIslands":6,"maxPlacementAttempts":800,
			"seaSizeLegacy":[5200,3800],"islandSizeLegacy":[2800,2000],
			"islandNames":["Isla Calavera","Isla del Faro","Isla Brumosa","Isla de las Sirenas","Isla del Coral","Isla Volcán","Isla Perdida","Isla del Náufrago","Isla Tortuga","Isla Esmeralda"],
			"islandMissions":[{"id":"kill","count":15},{"id":"chest","count":1},{"id":"rescue","count":3},{"id":"beast","count":1}],
			"seaMissions":[{"id":"carta"},{"id":"monstruos","count":10},{"id":"explorar","count":3},{"id":"contrabando","seconds":300}]}},
	{"id":"fishing","kind":"lifestyle","name":"Pesca",
		"requirements":{"zoneId":"town","npcId":"pescador","descriptive_only":true},
		"source":"js/main.js: FISH,fishStart,ACT.fishpull,NPCM.pescador",
		"legacyParams":{"descriptive_only":true,"species":FISH,"waitMinMs":1200,"waitMaxMs":3400,"biteMs":1300}},
	{"id":"cooking","kind":"lifestyle","name":"Cocina",
		"requirements":{"zoneId":"i2","npcId":"cocinero"},
		"source":"js/main.js: FOOD,cook,NPCM.cocinero,ca37,st37",
		"legacyParams":{"descriptive_only":true,"maxActiveFishMeals":1,"paidServices":[
			{"id":"cocinero-stew","seconds":90,"effects":[{"id":"hp","v":25,"t":"p"},{"id":"regen","v":30,"t":"f"}]},
			{"id":"cocinero-roast","seconds":90,"effects":[{"id":"critdmg","v":25,"t":"p"},{"id":"dmg","v":10,"t":"p"}]},
			{"id":"cocinero-tea","seconds":90,"effects":[{"id":"cdr","v":20,"t":"p"},{"id":"ms","v":15,"t":"p"}]}]}},
	{"id":"blessings","kind":"lifestyle","name":"Bendiciones",
		"requirements":{"zoneId":"i3","npcId":"sacerdote","descriptive_only":true},
		"source":"js/main.js: NPCM.sacerdote,setBuff,npcBuy",
		"legacyParams":{"descriptive_only":true,"services":[
			{"id":"sacerdote-minor","seconds":90,"freeLegacy":true,"fullHealLegacy":true,"effects":[{"id":"dr","v":10,"t":"p"}]},
			{"id":"sacerdote-major","seconds":120,"freeLegacy":false,"effects":[{"id":"exp","v":30,"t":"p"},{"id":"gf","v":20,"t":"p"}]}]}}
]

static func list_features() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in FEATURES:
		out.append(row.duplicate(true))
	return out

static func get_feature(id: String) -> Dictionary:
	if id.length() > 32:
		return {}
	for row in FEATURES:
		if row.id == id:
			return row.duplicate(true)
	return {}
