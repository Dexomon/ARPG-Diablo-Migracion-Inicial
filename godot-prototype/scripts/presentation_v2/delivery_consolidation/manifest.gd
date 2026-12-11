extends RefCounted
static func validate(data: Dictionary) -> bool:
	if data.get("schema") != 1 or not data.get("blocks") is Array:
		return false
	var blocks: Array = data.blocks
	if blocks.size() != 11:
		return false
	var seen := {}
	var previous := ""
	var count := 0
	for b in blocks:
		if not b is Dictionary or not b.get("files") is Array:
			return false
		if previous != "" and b.get("base") != previous:
			return false
		previous = str(b.get("head", ""))
		if previous.length() != 40:
			return false
		for f in b.files:
			if not f is Dictionary:
				return false
			var path := str(f.get("path", ""))
			if path.is_empty() or path.contains("..") or seen.has(path) or str(f.get("sha","")).length() != 40:
				return false
			seen[path] = true
			count += 1
		if not seen.has(b.get("oracle")) or not seen.has(b.get("smoke")):
			return false
	return previous == data.get("candidate_head") and count == data.get("verified_blobs")
