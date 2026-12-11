extends "res://scripts/presentation_v2/artisan_responsive/artisan_gallery.gd"
func _ready()->void:
	super._ready()
	var f:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_artisan_responsive_v2/fixture.json"))
	f.revision=int(f.revision)
	for r in f.recipes:
		for m in r.materials:
			m.required=int(m.required)
			if m.owned!=null: m.owned=int(m.owned)
		if r.has("target"): r.target.index=int(r.target.index)
	configure(f)
