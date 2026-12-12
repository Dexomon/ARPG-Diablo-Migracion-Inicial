extends RefCounted
const Inventory=preload("res://scripts/presentation_v2/v2_inventory_quality_review/review.gd")
const TARGETS=[Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]
static func _linear(v:float)->float:
	return v/12.92 if v<=.04045 else pow((v+.055)/1.055,2.4)
static func _luminance(c:Color)->float:return .2126*_linear(c.r)+.7152*_linear(c.g)+.0722*_linear(c.b)
static func contrast(a:Color,b:Color)->float:
	var x:=_luminance(a);var y:=_luminance(b)
	return (maxf(x,y)+.05)/(minf(x,y)+.05)
static func proposal(size:Vector2i,scale_factor:float,reduced_motion:bool)->Dictionary:
	var layout:=Inventory.plan(size,scale_factor)
	if layout.is_empty():return {}
	var s:=clampf(scale_factor,1.0,1.5)
	return {"resolution":size,"fontMinimum":ceili(14*s),"targetMinimum":ceili(44*s),"inventory":layout,"reducedMotion":reduced_motion,"blink":false,"animateDecorative":not reduced_motion,"focusRequired":true,"textAlongsideColor":true,"runtimeEnabled":false}
## Observational sweep. Does not assign focus or modify controls.
static func inspect(root_control:Control,min_target:float=44.0)->Dictionary:
	if not is_instance_valid(root_control) or not root_control.is_inside_tree() or not is_finite(min_target) or min_target<=0:return {}
	var focusable:Array[String]=[]
	var unfocusable:Array[String]=[]
	var small:Array[String]=[]
	for n in root_control.find_children("*","Control",true,false):
		if not n.is_visible_in_tree():continue
		if n is BaseButton and n.disabled:continue
		if n is BaseButton or n is LineEdit or n is ItemList or n is SpinBox:
			var path:=str(root_control.get_path_to(n))
			if n.focus_mode==Control.FOCUS_NONE:unfocusable.append(path)
			else:focusable.append(path)
			if n.size.x<min_target or n.size.y<min_target:small.append(path)
	return {"focusable":focusable,"unfocusable":unfocusable,"smallTargets":small,"outside":Inventory.inspect(root_control,root_control.get_viewport().get_visible_rect()).get("outsideViewport",[]),"keyboardTraversalVerified":false,"renderVerified":false}
