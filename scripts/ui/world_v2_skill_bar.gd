extends PanelContainer
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
var _labels:Array[Label]=[]
var _elapsed:=0.0
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var row:=HBoxContainer.new()
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(row)
	for i in range(6):
		var l:=Label.new()
		l.custom_minimum_size=Vector2(96,56)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter=Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_size_override("font_size",12)
		row.add_child(l)
		_labels.append(l)
func refresh(player)->void:
	if not is_node_ready():return
	if not is_instance_valid(player) or player.skill_runtime==null:
		hide()
		return
	var state:Dictionary=player.skill_authority.snapshot()
	for i in range(6):
		var q:Dictionary=player.skill_runtime.inspection(i)
		var skill:=Catalog.get_skill(state.slots[i])
		var status:String={"locked":"Nv %d"%skill.unlockLevel,"pending":"Pendiente","resource":"Recurso","channel":"Canalizando","return":"Regresar","ok":"Lista"}.get(q.reason,"%.1f s"%float(q.remaining))
		_labels[i].text="%d · %s\n%s"%[i+1,skill.name,status]
		_labels[i].modulate=Color("#e6cf98") if q.allowed else Color("#a6a7ac")
	show()
