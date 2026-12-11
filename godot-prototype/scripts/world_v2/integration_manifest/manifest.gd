extends RefCounted
const Manifest = preload("manifest_data.gd")
static func snapshot() -> Dictionary:
	return Manifest.DATA.duplicate(true)

## Explicitly return a review list, not an import operation.
static func review() -> Dictionary:
	var out := {"reuse":[],"candidateAdd":[],"requiresReview":[],"unresolved":[],"automaticImportAllowed":false}
	var indexed := {}
	for row in Manifest.DATA.entries:
		if indexed.has(row.path):
			out.unresolved.append(row.path)
		indexed[row.path] = true
		match row.status:
			"identical": out.reuse.append(row.path)
			"missing_in_A": out.candidateAdd.append(row.path)
			"conflict": out.requiresReview.append(row.path)
			_: out.unresolved.append(row.path)
	for row in Manifest.DATA.entries:
		for dep in row.deps:
			if not indexed.has(dep):
				out.unresolved.append(dep)
	return out

static func integration_gaps() -> Array[Dictionary]:
	return [
		{"field":"version","source":"edran-world-v2-layout-1","target":"edran-region-1","policy":"new validator and explicit selection"},
		{"field":"width,height","source":"V2 expanded","target":"v1 canonical regeneration","policy":"never masquerade as v1"},
		{"field":"gates","source":"gate-v2 with returnGateId","target":"legacy World.get_gate","policy":"map approved edges and reject mismatches"},
		{"field":"spawns","source":"packs.members plus guardian","target":"spawns + Population.compose","policy":"single population source; avoid duplicate packs"},
		{"field":"props","source":"sites/sectors/routes","target":"props and independent SitePlanner","policy":"avoid reprojecting POI; define decor DTO"},
		{"field":"paletteId","source":"style + world biome","target":"paletteId","policy":"read canonical region biome"},
		{"field":"arrival","source":"entrance or reciprocal gate","target":"World returnGateId","policy":"authority confirms contact and destination before commit"},
		{"field":"waypoint","source":"explicit candidate","target":"WaypointPlacement on field","policy":"preserve IDs, no new unlock"},
		{"field":"level,difficulty","source":"act band, 0..3","target":"Bridge eligibility/frozen context","policy":"do not extend to Tormento without canonical profiles"}
	]
