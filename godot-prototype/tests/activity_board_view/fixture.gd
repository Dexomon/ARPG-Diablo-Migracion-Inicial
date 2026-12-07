extends RefCounted
const Contracts=preload("../../scripts/activities/contract_catalog.gd")
static func model()->Dictionary:
	var offers:=[]
	for type in ["contract","rift","extreme_rift"]:
		var ctx:={"activityType":type,"cls":"monje","level":70,"difficultyIndex":3,"unlockedTorment":0,"highestRift":0,"tier":int(type=="extreme_rift"),"stones":1,"seed":42,"runId":"demo/"+type}
		var o:={"context":ctx,"progress":0,"status":"offered"}
		if type=="contract":
			o.boardId="demo";o.offer=Contracts.generate_offers(42,"demo",70)[0]
		offers.append(o)
	return {"characterId":"demo","revision":1,"offers":offers,"activeId":"","nowMs":0,"receipts":[],"paused":false,"capabilities":{"start":true,"quote":true}}
