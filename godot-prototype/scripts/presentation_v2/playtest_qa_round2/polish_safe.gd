extends "res://scripts/presentation_v2/skill_vfx_polish/polish_view.gd"
## Reset only label style belonging to the isolated view; retain canonical text and visibility.
func _apply_polish()->void:
	super._apply_polish()
	if not is_instance_valid(_feedback): return
	for slot in _feedback._slots:
		if slot.id.is_empty() or not _polished.has(slot.id):
			slot.label.font_size=42
			slot.label.modulate=Color.WHITE
func consume(event:Dictionary)->Dictionary:
	var result:=super.consume(event)
	# Parent applies priority polish only for selected skills. Reset non-priority reused slots too.
	_apply_polish()
	return result
