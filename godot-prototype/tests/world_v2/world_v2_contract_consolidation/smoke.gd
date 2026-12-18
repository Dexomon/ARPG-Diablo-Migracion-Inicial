extends SceneTree
const B = preload("res://scripts/world_v2/world_v2_contract_consolidation/contracts.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed world_v2_contract_consolidation")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var matrix: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(B.FILE))
	var report := B.audit(matrix)
	if report.is_empty() or report.contracts.size()!=40 or not report.drift.is_empty(): return false
	var row: Dictionary=matrix.entries["GODOT-109B"]
	row.sha256[row.module]="wrong"
	if B.audit(matrix).drift!=[row.module]: return false
	matrix.schema="future"
	print("129B contracts=",report.contracts.size())
	return B.audit(matrix).is_empty()
