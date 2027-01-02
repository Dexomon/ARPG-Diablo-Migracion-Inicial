extends SceneTree
## Interactions in Esc > Amigos with a disposable solo character.
const Roster=preload("res://scripts/character/character_roster.gd")
var failures:=0
var checks:=0

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	var folder:="user://lobby-"+Crypto.new().generate_random_bytes(10).hex_encode()
	var w=load("res://scenes/refuge_start.tscn").instantiate()
	w.profile_store.directory=folder
	w.requested_class="guerrero"
	check(Roster.create(folder,"guerrero","Aster",0)=="guerrero","disposable profile")
	root.add_child(w)
	await process_frame
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size=Vector2i.ZERO
	w._toggle_menu(w.pause_menu)
	var page=w.pause_menu.friends
	page.port=randi_range(34000,47000)
	w.pause_menu.friends_button.pressed.emit()
	check(page.network.has_focus(),"focus on network")
	page.network.select(page.network.item_count-1)
	page.network.item_selected.emit(page.network.selected)
	check(page.status.text.contains("Solo esta PC"),"local only hint")
	var before=w._profile_slot
	page.address.text="example.org"
	page.join_button.pressed.emit()
	check(page.address.has_focus() and page.status.text.contains("IPv4"),"reject address")
	page.address.text="127.0.0.1"
	page.invite.text="+012345678"
	page.invite.text_submitted.emit(page.invite.text)
	check(page.invite.has_focus() and page.status.text.contains("10"),"reject malformed code")
	check(page.link==null and before==w._profile_slot and w.party==null,"no network or checkpoint on malformed input")
	page._paste("  127.0.0.1\t aBCd012345\n")
	check(page.address.text=="127.0.0.1" and page.invite.text=="ABCD012345" and page.invite.secret,"paste privately")
	for size:Vector2i in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=size
		await process_frame
		await process_frame
		for b:Control in [page.network,page.address,page.invite,page.join_button,page.host_button]:
			check(b.get_global_rect().position.x>=0 and b.get_global_rect().end.x<=size.x,"fits width "+str(size))
	page.host_button.pressed.emit()
	check(w.party!=null and page.copy_ticket.has_focus(),"host and focus")
	if w.party==null:
		quit(1)
		return
	check(page.capacity_label.text.contains("libres · 3") and page.capacity_label.text.contains("Solo esta PC"),"host capacity")
	check(page.ticket.secret and not page.status.text.contains(w.party.code),"hidden by default")
	page.reveal.button_pressed=true
	check(not page.ticket.secret,"explicit reveal")
	var active_ticket:String=page.ticket.text
	w.pause_menu.back_to_pause()
	check(not active_ticket.is_empty() and active_ticket==page.ticket.text,"host remains open when panel closes")
	check(page.ticket.secret and page.invite.text.is_empty() and not page.is_processing(),"clear on exit")
	w.pause_menu.friends_button.pressed.emit()
	check(page.ticket.secret and page.copy_ticket.has_focus(),"hidden on return")
	page.leave.pressed.emit()
	check(w.party==null and page.ticket.text.is_empty() and not w.pause_menu.panel.visible,"close and clear")
	w._toggle_menu(w.pause_menu)
	w.pause_menu.friends_button.pressed.emit()
	check(page.options.visible and not page.ticket.visible and page.network.has_focus(),"return to offline page")
	w._close_panels()
	w.queue_free()
	await create_timer(.5).timeout
	print("GODOT-160A lobby ",checks," checks, ",failures," failures")
	quit(int(failures>0))
