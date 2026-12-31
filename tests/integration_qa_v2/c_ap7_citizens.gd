extends SceneTree
## Run against the assembled import. Neither opens nor writes player files.
const Citizen = preload("res://scripts/towns_c/citizen.gd")
const Life = preload("res://scripts/towns_c/town_life.gd")
const Local = preload("res://scripts/integration_c/encargo_citizen.gd")
const Village = preload("res://scripts/integration_c/encargo_villages.gd")
const Kit = preload("res://scripts/towns_c/civilian_kit.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func snapshot(actor: Citizen) -> Array:
	var result := [actor.get_meta("sex"),actor.get_meta("lineage"),actor.scale,
		actor._dye.albedo_texture.get_image().get_data()]
	for node in actor.find_children("*","MeshInstance3D",true,false):
		var part := node as MeshInstance3D
		check(part.mesh!=null and part.material_override==actor._dye,"missing mesh or dye")
		result.append(part.mesh)
	return result

func street(walk_seed: int, wardrobe_seed: int) -> Array:
	var life := Life.new()
	root.add_child(life)
	var path := PackedVector3Array([Vector3.ZERO,Vector3.RIGHT*3.0])
	life.populate([[2,path],[2,path]],walk_seed,["human","mavari","orvel","vaelun"],wardrobe_seed)
	var rows := []
	for actor in life.get_children():
		rows.append(snapshot(actor as Citizen))
	check(rows.size()==4 and rows[0][0]!=rows[1][0] and rows[2][0]!=rows[3][0],"street pairs")
	life.free()
	return rows

func _run() -> void:
	check(Kit.library().size()==15,"occupational bank")
	var rng := RandomNumberGenerator.new()
	rng.seed = 97
	for key in Local.Lineages.LOOKS:
		for sex_key in ["m","f"]:
			for variant_index in [0,5]:
				var actor := Local.new()
				root.add_child(actor)
				var profile := Roster.resident(rng)
				var original := profile.duplicate()
				actor.dress_local(profile,key,variant_index,sex_key)
				var tag: String = key+"/"+sex_key
				check(profile==original and actor.get_meta("sex")==sex_key,tag)
				check(actor._head.get_child_count()==(2 if key=="human" else 1),tag+" head")
				if sex_key=="f":
					var index: int = profile[0] if key=="human" else ((variant_index >> 2) & 1)
					var face := actor._head.get_child(0) as MeshInstance3D
					check(face.mesh==Kit.Forms.library()[key+"Face"+str(index)],tag+" face")
				if key=="tharun": check(is_instance_valid(actor._staff),tag+" rod")
				if key in ["zareth","mavari","drakhen"]: check(is_instance_valid(actor._tail),tag+" tail")
				if key=="vaelun": check(actor._feet[0].has_node("vaelunHoof"),tag+" hoof")
				actor.walking = 1.0
				actor.speaking = true
				for frame in 20: actor._pose(.04)
				check(actor._head.global_transform.is_finite(),tag+" pose")
				snapshot(actor)
				actor.free()
	for id in Roster.FIXED:
		var stage := Node3D.new()
		root.add_child(stage)
		Citizen.fixed(stage,id,Vector3.ZERO,0)
		var fixed := stage.get_child(0) as Citizen
		check(fixed.get_meta("sex")==("f" if id in Kit.FIXED_F else "m"),id)
		check(snapshot(fixed).size()==20,id+" 16 parts")
		stage.free()
	var first := street(19,117)
	check(first==street(23,117),"wardrobe independent of movement")
	check(first!=street(19,118),"district variety")
	var visitor := CharacterBody3D.new()
	root.add_child(visitor)
	for zone in Village.PLACES:
		var contacts := {}
		var street_rows := []
		for visit in 3:
			var village := Village.new()
			root.add_child(village)
			village.build(zone,visitor,531 if visit<2 else 848)
			var neighbors := []
			for row in village._people:
				var actor := row.actor as Local
				if row.speaker<0:
					neighbors.append(snapshot(actor))
					continue
				var id: String = actor.get_meta("resident_id")
				check(actor.get_meta("sex")==Kit.LOCALS[zone][row.speaker],id+" cast")
				if visit==0: contacts[id] = snapshot(actor)
				else: check(contacts[id]==snapshot(actor),id+" return")
			if visit==0: street_rows = neighbors
			elif visit==1: check(street_rows==neighbors,zone+" return")
			else: check(street_rows!=neighbors,zone+" new session")
			village.free()
		check(contacts.size()==4,zone+" speakers")
	visitor.free()
	print("C-AP7 failures ",failures)
	quit(1 if failures else 0)
