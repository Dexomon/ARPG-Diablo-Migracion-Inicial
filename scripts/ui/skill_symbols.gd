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
