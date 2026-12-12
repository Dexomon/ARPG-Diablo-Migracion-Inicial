extends RefCounted
## Read-only shape gate for the actual 100A disposable pilot.
const REQUIRED:={"event":["eventId","visitId","siteId","status","phaseIndex","progress","remainingMs","targetIds","siteName","targetCount"],"dungeon":["runId","layout","pendingSpawnIds","defeatedSpawnIds","exitUnlocked","completed","remaining","rewardEnabled"],"contracts":["version","boardId","offers","active","claimed"],"rift":["version","context","progressUnits","guardianReady","guardianId","state","remainingMs","elapsedMs","registered","remaining","exitUnlocked","rewardEnabled"]}
static func inspect(kind:String,s:Dictionary)->Dictionary:
	if not REQUIRED.has(kind):return {"compatible":false,"reason":"unsupported"}
	for key in REQUIRED[kind]:
		if not s.has(key):return {"compatible":false,"reason":"missing:"+key}
	match kind:
		"event":
			if s.status not in ["locked","active","success","failure"] or not s.targetIds is Array:return {"compatible":false,"reason":"event_shape"}
		"dungeon":
			if s.rewardEnabled!=false or not s.pendingSpawnIds is Array or not s.defeatedSpawnIds is Array:return {"compatible":false,"reason":"dungeon_shape"}
		"contracts":
			if s.version!="edran-contract-board-1" or not s.offers is Array or s.offers.size()!=5 or not s.claimed is Array or not s.claimed.is_empty():return {"compatible":false,"reason":"contract_shape"}
		"rift":
			if s.version!="edran-rift-1" or s.rewardEnabled!=false or not s.context is Dictionary or s.context.get("activityType") not in ["rift","extreme_rift"]:return {"compatible":false,"reason":"rift_shape"}
	return {"compatible":true,"kind":kind,"runtimeActivated":false}
