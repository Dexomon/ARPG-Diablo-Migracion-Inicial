extends RefCounted
## Original abstract glyphs: categories communicate the type of action, not imported art.
const GLYPHS := {
	"strike":'<path d="M6 26L25 7M12 8l12 12M6 20l6 6"/>',
	"area":'<circle cx="16" cy="16" r="10"/><circle cx="16" cy="16" r="3"/><path d="M16 2v6m0 16v6M2 16h6m16 0h6"/>',
	"projectile":'<path d="M4 25L26 6l-3 10-7-7 10-3M3 16l8-6M13 29l7-8"/>',
	"movement":'<path d="M5 9l9 7-9 7m10-14 9 7-9 7M2 16h7"/>',
	"heal":'<path d="M13 5h6v8h8v6h-8v8h-6v-8H5v-6h8z"/>',
	"defense":'<path d="M16 3l11 5v10q-3 8-11 12Q8 26 5 18V8zM10 16l4 4 8-9"/>',
	"magic":'<path d="M16 2l4 10 10 4-10 4-4 10-4-10-10-4 10-4z"/>',
	"summon":'<circle cx="16" cy="10" r="5"/><path d="M5 28q0-13 11-13t11 13M3 8l4 3m22-3-4 3"/>',
	"channel":'<path d="M18 2L7 18h9l-2 12 11-17h-9z"/>'
}
var cache := {}
func icon(kind: String) -> Texture2D:
	var group := "magic"
	if kind in ["aoe","zone","pulse","frostnova","e_ring","storm","rain","e_blackhole","e_meteor","spiral","orbit"]: group="area"
	elif kind in ["proj","fan","e_barrage","boomer","blades","mark"]: group="projectile"
	elif kind in ["dash","leap","recall","e_blink","charge"]: group="movement"
	elif kind in ["heal","drain","potion"]: group="heal"
	elif kind in ["shield","absorb","buff"]: group="defense"
	elif kind in ["turret","totem","e_summon"]: group="summon"
	elif kind in ["beam","e_chain","overload","contagio"]: group="channel"
	elif kind in ["attack","melee"]: group="strike"
	if cache.has(group): return cache[group]
	var image := Image.new()
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 32 32"><g stroke="#e0d3b5" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" fill="none">'+GLYPHS[group]+'</g></svg>'
	if image.load_svg_from_string(svg)!=OK: return null
	cache[group]=ImageTexture.create_from_image(image)
	return cache[group]

