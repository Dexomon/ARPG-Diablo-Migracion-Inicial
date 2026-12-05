extends SceneTree
const V = preload("../../scripts/build_view/build_view.gd")
const Atlas = preload("../../scripts/passives/passive_atlas.gd")
const Loadout = preload("../../scripts/skill_core/skill_loadout.gd")
var v := V.new()
var model := {}
var calls := 0
var errors := 0
func ck(b: bool) -> void:
	if not b: errors+=1; push_error(str(get_stack()))
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.add_child(v)
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		var s := Loadout.empty("demo",cls)
		var a := {"characterId":"demo","cls":cls,"level":70,"earned":[],"ownedJewels":[],"skillRevision":0,"atlasRevision":0,"paragonRank":0,"inRefuge":true,"currentSkills":s}
		var p:Dictionary = Atlas.pilot().empty(cls,{"characterId":"demo","cls":cls,"earned":[],"jewels":[]})
		var preset := V.Rules.capture("demo",cls,s,p,{"ofensiva":0,"defensiva":0,"utilidad":0,"dominio":0})
		model={"characterId":"demo","revision":1,"authority":a,"presets":[{"id":"one","name":"Uno","gearIds":[],"preset":preset,"preview":{}}],"ownedIds":[],"current":preset,"preview":{}}
		v.configure(func():return model,func(_cmd):calls+=1;return true)
		if not v.panel.visible: v.toggle()
		v.prepare("apply","one"); ck(not v.pending.is_empty())
		v.clear_selection(); ck(v.pending.is_empty())
		v.prepare("quote","one"); model.revision+=1; v.submit(); ck(calls==0)
		model.presets[0].gearIds=["perdido"]; v.refresh(); v.prepare("apply","one"); ck(v.pending.is_empty())
		model.presets[0].gearIds=[]; a.inRefuge=false; v.refresh();v.prepare("apply","one");ck(v.pending.is_empty())
		model.presets[0].preset={"characterId":"otro"};v.refresh();ck(v.data.is_empty())
	ck(v.scroll.follow_focus and v.cancel.has_focus())
	print("build errors=",errors);quit(int(errors!=0))
