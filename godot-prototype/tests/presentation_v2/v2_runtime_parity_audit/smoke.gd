extends SceneTree
const A=preload("res://scripts/presentation_v2/v2_runtime_parity_audit/audit.gd")
func _initialize()->void:
	var s={"version":"edran-contract-board-1","boardId":"fixture","offers":[{},{},{},{},{}],"active":[],"claimed":[]}
	assert(A.inspect("contracts",s).compatible)
	for k in A.REQUIRED.contracts:
		var missing:=s.duplicate(true);missing.erase(k)
		assert(not A.inspect("contracts",missing).compatible)
	s.claimed=["x"]
	assert(not A.inspect("contracts",s).compatible)
	for k in ["event","dungeon","rift","unknown"]:assert(not A.inspect(k,{}).compatible)
	quit()
