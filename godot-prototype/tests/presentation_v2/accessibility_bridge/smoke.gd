extends SceneTree
const Profile=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const Local=preload("res://scripts/presentation_v2/accessibility_bridge/accessible_local_feedback.gd")
const Effects=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_effects.gd")
const Audio=preload("res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd")
const Loot=preload("res://scripts/presentation_v2/loot_services/ground_marker_pool.gd")
const Skill=preload("res://scripts/presentation_v2/skills/skill_fx_view.gd")
var failures:=0
func check(ok:bool,msg:String)->void:
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("run")
func run()->void:
	var profile:=Profile.new()
	var local:=Local.new()
	var fx:=Effects.new()
	var audio:=Audio.new()
	var loot:=Loot.new()
	var skills:=Skill.new()
	audio.simulate_playback=true
	for n in [local,fx,audio,loot,skills]: root.add_child(n)
	local.set_process(false)
	for name in Profile.PRESETS:
		check(profile.preset(name),"preset")
		var patch:=profile.patches()
		check(local.configure_accessibility(patch.local),"local")
		check(fx.configure(patch.effects),"effects")
		check(audio.configure(patch.audio),"audio")
		check(loot.configure(patch.loot),"loot")
		check(skills.configure(patch.skillEffects),"skill effects")
		check(patch.skillEffects.maxWarnings==8,"warning cap retained")
		var theme:=profile.service_theme()
		check(theme!=null and theme.default_font_size==roundi(16*float(patch.ui.scale)),"theme")
		local.clear()
		for i in range(32):
			local.damage_number(i+1,Color.RED,1.0)
			local.flash(Color.GOLD,1.0)
		var active:Array=local.inspection().active
		check(active.size()<=8,"bounded")
		if patch.local.reducedMotion:
			for s in active: check(s.kind=="text","no cosmetic rings")
		local.advance_delta(2.0)
		check(local.inspection().active.is_empty(),"expired")
		var old:=profile.settings()
		check(not profile.configure({"uiScale":9.0}),"reject scale")
		check(profile.settings()==old,"atomic")
		check(profile.describe_signal({"id":"q","kind":"boss_warning","confirmed":false}).is_empty(),"unconfirmed")
		check(profile.describe_signal({"id":"q","kind":"boss_warning","confirmed":true}).text=="AVISO JEFE","noncolor label")
	for n in [local,fx,audio,loot,skills]: n.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
