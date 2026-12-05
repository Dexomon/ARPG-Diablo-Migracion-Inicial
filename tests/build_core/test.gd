extends SceneTree
const Preset=preload("res://scripts/build_core/preset_rules.gd")
const Skill=preload("res://scripts/skill_core/skill_loadout.gd")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Atlas=preload("res://scripts/passives/passive_atlas.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(msg)
func _initialize()->void:
	for cls in Classes.IDS:
		var id:String="hero-"+cls
		var authority={"characterId":id,"cls":cls,"level":70}
		var state:=Skill.empty(id,cls)
		var slots:Array=[]
		for s in Catalog.list_for_class(cls):
			if Spec.supports(s) and slots.size()<6: slots.append(s.id)
		state.slots=slots
		var rune_id:String=slots[0]
		for i in 5:
			if Spec.supports(Catalog.get_skill(rune_id),Catalog.get_rune(rune_id,i)):
				state=Skill.select_rune(state,rune_id,i,authority)
				break
		var earned:Array=[]
		for n in range(1,71): earned.append("nivel/"+str(n))
		var atlas=Atlas.pilot()
		var ap:Dictionary=atlas.empty(cls,{"characterId":id,"cls":cls,"earned":earned,"jewels":[]})
		var p:=Preset.capture(id,cls,state,ap,{"ofensiva":1,"defensiva":0,"utilidad":0,"dominio":0})
		var a={"characterId":id,"cls":cls,"level":70,"earned":earned,"ownedJewels":[],"skillRevision":state.revision,"atlasRevision":ap.revision,"paragonRank":1,"inRefuge":true,"currentSkills":state}
		var q:=Preset.quote(p,a)
		ck(q.allowed,"valid "+cls)
		if not q.allowed: continue
		ck(q.changes.skills.slots==state.slots and q.changes.skills.revision==state.revision+1 and q.changes.passives.revision==ap.revision+1,"candidate revisions")
		ck(Preset.validate(JSON.parse_string(JSON.stringify(p,"",false,true)),a),"JSON roundtrip")
		var bad:=p.duplicate(true)
		bad.slots[0]="foreign/0"
		ck(not Preset.validate(bad,a),"unknown skill")
		bad=p.duplicate(true);bad.allocated=["foreign"]
		ck(not Preset.validate(bad,a),"unknown atlas")
		bad=p.duplicate(true);bad.paragon.ofensiva=2
		ck(not Preset.validate(bad,a),"overspent Paragon")
		a.inRefuge=false
		ck(not Preset.validate(p,a),"refuge only")
		a.inRefuge=true
		a.characterId="other"
		ck(not Preset.validate(p,a),"foreign")
		ck(p.slots==state.slots and ap.allocated.is_empty(),"no mutation")
	print("BUILD_PRESETS ",checks-failures,"/",checks)
	quit(1 if failures else 0)
