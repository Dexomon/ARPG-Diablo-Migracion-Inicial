# 120C · Condiciones de lanzamiento

- SkillRules.cast_terms(skill, rune, cost_reduction, cooldown_reduction)
  recibe las dos fichas de catálogo y dos fracciones finitas. Devuelve cost
  entero y cooldownSeconds con el mismo redondeo y límites que quote_cast.
  Runa de otro ID o fracción inválida devuelve {}. Solo quote_cast comprueba
  nivel, recurso y disponibilidad. No usar la ficha para autorizar acciones.
- SkillPanel.read_effective es una lectura opcional del perfil de Arena.
  Sin ella, la ficha indica que no se incluye equipo.
- c120_skill_card.gd::describe(plan, stats, kind_label) devuelve label, body
  y terms. Requiere el plan de ExecutionSpec, effective y el rótulo localizado.
  Sin plan o sin términos válidos devuelve {}. El panel reconstruye los textos
  al refrescar la lista y al elegir la habilidad. No conserva copias de equipo.
- Los alcances son máximos teóricos o radios, según el efecto. El adaptador
  comparte velocidad, vida del proyectil y radios con la ficha. Obstáculos y
  objetivos pueden acortarlos. El coeficiente de arma no predice daño final.
