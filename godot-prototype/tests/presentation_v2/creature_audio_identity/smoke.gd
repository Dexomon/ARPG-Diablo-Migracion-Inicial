extends SceneTree
const Audio=preload("res://scripts/presentation_v2/creature_audio_identity/identity_audio.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=Audio.new()
	v.simulate_playback=true
	root.add_child(v)
	var failed:=0
	var families:=["goblin","ogre","archer","cultist","mage","wolf","wolfdark","frostwolf","spider","scorp","skeleton","archerS","ghoul","ghost","wraith","knight","imp","lavaImp","treant","golem","bat","slime"]
	if v.warmup_identity(families).get("cached")!=66: failed+=1
	var now:=0
	for family in families:
		for semantic in Audio.SEMANTICS:
			var kind:String={"presence":"creature_presence","attack":"melee","defeat":"death"}[semantic]
			var dto:={"id":family+"/"+semantic,"kind":kind,"creatureFamily":family,"creatureSemantic":semantic,"confirmed":true,"nowMs":now,"position":Vector3.ZERO}
			if not v.consume(dto) or v.consume(dto): failed+=1
			now+=400
			v.advance(now)
			if v.get_child_count()!=32 or v.inspection().voices>16: failed+=1
	v.release_identity()
	if v.inspection().identityCached!=0: failed+=1
	v.free()
	print("CREATURE_AUDIO failed=",failed)
	quit(0 if failed==0 else 1)
