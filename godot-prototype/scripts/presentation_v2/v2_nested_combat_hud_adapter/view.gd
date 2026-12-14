extends VBoxContainer
var _header:=Label.new()
var _hp:=ProgressBar.new()
var _resource:=ProgressBar.new()
var _stamina:=ProgressBar.new()
var _details:=Label.new()
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for n in [_header,_hp,_resource,_stamina,_details]:
		n.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(n)
	_details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hide()
func refresh(p:Dictionary)->void:
	visible=not p.is_empty()
	if p.is_empty():return
	_header.text="Piloto · %s · Nv %d · %s"%[p.scope,p.level,p.get("class","")]
	for pair in [[_hp,"hp","hpMax"],[_resource,"resource","resourceMax"],[_stamina,"stamina","staminaMax"]]:
		pair[0].max_value=p[pair[2]]
		pair[0].value=p[pair[1]]
	var lines:Array[String]=[]
	for skill in p.skills:lines.append("%s · %s · %s"%[skill.key,skill.name,skill.caption])
	if p.has("population"):
		var pop:Dictionary=p.population
		lines.append("Activos %d · Dormidos %d · Pendientes %d"%[pop.active,pop.dormant,pop.pending])
	elif p.scope=="dungeon":
		lines.append("Amenazas restantes: "+str(p.objective.remaining)+" · "+p.objective.caption)
	elif p.scope=="rift":
		lines.append("Amenazas restantes: "+str(p.objective.remaining)+" · Ver progreso de fisura")
	if not p.target.is_empty():lines.append("Objetivo: "+str(p.target.get("name","")))
	_details.text="\n".join(lines)
func clear()->void:
	_details.text=""
	hide()
