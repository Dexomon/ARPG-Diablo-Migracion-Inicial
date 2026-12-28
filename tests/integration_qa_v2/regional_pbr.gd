extends SceneTree
## Run on the assembled, imported project. This checks actual texture binding.
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var profiles := 0
	var textures := {}
	for zone in Landscape.Profiles.DISTRICTS:
		var node := Landscape.new()
		node._profile = Landscape.Profiles.DISTRICTS[zone]
		node._court = int(zone.right(1)) if zone.begins_with("hub/") else 0
		var palette: String = Landscape.Surfaces.BIOMES[int(zone.right(1))]
		var data := {"zoneId":zone,"paletteId":palette,"width":24,"height":24,"seed":123}
		for wall in [false,true]:
			var material := node._surface(data,6.0,wall)
			var span: Vector2 = material.get_shader_parameter("pbr_span")
			if span.x<=0 or span.y<=0: failures += 1
			for layer in ["bed","track"]:
				for kind in ["albedo","normal","orm"]:
					var slot := "%s_%s"%[layer,kind]
					var tex := material.get_shader_parameter(slot) as Texture2D
					if tex==null or tex.get_size()!=Vector2(1024,1024):
						push_error(str(zone)+" "+slot)
						failures += 1
					else:
						textures[tex.resource_path] = true
		profiles += 1
		node.free()
	if profiles!=39 or textures.size()!=21: failures += 1
	print("PBR profiles ",profiles,", maps ",textures.size(),", failures ",failures)
	quit(1 if failures else 0)
