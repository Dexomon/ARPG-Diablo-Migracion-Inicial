extends VBoxContainer
func show_rows(rows:Array[Dictionary])->void:
	for c in get_children():remove_child(c);c.queue_free()
	for r in rows:
		var l:=Label.new()
		l.text="%s %s · %s\n%s"%[r.symbol,r.title,r.caption,r.phase]
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter=Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_color",r.color)
		add_child(l)
