extends SceneTree
## Isolated UI contract. No save directory, purchases or actor mutations.
const Art = preload("res://scripts/ui/obsidian/gear_art.gd")
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Merchant = preload("res://scripts/merchant_view_v2/merchant_view.gd")
const Signs = preload("res://scripts/ui/obsidian/trade_sign.gd")
const Hud = preload("res://scripts/expeditions_c/field_hud.gd")
const Readout = preload("res://scripts/expeditions_c/hud_readout.gd")
const Items = preload("res://scripts/items/catalog.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Skills = preload("res://scripts/skill_core/skill_catalog.gd")
var failures := 0
var checks := 0

# Deliberately identical translated labels. Only IDs and revisions may select art.
class DisplaySource:
	extends RefCounted
	var revision := 7
	var pieces := {}
	var items := []
	var reads := 0

	func snapshot() -> Dictionary:
		reads += 1
		return {"shop":{"items":items.duplicate(true)}}

	func merchant_piece(id: String, expected: int) -> Dictionary:
		return pieces.get(id,{}).duplicate() if expected==revision else {}

	func identity(_original: Dictionary) -> Dictionary:
		return {"unique":{"id":"aurora","slot":"arma"}}

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(what)

func _run() -> void:
	_check_readout()
	var source := DisplaySource.new()
	var model := {"characterId":"qa","merchantId":"mercader","revision":7,"offers":[],
		"fixture":false,"currency":"Oro","balance":1000,"freeSlots":10,"receipts":[]}
	var expected := {}
	for action in Trade.ACTIONS:
		for weapon in Items.WEAPONS:
			var base: String = weapon[0]
			var id := "qa/" + str(action) + "/" + base
			var row_id := str(action)+":"+id
			var piece := {"id":id,"baseId":base,"slot":"arma"}
			model.offers.append({"action":action,"slot":"arma","id":row_id,"itemId":id,
				"stock":1,"price":10,"name":"Mismo nombre","protected":false,"expiresAt":99})
			if action=="sell":
				source.items.append({"original":piece})
			else:
				source.pieces[row_id] = piece
			expected[row_id] = Art.tile(base)
			_check(expected[row_id] is AtlasTexture and expected[row_id].region.size==Vector2(512,512),row_id)
	var vendor := Merchant.new()
	vendor.stock_source = source
	root.add_child(vendor)
	vendor.size = Vector2(1200,720)
	var before := model.duplicate(true)
	_check(vendor.configure(model,func(): return 10,func(): return "unused"),"configure")
	await process_frame
	for i in Trade.ACTIONS.size():
		vendor._set_mode(i)
		_check(vendor.offers.item_count==11 and vendor.backpack.item_count==11,"all families")
		for items in [vendor.offers,vendor.backpack]:
			for n in items.item_count:
				var row: String = items.get_item_metadata(n)
				_check(items.get_item_icon(n)==expected[row],"exact tile "+row)
		vendor._select(0)
		var quote := vendor.preview.duplicate(true)
		_check(vendor._model_button.visible,"available on wide layout")
		vendor._model_button.button_pressed = true
		_check(vendor._showpiece._weapon.visible,"3D model available")
		vendor._model_button.button_pressed = false
		_check(vendor._showpiece._art.visible and vendor.preview==quote,"return to illustration, same quote")
		vendor._clear()
		_check(vendor._selected_id.is_empty() and not vendor._model_button.visible,"clear preview")
	_check(model==before and source.reads==1,"no mutation, one read per refresh")
	_check(not vendor.refresh(before) and source.reads==1,"stale revision rejected")
	var next := before.duplicate(true)
	next.revision = 8
	source.revision = 8
	source.pieces.clear()
	next.offers[11+2].protected = true # Hacha with verified Aurora art.
	_check(vendor.refresh(next),"next revision")
	vendor._set_mode(0)
	_check(vendor.offers.get_item_icon(0)==Art.tile("arma"),"missing identity never reuses last icon")
	vendor._select(0)
	_check(not vendor._model_button.visible,"missing model not advertised")
	vendor._set_mode(1)
	_check(vendor.offers.get_item_icon(2)==load("res://assets/edran_items/unique_aurora_hacha.svg"),"unique has priority")
	vendor._select(2)
	_check(vendor.confirm.disabled,"protected item remains protected")
	var sign := Node3D.new()
	Signs.attach(sign,"mercader-shop",Vector3.ZERO,1.0)
	Signs.attach(sign,"unknown",Vector3.ZERO,1.0)
	_check(sign.get_child_count()==1 and sign.get_child(0).get("region_rect")==Art.tile("arma").region,"crest")
	sign.free()
	vendor.queue_free()
	await process_frame
	print("MERCHANT_HERALDRY ",checks-failures,"/",checks)
	quit(int(failures>0))

func _check_readout() -> void:
	var hud := Hud.new()
	root.add_child(hud)
	_check(hud.mouse_filter==Control.MOUSE_FILTER_IGNORE,"no interception")
	hud.queue_free()
	for cls in Classes.IDS:
		_check(Readout.RESOURCE_NAMES[cls]==Skills.resource(cls).name,cls)
	for width in [800,960,1112,1280,1920,3440]:
		var factor := Readout.bar_scale(width,true)
		var clearance: float = float(width)*.5-factor*Readout.HALF_WIDTH
		_check(clearance>=clampf((width-650.0)*.5-20.0,80,200)+8,"clear map")
		for i in 6:
			var center: int = -190+i*76
			_check(Readout.hover_index(Vector2(center,0),6)==i,"key %d" % i)
			_check(Readout.hover_index(Vector2(center+38,0),6)==-1,"gutter")
	var slot := {"name":"Prueba","unlock":15}
	var live := {"reason":"ok","allowed":true,"charges":1,"remaining":0.0,"cooldownSeconds":4.0,
		"rechargeRemaining":3.0,"cost":12,"effectSpec":{"rune":{"name":"Runa"}}}
	var original := live.duplicate(true)
	Readout.skill(slot,live,false)
	_check(live==original and slot.ready and slot.status=="1/2" and slot.refill==.25,"refill while usable")
	_check("Runa" in Readout.description(slot,"Maná")[0],"rune")
	Readout.skill(slot,live,true)
	_check(not slot.ready and slot.status=="Espera","busy")
	for reason in ["resource","locked","cooldown","return","pending","channel","invalid"]:
		live.reason=reason
		live.allowed=reason=="return"
		live.beaconRemaining=.03
		live.remaining=.02
		Readout.skill(slot,live,false)
		_check(not slot.status.is_empty() and slot.ready==live.allowed,"status "+reason)
		if reason=="return": _check(slot.status=="Volver 0.1s" and slot.charges==-1,"return window")
		if reason=="cooldown": _check(slot.status=="0.1s","never display zero during lockout")
	_check(Readout.ratio(1,0)==0 and Readout.ratio(9,5)==1 and Readout.ratio(-2,10)==0,"gauge bounds")
