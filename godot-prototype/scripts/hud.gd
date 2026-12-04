extends CanvasLayer

var health_bar: ProgressBar
var stamina_bar: ProgressBar
var quest_label: Label
var skill_bar: Label
var status: Label
var notice: Label
var label: Label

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
	skill_bar = Label.new()
	stack.add_child(skill_bar)
	status = Label.new()
	stack.add_child(status)
	notice = Label.new()
	stack.add_child(notice)
	quest_label = Label.new()
	stack.add_child(quest_label)
	var controls := Label.new()
	controls.text = "WASD mover · Shift correr · Espacio esquivar\nF / clic ataque · Q poción · R reiniciar\nE recoger/cofre · I inventario\n1 Barrido · 2 Guardia"
	stack.add_child(controls)

func refresh(player, session, remaining: int) -> void:
	health_bar.max_value = player.health.maximum
	health_bar.value = player.health.current
	stamina_bar.value = player.stamina
	skill_bar.text = "Recurso %.0f | Barrido %.1fs | Guardia %.1fs" % [player.abilities.resource, player.abilities.remaining("warrior_cleave"), player.abilities.remaining("warrior_guard")]
	status.text = "Oro: %d  |  Bajas: %d  |  Pociones: %d  |  Enemigos: %d" % [session.gold, session.kills, player.potions, remaining]
	if not player.health.alive():
		notice.text = "Derrotado. Presioná R para volver a intentar."
	elif remaining == 0:
		notice.text = "Zona superada. Botín de prueba: %d objetos. R para repetir." % session.items.size()

func set_quest(text: String) -> void:
	quest_label.text = text