# Edran's own engraved sigils. Each combination identifies a specific catalog ID;
# rune selection does not change the identity of a skill on the action bar.
# Shapes are deliberately simple enough to survive reduction to 26 pixels.
const MOTIFS := {
	"blade": '<path d="M5 27L21 6l6-3-2 7L9 29M5 17l10 9"/>',
	"hammer": '<path d="M7 28l13-17M15 4l12 5-4 8-12-6z"/>',
	"crack": '<path d="M3 9l9 5-5 5 10 3 1 7M12 14l9-5 8 3M17 22l9-3"/>',
	"horn": '<path d="M4 20l5-9 9 4q6-1 10-8l-2 13q-7 6-18 3zM10 12l-4-4M15 25l-2 5"/>',
	"swirl": '<path d="M17 3C4 2 1 15 8 22s20 3 21-6S15 6 12 15s10 10 9 2"/>',
	"fist": '<path d="M6 24V12l4-3 3 2 2-5 4 1 2 4 5-1v11l-6 8H12zM11 15h15M16 11v4M21 11v4"/>',
	"wing": '<path d="M4 28L16 13 28 4l-3 9-7 4 5 1-8 6-5 1zM12 22l11-11"/>',
	"heart": '<path d="M16 27L5 17C-1 6 11 3 16 11 21 3 33 6 27 17zM7 17h5l3-5 3 8 3-3h6"/>',
	"ring": '<ellipse cx="16" cy="16" rx="12" ry="9"/><ellipse cx="16" cy="16" rx="5" ry="3"/>',
	"mark": '<path d="M16 3l9 13-9 13-9-13zM16 11v10M11 16h10"/>',
	"bull": '<path d="M5 4q1 12 8 10L9 26l7 3 7-3-4-12q7 2 8-10M13 21h6"/>',
	"totem": '<path d="M9 4h14l-2 7 3 6-4 5 3 6H9l3-6-4-5 3-6zM11 11h10m-9 11h8"/>',
	"shield": GLYPHS.defense,
	"jump": '<path d="M3 26l10-17 8 12 8-17M19 5h10v10M3 29h26"/>',
	"rain": '<path d="M4 7l8-4-5 13M13 12l8-4-5 13M21 17l8-4-5 13M4 24l3 5"/>',
	"wave": '<path d="M2 20q6-18 13 0t14 0M2 26q6-10 13 0t14 0"/>',
	"crown": '<path d="M4 8l7 6 5-11 5 11 7-6-4 17H8zM8 28h16"/>',
	"hoof": '<path d="M6 5l7 2 3 9-6 9-6-2zM20 6l6-1 3 18-7 3-5-9z"/>',
	"spear": '<path d="M4 28L25 7M19 5l10-2-2 10-3-5zM4 22l6 6"/>',
	"bow": '<path d="M5 5q23 1 22 22L5 5M5 5v22h22M4 28L24 8M18 8h6v6"/>',
	"arrow": '<path d="M4 25L27 5m-12 1 12-1-1 12M4 18v7h7"/>',
	"fan": '<path d="M5 27l8-22m-6 2 6-2 3 5M5 27L26 8m-8 0h8v8M5 27l23-7m-5-4 5 4-4 6"/>',
	"trap": '<path d="M3 23h26L23 11l-4 6-3-8-4 8-3-6zM7 26h18M16 3v4"/>',
	"boomer": '<path d="M4 8l24 2-10 19-5-4 4-10-11 1zM7 20l-4 5"/>',
	"tower": '<path d="M7 27h18l-4-7V7H11v13zM6 5h20M13 12h6M16 3V1"/>',
	"beam": '<path d="M4 25L24 5l3 3L7 28zM5 12l6 2M23 19l6 2M16 3l2 5"/>',
	"beacon": '<path d="M7 28h18M16 28V9M10 9l6-6 6 6-6 6zM4 10q-1 9 6 12M28 10q1 9-6 12"/>',
	"skull": '<path d="M8 22Q1 20 4 11 7 3 16 3t12 8q3 9-4 11v5H8zM10 14h3m6 0h3M16 19l-2 3h4M12 25v3m8-3v3"/>',
	"spark": GLYPHS.channel,
	"void": '<circle cx="16" cy="16" r="12"/><path d="M16 4q17 5 4 16t-13-4q2-10 9-5t0 8"/>',
	"snow": '<path d="M16 2v28M4 9l24 14M4 23L28 9M12 5l4 4 4-4M12 27l4-4 4 4M4 14l6-1 1-5M28 18l-6 1-1 5"/>',
	"fire": '<path d="M16 3q-3 8 4 10l3-6q11 19-5 22T5 17q1-5 6-8-1 6 4 9z"/>',
	"orb": '<circle cx="16" cy="16" r="11"/><path d="M8 12q3-6 8-6M8 23l17-13M16 27l11-15"/>',
	"meteor": '<path d="M19 12l9-9-4 10 6-1-9 11M20 17a9 9 0 1 1-9-9zM4 27l5-5"/>',
	"chain": '<path d="M7 3l-4 6 6 5 6-7-4-4M17 25l6 4 6-7-6-5zM10 21l12-12M13 18l-3-3M19 12l3 3"/>',
	"star": GLYPHS.magic,
	"cross": GLYPHS.heal,
	"sun": '<circle cx="16" cy="16" r="8"/><path d="M16 1v6m0 18v6M1 16h6m18 0h6M5 5l4 4m14 14 4 4M27 5l-4 4M9 23l-4 4"/>',
	"halo": '<ellipse cx="16" cy="8" rx="11" ry="4"/><path d="M7 19l9-6 9 6-3 10H10zM12 19h8"/>',
	"dagger": '<path d="M6 28l5-5-4-4 4-4 4 4L27 3l-3 17-7 3-3 6-4-4"/>',
	"drop": '<path d="M16 3Q5 16 5 21a11 9 0 0 0 22 0Q27 16 16 3zM10 22q1 4 6 4"/>',
	"smoke": '<path d="M3 26q16 1 9-9T23 7M12 29q19 0 12-10T29 3M4 18q-2-7 5-10"/>',
	"shadow": '<path d="M24 4Q3 3 4 19t23 7Q13 21 24 4zM9 12l5 3"/>',
	"bone": '<path d="M5 18l13-13q-1-6 5-3l2 3q6-1 5 5l-7 2-12 13q1 6-5 4l-2-3q-6 1-4-5z"/>',
	"soul": '<path d="M12 29Q2 18 10 9l6-6-1 9q9-1 10 7t-8 10M11 18h3m5 0h3"/>',
	"palm": '<path d="M8 27L5 15l3-3 4 7V5l3-2 2 3v9l2-12 3 2-1 11 3-8 3 2-2 12-7 7z"/>',
	"lotus": '<path d="M16 27Q2 27 3 12q6 0 10 6L16 3l3 15q4-6 10-6 1 15-13 15z"/>',
	"dragon": '<path d="M5 27q2-13 14-13l-6-8 8 2 7-4-2 8 4 4-7 1q-3 10-12 10zM23 12h2"/>',
	"kick": '<path d="M6 4l9 3 3 9 10 3-1 6-14-3-5-8-4 5M5 27h23"/>',
	"mountain": '<path d="M3 27L13 7l6 9 4-5 6 16zM9 15l4 4 4-5"/>',
	"eye": '<path d="M2 16Q16 0 30 16 16 32 2 16z"/><circle cx="16" cy="16" r="5"/>'
}
const CLASS_COLORS := {"guerrero":"#e7b675","cazador":"#9bd3a4","arcanista":"#bdb3ff","paladin":"#f3d87e","asesino":"#c2a8e6","nigromante":"#95cbd5","monje":"#efab83"}
const IDENTITIES := {
	"guerrero": ["crack+hammer","blade+arrow","horn+star","swirl+blade","fist+crown","heart+cross","blade+ring","mark+blade","bull+arrow","horn+crack","totem+blade","shield+crack","jump+hammer","rain+blade","wave+crack","crown+hammer","hoof+crack","horn+wave","blade+swirl","spear+ring"],
	"cazador": ["rain+arrow","jump+bow","fan+arrow","trap+fire","arrow+blade","mark+skull","boomer+blade","tower+spark","beam+arrow","beacon+arrow","swirl+arrow","drop+chain","rain+bow","arrow+spark","ring+arrow","rain+skull","fan+bow","spark+arrow","trap+void","rain+drop"],
	"arcanista": ["snow+ring","fire+orb","shield+star","meteor+rain","beam+spear","heart+soul","orb+ring","mark+star","beam+snow","tower+orb","beacon+star","spark+swirl","meteor+fire","snow+shield","chain+spark","void+star","rain+star","ring+star","meteor+snow","void+swirl"],
	"paladin": ["hammer+sun","shield+sun","sun+ring","cross+star","mark+sun","fire+sun","hammer+ring","mark+cross","wing+arrow","totem+sun","shield+fire","beam+sun","wave+sun","wing+halo","ring+sun","crown+sun","jump+hammer","beam+star","sun+wave","halo+wing"],
	"asesino": ["dagger+arrow","shadow+arrow","fan+dagger","drop+dagger","smoke+shield","dagger+skull","boomer+dagger","mark+dagger","trap+tower","beacon+shadow","swirl+dagger","drop+chain","dagger+swirl","shadow+star","rain+dagger","shadow+dagger","jump+dagger","smoke+drop","shadow+eye","dagger+fan"],
	"nigromante": ["bone+spear","skull+fire","skull+bone","mark+soul","drop+heart","crown+skull","skull+ring","mark+skull","beam+soul","totem+bone","soul+chain","tower+bone","soul+heart","void+orb","bone+skull","skull+drop","skull+wing","void+soul","wave+skull","void+skull"],
	"monje": ["fist+fan","kick+swirl","palm+wave","lotus+heart","dragon+arrow","palm+fan","orb+ring","palm+mark","dragon+fist","beam+star","lotus+crack","swirl+orb","wave+orb","kick+ring","meteor+lotus","fist+crown","fist+spark","kick+spark","wave+lotus","rain+fist"]
}
const CLASS_EMBLEMS := {"guerrero":"blade","cazador":"bow","arcanista":"star","paladin":"sun","asesino":"dagger","nigromante":"bone","monje":"lotus"}

