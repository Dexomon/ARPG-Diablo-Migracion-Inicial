extends SceneTree
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
const Spec=preload("res://scripts/skill_execution_core/execution_spec.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String)->void:
	checks+=1
	if not ok: failures+=1; push_error(msg)
func _initialize()->void:
	var count:=0
	var runes:=0
	var mapped:=0
	var mapped_runes:=0
	for cls in Classes.IDS:
		for skill in Catalog.list_for_class(cls):
			var base:=Spec.describe_skill(skill.id)
			count+=1
			ck(base.id==skill.id and not base.operations.is_empty() and base.legacyParams==skill.legacyParams,"base "+skill.id)
			if base.status=="ready_for_adapter": mapped+=1
			for i in 5:
				var rune:=Catalog.get_rune(skill.id,i)
				var plan:=Spec.compose(skill.id,i)
				runes+=1
				ck(plan.id==skill.id and plan.rune==rune and plan.skill==skill,"rune identity "+skill.id)
				var expected:Dictionary=skill.legacyParams.duplicate(true)
				for k in rune.modifiers:
					if k in ["cost","pw"]: continue
					if k in ["k","inv"]: expected[k]=expected.get(k,0)+rune.modifiers[k]
					elif k in ["slow","pierce"]: expected[k]=1
					else: expected[k]=expected.get(k,0)*rune.modifiers[k]
				if not rune.element.is_empty(): expected.el=rune.element
				ck(plan.legacyParams==expected and plan.powerScale==rune.modifiers.get("pw",1.0),"numeric composition "+skill.id)
				ck(plan.costScale==rune.modifiers.get("cost",1.0) and plan.cooldownScale==rune.modifiers.get("cd",1.0),"quote scales "+skill.id)
				ck(plan.status in ["ready_for_adapter","partial"] and (plan.status=="ready_for_adapter")==plan.reason.is_empty(),"explicit support")
				if plan.status=="ready_for_adapter": mapped_runes+=1
				plan.legacyParams["m"]=-1
				ck(Spec.compose(skill.id,i).legacyParams==expected,"isolated copy")
	ck(count==140 and runes==700,"complete archive")
	ck(Spec.compose("foreign/0").is_empty() and Spec.compose("guerrero/0",6).is_empty(),"invalid input")
	print("EXECUTION_SPECS ",checks-failures,"/",checks,"; base=",mapped," runes=",mapped_runes)
	quit(1 if failures else 0)
