extends SceneTree
const Kit=preload("res://scripts/presentation_v2/item_icon_readability/readable_icons.gd")
func _initialize()->void:
	var k:=Kit.new()
	var failed:=0
	for r in k.catalog():
		for mode in Kit.MODES:
			for size in Kit.SIZES:
				var t:=k.icon(r.id,mode,size)
				if t==null or t.get_width()!=size or t.get_height()!=size: failed+=1
				if k.icon(r.id,mode,size)!=t: failed+=1
	if k.icon("invalid")!=null or k.icon("base_casco","standard",13)!=null: failed+=1
	k.clear()
	if k.inspection().cached!=0: failed+=1
	print("READABLE_ICONS failed=",failed)
	quit(0 if failed==0 else 1)
