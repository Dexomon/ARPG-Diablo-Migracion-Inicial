extends PanelContainer
var _hp:ProgressBar
var _resource:ProgressBar
var _stamina:ProgressBar
var _status:Label
var _skills:Label
var _target:Label
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var stack:=VBoxContainer.new()
	stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(stack)
	_status=Label.new();stack.add_child(_status)
	_hp=_bar(stack);_resource=_bar(stack);_stamina=_bar(stack)
	_skills=Label.new();_skills.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;stack.add_child(_skills)
	_target=Label.new();_target.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;stack.add_child(_target)
	for child in stack.get_children():child.mouse_filter=Control.MOUSE_FILTER_IGNORE
func _bar(stack:VBoxContainer)->ProgressBar:
	var bar:=ProgressBar.new()
	bar.custom_minimum_size=Vector2(180,16)
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stack.add_child(bar)
	return bar
func show_frame(frame:Dictionary)->void:
	if not is_node_ready():return
	if frame.is_empty():hide();return
	_hp.max_value=frame.hpMax;_hp.value=frame.hp
	_resource.max_value=frame.resourceMax;_resource.value=frame.resource
	_stamina.max_value=frame.staminaMax;_stamina.value=frame.stamina
	var p:Dictionary=frame.population
	_status.text="Piloto · Nv %d · %s | Activos %d · Dormidos %d · Pendientes %d · Bajas %d"%[frame.level,frame.class,p.active,p.dormant,p.pending,p.dead]
	var lines:Array[String]=[]
	for row in frame.skills:lines.append("%s · %s · %s · coste %.1f"%[row.key,row.name,row.caption,row.cost])
	_skills.text="Vida · Recurso · Aguante\n"+"\n".join(lines)+("\nAcción en curso" if frame.busy else "")
	var t:Dictionary=frame.target
	_target.text="" if t.is_empty() else "%s %s %s %s"%[t.name,t.phase,t.shield,t.warning]
	show()
