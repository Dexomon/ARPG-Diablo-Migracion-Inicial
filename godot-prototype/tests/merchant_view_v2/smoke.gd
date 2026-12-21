extends SceneTree
const View = preload("res://scripts/merchant_view_v2/merchant_view.gd")
const Trade = preload("res://scripts/merchant_core/trade.gd")
var failures := []
var count := 0
var now := 5
var requests := []
func check(ok:bool, msg:String):
	count += 1
	if not ok: failures.append(msg)
func _initialize(): call_deferred("run")
func run():
	var model := {"fixture":true,"characterId":"qa","merchantId":"puesto","revision":1,"balance":50,"currency":"oro","freeSlots":1,"receipts":["old"],"offers":[]}
	for i in 90:
		model.offers.append({"action":Trade.ACTIONS[i%3],"id":str(i),"itemId":"qa/"+str(i),"slot":"arma","name":"Pieza %d"%i,"description":"Objeto de prueba","price":12,"stock":1,"expiresAt":10,"protected":false})
	var original := model.duplicate(true)
	for i in 3:
		var q := Trade.quote(model,str(i),5)
		check(q.get("action")==Trade.ACTIONS[i],"mode")
		check(Trade.intent(model,q,10,"new").is_empty(),"expired")
		check(Trade.intent(model,q,5,"old").is_empty(),"replayed receipt")
		var changed := model.duplicate(true)
		changed.revision += 1
		check(Trade.intent(changed,q,5,"new").is_empty(),"stale")
	for pair in [["balance",0,"funds"],["freeSlots",0,"capacity"]]:
		var changed := model.duplicate(true)
		changed[pair[0]]=pair[1]
		check(Trade.quote(changed,"0",5).error==pair[2],"resources")
	var blocked := model.duplicate(true)
	blocked.offers[1].protected = true
	check(Trade.quote(blocked,"1",5).error=="protected","protected")
	blocked.offers[0].stock = 0
	check(Trade.quote(blocked,"0",5).error=="empty","stock")
	blocked.offers[0].price = -1
	check(not Trade.valid(blocked),"invalid price")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for size_px in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size_px
		var v := View.new()
		root.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.action_requested.connect(func(r): requests.append(r))
		check(v.configure(model,func(): return now,func(): return "test"),"configure")
		await process_frame
		await process_frame
		check(v.confirm.get_global_rect().end.y<=size_px.y and v.details.get_global_rect().end.x<=size_px.x,"viewport")
		v.offers.custom_minimum_size.y=80
		v.offers.wells.get_child(29).grab_focus()
		await process_frame
		check(v.offers.wells.get_child(29).has_focus() and v.offers.get_global_rect().intersects(v.offers.wells.get_child(29).get_global_rect()),"keyboard focus reaches last offer")
		v._set_mode(1)
		check(v.offers.item_count==0 and v.backpack.item_count==30,"gear tab excludes weapons and preserves bag")
		v._set_mode(0)
		v.search.text="Pieza 0"
		v.search.text_changed.emit(v.search.text)
		check(v.offers.item_count==1,"filter")
		v.offers.item_selected.emit(0)
		v.cancel.pressed.emit()
		check(v.confirm.disabled,"cancel")
		v.offers.item_selected.emit(0)
		now=10
		v.confirm.pressed.emit()
		check(v.confirm.disabled and "vencida" in v.details.text,"expiry at confirm")
		now=5
		v.offers.item_selected.emit(0)
		var n := requests.size()
		v.confirm.pressed.emit()
		v.confirm.pressed.emit()
		check(requests.size()==n+1 and requests[-1].quote.offerId=="0","one intent")
		check(not v.refresh(model),"old revision")
		v.free()
	check(original==model,"immutable input")
	print("MERCHANT ",count-failures.size(),"/",count," ",failures)
	quit(int(not failures.is_empty()))
