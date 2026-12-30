extends SceneTree
## Isolated model and editor checks. No profile files are opened here.
const Doll = preload("res://scripts/character/hero_doll.gd")
const Look = preload("res://scripts/character/appearance.gd")
const Editor = preload("res://scripts/character_lobby/appearance_editor.gd")
var failures := 0
var count := 0

func check(ok: bool, tag: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error(tag)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var kit := Doll.BattleAttire.library()
	check(kit.size()==66,"GLB")
	for cls in Look.STYLES:
		for key in Look.Lineages.LOOKS:
			var original := Look.for_lineage(cls,key)
			check(Look.with_attire(original,"classic")==original,"legacy unchanged")
			var illegal := original.duplicate(true)
			illegal.attire="arena"
			check(not Look.valid(cls,illegal),"reject unversioned attire")
			var actor := Doll.new()
			root.add_child(actor)
			actor.build(original)
			var grip := actor.find_child("handR",true,false) as Node3D
			var pose := grip.global_transform
			for sex in Look.SEX_LABELS:
				var classic := Look.with_sex(original,sex)
				actor.update_look(classic,[])
				var body: Mesh = actor._pieces.body[0].mesh
				var face: Mesh = actor._pieces.face[0].mesh
				for style in ["arena","sun","vesper"]:
					if sex=="m" and style=="vesper":
						check(Look.with_attire(classic,style).is_empty(),"reject incompatible style")
						continue
					var look := Look.with_attire(classic,style)
					var tag: String = cls+"/"+key+"/"+sex+"/"+style
					check(Look.normalized(cls,JSON.parse_string(JSON.stringify(look)))==look,tag+" JSON")
					check(Look.with_attire(look,"classic")==classic,tag+" revert")
					var stale := look.duplicate(true)
					stale.version=Look.SEX_VERSION
					check(not Look.valid(cls,stale),tag+" v3")
					for bad in [null,0,{},true,"classic","res://bad.glb"]:
						var wrong := look.duplicate(true)
						wrong.attire=bad
						check(not Look.valid(cls,wrong),tag+" reject")
					actor.update_look(look,[])
					check(actor._pieces.body[0].mesh!=body and actor._pieces.face[0].mesh==face,tag+" fit")
					check(actor._pieces.arm[0].mesh==kit.get(sex+style+"Arm0"),tag+" arms")
					if style=="vesper":
						check(actor._pieces.lower[0].mesh==kit.get("fvesperHem"+str(look.lower)),tag+" hem")
						var other := Look.with_sex(look,"m")
						check(Look.valid(cls,other) and Look.attire(other)=="classic",tag+" change")
						var forged := look.duplicate(true)
						forged.sex="m"
						check(not Look.valid(cls,forged),tag+" mismatch")
					actor.wear(Look.PREVIEW)
					check(actor._pieces.arm[0].mesh==kit.get(sex+style+"Arm1"),tag+" armour")
					check(actor._pieces.accessory[0].mesh==kit.get("clasp1"),tag+" amulet")
					check(grip.global_transform==pose,tag+" weapon anchor")
					actor.update_look(classic,[])
					check(actor._pieces.body[0].mesh==body,tag+" restore")
			actor.free()
	var editor := Editor.new()
	root.add_child(editor)
	editor.select_class("paladín")
	editor._choose_attire(1)
	editor._choose_sex(1)
	editor._choose_lineage(Look.Lineages.LOOKS.keys().find("mavari"))
	check(Look.attire(editor.value())=="arena" and Look.sex(editor.value())=="f","draft")
	editor._choose_attire(2)
	check(editor._fields.top.disabled and Look.attire(editor.value())=="sun","mask")
	editor._choose_attire(0)
	check(not editor._fields.top.disabled and not editor.value().has("attire"),"classic")
	var index := Look.ATTIRE_LABELS.keys().find("vesper")
	editor._choose_attire(index)
	editor._choose_lineage(Look.Lineages.LOOKS.keys().find("zareth"))
	check(Look.attire(editor.value())=="vesper","lineage change")
	editor._choose_sex(0)
	check(editor._attire.is_item_disabled(index) and Look.attire(editor.value())=="classic","switch")
	editor._choose_attire(index)
	check(Look.valid("paladín",editor.value()) and not editor.value().has("attire"),"guard")
	editor.free()
	print("C-AP5 ",count," checks, ",failures," failures")
	quit(1 if failures else 0)
