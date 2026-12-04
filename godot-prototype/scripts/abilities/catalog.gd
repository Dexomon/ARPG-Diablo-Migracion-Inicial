extends RefCounted
# Provisional exercises, not a port of the seven classes' original skills.
const SKILLS = [
	{"id":"warrior_cleave","cls":"guerrero","name":"Barrido","cost":20.0,"cooldown":3.0,"damage":36,"reach":2.6,"shape":"arc","effect":""},
	{"id":"warrior_guard","cls":"guerrero","name":"Guardia","cost":25.0,"cooldown":8.0,"damage":0,"reach":0.0,"shape":"self","effect":"guard"},
	{"id":"hunter_shot","cls":"cazador","name":"Disparo preciso","cost":15.0,"cooldown":2.5,"damage":28,"reach":8.0,"shape":"arc","effect":""},
	{"id":"arcane_burst","cls":"arcanista","name":"Pulso arcano","cost":30.0,"cooldown":5.0,"damage":32,"reach":3.5,"shape":"circle","effect":""},
	{"id":"paladin_guard","cls":"paladín","name":"Bastión","cost":25.0,"cooldown":7.0,"damage":0,"reach":0.0,"shape":"self","effect":"guard"},
	{"id":"assassin_cut","cls":"asesino","name":"Corte veloz","cost":18.0,"cooldown":2.0,"damage":30,"reach":2.1,"shape":"arc","effect":""},
	{"id":"necro_pulse","cls":"nigromante","name":"Onda umbría","cost":25.0,"cooldown":4.0,"damage":26,"reach":3.0,"shape":"circle","effect":""},
	{"id":"monk_strike","cls":"monje","name":"Golpe resonante","cost":16.0,"cooldown":2.5,"damage":32,"reach":2.3,"shape":"arc","effect":""}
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
