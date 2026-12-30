extends Node3D
## Encuentro temporal. Nunca carga ni escribe un perfil, inventario o recompensa.
const Fighter = preload("res://scripts/coop/fighter.gd")
const EnemyActor = preload("res://scripts/enemy.gd")
const Look = preload("res://scripts/character/appearance.gd")
const Link = preload("res://scripts/coop/link.gd")
const Court = preload("res://scripts/coop/court.gd")
const Actions = preload("res://scripts/input_actions.gd")
const Attacks = preload("res://scripts/integration/encounter_attack.gd")
const WAVES := [
	[Vector2(-3,-3),Vector2(0,-5),Vector2(3,-3)],
	[Vector2(-5,-3),Vector2(5,-3),Vector2(-4,1),Vector2(4,1),Vector2(0,-6)],
	[Vector2(0,-4),Vector2(-4,-2),Vector2(4,-2)]
]
const CLIPS := ["idle","walk","run","attack","hit","dodge","defeat"]
const STEP := 14
enum Result { ACTIVE, VICTORY, DEFEAT }
var court := Court.new()
var heroes: Array[Fighter]=[]
var foes: Array[EnemyActor]=[]
var labels: Array[Label3D]=[]
var server := false
var wave := 0
var result := Result.ACTIVE
var attempt := 0
var local := 0
var _mobs: Node3D
var _transition := 0.0
var _spawned := false
var _last_flags := [0,0]
var _target_positions: Array[Vector3]=[]

func _ready() -> void:
	Actions.configure()
	add_child(court)

func start(authority: bool, first: int, second: int) -> void:
	server=authority
	local=0 if server else 1
	for index in [first,second]:
		var hero := Fighter.new()
		hero.character_class=Link.Classes.IDS[index]
		hero.appearance=Look.defaults(hero.character_class)
		hero.position=Vector3(-1.4 if heroes.is_empty() else 1.4,.1,4)
		add_child(hero)
		hero.set_physics_process(false)
		var who := "Vos" if heroes.size()==local else "Aliado"
		_badge(hero,who+" · "+hero.character_class.capitalize(),Color("#f9dc90") if heroes.size()==local else Color("#89f4cb"))
		heroes.append(hero)
	_new_wave(0)
	court.follow(heroes[local])

func _badge(actor: Node3D, caption: String, tint: Color) -> void:
	var label := Label3D.new()
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test=true
	label.font_size=32
	label.outline_size=8
	label.pixel_size=.009
	label.position.y=2.35
	label.modulate=tint
	label.text=caption
	actor.add_child(label)
	labels.append(label)

func _new_wave(index: int) -> void:
	wave=index
	_transition=0
	_spawned=false
	if is_instance_valid(_mobs):
		remove_child(_mobs)
		_mobs.queue_free()
	_mobs=Node3D.new()
	add_child(_mobs)
	labels.resize(2)
	foes.clear()
	_target_positions.clear()
	for player in heroes:
		player.clear_basic_flights()
	for pos: Vector2 in WAVES[index]:
		var enemy := EnemyActor.new()
		enemy.boss=index==2 and foes.is_empty()
		enemy.position=Vector3(pos.x,0,pos.y)
		_mobs.add_child(enemy)
		# Dos jugadores. El bono se aplica una sola vez antes de empezar a luchar.
		enemy.health.setup(roundi(enemy.health.maximum*(1.9 if enemy.boss else 1.55)))
		enemy.damage_amount=roundi(enemy.damage_amount*1.08)
		enemy.set_physics_process(false)
		_badge(enemy,"",Color("#ffbe98"))
		if enemy.boss: labels.back().position.y=3.15
		foes.append(enemy)
		if not server: enemy.remove_from_group("enemies")
	_update_labels()

func _update_labels() -> void:
	for i in foes.size():
		var enemy := foes[i]
		if not is_instance_valid(enemy): continue
		var caption := ("Rey esqueleto · " if enemy.boss else "")+str(enemy.health.current)
		if labels[i+2].text!=caption: labels[i+2].text=caption
		labels[i+2].visible=enemy.health.alive()

func _reset() -> void:
	result=Result.ACTIVE
	attempt=(attempt+1)%256
	for i in 2:
		var hero := heroes[i]
		hero.reset_expedition(Vector3(-1.4 if i==0 else 1.4,.1,4))
		hero.potion_cooldown=0
		hero.take(PackedByteArray())
		_last_flags[i]=0
	_new_wave(0)

func _finish(value: int) -> void:
	result=value
	for actor in heroes:
		actor.set_physics_process(false)
		actor.clear_basic_flights()
		if actor.health.alive(): actor.visual.play("idle")
	for mob in foes:
		if is_instance_valid(mob):
			mob.set_physics_process(false)
			mob.telegraph.hide()

func step_host(delta: float, mine: PackedByteArray, other: PackedByteArray) -> void:
	if not server: return
	if result!=Result.ACTIVE:
		if Input.is_action_just_pressed("restart"): _reset()
		return
	heroes[0].take(mine)
	heroes[1].take(other)
	var alive: Array[Fighter]=[]
	for hero in heroes:
		if hero.health.alive():
			alive.append(hero)
			hero.set_physics_process(true)
	if alive.is_empty():
		_finish(Result.DEFEAT)
		return
	var remaining := 0
	for enemy in foes:
		if not is_instance_valid(enemy) or not enemy.health.alive(): continue
		remaining+=1
		if enemy.state in [EnemyActor.State.IDLE,EnemyActor.State.CHASE]:
			enemy.target=alive[0]
			if alive.size()==2 and enemy.position.distance_squared_to(alive[1].position)<enemy.position.distance_squared_to(alive[0].position):
				enemy.target=alive[1]
		enemy.set_physics_process(true)
	_update_labels()
	if remaining==0:
		if wave==WAVES.size()-1: _finish(Result.VICTORY)
		else:
			_transition+=delta
			if _transition>=1.7: _new_wave(wave+1)
	court.follow(heroes[0])

