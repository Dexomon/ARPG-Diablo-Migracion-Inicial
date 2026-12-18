extends RefCounted
const Rescue = preload("res://scripts/world_v2/regional_rescue_events/rescue.gd")
const CLUES := ["Compará las hojas talladas con el arco","Leé las vetas de azufre bajo la piedra",
	"Buscá la grieta que no recoge escarcha","Seguí los remaches de cobre","Reuní las sombras de las cinco agujas"]

static func project(m: Dictionary, sites: Array, visit: String, reserved: Array) -> Dictionary:
	var row := Rescue.base(m,"relic","site/"+m.zoneId+"/altar",sites,visit)
	if row.is_empty(): return {}
	var clue: String="site/"+m.zoneId+"/ruin"
	if clue not in sites: return {}
	var blocked := {}
	for p in reserved:
		if not p is Vector2i or not Rescue.Paths._floor(m,p): return {}
		blocked[p]=true
	for site in m.sites:
		if site.siteId!=clue: continue
		var path := Rescue.Paths._path(m,Rescue.Paths._cell(m,site),row.anchor,blocked)
		if path.size()<2: return {}
		row["clue"]=CLUES[row.act]
		row["path"]=path
		row["clueRef"]=clue
		return row
	return {}