func skill_icon(id: String, fallback_kind: String = "") -> Texture2D:
	var parts := id.split("/")
	if parts.size() != 2 or not IDENTITIES.has(parts[0]) or not parts[1].is_valid_int():
		return icon(fallback_kind)
	var index := parts[1].to_int()
	if index < 0 or index >= IDENTITIES[parts[0]].size() or str(index) != parts[1]:
		return icon(fallback_kind)
	var key: PackedStringArray = IDENTITIES[parts[0]][index].split("+")
	return _engraving(id,CLASS_COLORS[parts[0]],key[0],key[1])

func class_icon(cls: String) -> Texture2D:
	var key := "paladin" if cls == "paladín" else cls
	if not CLASS_EMBLEMS.has(key): return icon("magic")
	return _engraving("class/"+key,CLASS_COLORS[key],CLASS_EMBLEMS[key],"")

func _engraving(key: String, color: String, primary: String, accent: String) -> Texture2D:
	if cache.has(key): return cache[key]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="1" y="1" width="62" height="62" rx="9" fill="#141c23" stroke="'+color+'" stroke-width="2"/><path d="M5 15V5h10M49 5h10v10M5 49v10h10M49 59h10V49" fill="none" stroke="'+color+'" stroke-opacity=".60" stroke-width="2"/><path d="M32 5l27 27-27 27L5 32z" fill="'+color+'" fill-opacity=".09"/>'
	var transform := "translate(8 8) scale(1.5)" if accent.is_empty() else "translate(6 5) scale(1.4)"
	svg += '<g transform="'+transform+'" fill="none" stroke="'+color+'" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">'+MOTIFS[primary]+'</g>'
	if not accent.is_empty():
		svg += '<circle cx="49" cy="49" r="13" fill="#141c23" stroke="'+color+'" stroke-width="1.5"/><g transform="translate(39 39) scale(.63)" fill="none" stroke="#fff2d5" stroke-width="2.7" stroke-linecap="round" stroke-linejoin="round">'+MOTIFS[accent]+'</g>'
	svg += '</svg>'
	var engraving := Image.new()
	if engraving.load_svg_from_string(svg) != OK: return icon("magic")
	cache[key] = ImageTexture.create_from_image(engraving)
	return cache[key]
