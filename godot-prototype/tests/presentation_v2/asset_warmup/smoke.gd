extends SceneTree
const Warm=preload("res://scripts/presentation_v2/asset_warmup/warmup.gd")
func _initialize()->void:
	var w:=Warm.new()
	var failed:=0
	var dto:={"confirmed":true,"visitId":"fixture","biome":"forest","profile":"low","environment":"open","actors":[{"creatureId":"forest-wolf","lod":1}]}
	var plan:=w.plan(dto)
	if plan.is_empty() or plan.sourceBytes>plan.maxSourceBytes or plan.paths.size()>plan.maxCount: failed+=1
	if w.begin(dto,false) or not w.begin(dto,true): failed+=1
	while w.inspection().pending>0:
		if w.step("other",true).size()!=0: failed+=1
		var result:=w.step("fixture",true)
		if result.is_empty(): failed+=1; break
	if not w.inspection().missing.is_empty(): failed+=1
	w.clear()
	if w.inspection().retained!=0: failed+=1
	print("ASSET_WARMUP failed=",failed)
	quit(0 if failed==0 else 1)
