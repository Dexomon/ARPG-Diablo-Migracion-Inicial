extends ScrollContainer
const Kit=preload("res://scripts/presentation_v2/item_icon_readability/readable_icons.gd")
var kit:=Kit.new()
func _ready()->void:
	var list:=VBoxContainer.new()
	add_child(list)
	for r in kit.catalog():
		var row:=HBoxContainer.new()
		list.add_child(row)
		var label:=Label.new()
		label.text=r.id
		label.custom_minimum_size.x=180
		row.add_child(label)
		for mode in Kit.MODES:
			for size in Kit.SIZES:
				var icon:=TextureRect.new()
				icon.texture=kit.icon(r.id,mode,size)
				icon.custom_minimum_size=Vector2(size,size)
				row.add_child(icon)
