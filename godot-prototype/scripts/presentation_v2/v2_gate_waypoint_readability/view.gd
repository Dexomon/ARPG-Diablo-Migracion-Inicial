extends VBoxContainer
## Passive label-only view. No interaction binding or travel button.
func show_markers(rows:Array[Dictionary])->void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for row in rows:
		var label:=Label.new()
		label.text="%s %s · %s%s"%[row.get("symbol",""),row.get("title",""),row.get("caption","")," · cerca" if row.get("near",false) else ""]
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		label.add_theme_color_override("font_color",row.get("color",Color.WHITE))
		add_child(label)
