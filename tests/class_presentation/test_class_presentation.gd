extends SceneTree
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
const Demo = preload("res://scenes/qa/class_presentation_demo.tscn")
var checks:=0
var failures:=0
func check(value: bool, label: String) -> void:
	checks+=1
	if not value:
		failures+=1
		push_error(label)
func _initialize()->void: call_deferred("run")
func find_animation(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found := find_animation(child)
		if found != null: return found
	return null
func run()->void:
	var art_hashes: Dictionary={}
	check(Catalog.all().size()==7,"seven canonical classes")
	for row in Catalog.all():
		check(Catalog.Classes.valid(row.id),"canonical ID")
		check(row.name==Catalog.Classes.definition(row.id).name,"catalog name")
		check(Color.html_is_valid(row.accent),"accent")
		for k in Catalog.KINDS:
			var art:=Catalog.visual(row.id,k)
			check(not art.fallback and art.texture is Texture2D,"resource "+row.id+" "+k)
			check(art.texture.get_size()==Vector2(256,256),"size "+row.id+" "+k)
			var im:Image=art.texture.get_image()
			check(im!=null and not im.is_empty(),"image")
			if im!=null and not im.is_empty():
				var digest:=im.get_data().hex_encode().sha256_text()
				check(not art_hashes.has(digest),"unique art")
				art_hashes[digest]=true
		var packed:=load(row.referenceModelPath) as PackedScene
		check(packed!=null,"real model "+row.id)
		if packed!=null:
			var model:=packed.instantiate()
			root.add_child(model)
			var player:=find_animation(model)
			check(player!=null,"real animation "+row.id)
			if player!=null:
				for clip in ["idle","walk","attack","dodge","defeat"]:
					var match_clip:=false
					for name in player.get_animation_list():
						if String(name)==clip or String(name).ends_with("/"+clip) or String(name).ends_with("_"+clip): match_clip=true
					check(match_clip,row.id+" imported clip "+clip)
			model.queue_free()
		var altered:=Catalog.describe(row.id)
		altered.name="MODIFIED"
		check(Catalog.describe(row.id).name==row.name,"defensive copy")
	for id in ["","unknown","paladin",null,42]:
		check(Catalog.describe(id).is_empty(),"unknown ID")
		for kind in Catalog.KINDS:
			var generic:=Catalog.visual(id,kind)
			check(generic.fallback and generic.texture is Texture2D,"generic fallback")
	check(Catalog.visual("guerrero","invalid").is_empty(),"invalid kind")
	for dims in [Vector2i(960,540),Vector2i(1280,720)]:
		var viewport:=SubViewport.new()
		viewport.size=dims
		root.add_child(viewport)
		var d:=Demo.instantiate()
		viewport.add_child(d)
		await process_frame
		await process_frame
		var screen:=Rect2(Vector2.ZERO,Vector2(dims))
		var state:Dictionary=d.inspection()
		check(state.cards.size()==7,"cards")
		check(screen.encloses(state.detailRect) and screen.encloses(state.portraitRect),"visible detail "+str(dims))
		for id in state.cards:
			var row:Dictionary=state.cards[id]
			check(screen.encloses(row.rect),"card "+id+" "+str(dims))
			check(row.rect.encloses(row.iconRect) and row.rect.encloses(row.labelRect),"contents "+id+" "+str(dims))
			check(row.iconRect.size.x>=64 and row.iconRect.size.y>=64,"mini "+id)
			check(d.select_class(id),"selection")
			var picked:Dictionary=d.inspection()
			check(picked.selected==id and picked.name==Catalog.describe(id).name,"correct displayed class")
			check(picked.cards.values().filter(func(v):return v.pressed).size()==1 and picked.cards[id].pressed,"one selection")
		check(not d.select_class("invalid"),"unknown selection")
		viewport.queue_free()
		await process_frame
	print("CLASS_PRESENTATION ",checks-failures,"/",checks)
	quit(1 if failures else 0)
