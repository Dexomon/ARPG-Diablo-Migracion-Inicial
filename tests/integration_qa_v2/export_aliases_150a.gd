extends SceneTree
## La exportación también procesa galerías y pruebas que no se abren con F5.
var files := 0
var aliases := 0
var errors := 0
var declaration := RegEx.new()

func _initialize() -> void:
	if declaration.compile("(?m)^[\\t ]*const[\\t ]+([A-Za-z_][A-Za-z_0-9]*)[\\t ]*(?::[\\t ]*\\w*[\\t ]*)?=[\\t ]*preload[\\t ]*\\(") != OK:
		quit(2)
		return
	for path in ["res://scripts", "res://tools", "res://tests", "res://assets", "res://balance", "res://loot"]:
		if not DirAccess.dir_exists_absolute(path): continue
		scan(path)
	print("150A export · %d scripts, %d alias de preload, %d conflictos" % [files, aliases, errors])
	quit(0 if files > 0 and aliases > 0 and errors == 0 else 1)

func scan(folder: String) -> void:
	for child in DirAccess.get_directories_at(folder):
		scan(folder.path_join(child))
	for entry in DirAccess.get_files_at(folder):
		if not entry.ends_with(".gd"): continue
		files += 1
		var path := folder.path_join(entry)
		var source := FileAccess.get_file_as_string(path)
		for hit in declaration.search_all(source):
			aliases += 1
			var identifier := hit.get_string(1)
			if ClassDB.class_exists(identifier):
				errors += 1
				push_error("%s · El alias %s coincide con una clase nativa" % [path, identifier])
