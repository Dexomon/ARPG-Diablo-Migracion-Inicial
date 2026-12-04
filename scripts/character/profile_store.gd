extends RefCounted
## Two-slot local checkpoint journal. Checksums detect corruption, not cheating.
## Each write replaces only the older slot; the newest valid checkpoint stays.
const FORMAT := "edran-character-1"
const MAX_BYTES := 16 * 1024 * 1024
const MAX_SEQUENCE := 9007199254740991
var directory := "user://edran-character"

func _path(slot: int) -> String:
	return directory.path_join("profile_%d.json" % slot)

func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES: return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK: return {}
	var decoded: Variant = parser.data
	if not decoded is Dictionary or decoded.get("format") != FORMAT or not decoded.get("payload") is String or not decoded.get("sha256") is String: return {}
	var payload: String = decoded.payload
	if payload.sha256_text() != decoded.sha256: return {}
	if parser.parse(payload) != OK: return {}
	var body: Variant = parser.data
	if not body is Dictionary or not body.get("profile") is Dictionary: return {}
	var sequence: Variant = body.get("sequence")
	if not (sequence is int or sequence is float) or not is_finite(sequence) or sequence < 1 or sequence > MAX_SEQUENCE or floor(sequence) != sequence: return {}
	body.sequence = int(sequence)
	return body

func candidates() -> Array:
	var entries: Array = []
	for slot in 2:
		var entry := _read(_path(slot))
		if not entry.is_empty():
			entry.slot = slot
			entries.append(entry)
	entries.sort_custom(func(a,b): return a.sequence > b.sequence)
	return entries

func has_files() -> bool:
	return FileAccess.file_exists(_path(0)) or FileAccess.file_exists(_path(1))

func save(profile: Dictionary, preserve_slot: int = -1) -> bool:
	if profile.is_empty(): return false
	var existing := candidates()
	var previous: int = existing[0].sequence if not existing.is_empty() else 0
	if previous >= MAX_SEQUENCE: return false
	var slot: int = 1-preserve_slot if preserve_slot in [0,1] else (1-existing[0].slot if not existing.is_empty() else 0)
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK: return false
	var payload := JSON.stringify({"sequence":previous+1,"profile":profile},"",false,true)
	var envelope := JSON.stringify({"format":FORMAT,"payload":payload,"sha256":payload.sha256_text()},"",false,true)
	if envelope.to_utf8_buffer().size() > MAX_BYTES: return false
	var tmp := _path(slot) + "." + Crypto.new().generate_random_bytes(8).hex_encode() + ".tmp"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file == null: return false
	file.store_string(envelope)
	file.flush()
	file.close()
	if _read(tmp).is_empty():
		DirAccess.remove_absolute(tmp)
		return false
	var target := _path(slot)
	if FileAccess.file_exists(target) and DirAccess.remove_absolute(target) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if DirAccess.rename_absolute(tmp,target) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	return not _read(target).is_empty()
