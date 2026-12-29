extends Node3D
## Desafíos de la partida normal. OfferRun conserva la autoridad de fase y reloj.
const Run=preload("res://scripts/integration/regional/offer_run_a.gd")
const Offers=preload("res://scripts/regional_activity_content/offers.gd")
const Catalog=preload("res://scripts/regional_activity_content/catalog.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Citizen=preload("res://scripts/towns_c/citizen.gd")
const Roster=preload("res://scripts/towns_c/roster.gd")
const Combat=preload("res://scripts/combat.gd")
const TYPES={"ruin":["ruin-research"],"shelter":["search-rescue"],
	"watchtower":["timed-signals","watch-defense","elite-watch"],"camp":["timed-patrol","elite-camp"]}
signal notice(text:String)
var _host
var _layout:Dictionary
var _visit:String
var _revision:=0
var _run:Run
var _row:Dictionary={}
var _ids:Dictionary={}
var _reserved:Dictionary={}
var _fraction:=0.0
var _markers:Dictionary={}
var _walking:Dictionary={}
# Solo descripciones del mapa inmutable. Nunca guardar disponibilidad ni permisos.
var _descriptions:Dictionary={}
var choices:Array=[]
var result:Dictionary={}
var _phase:Dictionary={}

func configure(host,layout:Dictionary)->void:
	_host=host
	_layout=layout
	_visit="challenge:%d:%d"%[get_instance_id(),int(layout.get("seed",0))]

func active()->bool:
	return _run!=null

func _valid_site(site:String)->bool:
	return not _layout.is_empty() and _host._journey.zone()==_layout.zoneId \
		and _host._journey.site_result(site)=="" and _host._valid_contact(_host._site_nodes.get(site))

# La población de ambiente y los escoltas no sustituyen a una base regional.
func _available(site:String)->Dictionary:
	var bases:Dictionary={}
	for spawn in _layout.spawns:
		bases[spawn.id]=spawn.archetype
	var cell:Vector2i=_host._view.cell_at(_host._site_nodes[site].global_position)
	var sorted:Array=[]
	for actor in get_tree().get_nodes_in_group("enemies"):
		if actor.get_parent()!=_host._view or actor.boss or actor.has_meta("campaign_elite_id"):continue
		var id:String=actor.get_meta("region_spawn_id","")
		if not bases.has(id) or _host._journey.defeated(id) or not actor.health.alive():continue
		if actor.encounter_profile.get("archetype","")!=bases[id] or bases[id] in ["jefe","jefe de acto"]:continue
		var distance:int=_host._view.distance_tiles(_host._view.cell_at(actor.global_position),cell)
		if distance>=0 and distance<=24:sorted.append({"node":actor,"id":id,"distance":distance})
	sorted.sort_custom(func(a,b):return a.distance<b.distance if a.distance!=b.distance else a.id<b.id)
	var available:Dictionary={}
	for entry in sorted:available[entry.id]=entry.node
	return available

func _context(site:String,template:String,alive:Dictionary)->Dictionary:
	return {"visitId":_visit,"revision":_revision,"characterLevel":int(_host._level.call()),
		"siteAvailability":{site:alive.keys()},"capabilities":["proposal/"+template],
		"blockedSiteIds":[],"excludedCandidateIds":[],"recentTemplateIds":[]}

func preview(site:String)->void:
	if active():return
	_revision+=1
	choices.clear()
	if not _valid_site(site):return
	var kind:String=Sites.get_site(site).kind
	if not TYPES.has(kind):return
	if _descriptions.is_empty():
		for row in Catalog.list_for_zone(_layout.zoneId,_layout.seed,_layout.level,_layout.difficultyIndex):
			if row.source=="proposal":_descriptions[row.id]=row
	var alive:Dictionary={}
	if kind in ["camp","watchtower"] and _layout.difficultyIndex>0:alive=_available(site)
	var archetypes:Dictionary={}
	for spawn in _layout.spawns:archetypes[spawn.id]=spawn.archetype
	var level:=int(_host._level.call())
	for template in TYPES[kind]:
		var key:="regional/%s/%s"%[template,site]
		var row:Dictionary=_descriptions.get(key,{})
		if row.is_empty() or level<row.minLevel or not Offers._sufficient(row,alive.keys(),archetypes):continue
		choices.append({"id":key,"template":template,"revision":_revision,"site":site,
			"title":row.title,"steps":row.steps.duplicate(true),"level":level})

func accept(id:String,revision:int)->bool:
	if active() or revision!=_revision or _host._state.get("status")!="locked":return false
	var site:String=_host._state.siteId
	if not _valid_site(site):return false
	var choice:Dictionary={}
	for item in choices:
		if item.id==id and item.site==site:choice=item
	if choice.is_empty() or choice.level!=int(_host._level.call()):return false
	var alive:=_available(site) if Sites.get_site(site).kind in ["camp","watchtower"] else {}
	var auth:=_context(site,choice.template,alive)
	var row:Dictionary=_descriptions[id]
	var targets:Dictionary={}
	var reserved:Dictionary={}
	for step in row.steps:
		var ids:Array=[]
		if step.kind=="defeat":
			for key in alive:
				if step.archetype!="" and alive[key].encounter_profile.archetype!=step.archetype:continue
				ids.append(key)
				reserved[key]=alive[key]
				if ids.size()==step.count:break
		elif step.kind=="interact":ids.append(site)
		else:
			for i in step.count:ids.append(step.id+"/"+str(i))
		targets[step.id]=ids
	var candidate:=Run.new()
	if not candidate.start_contact(_layout,auth,id,targets):return false
	_run=candidate
	_row=row
	_ids=targets
	_reserved=reserved
	_fraction=0
	result={}
	choices.clear()
	_host._state={}
	_host._clear_rescued()
	_begin_phase()
	_host._hud.refresh()
	return true

func _clear_markers()->void:
	for node in _markers.values():
		if is_instance_valid(node):node.queue_free()
	_markers.clear()
	_walking.clear()
	_host._clear_combat_targets()

func _origin()->Vector3:
	return _host._site_nodes[_row.siteId].global_position

func _begin_phase()->void:
	_clear_markers()
	var state:=_run.snapshot()
	for step in _row.steps:
		if step.id==state.phase:_phase=step
	if _phase.kind=="defeat":
		var enemies:Array=[]
		for key in _ids[_phase.id]:enemies.append({"id":key,"node":_reserved[key]})
		_host._mark_combat_targets(enemies)
		return
	var center:=to_local(_origin())
	for i in _phase.count:
		var id:String=_ids[_phase.id][i]
		var marker:=Node3D.new()
		add_child(marker)
		_markers[id]=marker
		var angle:float=TAU*i/_phase.count+.25
		marker.position=center
		if _phase.kind!="interact":
			marker.position+=Vector3(cos(angle),0,sin(angle))*minf(2.8,_host._view.tile_size*.37)
		var label:=Label3D.new()
		marker.add_child(label)
		label.position.y=1.35
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=28
		label.outline_size=7
		label.pixel_size=.007
		label.modulate=Color("#ffdb8e")
		var caption:="Examinar marca %d"%(i+1)
		if _phase.kind=="rescue":
			caption="Acompañar a viajero %d"%(i+1)
			var person:=Citizen.new()
			marker.add_child(person)
			var rng:=RandomNumberGenerator.new()
			rng.seed=int(_layout.seed)+i+91
			person.dress(Roster.resident(rng),"traveler")
		else:
			if _phase.kind=="interact":caption="Encender señal" if _phase.id=="signal" else "Entregar informe"
			var ring:=MeshInstance3D.new()
			var mesh:=TorusMesh.new()
			mesh.inner_radius=.39
			mesh.outer_radius=.52
			ring.mesh=mesh
			ring.position.y=.12
			var mat:=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color("#edbe68")
			ring.material_override=mat
			marker.add_child(ring)
		marker.set_meta("caption",caption)
		label.text="E · "+caption

func nearby()->String:
	for id in _markers:
		if not _walking.has(id) and _host._valid_contact(_markers[id],.95):return id
	return ""

func hint()->String:
	var id:=nearby()
	return "" if id=="" else "E · "+str(_markers[id].get_meta("caption"))

func distance()->float:
	var id:=nearby()
	return INF if id=="" else _host._player.global_position.distance_to(_markers[id].global_position)

func interact()->String:
	var id:=nearby()
	if id=="":return ""
	if _phase.kind=="rescue":
		_walking[id]=true
		var label:Label3D=_markers[id].get_child(0)
		label.text="Volvé al centro con el viajero"
		return "Acompañá al viajero hasta la señal del refugio."
	if not _record(id):return ""
	return "Objetivo registrado." if active() else "Desafío completado · vida restaurada."

func _escort(delta:float)->void:
	var safe:=_origin()
	for id in _walking.keys():
		var node:Node3D=_markers[id]
		var person:Citizen=node.get_child(1)
		var player:Node3D=_host._player
		var near:bool=player.global_position.distance_to(node.global_position)<3.5 and Combat.clear_path(player,node)
		person.walking=1.0 if near else 0.0
		if not near:continue
		node.global_position=node.global_position.move_toward(safe,delta*1.65)
		if node.global_position.distance_to(safe)<=.25 and player.global_position.distance_to(safe)<1.5:
			_record(id)

func _record(id:String)->bool:
	var before:=_run.snapshot()
	if not _run.record(_visit,_revision,before.offerId,_phase.id,_phase.kind,id):return false
	if _markers.has(id):
		_markers[id].queue_free()
		_markers.erase(id)
		_walking.erase(id)
	var after:=_run.snapshot()
	if after.state=="completed":_finish()
	elif after.phase!=before.phase:_begin_phase()
	_host._hud.refresh()
	return true

func defeat(enemy:Node3D)->bool:
	if not active() or not is_instance_valid(enemy) or enemy.get_parent()!=_host._view or get_tree().paused:return false
	var id:String=enemy.get_meta("region_spawn_id","")
	if _reserved.get(id)!=enemy or enemy.health.alive() or not _host._journey.defeated(id):return false
	if _phase.kind!="defeat":
		cancel("invalidated")
		return false
	if not _record(id):return false
	_reserved.erase(id)
	if is_instance_valid(_host._combat_labels.get(id)):_host._combat_labels[id].queue_free()
	_host._combat_labels.erase(id)
	_host._combat_targets.erase(id)
	return true

func advance(delta:float)->void:
	if not active() or get_tree().paused or _host._player.inventory_open:return
	if not _host._player.health.alive():cancel("death");return
	if _host._journey.zone()!=_layout.zoneId:cancel("travel");return
	_fraction+=maxf(0.,delta)*1000.
	var ms:=int(_fraction)
	_fraction-=ms
	_run.advance_ms(ms)
	if _run.snapshot().state=="timeout":_finish();return
	if _phase.kind=="rescue":_escort(delta)

func cancel(reason:String)->void:
	if active() and _run.cancel(reason):_finish()

func _finish()->void:
	result=_run.snapshot()
	var won:bool=result.state=="completed"
	var recorded:bool=_host._journey.finish_site(_row.siteId,"success" if won else "failure")
	_clear_markers()
	_reserved.clear()
	_run=null
	if recorded and won:
		_host._player.health.heal(_host._player.health.maximum)
		notice.emit(_row.title+" · completado · vida restaurada")
	elif result.state=="timeout":notice.emit("Se agotó el tiempo · "+_row.title)
	elif result.state=="invalidated":notice.emit("Perdiste una amenaza antes de iniciar la cacería.")
	_host._hud.refresh()

func guidance()->String:
	if not active():return ""
	var best:=INF
	var origin:Vector3=_host._player.global_position
	var dest:=origin
	var nodes:Array=_reserved.values() if _phase.kind=="defeat" else _markers.values()
	for n in nodes:
		if not is_instance_valid(n):continue
		var goal:Vector3=n.global_position
		if _walking.has(_markers.find_key(n)) and origin.distance_to(goal)<3.5:goal=_origin()
		var dist:=origin.distance_to(goal)
		if dist<best:
			best=dist
			dest=goal
	if best==INF or best<1.0:
		if _phase.kind=="defeat":return "Amenaza al alcance"
		if _phase.kind=="rescue" and not _walking.is_empty():return "Esperá a los viajeros en el centro"
		return "E · interactuar"
	var next:Vector3=_host._view.next_waypoint(origin,dest)
	var diff:=next-origin
	var arrow:String=["→","↘","↓","↙","←","↖","↑","↗"][posmod(roundi(atan2(diff.z,diff.x)*4.0/PI),8)]
	return "%s  %.0f m · objetivo más cercano"%[arrow,best]
