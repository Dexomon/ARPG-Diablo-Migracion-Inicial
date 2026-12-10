extends SceneTree
## Load every scene as a resource, without triggering demo or gameplay callbacks.
func scan(directory: String, scenes: Array[String]) -> void:
	for file in DirAccess.get_files_at(directory):
		if file.ends_with(".tscn"): scenes.append(directory.path_join(file))
	for child in DirAccess.get_directories_at(directory):
		scan(directory.path_join(child),scenes)

func _initialize():
	var scenes: Array[String] = []
	var failed := []
	scan("res://scenes",scenes)
	for path in scenes:
		if not load(path) is PackedScene: failed.append(path)
	print("Recursos de escena: ",scenes.size()," · fallos: ",failed)
	quit(int(not failed.is_empty() or scenes.is_empty()))
