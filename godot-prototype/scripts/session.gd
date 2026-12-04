extends RefCounted

# Disposable rewards only; production Loot 2.0 is deliberately not ported here.
var gold: int = 0
var kills: int = 0
var items: Array[String] = []
var awarded: Dictionary = {}

func award(id: int, boss: bool, gold_reward: int = -1) -> bool:
	if awarded.has(id):
		return false
	awarded[id] = true
	kills += 1
	gold += gold_reward if gold_reward >= 0 else (75 if boss else 10)
	items.append("Reliquia de prueba" if boss else "Fragmento de hueso")
	return true
