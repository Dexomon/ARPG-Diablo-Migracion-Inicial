extends SceneTree
const R=preload("res://scripts/presentation_v2/v2_inventory_quality_review/review.gd")
func _initialize()->void:
	for size in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		for s in [1.0,1.25,1.5]:
			var p=R.plan(size,s)
			assert(p.bagColumns>=1 and p.bagColumns<=6 and not p.mutatesInventory)
	assert(R.plan(Vector2i(960,540),1.5).layout=="stacked_tabs")
	assert(R.plan(Vector2i(1920,1080),1.0).layout=="three_columns")
	quit()
