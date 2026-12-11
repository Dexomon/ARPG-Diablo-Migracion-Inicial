extends SceneTree
const Card=preload("res://scripts/presentation_v2/inventory_detail_kit/detail_card.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_inventory_detail_kit_v2/fixture.json"))
	# JSON numeric values need explicit normalization for this integer DTO.
	for k in ["revision","requiredLevel","ilvl","maxSockets"]: data[k]=int(data[k])
	data.price.amount=int(data.price.amount)
	for s in data.sockets:
		if s is Dictionary: s.rank=int(s.rank)
	var v:=Card.new()
	root.add_child(v)
	var failed:=0
	for size in [Vector2(420,500),Vector2(540,600)]:
		for preset in ["standard","high_contrast","large_text"]:
			v.preset(preset)
			v.size=size
			if not v.configure(data): failed+=1
			await process_frame
			await process_frame
			var r:=v.inspection()
			if r.lineCount<16 or not r.card.grow(1).encloses(r.footerRect) or not r.card.grow(1).encloses(r.scrollRect): failed+=1
			if not v.tooltip_text_for(data).contains(data.affixes[-1].label): failed+=1
	if not Card.describe(data.merged({"confirmed":false},true)).is_empty(): failed+=1
	v.clear()
	v.free()
	print("DETAIL_CARD failed=",failed)
	quit(0 if failed==0 else 1)
