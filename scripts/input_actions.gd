extends RefCounted

static func configure() -> void:
	var bindings := {
		"move_left": KEY_A, "move_right": KEY_D,
		"move_forward": KEY_W, "move_backward": KEY_S,
		"run": KEY_SHIFT, "dodge": KEY_SPACE, "attack": KEY_F,
		"heal": KEY_Q, "restart": KEY_R, "interact": KEY_E, "inventory": KEY_I, "workshop": KEY_T, "paragon":KEY_P, "cube":KEY_C, "character_select":KEY_N, "dungeon_select":KEY_M, "save_character":KEY_F6, "load_character":KEY_F9, "difficulty_down":KEY_F7, "difficulty_up":KEY_F8, "refuge": KEY_H, "passive_atlas":KEY_L, "world_map":KEY_G, "local_map":KEY_TAB, "hud_details":KEY_F1, "progression_details":KEY_F2, "combat_mode":KEY_F3, "close_menu":KEY_ESCAPE, "skill_1": KEY_1, "skill_2": KEY_2, "skill_3": KEY_3, "skill_4": KEY_4, "skill_5": KEY_5, "skill_6": KEY_6, "skills_menu": KEY_K, "campaign_journal": KEY_J, "collection_codex": KEY_B
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = bindings[action]
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)
	if not InputMap.has_action("attack_mouse"):
		InputMap.add_action("attack_mouse")
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("attack_mouse", mouse):
		InputMap.action_add_event("attack_mouse", mouse)
