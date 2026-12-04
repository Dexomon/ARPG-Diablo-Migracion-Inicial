extends CanvasLayer

const Classes = preload("res://scripts/character/class_catalog.gd")
const Skills = preload("res://scripts/abilities/catalog.gd")
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var xp_bar: ProgressBar
var progression_label: Label
var stats_label: Label
var quest_label: Label
var skill_bar: Label
var status: Label
var notice: Label
var label: Label
var expedition_label: Label

func _ready() -> void:
	var margin := MarginContainer.new()
	margin.position = Vector2(18, 15)
	add_child(margin)
	var stack := VBoxContainer.new()
	margin.add_child(stack)
	label = Label.new()
	label.text = "EDRAN · Prueba de combate"
	label.add_theme_font_size_override("font_size", 26)
	stack.add_child(label)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(300, 24)
	stack.add_child(health_bar)
	stamina_bar = ProgressBar.new()
	stamina_bar.custom_minimum_size = Vector2(300, 18)
	stack.add_child(stamina_bar)
	progression_label = Label.new()
	stack.add_child(progression_label)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(300, 16)
	xp_bar.show_percentage = false
	xp_bar.step = 0.01
	stack.add_child(xp_bar)
	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 14)
	stack.add_child(stats_label)
	skill_bar = Label.new()
	stack.add_child(skill_bar)
	status = Label.new()
	stack.add_child(status)
	notice = Label.new()
	stack.add_child(notice)
	quest_label = Label.new()
	stack.add_child(quest_label)
	expedition_label = Label.new()
	stack.add_child(expedition_label)
	var controls := Label.new()
	controls.text = "WASD mover · Shift correr · Espacio esquivar\nF / clic ataque · Q poción · R reiniciar\nE recoger/cofre · I inventario\n1 / 2 habilidades · N personajes (calibrado)"
	stack.add_child(controls)

func refresh(player, session, remaining: int, loot_mode: String = "demo", workshop_gold: int = -1) -> void:
	label.text = "EDRAN · " + Classes.definition(player.character_class).name if player.calibrated else "EDRAN · Prueba de combate"
	health_bar.max_value = player.health.maximum
	health_bar.value = player.health.current
	stamina_bar.value = player.stamina
	var progress: Dictionary = player.progression.snapshot()
	xp_bar.max_value = maxf(1.0, progress.required)
	xp_bar.value = progress.xp
	var rank_text := "Nv. %d" % progress.level if progress.phase == "level" else "Nv. 70 · Paragon %d" % progress.paragonRank
	progression_label.text = "%s | XP %.0f / %.0f (%s)" % [rank_text, progress.xp, progress.required,"Balance" if player.calibrated else "entrenamiento"]
	var stats: Dictionary = player.stat_preview.get("effective", {})
	if not stats.is_empty():
		var heading := ("Balance equipado (combate activo)" if player.calibrated else "Balance equipado (vista previa; no aplicado)") if loot_mode == "loot2" else "Referencia Balance sin equipo (no aplicada)"
		stats_label.text = ("%s\nFUE %d · DES %d · INT %d · VIT %d\nVida %.0f · Armadura %.0f · Resistencia %.1f" % [
			heading, stats.str, stats.dex, stats.int, stats.vit, stats.health, stats.armor, stats.resistance])
		if loot_mode == "loot2":
			if player.stat_preview.get("mode") == "balance_workshop_preview":
				stats_label.text += "\nT: taller · gemas y estrellas"
			stats_label.text += "\nArma %.1f · APS %.2f · Equipo %d/7" % [stats.weapon, stats.attacksPerSecond, player.stat_preview.equipmentCount]
			if player.stat_preview.has("resonance"):
				stats_label.text += "\nC: Cubo · Poder %d/%d" % [player.stat_preview.resonance.spent,player.stat_preview.resonance.budget]
			if player.calibrated:
				stats_label.text += "\nDPS básico estimado %.1f · Crítico %.1f%%" % [player.estimated_dps,stats.critChance*100.0]
				if not player.last_combat_event.is_empty(): stats_label.text += "\nÚltimo evento: " + player.last_combat_event
	else:
		stats_label.text = "Loot 2.0 no disponible: instalar #35 y #31." if loot_mode == "unavailable" else "Estadísticas no disponibles"
	var first := Skills.get_skill(player.skill_ids[0])
	var second := Skills.get_skill(player.skill_ids[1])
	skill_bar.text = "Recurso %.0f | 1 %s %.1fs | 2 %s %.1fs" % [player.abilities.resource,first.name,player.abilities.remaining(first.id),second.name,player.abilities.remaining(second.id)]
	status.text = "Oro: %d  |  Bajas: %d  |  Pociones: %d  |  Enemigos: %d" % [workshop_gold if workshop_gold >= 0 else session.gold, session.kills, player.potions, remaining]
	if not player.health.alive():
		notice.text = "Derrotado. Presioná R para volver a intentar."
	elif remaining == 0:
		if loot_mode == "demo":
			notice.text = "Zona superada. Botín de prueba: %d objetos. R para repetir." % session.items.size()
		else:
			notice.text = "Zona superada. R para repetir."

func set_quest(text: String) -> void:
	quest_label.text = text

func set_expedition(text: String) -> void:
	expedition_label.text = text
