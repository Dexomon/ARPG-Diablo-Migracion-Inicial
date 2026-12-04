extends RefCounted
# Provisional exercises, not a port of the seven classes' original skills.
const SKILLS = [
	{"id":"warrior_cleave","cls":"guerrero","name":"Barrido","cost":20.0,"cooldown":3.0,"damage":36,"reach":2.6,"shape":"arc","effect":""},
	{"id":"warrior_guard","cls":"guerrero","name":"Guardia","cost":25.0,"cooldown":8.0,"damage":0,"reach":0.0,"shape":"self","effect":"guard"},
	{"id":"hunter_shot","cls":"cazador","name":"Disparo preciso","cost":15.0,"cooldown":2.5,"damage":28,"reach":8.0,"shape":"single","effect":""},
	{"id":"arcane_burst","cls":"arcanista","name":"Pulso arcano","cost":30.0,"cooldown":5.0,"damage":32,"reach":3.5,"shape":"circle","effect":""},
	{"id":"paladin_guard","cls":"paladín","name":"Bastión","cost":25.0,"cooldown":7.0,"damage":0,"reach":0.0,"shape":"self","effect":"guard"},
	{"id":"assassin_cut","cls":"asesino","name":"Corte veloz","cost":18.0,"cooldown":2.0,"damage":30,"reach":2.1,"shape":"arc","effect":""},
	{"id":"necro_pulse","cls":"nigromante","name":"Onda umbría","cost":25.0,"cooldown":4.0,"damage":26,"reach":3.0,"shape":"circle","effect":""},
	{"id":"monk_strike","cls":"monje","name":"Golpe resonante","cost":16.0,"cooldown":2.5,"damage":32,"reach":2.3,"shape":"arc","effect":""},
	{"id":"hunter_volley","cls":"cazador","name":"Salva de flechas","cost":30.0,"cooldown":5.0,"damage":34,"reach":6.0,"shape":"arc","effect":""},
	{"id":"arcane_lance","cls":"arcanista","name":"Lanza astral","cost":18.0,"cooldown":2.5,"damage":30,"reach":7.0,"shape":"single","effect":""},
	{"id":"paladin_radiance","cls":"paladín","name":"Resplandor","cost":20.0,"cooldown":3.0,"damage":32,"reach":2.8,"shape":"circle","effect":""},
	{"id":"assassin_whirl","cls":"asesino","name":"Corte circular","cost":28.0,"cooldown":5.0,"damage":35,"reach":2.7,"shape":"circle","effect":""},
	{"id":"necro_bolt","cls":"nigromante","name":"Dardo umbrío","cost":16.0,"cooldown":2.5,"damage":29,"reach":6.5,"shape":"single","effect":""},
	{"id":"monk_focus","cls":"monje","name":"Concentración","cost":25.0,"cooldown":7.0,"damage":0,"reach":0.0,"shape":"self","effect":"guard"}
]

static func get_skill(id: String) -> Dictionary:
	for skill in SKILLS:
		if skill.id == id:
			return skill.duplicate(true)
	return {}

static func for_class(cls: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for skill in SKILLS:
		if skill.cls == cls:
			result.append(skill.duplicate(true))
	return result

# Existing coefficients preserve the training relative damage; not ported
# canonical class rotations. Self skills cannot be used as an attack.
static func attack_coefficient(id: String) -> float:
	var skill := get_skill(id)
	return float(skill.damage)/28.0 if not skill.is_empty() and skill.damage > 0 else 0.0
