extends Control
## QA adapter only: no profile IDs generated or persisted, no success simulated.
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const F=preload("res://tests/character_lobby/fixtures.gd")
const Feedback=preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const Style=preload("res://scripts/character_lobby/lobby_theme.gd")
var lobby:Control
var feedback:Node
var snapshot:Dictionary
var result:Label

func _ready() -> void:
	var base:=VBoxContainer.new()
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var header:=HBoxContainer.new()
	base.add_child(header)
	Style.label(header,"QA · PERFILES FICTICIOS · NINGÚN GUARDADO",14,Style.GOLD)
	Style.button(header,"Salón fixture",func(): _fixture("select"))
	Style.button(header,"Taller fixture",func(): _fixture("create"))
	Style.button(header,"Movimiento reducido",_reduce)
	result=Style.label(header,"Intenciones de vista",13,Style.MUTED)
	result.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	feedback=Feedback.new()
	feedback.simulate_playback=DisplayServer.get_name()=="headless"
	add_child(feedback)
	lobby=Lobby.instantiate()
	lobby.size_flags_vertical=Control.SIZE_EXPAND_FILL
	lobby.action_requested.connect(_receive)
	base.add_child(lobby)
	lobby.bind_feedback(feedback)
	_fixture("create")

func _process(_delta:float) -> void:
	if is_instance_valid(feedback): feedback.advance(Time.get_ticks_msec())

func _fixture(mode:String) -> void:
	snapshot=F.creation(snapshot.get("revision",0)+1,2,0)
	snapshot.mode=mode
	snapshot.message="Proveedor QA: perfiles ficticios, sin autoridad real."
	lobby.refresh(snapshot)

func _reduce() -> void:
	snapshot.revision+=1
	snapshot.capabilities.reducedMotion=not snapshot.capabilities.reducedMotion
	lobby.refresh(snapshot)

func _receive(req:Dictionary) -> void:
	snapshot.revision+=1
	result.text="Intención: "+req.kind
	snapshot.status="ready"
	snapshot.message="Proveedor QA: intención registrada, sin guardados."
	match req.kind:
		"select_character": snapshot.selectedId=req.characterId
		"open_create": snapshot.mode="create"
		"back": snapshot.mode="select"
		"create_character":
			snapshot.status="error"
			snapshot.message="QA: creación no disponible. Se registró la solicitud; no se creó ningún perfil."
		_: pass
	lobby.refresh(snapshot)
