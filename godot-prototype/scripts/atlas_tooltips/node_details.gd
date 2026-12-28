extends RefCounted
const Design = preload("res://scripts/passive_design_core/passive_design.gd")
const Stats := {"str":"Fuerza","dex":"Destreza","int":"Inteligencia","vit":"Vitalidad","armor":"Armadura","resistance":"Resistencia","additive":"Daño aditivo","healthPct":"Vida","skillDamage":"Daño de habilidad","critChance":"Probabilidad crítica","critExtra":"Daño crítico adicional","attacksPerSecond":"Velocidad de ataque","resourceGeneration":"Generación de recurso","resourceCost":"Reducción de coste","cooldown":"Reducción de enfriamiento","block":"Bloqueo","dodge":"Esquiva","reduction":"Reducción de daño","jewelSocket":"Engarce"}
const Conditions := {"requires_verified_jewel":"Requiere una joya verificada","chosen_mastery_only":"Sólo la opción elegida","skill_cast":"Al usar la habilidad"}
var authority
var nodes := {}

func configure(provider) -> bool:
	nodes.clear()
	authority = null
	if provider == null or not provider.ready(): return false
	var graph: Dictionary = provider.graph()
	for node in graph.nodes: nodes[node.id] = node
	authority = provider
	return true

static func _amount(row: Dictionary) -> String:
	var suffix: String = {"points":" pts","socket":" huecos","absolute_aps":" ataques/s","ratio":" %"}[row.unit]
	var value: float = row.value * (100.0 if row.unit=="ratio" else 1.0)
	return "%s +%s%s" % [Stats[row.stat],String.num(value,4).trim_suffix(".0"),suffix]

func describe(id: String) -> Dictionary:
	if not nodes.has(id): return {}
	var node: Dictionary = nodes[id]
	var state: Dictionary = authority.snapshot()
	var owned: bool = id in state.allocated
	var root: bool = node.has("root")
	var assigned := "Asignado" if owned else "Sin asignar"
	var route_text := ""
	if root:
		assigned = "Raíz de clase" if node.root == state.cls else "Raíz de otra clase"
		route_text = "Raíz gratuita" if node.root == state.cls else "No disponible para tu clase"
	elif owned: route_text = "Ruta asignada"
	else:
		var quote: Dictionary = authority.quote(id)
		route_text = "Sin ruta disponible"
		if not quote.is_empty():
			var labels := PackedStringArray()
			for key in quote.path: labels.append(nodes[key].label)
			route_text = "%s · %d puntos · %s" % [" → ".join(labels),quote.cost,"disponibles" if quote.affordable else "faltan puntos"]
	var requirements := PackedStringArray()
	for key in node.get("requirements",[]):
		requirements.append("%s (%s)" % [nodes[key].label,"asignado" if key in state.allocated else "pendiente"])
	var effects := PackedStringArray(["Efecto en combate: sin bonificación activa."])
	var live: Dictionary=authority.effect_for_node(id) if authority.has_method("effect_for_node") else {}
	var proposal := Design.proposed_node(id)
	if not proposal.is_empty():
		if live.get("status")=="active":
			effects=PackedStringArray(["Efecto en combate: activo (balance piloto)."])
			for source in live.sources:
				var mod: Dictionary=proposal.options.get(source.choice,proposal)
				effects.append(_amount(mod.merged({"value":source.value}, true)))
		elif live.get("status")=="jewel_pending":
			effects.append("Engarce pendiente: no concede estadísticas.")
		else:
			effects.append("Disponible al asignar" if live.get("status")=="available" else ("Elegí una maestría" if live.get("status")=="choose_mastery" else "Propuesta inactiva"))
			if proposal.options.is_empty(): effects.append(_amount(proposal))
			else:
				for option in proposal.options:
					effects.append("%s · %s" % [option.capitalize(),_amount(proposal.options[option])])
		if Conditions.has(proposal.condition): effects.append(Conditions[proposal.condition])
	var req := "Requisitos de maestría: "+", ".join(requirements) if requirements.size() else ("Sin requisitos adicionales." if root else "Requiere conexión con la raíz.")
	if node.kind == "clave": req += " Máximo de tres claves asignadas."
	return {"id":id,"revision":state.revision,"label":node.label,"section":node.discipline+" · "+node.kind,
		"status":assigned,"cost":node.cost,"requirement":req,"route":route_text,"effects":"\n".join(effects)}
