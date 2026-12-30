extends SceneTree
## Ejecutar mediante comprobar.py contra una instalación de pruebas importada.
const Room = preload("res://scripts/coop/room.gd")
const Link = Room.Link
const LOCAL := "127.0.0.1"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=4 or args[0] not in ["host","guest"] or args[1] not in ["host","guest","socket"]:
		quit(2)
		return
	var host := args[0]=="host"
	var file_name: String=args[2]
	var port := int(args[3])
	var room := Room.new()
	root.add_child(room)
	if host:
		if not room.link.host(LOCAL,0,port):
			quit(3)
			return
		var file := FileAccess.open(file_name,FileAccess.WRITE)
		if file==null:
			quit(4)
			return
		file.store_string(room.link.code)
		file.close()
	else:
		if not room.link.join(LOCAL,FileAccess.get_file_as_string(file_name),1,port):
			quit(5)
			return
	room._refresh()
	var instance := 0
	var dropped := false
	var recovered := 0
	var count := 0
	var initial := 0
	var sync_ok := false
	for tick in 1850:
		await physics_frame
		if room.link.phase==Link.Phase.CLOSED: break
		if room.link.recovering(): dropped=true
		if room.link.phase!=Link.Phase.PLAYING or room.link.paused(): continue
		var battle := room.match_view
		if instance==0: instance=battle.get_instance_id()
		if battle.get_instance_id()!=instance or battle.attempt!=0 or battle.wave!=0: break
		if battle.countdown>0: continue
		count+=1
		if count==1 and host:
			# Vida distinta a la inicial para detectar un reinicio encubierto.
			battle.heroes[0].health.damage(7)
			battle.foes[0].health.damage(9)
		if count==10: Input.action_press("move_forward")
		if count==26: Input.action_release("move_forward")
		if count==40:
			initial=battle.heroes[1].health.current
			if args[1]==args[0]: OS.delay_msec(4500)
			if args[1]=="socket" and not host: room.link.peer.close()
		if dropped:
			recovered+=1
			if recovered==22 and host:
				battle.heroes[1].health.damage(5)
			if recovered>=40 and battle.heroes[1].health.current<initial and battle.heroes[0].health.current<=93 and battle.foes[0].health.current==78 and battle.heroes[1].position.z<3.9:
				sync_ok=true
			if recovered>100: break
	var success := dropped and sync_ok and recovered>=50
	print("QA152 ",args[0]," ",args[1]," match=",success," frames=",recovered)
	room._back()
	room.queue_free()
	await process_frame
	quit(0 if success else 1)
