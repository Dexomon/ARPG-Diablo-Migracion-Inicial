extends RefCounted

# Returns lines and intent; the caller alone records game events.
static func training_keeper(journal) -> Dictionary:
	var p: Dictionary = journal.snapshot("arena_training")
	if p.is_empty():
		return {"line":"Bienvenido a la arena de práctica.","intent":"none"}
	if p.completed:
		return {"line":"Has superado la prueba. Descansá antes de continuar.","intent":"none"}
	if p.index == 2:
		return {"line":"Buen trabajo. La prueba ha terminado.","intent":"report"}
	return {"line":"Vencí a los esqueletos y a su jefe. Después regresá conmigo.","intent":"none"}
