extends Node3D
## Reuses reserved inactive POIs; no extra world collision or reward authority.
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Combat=preload("res://scripts/combat.gd")
const CONTACT:=1.6
const CRYSTAL_SECONDS:=30.0
signal activated(message:String)
var _journey
var _player
var _markers:Dictionary={}
var _elapsed:=0.0

static func plan(layout:Dictionary,placements:Array)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	var shelters:Array[Dictionary]=[]
	var secrets:Array[Dictionary]=[]
	for placement in placements:
		var site:=Sites.get_site(str(placement.get("siteId","")))
		if site.is_empty() or site.zoneId!=layout.zoneId:continue
		if site.kind=="shelter":shelters.append(placement)
		elif site.kind=="secret":secrets.append(placement)
	var rng:=RandomNumberGenerator.new()
	rng.seed=int(layout.seed)^0xB1E55
	if not shelters.is_empty():
		var p:Dictionary=shelters[rng.randi_range(0,shelters.size()-1)]
		rows.append(p.duplicate(true).merged({"kind":"healing"}))
	if not secrets.is_empty():
		var p:Dictionary=secrets[rng.randi_range(0,secrets.size()-1)]
		rows.append(p.duplicate(true).merged({"kind":"power"}))
	return rows

func configure(journey,view,actor,layout:Dictionary)->void:
	_journey=journey
	_player=actor
	for row in plan(layout,view.site_placements):
		if journey.site_result(row.siteId)!="":continue
		var marker:=Node3D.new()
		marker.position=view.position_for(row)
		add_child(marker)
		var healing:bool=row.kind=="healing"
		var tint:=Color("#75d8b7") if healing else Color("#cb9bff")
		var label:=Label3D.new()
		label.text="Fuente curativa" if healing else "Cristal de poder"
		label.position.y=1.7
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=32
		label.outline_size=7
		label.pixel_size=.009
		label.modulate=tint
		marker.add_child(label)
		var art:=MeshInstance3D.new()
		if healing:
			var ring:=TorusMesh.new()
			ring.inner_radius=.42
			ring.outer_radius=.62
			art.mesh=ring
		else:
			var crystal:=PrismMesh.new()
			crystal.size=Vector3(.48,1.05,.48)
			art.mesh=crystal
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=tint
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		art.material_override=mat
		art.position.y=.65
		art.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marker.add_child(art)
		_markers[row.siteId]={"node":marker,"kind":row.kind}

func advance(delta:float)->void:
	if not is_inside_tree() or get_tree().paused or not is_instance_valid(_player) or not _player.health.alive() or _player.inventory_open or not is_finite(delta) or delta<0:return
	_elapsed+=delta
	if _elapsed<.15:return
	_elapsed=0.0
	for id in _markers.keys():
		var entry:Dictionary=_markers[id]
		var marker:Node3D=entry.node
		if not is_instance_valid(marker) or not marker.visible:continue
		if _player.global_position.distance_squared_to(marker.global_position)>CONTACT*CONTACT:continue
		if not Combat.clear_path(_player,marker):continue
		if entry.kind=="healing" and _player.health.current>=_player.health.maximum:continue
		if entry.kind=="power" and _player.skill_runtime==null:continue
		if _journey.site_result(id)!="":
			marker.hide()
			continue
		_journey.discover_site(id)
		if not _journey.finish_site(id,"success"):continue
		if entry.kind=="healing":
			_player.health.heal(_player.health.maximum)
			activated.emit("Fuente curativa · vida restaurada")
		else:
			_player.skill_runtime.buff_time=maxf(_player.skill_runtime.buff_time,CRYSTAL_SECONDS)
			activated.emit("Cristal de poder · +40% daño / +30% velocidad de ataque · 30 s")
		marker.hide()

func inspection()->Dictionary:
	var result:Dictionary={}
	for id in _markers:
		var entry:Dictionary=_markers[id]
		if is_instance_valid(entry.node):result[id]={"kind":entry.kind,"position":entry.node.global_position,"available":entry.node.visible}
	return result
