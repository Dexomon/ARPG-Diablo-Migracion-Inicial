extends RefCounted
## Layout proposal only. Never reparent or write to the live inventory.
static func plan(viewport:Vector2i,scale_factor:float)->Dictionary:
	if viewport.x<320 or viewport.y<240 or not is_finite(scale_factor):return {}
	var s:=clampf(scale_factor,1.0,1.5)
	var inner:=viewport.x-32
	var wide:=inner>=ceili(823*s)
	var available:=maxi(0,inner-ceili(468*s)) if wide else inner
	var cols:=clampi(floori((available+5)/(52*s+5)),1,6)
	return {"layout":"three_columns" if wide else "stacked_tabs","bagColumns":cols,"verticalScroll":viewport.y<650*s,"tileMinimum":Vector2(52,57)*s,"comparisonSeparate":true,"socketLegend":"◇ Libre · ◆ Ocupado","mutatesInventory":false}
## Optional live observer: measure actual controls without modifying.
static func inspect(control:Control,viewport:Rect2)->Dictionary:
	if not is_instance_valid(control) or not control.is_inside_tree():return {}
	var outside:Array[String]=[]
	for child in control.find_children("*","Control",true,false):
		if child.is_visible_in_tree() and (child is Button or child is OptionButton or child is LineEdit):
			var box:Rect2=child.get_global_rect()
			if not viewport.encloses(box):outside.append(str(child.name))
	return {"outsideViewport":outside,"candidateOnly":true}
