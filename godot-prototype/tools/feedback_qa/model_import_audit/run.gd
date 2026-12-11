extends SceneTree
const MANIFEST = "res://assets/edran_model_import_audit_v2/manifest.json"
func _initialize() -> void:
	call_deferred("_run")

func _scan(n: Node, r: Dictionary) -> void:
	if n is MeshInstance3D:
		r.meshes += 1
		if n.mesh != null:
			for i in range(n.mesh.get_surface_count()):
				var mat = n.get_active_material(i)
				if mat != null:
					r.materials += 1
					if mat is BaseMaterial3D and mat.albedo_texture != null:
						r.textures += 1
	if n is Skeleton3D:
		r.bones += n.get_bone_count()
	if n is AnimationPlayer:
		for clip in n.get_animation_list():
			if not String(clip) in r.clips:
				r.clips.append(String(clip))
	if n is Node3D and (not n.position.is_finite() or not n.scale.is_finite()):
		r.errors.append("nonfinite_transform")
	for child in n.get_children():
		_scan(child, r)

func _run() -> void:
	var f = FileAccess.open(MANIFEST, FileAccess.READ)
	if f == null:
		quit(1)
		return
	var data = JSON.parse_string(f.get_as_text())
	var results: Array = []
	var failures = 0
	for row in data.resources:
		var r = {"path": row.path, "meshes": 0, "bones": 0, "materials": 0, "textures": 0, "clips": [], "errors": []}
		if ResourceLoader.exists(row.path, "PackedScene"):
			var scene = ResourceLoader.load(row.path, "PackedScene")
			if scene is PackedScene:
				var instance = scene.instantiate()
				if instance != null:
					root.add_child(instance)
					_scan(instance, r)
					instance.free()
		if r.meshes == 0:
			r.errors.append("no_mesh_or_load_failed")
		if row.kind == "rig" and r.bones != int(row.joints):
			r.errors.append("bone_count_mismatch")
		for expected in row.clips:
			var found = false
			for actual in r.clips:
				if actual == expected or actual.ends_with("/" + expected):
					found = true
			if not found:
				r.errors.append("missing_clip:" + expected)
		if not r.errors.is_empty():
			failures += 1
		results.append(r)
	DirAccess.make_dir_recursive_absolute("user://feedback_qa")
	var out = FileAccess.open("user://feedback_qa/model_import_audit.json", FileAccess.WRITE)
	if out == null:
		quit(1)
		return
	out.store_string(JSON.stringify({"engine": Engine.get_version_info(), "rows": results, "failed": failures}, "\t"))
	print("MODEL_IMPORT_AUDIT rows=", results.size(), " failed=", failures)
	quit(0 if failures == 0 else 1)
