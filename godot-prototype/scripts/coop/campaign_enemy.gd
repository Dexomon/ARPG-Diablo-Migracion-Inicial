extends "res://scripts/enemy.gd"
var party

func receive_hit(amount:int)->bool:
	if is_instance_valid(party) and not party.authority():
		if amount<=0 or not health.alive() or health.invulnerable:return false
		party.publish(["hit",get_meta("reward_id"),amount])
		return true
	return super.receive_hit(amount)

# Rebuild danger shapes from local attack definitions. Never load geometry
# or damage values from an enemy snapshot.
func warning_frame()->Array:
	if state!=State.WINDUP or attack_plan.is_empty() or timer<=0:return []
	var center:Vector3=attack_plan.center
	return [center.x,center.z,timer,_phase_pulse_attack]

func show_warning(frame:Array)->void:
	if frame.is_empty():
		if state==State.WINDUP:
			telegraph.hide()
			attack_plan={}
			state=State.IDLE
			_phase_pulse_attack=false
		return
	if frame.size()!=4 or not party.number(frame[0],-100000,100000) or not party.number(frame[1],-100000,100000) or not party.number(frame[2],0,30) or not frame[3] is bool:return
	_phase_pulse_attack=frame[3] and boss
	var spec:Dictionary={"shape":"disk","range":6.0,"radius":0.0} if _phase_pulse_attack else attack_spec
	attack_plan=Attacks.plan(spec,global_position,Vector3(frame[0],0,frame[1]))
	_windup_duration=maxf(PHASE_PULSE_WINDUP if _phase_pulse_attack else attack_spec.windup,frame[2])
	timer=frame[2]
	state=State.WINDUP
	Attacks.visualize(telegraph,attack_plan)

func _physics_process(delta:float)->void:
	if not is_instance_valid(party):
		super._physics_process(delta)
		return
	if not party.authority():return
	if state in [State.IDLE,State.CHASE] or not is_instance_valid(target):
		target=party.nearest(global_position)
	super._physics_process(delta)
