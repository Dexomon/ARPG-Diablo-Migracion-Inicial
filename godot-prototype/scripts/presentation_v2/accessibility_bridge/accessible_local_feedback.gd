extends "res://scripts/presentation_v2/action_feedback_pool/local_feedback.gd"
## Opt-in replacement; inherits fixed pool and original public feedback signatures.
var _access:Dictionary={"reducedMotion":false,"cosmeticRings":true,"highContrast":false,"textScale":1.0}
func configure_accessibility(patch:Dictionary)->bool:
	var next:=_access.duplicate()
	for key in patch:
		if not next.has(key): return false
		var value:Variant=patch[key]
		if key=="textScale":
			if not (value is int or value is float) or float(value) not in [1.0,1.25,1.5]: return false
			next[key]=float(value)
		else:
			if not value is bool: return false
			next[key]=value
	_access=next
	for i in range(_slots.size()):
		var s:Dictionary=_slots[i]
		s.label.font_size=roundi(44*float(_access.textScale))
		s.label.outline_size=roundi(10*float(_access.textScale))
		if s.lease!=0:
			if s.kind=="ring" and (not _access.cosmeticRings or _access.reducedMotion): _release(i)
			elif s.kind=="text" and _access.highContrast: s.label.modulate=Color.WHITE
	return true
func _ready()->void:
	super._ready()
	configure_accessibility({})
func flash(color:Color,radius:float)->void:
	# Only the cosmetic local ring, not confirmed 003D/022D warnings.
	if not _access.cosmeticRings or _access.reducedMotion: return
	super.flash(color,radius)
func combat_text(value:String,color:Color,height:float)->void:
	super.combat_text(value,Color.WHITE if _access.highContrast else color,height)
func advance_delta(delta:float)->void:
	if not _access.reducedMotion:
		super.advance_delta(delta)
		if _access.highContrast:
			for s in _slots:
				if s.lease!=0 and s.kind=="text":
					s.label.modulate=Color(1,1,1,s.label.modulate.a)
		return
	if not is_inside_tree() or get_tree().paused or not is_finite(delta) or delta<0: return
	_clock+=delta
	for i in range(_slots.size()):
		var s:Dictionary=_slots[i]
		if s.lease==0: continue
		if _clock>=s.end:
			_release(i)
		elif s.kind=="text":
			s.label.position.y=s.height
			s.label.modulate=Color.WHITE if _access.highContrast else s.color
func inspection()->Dictionary:
	return super.inspection().merged({"accessibility":_access.duplicate()},true)
