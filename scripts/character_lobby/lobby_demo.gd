extends Control
## Deliberately isolated fixture. No persistence or scene transition.
const Lobby = preload("res://scenes/character_lobby/character_lobby.tscn")
const Fixtures = preload("res://tests/character_lobby/fixtures.gd")
const Feedback = preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const Style = preload("res://scripts/character_lobby/lobby_theme.gd")
var lobby:Control
var snapshot:Dictionary
var feedback:Node
var response:Label

func _ready() -> void:
	var root:=VBoxContainer.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var toolbar:=HBoxContainer.new()
	root.add_child(toolbar)
	Style.label(toolbar,"QA AISLADA · PERFILES FICTICIOS",16,Style.GOLD)
	for n in [0,1,7,12]:
		Style.button(toolbar,"%d filas"%n,func(): _load_fixture(n))
	Style.button(toolbar,"Movimiento reducido",_reduce)
	response=Style.label(toolbar,"Sin autoridad real",13,Style.MUTED)
	response.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	feedback=Feedback.new()
	# Dummy driver must not be interpreted as an audible test.
	feedback.simulate_playback=DisplayServer.get_name()=="headless"
	add_child(feedback)
	lobby=Lobby.instantiate()
	lobby.size_flags_vertical=Control.SIZE_EXPAND_FILL
	lobby.action_requested.connect(_intent)
	root.add_child(lobby)
	lobby.bind_feedback(feedback)
	_load_fixture(7)

func _process(_delta:float) -> void:
	if is_instance_valid(feedback): feedback.advance(Time.get_ticks_msec())

func _load_fixture(n:int) -> void:
	snapshot=Fixtures.model(n,0,snapshot.get("revision",0)+1,true)
	snapshot.capabilities.canDelete=true
	snapshot.capabilities.maxCharacters=12
	lobby.refresh(snapshot)
	response.text="Fixture renovado · sin guardados"

func _reduce() -> void:
	snapshot.capabilities.reducedMotion=not snapshot.capabilities.reducedMotion
	snapshot.revision+=1
	lobby.refresh(snapshot)

func _intent(req:Dictionary) -> void:
	snapshot.revision+=1
	if req.kind=="select_character":
		snapshot.selectedId=req.characterId
		snapshot.message="Fixture: selección reflejada."
	elif req.kind=="delete_character":
		snapshot.status="error"
		snapshot.message="Fixture: solicitud registrada; ningún guardado fue eliminado."
	else: snapshot.message="Fixture: intención %s; no se ejecuta una partida."%req.kind
	response.text="Recibida: "+req.kind
	lobby.refresh(snapshot)
