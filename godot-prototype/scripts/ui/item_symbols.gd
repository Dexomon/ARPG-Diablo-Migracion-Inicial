extends RefCounted
# Original symbolic item silhouettes, independent of imported game assets.
const SHAPES := {
	"arma":'<path d="M8 24L24 5l3-1-1 4L12 28zM5 21l7 7m-5-2-4 4"/>',
	"casco":'<path d="M6 16C6 3 26 3 26 16v8l-5 4-3-7h-4l-3 7-5-4zM6 16h20M14 16v5m4-5v5"/>',
	"pecho":'<path d="M11 4l5 4 5-4 8 6-5 6-2-3v15H10V13l-2 3-5-6zM16 8v20M11 17h10"/>',
	"guantes":'<path d="M7 27v-9L4 12q0-3 3-2l4 5V5q0-3 3-1v9-9q3-2 4 1v8-7q3-2 4 1v8-4q4-2 4 2v8l-4 6z"/>',
	"botas":'<path d="M10 4h13v13l4 4v6H5q-3-3 0-6l5-4zM10 9h13M5 23h22"/>',
	"anillo":'<circle cx="16" cy="19" r="9"/><path d="M9 9l4-6h6l4 6-7 4z"/>',
	"amuleto":'<path d="M5 5Q16 25 27 5M16 15l5 6-5 8-5-8z"/>'
}
const WEAPON_SHAPES := {
	"arco":'<path d="M9 3Q33 16 9 29zm0 0v26M4 16h22l-4-4m4 4-4 4"/>',
	"baculo":'<path d="M8 29L21 8m-4-5 6 0 5 6-5 6h-6l-3-6z"/>',
	"varita":'<path d="M5 27L23 9l4 4L9 31zM24 3v5m5-2-3 3m4 5-5-1"/>',
	"martillo":'<path d="M8 28L19 13l4 3L12 31zM10 7l5-5 15 10-5 6z"/>',
	"guadana":'<path d="M7 29L20 6M20 6Q7 0 3 13Q10 4 20 6"/>',
	"hacha":'<path d="M7 29L23 6M10 4l7 1 2 5-3 6-10 1z"/>',
	"maza":'<path d="M7 29L20 13l4 3L11 31zM15 5l6-3 7 5 1 7-6 4-9-5z"/>',
	"daga":'<path d="M9 24L27 4l-6 22-8 2zM6 22l8 8m-7-3-4 4"/>',
	"garras":'<path d="M5 27l4-10 6-5 8-8-4 13 8-10-5 15 6-8-4 13-8 3z"/>',
	"nudillos":'<path d="M5 13h22v13H5zM6 13V8h5v5m0 0V6h5v7m0 0V6h5v7m0 0V8h5v5M8 19h16"/>'
}
var _cache := {}
func icon(slot: String, base_id: String = "") -> Texture2D:
	var key := base_id if WEAPON_SHAPES.has(base_id) else slot
	if _cache.has(key): return _cache[key]
	var shape: String = WEAPON_SHAPES.get(key,SHAPES.get(slot,""))
	if shape.is_empty(): return null
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32"><g fill="none" stroke="#e4e4df" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'+shape+'</g></svg>'
	var img := Image.new()
	if img.load_svg_from_string(svg) != OK: return null
	var texture := ImageTexture.create_from_image(img)
	_cache[key] = texture
	return texture
