extends RefCounted
## Keep the original registry in charge of variants, orientation and LOD.
const ROOT := "res://assets/edran_bestiary_c/"

static func resolve(source: String) -> String:
	var key := source.get_file().get_basename()
	match source.get_base_dir():
		"res://assets/models":
			if key == "esqueleto":
				key = "skeleton-crypt"
			elif key == "rey_esqueleto":
				key = "rey-esqueleto"
			else:
				return source
		"res://assets/edran_creatures", "res://assets/edran_creatures_v2", "res://assets/edran_world_detail":
			pass
		_:
			return source
	var candidate := ROOT + key + ".glb"
	return candidate if ResourceLoader.exists(candidate,"PackedScene") else source
