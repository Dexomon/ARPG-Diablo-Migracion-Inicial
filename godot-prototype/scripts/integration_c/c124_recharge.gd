extends RefCounted
## Two sequential charges. The ongoing deadline belongs to the previous cast.
## Once another charge is spent only its own interval goes at the back.
static func spend(current: Dictionary, seconds: float) -> Dictionary:
	return {"left": current.get("left", seconds), "duration": seconds}

static func change(before: Dictionary, after: Dictionary, resource: String) -> String:
	if before.is_empty() or after.is_empty(): return ""
	var lines := PackedStringArray()
	if before.cost != after.cost:
		lines.append("%s %d → %d" % [resource, before.cost, after.cost])
	if before.cooldownSeconds != after.cooldownSeconds:
		lines.append("Recarga %s → %s s por uso" % [
			String.num(before.cooldownSeconds, 4), String.num(after.cooldownSeconds, 4)])
	return "\n".join(lines)
