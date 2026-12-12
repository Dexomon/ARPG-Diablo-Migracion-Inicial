extends RefCounted
const ACTIONS:={"move":["move_forward","move_left","move_backward","move_right"],"attack":["attack","attack_mouse"],"skill1":["skill_1"],"skill2":["skill_2"],"heal":["heal"],"dodge":["dodge"],"map":["local_map"],"interact":["interact"],"close":["close_menu"]}
const LABELS:={"move":"Moverse","attack":"Ataque básico","skill1":"Habilidad 1","skill2":"Habilidad 2","heal":"Curar","dodge":"Esquivar","map":"Mapa local","interact":"Interactuar","close":"Cerrar"}
## A supplies available actions as semantic IDs; never enables input or reads input state.
static func project(screen:String,confirmed_actions:Array,interaction_label:String="")->Array[Dictionary]:
	var out:Array[Dictionary]=[]
	if screen not in ["title","region","hub","contracts","dungeon","rift"]:return out
	var allowed:Array=[]
	match screen:
		"title":allowed=["open_pilot"]
		"contracts":allowed=["close","select_contract"]
		"region":allowed=["move","attack","skill1","skill2","heal","dodge","map","interact"]
		"hub":allowed=["move","map","interact","open_contracts","start_rift","start_extreme"]
		"dungeon","rift":allowed=["move","attack","skill1","skill2","heal","dodge","interact"]
	for id in allowed:
		if id not in confirmed_actions:continue
		if id=="interact" and interaction_label.strip_edges().is_empty():continue
		var label:String=LABELS.get(id,{"open_pilot":"Entrar al piloto","select_contract":"Seleccionar contrato","open_contracts":"Tablero de contratos","start_rift":"Iniciar fisura normal","start_extreme":"Iniciar fisura extrema T1"}.get(id,""))
		if id=="interact":label=interaction_label.substr(0,100)
		var keys:Array[String]=[]
		for action in ACTIONS.get(id,[]):
			if not InputMap.has_action(action):continue
			for event in InputMap.action_get_events(action):
				var key:=""
				if event is InputEventKey:
					var code:Key=event.physical_keycode if event.physical_keycode!=KEY_NONE else event.keycode
					if code!=KEY_NONE:key=OS.get_keycode_string(code)
				elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:key="Click izq."
				elif event is InputEventJoypadButton:key="Mando "+str(event.button_index)
				if not key.is_empty() and not key in keys:keys.append(key)
		if ACTIONS.has(id) and keys.is_empty():continue
		out.append({"id":id,"label":label,"binding":" / ".join(keys) if not keys.is_empty() else "Botón"})
	return out
