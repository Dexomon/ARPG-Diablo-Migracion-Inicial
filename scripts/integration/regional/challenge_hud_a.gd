extends "res://scripts/discovery_view/event_hud.gd"
## El encargo normal y sus alternativas comparten el mismo panel.
var challenges
var _options:VBoxContainer
var _revision:=-1

func _ready()->void:
	super._ready()
	_options=VBoxContainer.new()
	panel.get_child(0).add_child(_options)
	_abandon.pressed.connect(_leave_challenge)

func _leave_challenge()->void:
	if challenges.active() and panel.visible and not get_tree().paused:
		challenges.cancel("abandon")

func _render()->void:
	if not is_instance_valid(_options) or not is_instance_valid(challenges):
		super._render()
		return
	_options.hide()
	if challenges.active():
		var state:Dictionary=challenges._run.snapshot()
		panel.show()
		_accept.hide()
		_abandon.show()
		_abandon.disabled=false
		_title.text=challenges._row.title
		_detail.text="%s  %d/%d\n%s"%[state.text,state.progress,state.count,challenges.guidance()]
		_clock.text="Tiempo restante · %.1f s"%(state.remainingMs/1000.)
		_progress.max_value=state.count
		_progress.value=state.progress
		return
	super._render()
	if _snapshot.get("status")!="locked" or challenges.choices.is_empty():return
	_options.show()
	if _revision==challenges._revision:return
	_revision=challenges._revision
	for child in _options.get_children():
		_options.remove_child(child)
		child.queue_free()
	_options.add_child(_label("O elegí un desafío · recuperá toda la vida al completarlo",14))
	for item in challenges.choices:
		var button:=Button.new()
		button.text=item.title+"  ·  %d s"%item.steps[0].timeoutSeconds
		var details:=PackedStringArray()
		for step in item.steps:details.append("%s (%d s)"%[step.text,step.timeoutSeconds])
		button.tooltip_text="\n".join(details)
		button.custom_minimum_size.y=36
		button.pressed.connect(_select.bind(item.id,item.revision))
		_options.add_child(button)

func _select(id:String,revision:int)->void:
	if not panel.visible or not _options.visible or _revision!=revision:return
	if not challenges.accept(id,revision):
		_clock.text="Cambió la oferta. Volvé a examinar el lugar."
