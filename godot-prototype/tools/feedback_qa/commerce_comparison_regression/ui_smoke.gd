extends SceneTree
# Run only after importing the candidate tools into A's disposable 092A checkout.
const Matrix=preload("res://scripts/presentation_v2/commerce_comparison_regression/matrix.gd")
var errors: Array[String]=[]
var requests:=0
func _initialize()->void:
	call_deferred("_run")
func _check(ok:bool,msg:String)->void:
	if not ok:errors.append(msg)
func _run()->void:
	var script=load("res://scripts/merchant_view_v2/merchant_view.gd")
	if script==null or not script.has_method("new"):
		quit(2)
		return
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		var vp:=SubViewport.new()
		vp.size=dims
		vp.gui_disable_input=false
		root.add_child(vp)
		var view=script.new()
		if not view.has_method("_set_slot") or not view.has_method("_show_compare"):
			push_error("Requires 092A merchant view; older D checkout not equivalent")
			view.free()
			vp.free()
			quit(2)
			return
		vp.add_child(view)
		view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		view.compare_provider=Matrix.compare_fixture
		view.action_requested.connect(func(_r):requests+=1)
		_check(view.configure(Matrix.fixture(),func():return 0,func():return "fixture-unused"),"configure")
		for mode in range(3):
			view._set_mode(mode)
			for slot in range(8):
				view._set_slot(slot)
				await process_frame
				_check(view.offers.item_count==(7 if slot==0 else 1),"slot count")
				view.offers.select(0)
				view._select(0)
				await process_frame
				if mode!=1:
					_check(view.comparison.get_child_count()>=5,"comparison")
				_check(view.confirm.get_global_rect().end.y<=dims.y,"footer clipping")
				_check(view.confirm.get_global_rect().end.x<=dims.x,"footer clipping x")
		view.search.grab_focus()
		await process_frame
		var tab:=InputEventKey.new()
		tab.keycode=KEY_TAB
		tab.pressed=true
		vp.push_input(tab)
		await process_frame
		_check(vp.gui_get_focus_owner()!=null,"tab focus lost")
		vp.free()
	_check(requests==0,"unexpected transaction request")
	for error in errors:push_error(error)
	quit(0 if errors.is_empty() else 1)
