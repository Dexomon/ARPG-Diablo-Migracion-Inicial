extends RefCounted
## Visual casting only. The 16-field roster, dialogue IDs and world RNG stay intact.
const Forms = preload("res://scripts/character/heroine_kit.gd")
const PATH := "res://assets/edran_towns_c/civilian_attire.glb"

# Explicit models in dialogue order, including the fourth workshop contact.
const LOCALS := {
	"f0":"fmff","h0":"fmff","c0":"fmfm","r0":"fmmf","m0":"fmmm",
	"f1":"fmmf","h1":"mffm","c1":"fmmm","r1":"fmmf","m1":"fmfm",
	"f2":"fmff","h2":"fmmm","c2":"mfff","r2":"mfmf","m2":"fmff",
	"f3":"mfmf","h3":"fmfm","c3":"fmmf","r3":"ffmf","m3":"fmfm",
	"f4":"fmff","h4":"fmmf","c4":"mfmf","r4":"fmff","m4":"fmfm"
}
# Existing portrait IDs. Never choose a service provider at random.
const FIXED_F := ["NPC-001","NPC-003","NPC-005","NPC-008","NPC-022"]
static var _bank := {}
static var _loaded := false

static func neighbor(seed_value: int, ordinal: int) -> String:
	# Each pair contains both models. The starting order varies independently.
	var pair := ordinal >> 1
	var first := hash([seed_value,pair]) & 1
	return "f" if (ordinal & 1)==first else "m"

static func library() -> Dictionary:
	if _loaded: return _bank
	_loaded = true
	if ResourceLoader.exists(PATH):
		var scene := load(PATH) as PackedScene
		if scene != null:
			var source := scene.instantiate()
			for node in source.find_children("*","MeshInstance3D",true,false):
				var part := node as MeshInstance3D
				if part.mesh != null: _bank[str(part.name)] = part.mesh
			source.free()
	if _bank.is_empty(): push_warning("Falta el vestuario civil. Se conserva el modelo base.")
	return _bank

static func resolve(profile: Array, lineage: String, variation: int) -> Dictionary:
	var kit := library()
	var forms := Forms.library()
	var names := {
		"face":lineage+"Face"+str(profile[0] if lineage=="human" else ((variation >> 2) & 1)),
		"body":"tunic"+str(profile[2]),
		"top":"civilTop"+str(profile[3]),
		"lower":("civilLower" if profile[4] in [2,3] else "hem")+str(profile[4]),
		"arm":"civilArm"+str(profile[5]),
		"accessory":("civilDetail" if profile[9] in [6,9] else "detail")+str(profile[9])
	}
	if lineage=="human" and profile[1]<4: names.haircut = "cut"+str(profile[1])
	var pieces := {}
	for family in names:
		var key: String = names[family]
		var mesh: Mesh = kit.get(key) if key.begins_with("civil") else forms.get(key)
		if mesh==null: return {}
		pieces[family] = mesh
	return pieces