func _actor(i: int):
	return heroes[i] if i<2 else foes[i-2]

# Cabecera de cuatro bytes y actores en orden fijo. Ningún dato recibido
# permite seleccionar una clase fuera del catálogo, un archivo o un método.
func world() -> PackedByteArray:
	var frame := PackedByteArray()
	frame.resize(4+STEP*(heroes.size()+foes.size()))
	frame.fill(0)
	frame[0]=Link.WORLD
	frame[1]=attempt
	frame[2]=wave
	frame[3]=result
	for i in heroes.size()+foes.size():
		var actor = _actor(i)
		var off := 4+i*STEP
		if not is_instance_valid(actor) or not actor.health.alive(): continue
		frame.encode_s16(off,roundi(actor.position.x*100))
		frame.encode_s16(off+2,roundi(actor.position.z*100))
		frame.encode_s16(off+4,roundi(wrapf(actor.visual.rotation.y,-PI,PI)*1000))
		frame.encode_u16(off+6,actor.health.current)
		frame[off+8]=maxi(0,CLIPS.find(actor.visual.current_clip))
		if i<2:
			var hero := heroes[i]
			frame[off+9]=roundi(hero.abilities.resource)
			frame[off+10]=ceili(hero.potion_cooldown)
			frame[off+11]=ceili(hero.abilities.remaining(hero.skill_ids[0]))
			frame[off+12]=ceili(hero.abilities.remaining(hero.skill_ids[1]))
			frame[off+13]=(1 if hero.did_hit and hero.attack_timer>0 else 0) | (2 if hero.skill_timer>0 else 0)
		else:
			frame[off+9]=int(actor.telegraph.visible)
	return frame

static func valid(frame: PackedByteArray) -> bool:
	if frame.size()<4 or frame[0]!=Link.WORLD or frame[2]>=WAVES.size() or frame[3]>Result.DEFEAT: return false
	var count: int = 2+WAVES[frame[2]].size()
	if frame.size()!=4+count*STEP: return false
	for i in count:
		var off := 4+i*STEP
		if absi(frame.decode_s16(off))>1600 or absi(frame.decode_s16(off+2))>1600 or absi(frame.decode_s16(off+4))>3142: return false
		if frame[off+8]>=CLIPS.size() or frame.decode_u16(off+6)>(100 if i<2 else 418): return false
		if i<2 and (frame[off+9]>100 or frame[off+10]>30 or frame[off+11]>30 or frame[off+12]>30 or frame[off+13]>3): return false
		if i>=2 and frame[off+9]>1: return false
	return true

func receive(frame: PackedByteArray) -> bool:
	if server or not valid(frame): return false
	if frame[1]!=attempt:
		if frame[1]!=(attempt+1)%256: return false
		_reset()
	if frame[2]!=wave: _new_wave(frame[2])
	result=frame[3]
	_target_positions.resize(2+foes.size())
	for i in 2+foes.size():
		var actor = _actor(i)
		if not is_instance_valid(actor): continue
		var off := 4+i*STEP
		var hp := frame.decode_u16(off+6)
		if hp==0:
			if actor.health.alive(): actor.health.damage(actor.health.current)
			continue
		if not actor.health.alive(): continue
		_target_positions[i]=Vector3(frame.decode_s16(off)*.01,0,frame.decode_s16(off+2)*.01)
		if not _spawned: actor.position=_target_positions[i]
		var yaw := frame.decode_s16(off+4)*.001
		actor.visual.rotation.y=yaw
		var clip: String=CLIPS[frame[off+8]]
		if actor.visual.current_clip!=clip: actor.visual.play(clip)
		if actor.health.current>hp: actor.feedback.damage_number(actor.health.current-hp,Color("#ffcf8a"),2.1)
		actor.health.current=hp
		if i<2:
			var hero := heroes[i]
			hero.abilities.resource=frame[off+9]
			hero.potion_cooldown=frame[off+10]
			for k in 2: hero.abilities._cooldowns[hero.skill_ids[k]]=float(frame[off+11+k])
			var flags := frame[off+13]
			if (flags&1)!=0 and (_last_flags[i]&1)==0 and is_instance_valid(hero.basic_flights):
				hero.basic_flights.launch(hero.position,Vector3(sin(yaw),0,cos(yaw)),func(_enemy):return false,func(_count):pass)
			if (flags&2)!=0 and (_last_flags[i]&2)==0: hero.feedback.flash(Color("#e6b96a"),2.6)
			_last_flags[i]=flags
		elif frame[off+9]==1:
			Attacks.visualize(actor.telegraph,Attacks.plan(actor.attack_spec,_target_positions[i],heroes[local].position))
		else: actor.telegraph.hide()
	_spawned=true
	_update_labels()
	return true

func step_guest(delta: float) -> void:
	if server: return
	for i in _target_positions.size():
		var actor = _actor(i)
		if is_instance_valid(actor) and actor.health.alive():
			actor.position=actor.position.lerp(_target_positions[i],minf(1,delta*28))
	for hero in heroes:
		if is_instance_valid(hero.basic_flights): hero.basic_flights.tick(delta)
	court.follow(heroes[1])
