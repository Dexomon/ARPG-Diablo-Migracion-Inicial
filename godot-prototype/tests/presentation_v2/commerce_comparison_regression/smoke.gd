extends SceneTree
const Matrix=preload("res://scripts/presentation_v2/commerce_comparison_regression/matrix.gd")
func _initialize()->void:
	var errors:=Matrix.verify_core()
	for error in errors:push_error(error)
	quit(0 if errors.is_empty() else 1)
