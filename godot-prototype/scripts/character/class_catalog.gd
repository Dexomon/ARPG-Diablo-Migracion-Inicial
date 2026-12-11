extends RefCounted
## Canonical class identifiers from Balance #31, presentation and starter
## training range are local gameplay choices, not a new balance curve.
const DEFAULT := "guerrero"
const IDS := ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]
const DEFINITIONS := {
	"guerrero":{"name":"Guerrero","attribute":"str","color":"#c29961","reach":2.4,"shape":"arc","asset":"res://assets/models/warrior_reference.glb","description":"Combate cercano y guardia."},
	"cazador":{"name":"Cazador","attribute":"dex","color":"#81b586","reach":64.0,"shape":"single","asset":"","description":"Ataque dirigido a distancia."},
	"arcanista":{"name":"Arcanista","attribute":"int","color":"#a39be1","reach":64.0,"shape":"single","asset":"","description":"Pulso de área y proyectil arcano."},
	"paladín":{"name":"Paladín","attribute":"str","color":"#dfcd9d","reach":2.4,"shape":"arc","asset":"","description":"Defensa y golpes de luz."},
	"asesino":{"name":"Asesino","attribute":"dex","color":"#8a8690","reach":2.1,"shape":"arc","asset":"","description":"Ataques cercanos y rápidos."},
	"nigromante":{"name":"Nigromante","attribute":"int","color":"#8599b9","reach":64.0,"shape":"single","asset":"","description":"Poder umbrío a distancia; invocaciones pendientes."},
	"monje":{"name":"Monje","attribute":"dex","color":"#cb9578","reach":2.2,"shape":"arc","asset":"","description":"Golpes cercanos y concentración."}
}

static func valid(cls: Variant) -> bool:
	return cls is String and IDS.has(cls)

static func definition(cls: String) -> Dictionary:
	if not valid(cls): return {}
	return DEFINITIONS[cls].duplicate(true).merged({"id":cls})

static func list_classes() -> Array:
	return IDS.map(func(id): return definition(id))

# Preserve #42/#43 warrior checkpoints; six new class directories are independent.
static func profile_directory(root: String, cls: String) -> String:
	if not valid(cls): return ""
	if cls == DEFAULT: return root
	return root.path_join("class-" + ("paladin" if cls == "paladín" else cls))
