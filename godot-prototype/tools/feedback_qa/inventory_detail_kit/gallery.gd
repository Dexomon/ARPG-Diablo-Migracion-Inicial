extends Control
const Card=preload("res://scripts/presentation_v2/inventory_detail_kit/detail_card.gd")
func _ready()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_inventory_detail_kit_v2/fixture.json"))
	for k in ["revision","requiredLevel","ilvl","maxSockets"]: data[k]=int(data[k])
	data.price.amount=int(data.price.amount)
	for s in data.sockets:
		if s is Dictionary: s.rank=int(s.rank)
	var row:=HBoxContainer.new()
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for preset in ["standard","large_text"]:
		var v:=Card.new()
		v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(v)
		v.preset(preset)
		v.configure(data)
