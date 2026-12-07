extends SceneTree
const View=preload("../../scripts/inventory_organization/preset_preview.gd")
const Loadout=preload("../../scripts/skill_core/skill_loadout.gd")
const Atlas=preload("../../scripts/passives/passive_atlas.gd")
const Classes=preload("../../scripts/character/class_catalog.gd")
var v:=View.new()
var model:Dictionary
var calls:=0
var checks:=0
var errors:=0
func ck(b:bool,label:String)->void:
	checks+=1
	if not b:errors+=1;push_error(label)
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.add_child(v)
	for cls in Classes.IDS:
		var s:=Loadout.empty("p",cls)
		var a:={"characterId":"p","cls":cls,"level":70,"earned":[],"ownedJewels":[],"skillRevision":0,"atlasRevision":0,"paragonRank":1,"inRefuge":true,"currentSkills":s}
		var atlas:Dictionary=Atlas.pilot().empty(cls,{"characterId":"p","cls":cls,"earned":[],"jewels":[]})
		var p:=View.Plan.Presets.capture("p",cls,s,atlas,{"ofensiva":0,"defensiva":0,"utilidad":0,"dominio":0})
		var row:={"id":"t","name":"Candidato","preset":p.duplicate(true),"gear":{"arma":"i"}}
		row.preset.paragon.ofensiva=1
		model={"characterId":"p","revision":2,"authority":a,"current":p,"currentGear":{},"gearById":{"i":{"id":"i","ownerId":"p","slot":"arma","canEquip":true}},"presets":[row]}
		var old:=model.duplicate(true)
		var plan:=View.Plan.compare(model,row)
		ck(plan.allowed and plan.changes.size()==2 and plan==View.Plan.compare(model,row),"estable")
		plan.changes[0].after.ofensiva=0
		ck(old==model,"copia")
		v.configure(func():return model,func(_x):calls+=1;return true)
		if not v.panel.visible:v.toggle()
		for size in [Vector2i(960,540),Vector2i(1280,720)]:
			root.size=size;await process_frame;await process_frame
			v.inspect_preset("t");v.submit()
			ck(v.cancel.has_focus() and v.panel.size.x<=size.x and calls==0,"solo lectura")
		row.gear.arma="huérfana"
		ck(View.Plan.compare(model,row).missing==["huérfana"],"faltante")
		row.gear.arma="i";model.gearById.i.canEquip=false
		ck(not View.Plan.compare(model,row).allowed,"inequipable")
		row.preset.allocated=["ajeno"]
		ck(not View.Plan.compare(model,row).allowed,"atlas")
		row.preset=p.duplicate(true);row.preset.runes={"ajeno":2}
		ck(not View.Plan.compare(model,row).allowed,"runa")
	print("presets ",checks-errors,"/",checks);quit(int(errors!=0))
