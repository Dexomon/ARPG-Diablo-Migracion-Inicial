extends SceneTree
## QA is isolated from the user's roster. Run in the assembled PC project.
const Doll = preload("res://scripts/character/hero_doll.gd")
const Look = preload("res://scripts/character/appearance.gd")
const Roster = preload("res://scripts/character/character_roster.gd")
const Lobby = preload("res://scripts/character_lobby/character_lobby.gd")
const Fixtures = preload("res://tests/character_lobby/fixtures.gd")
var errors := 0
var checks := 0
var messages: Array[Dictionary] = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(label)

func run() -> void:
	var bank := Doll.Heroines.library()
	check(bank.size()==115,"exported geometry")
	for cls in Look.STYLES:
		for lineage in Look.Lineages.LOOKS:
			check_pair(cls,lineage,bank)
	check_fallback(bank)
	check_lobby()
	check_profiles()
	print("C-AP3 · ",checks," comprobaciones, ",errors," errores")
	quit(0 if errors==0 else 1)

func check_pair(cls: String, lineage: String, bank: Dictionary) -> void:
	var base := Look.for_lineage(cls,lineage)
	var female := Look.with_sex(base,"f")
	var tag := cls+"/"+lineage
	var actor := Doll.new()
	root.add_child(actor)
	actor.build(base)
	var old_mesh: Mesh = actor._pieces.face[0].mesh
	var old_scale := actor.scale
	var right := actor.find_child("handR",true,false) as Node3D
	var left := actor.find_child("handL",true,false) as Node3D
	var right_pose := right.global_transform
	var left_pose := left.global_transform
	for cycle in 3:
		actor.update_look(female,[])
		check(actor._pieces.face[0].mesh==bank.get(lineage+"Face"+str(base.face)),tag+" face")
		check(actor._pieces.body[0].mesh==bank.get("tunic"+str(base.build)),tag+" body")
		check(actor._pieces.lower[0].mesh==bank.get("hem"+str(base.lower)),tag+" lower")
		check(actor.scale==old_scale and right.global_transform==right_pose and left.global_transform==left_pose,tag+" anchors")
		actor.wear(Look.PREVIEW)
		var coat := cls.replace("í","i")+"Coat"+str(Look.EQUIPPED[cls][1])
		check(actor._pieces.top[0].mesh==bank.get(coat),tag+" coat")
		female.helmet=false
		actor.update_look(female,Look.PREVIEW)
		check(actor._ring.visible and actor._pieces.haircut[0].visible==(lineage=="human"),tag+" jewelry")
		female.helmet=true
		actor.update_look(base,[])
		check(actor._pieces.face[0].mesh==old_mesh and not actor._ring.visible,tag+" reset")
	actor.update_look(female,[])
	var clips := actor.animator.get_animation_list()
	check(clips.size()==17,tag+" bank")
	for clip in clips:
		actor.animator.play(clip)
		actor.animator.advance(actor.animator.get_animation(clip).length*.45)
		check(right.global_transform.is_finite() and left.global_transform.is_finite(),tag+" "+clip)
	actor.free()

func check_fallback(bank: Dictionary) -> void:
	# Withhold just one mesh from this isolated process and restore it immediately.
	var base := Look.for_lineage("monje","kireth")
	var actor := Doll.new()
	root.add_child(actor)
	actor.build(base)
	var prior: Mesh = actor._pieces.face[0].mesh
	var missing: Variant = bank.get("kirethFace0")
	bank.erase("kirethFace0")
	actor.update_look(Look.with_sex(base,"f"),[])
	if missing!=null: bank.kirethFace0=missing
	check(actor._pieces.face[0].mesh==prior and actor._pieces.body[0].mesh!=null,"fallback")
	actor.free()

func check_lobby() -> void:
	var model := Fixtures.model(12,0,1,true)
	model.capabilities.canEditAppearance=true
	model.characters[0].appearance=Look.for_lineage("guerrero","vaelun")
	model.characters[7].appearance=Look.defaults("guerrero")
	var view := Lobby.new()
	check(view.configure(model),"configure")
	view.action_requested.connect(func(request: Dictionary): messages.append(request))
	root.add_child(view)
	view._start_edit()
	check(view._editing and view.rotate_preview(45),"inspect")
	view._editor._choose_sex(1)
	check(view.request_action("back") and messages.is_empty() and view._model==model,"cancel")
	view._start_edit()
	check(Look.sex(view._editor.value())=="m","old draft discarded")
	view._editor._choose_sex(1)
	view._primary_pressed()
	check(messages.size()==1,"single request")
	if messages.size()==1:
		var edit := messages[0]
		check(edit.kind=="edit_appearance" and edit.revision==1 and edit.characterId==model.selectedId,"route")
		check(edit.appearance==Look.with_sex(model.characters[0].appearance,"f"),"selected hero only")
	model.revision=2
	model.selectedId=model.characters[2].id
	check(view.refresh(model) and view._edit.disabled,"blocked row")
	view._start_edit()
	check(not view._editing,"locked")
	view.free()

func check_profiles() -> void:
	var tmp := "user://ap3-"+Crypto.new().generate_random_bytes(12).hex_encode()
	for i in 12:
		var cls: String=Roster.Classes.IDS[i%7]
		var key: String=Look.Lineages.LOOKS.keys()[i]
		var look:=Look.for_lineage(cls,key)
		if i==0: look={}
		elif i%2==0: look=Look.with_sex(look,"f")
		var id:=Roster.create(tmp,cls,"AP3-%02d"%i,0,look)
		check(not id.is_empty(),"create "+str(i))
	var rows:=Roster.inspect(tmp,true,true)
	check(rows.size()==12 and Roster.create(tmp,"monje","Overflow",0).is_empty(),"capacity")
	for id in rows:
		var row:Dictionary=rows[id]
		var look:Dictionary=row.appearance
		if look.is_empty(): look=Look.defaults(row.classId)
		var next:=Look.with_sex(look,"m" if Look.sex(look)=="f" else "f")
		check(Roster.edit_appearance(tmp,id,row,next),"apply "+id)
		var saved:Dictionary=Roster.inspect(tmp,true,true).get(id,{})
		check(saved.get("appearance")==next and saved.get("name")==row.name,"reopen "+id)
		var store:=Roster.Store.new()
		store.directory=Roster.directory(tmp,id)
		var slots:=store.candidates()
		check(slots.size()==2,"checkpoint "+id)
		if slots.size()==2:
			for item in slots: item.profile.erase("appearance")
			check(slots[0].profile==slots[1].profile,"unrelated fields "+id)
