extends SceneTree

var checks: int=0
var failures: int=0
var capture: bool=false
var review: Node
var controller: GameController

func _initialize() -> void:
	capture="--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	_run.call_deferred()

func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	review=(load("res://tests/visual_review.tscn") as PackedScene).instantiate()
	review.review_directory="res://.godot/h5-ref-%d" % Time.get_ticks_usec()
	root.add_child(review)
	controller=review.controller
	await create_timer(.3).timeout
	await _monitors()
	await _mannequin()
	await _displays()
	review.queue_free()
	await process_frame
	await process_frame
	print("H5 REFINEMENT RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)

func _monitors() -> void:
	var ui: TableUI=controller._table
	var room: CasinoEnvironment=ui.presentation.room
	var before:=JSON.stringify(SaveCodec.encode(controller.profile,controller.engine,controller.organs,controller.ability))
	_check(room.monitors.size()==2,"two physical ambient monitors")
	_check(not room.monitors[0].implant_terminal and room.monitors[1].implant_terminal,"vital signs and implant diagnostics are distinct")
	_check(room.monitors[0].viewport!=room.monitors[1].viewport,"independent animated content")
	var refreshes: int=room.monitors[0].refresh_count
	await create_timer(1.15).timeout
	var updates: int=room.monitors[0].refresh_count-refreshes
	_check(updates>=8 and updates<=14,"ambient refresh rate bounded near 10 Hz")
	_check(JSON.stringify(SaveCodec.encode(controller.profile,controller.engine,controller.organs,controller.ability))==before,"ambient animation never changes deck RNG balance inventory or profile")
	_check((load("res://assets/textures/operating_room_atlas.png") as Texture2D).get_image().has_mipmaps(),"room atlas has mip levels for distance sampling")
	_check((load("res://assets/textures/surgeon_atlas.png") as Texture2D).get_image().has_mipmaps(),"surgeon atlas has mip levels")
	await _shot("clean-table")
	if capture:
		await RenderingServer.frame_post_draw
		for i: int in range(2):
			_check(room.monitors[i].viewport.get_texture().get_image().save_png("res://.godot/h5-model-monitor-%d.png"%i)==OK,"capture real monitor viewport")
	ui.inventory_panel.present()
	await process_frame
	refreshes=room.monitors[0].refresh_count
	await create_timer(.35).timeout
	_check(room.monitors[0].refresh_count==refreshes,"hidden table stops refreshing CRTs")
	ui.inventory_panel.hide()
	await create_timer(.15).timeout
	_check(room.monitors[0].refresh_count>refreshes,"return to table resumes CRTs")

func _shot(label: String) -> void:
	if not capture:return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h5-model-"+label+".png")==OK,"capture "+label)

func _mannequin() -> void:
	var c:=controller
	var panel: InventoryPanel=c._table.inventory_panel
	panel.present()
	await _frames()
	var id: StringName=c.profile.equipment.unit_at(&"eye").instance_id
	_check(panel.mannequin.specimens[&"eye"].instance_id==id,"mannequin shows real equipped instance")
	_check(panel.mannequin.illustration.texture.resource_path=="res://assets/ui/anatomical_body_v1.png","inventory uses original anatomical illustration")
	_check(panel.mannequin.find_children("*","Node3D",true,false).is_empty() and panel.mannequin.find_children("*","SubViewport",true,false).is_empty(),"anatomical interface has no hidden 3D model or viewport")
	for slot: StringName in OrganEquipment.BODY_PARTS:
		_check(panel.mannequin.specimens[slot].visible==(c.profile.equipment.unit_at(slot)!=null),"empty body slot never displays a fictional organ")
	await _shot("mannequin")
	await _drag(panel.mannequin.slot_buttons[&"eye"].get_global_rect().get_center(),panel._scroll.get_global_rect().get_center(),false)
	_check(c.profile.equipment.unit_at(&"eye")==null and c.profile.inventory.find(id)!=null,"mouse drag removes without losing ownership")
	_click(panel.find_child("Replace_eye",true,false))
	await _frames()
	var basic:=c.profile.equipment.unit_at(&"eye")
	_check(basic!=null and basic.definition.is_basic and c.profile.credits==0,"context installs a free basic using H3")
	var before:=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))
	await _drag(panel._unit_buttons[id].get_global_rect().get_center(),panel.mannequin.socket_center(&"heart"),false)
	_check(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))==before,"incompatible drop leaves complete profile unchanged")
	_check(panel.last_feedback.contains("incompatible"),"invalid drop explains incompatibility")
	await _drag(panel._unit_buttons[id].get_global_rect().get_center(),panel.mannequin.slot_buttons[&"eye"].get_global_rect().get_center(),false)
	_check(c.profile.equipment.unit_at(&"eye").instance_id==id and c.profile.inventory.find(basic.instance_id)!=null,"mouse drop swaps real units without duplication")
	await _drag(panel.mannequin.slot_buttons[&"eye"].get_global_rect().get_center(),panel._scroll.get_global_rect().get_center(),true)
	_check(c.profile.equipment.unit_at(&"eye")==null,"touch drag unequips")
	await _drag(panel._unit_buttons[id].get_global_rect().get_center(),panel.mannequin.socket_center(&"eye"),true)
	_check(c.profile.equipment.unit_at(&"eye").instance_id==id and c.profile.inventory.units().size()==2,"touch drop equips once, emulated mouse cannot duplicate")
	await create_timer(.4).timeout
	_click(panel.find_child("Unequip_eye",true,false))
	await _frames()
	_click(panel._unit_buttons[id])
	await _frames()
	_click(panel.mannequin.slot_buttons[&"eye"])
	await _frames()
	_check(c.profile.equipment.unit_at(&"eye")==null,"selecting the compatible slot waits for explicit installation")
	_click(panel.find_child("EquipSelected",true,false))
	await _frames()
	_check(c.profile.equipment.unit_at(&"eye").instance_id==id,"select plus slot plus confirmation installs without drag")
	for dimensions: Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=dimensions
		await _frames()
		for button: Button in panel.mannequin.slot_buttons.values():
			_check(panel.get_global_rect().encloses(button.get_global_rect()) and button.size.y>=132,"anatomical touch target within screen")
		_check(panel.get_global_rect().encloses(panel._scroll.get_global_rect()),"tray visible below mannequin")
		_check(panel.mannequin.get_global_rect().encloses(panel.mannequin.illustration.get_global_rect()),"full-body illustration remains inside station")
		for slot: StringName in OrganEquipment.BODY_PARTS:
			_check(panel.mannequin.slot_at(panel.mannequin.socket_center(slot))==slot,"normalized anatomical region stays selectable after resize")
		await _shot("mannequin-%dx%d"%[dimensions.x,dimensions.y])
	root.size=Vector2i(450,800)
	await _frames()
	panel.hide()
	c.request_deal()
	await _idle()
	panel.present()
	await _frames()
	before=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))
	await _drag(panel.mannequin.slot_buttons[&"eye"].get_global_rect().get_center(),panel._scroll.get_global_rect().get_center(),false)
	_check(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))==before,"read-only turn cannot remove equipment by dragging")
	_check(not panel._drag_active and not panel._ghost.visible,"invalid or cancelled drag releases its visual state")
	panel.hide()
	c.request_stand()
	await _idle()
	var snapshot:=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))
	var directory: String=review.review_directory
	review.queue_free()
	await _frames()
	review=(load("res://tests/visual_review.tscn") as PackedScene).instantiate()
	review.review_directory=directory
	review.resume_saved=true
	root.add_child(review)
	controller=review.controller
	await _frames()
	_check(JSON.stringify(SaveCodec.encode(controller.profile,controller.engine,controller.organs,controller.ability))==snapshot,"drag changes persist through reopening without grants")
	await _touch_scroll()

func _touch_scroll() -> void:
	var panel:=controller._table.inventory_panel
	# An isolated large-inventory fixture; it is never saved or awarded to the player.
	var fixture:=PlayerProfile.create_initial()
	for i: int in range(20):fixture.inventory.add(controller.eye.definition)
	panel.present()
	panel.render(fixture,true)
	panel._scroll.scroll_vertical=0
	await _frames()
	var selected: StringName=panel._selected_id
	var start: Vector2=panel._unit_buttons[&"organ_000001"].get_global_rect().get_center()
	_pointer(start,true,true)
	var motion:=InputEventScreenDrag.new()
	motion.index=0
	motion.position=start-Vector2(0,190)
	root.push_input(motion,true)
	_check(panel._pan_active and not panel._drag_active,"quick touch swipe scrolls rather than picking up organ")
	_pointer(motion.position,false,true)
	await _frames()
	_check(panel._scroll.scroll_vertical>0,"long inventory remains accessible by touch")
	_check(fixture.inventory.units().size()==21 and fixture.equipment.unit_at(&"eye").instance_id==&"organ_000001" and panel._selected_id==selected,"scroll gesture never equips selects or duplicates")
	panel.hide()
	panel.render(controller.profile,controller.can_manage_equipment())

func _frames() -> void:
	for i: int in range(6):await process_frame

func _displays() -> void:
	var c:=controller
	var ui:=c._table
	c.request_deal()
	await _idle()
	var view:=ui.presentation
	_check(view.dealer_display.reading=="%d + ?"%c.engine.dealer_hand.card_at(0).value(),"physical dealer meter exposes only visible card")
	_check(view.player_display.reading==ui._hand_text(c.engine.player_hand,false),"physical player meter matches public hand including soft aces")
	_check(not ui._dealer_overlay.visible and not ui._player_overlay.visible,"no duplicate floating totals")
	for dimensions: Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=dimensions
		await _frames()
		for device: HandDisplay in [view.player_display,view.dealer_display]:
			var camera:=view.room.camera
			var bounds:=Rect2(Vector2.ZERO,Vector2(camera.get_viewport().size))
			for corner: Vector3 in [Vector3(-.47,-.20,.03),Vector3(.47,.20,.03)]:
				var point:=camera.unproject_position(device.to_global(corner))
				_check(bounds.has_point(point),"physical meter %s remains inside camera: %s within %s"%[device.caption,point,bounds])
		for monitor: MedicalMonitor in view.room.monitors:
			var camera:=view.room.camera
			var a:=camera.unproject_position(monitor.to_global(Vector3(-.425,.285,.202)))
			var b:=camera.unproject_position(monitor.to_global(Vector3(.425,-.215,.202)))
			var bounds:=Rect2(Vector2.ZERO,Vector2(camera.get_viewport().size))
			_check(bounds.has_point(a) and bounds.has_point(b),"physical CRT inside camera %s: %s / %s within %s"%[dimensions,a,b,bounds])
			_check(absf(b.x-a.x)>=25.0,"CRT retains enough internal pixels for primary signal")
		await _shot("displays-%dx%d"%[dimensions.x,dimensions.y])
	root.size=Vector2i(450,800)
	c.request_hit()
	await _idle()
	if c.engine.state==BlackjackEngine.State.PLAYER_TURN:
		_check(view.player_display.reading==ui._hand_text(c.engine.player_hand,false),"meter updates on hit")
		c.request_stand()
		await _idle()
	_check(view.player_display.reading=="—" and view.dealer_display.reading=="—","meters clear with retired cards")
	# Separate fixture checks the soft-ace and natural labels without affecting a save.
	var hand:=Hand.new()
	hand.add(PlayingCard.new(1,PlayingCard.Suit.CLUBS))
	hand.add(PlayingCard.new(6,PlayingCard.Suit.HEARTS))
	view.player_display.set_reading(ui._hand_text(hand,false))
	_check(view.player_display.reading=="17 / BLANDO" and view.player_display._note.text=="BLANDO","soft ace is clearly identified")

func _idle() -> void:
	var deadline: int=Time.get_ticks_msec()+12000
	while controller.busy and Time.get_ticks_msec()<deadline:await process_frame
	_check(not controller.busy,"controller returns control")
	await _frames()

func _click(button: Button) -> void:
	_check(button!=null and not button.disabled and button.is_visible_in_tree(),"click visible enabled control")
	if button==null:return
	var point:=button.get_global_rect().get_center()
	for down: bool in [true,false]:_pointer(point,down,false)

func _pointer(point: Vector2, down: bool, touch: bool) -> void:
	if touch:
		var event:=InputEventScreenTouch.new()
		event.position=point
		event.index=0
		event.pressed=down
		root.push_input(event,true)
	else:
		var event:=InputEventMouseButton.new()
		event.position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		root.push_input(event,true)

func _drag(start: Vector2, destination: Vector2, touch: bool) -> void:
	_pointer(start,true,touch)
	if touch:await create_timer(.20).timeout
	for step: int in range(1,5):
		var point:=start.lerp(destination,step/4.0)
		if touch:
			var event:=InputEventScreenDrag.new()
			event.index=0
			event.position=point
			root.push_input(event,true)
		else:
			var event:=InputEventMouseMotion.new()
			event.position=point
			event.button_mask=MOUSE_BUTTON_MASK_LEFT
			root.push_input(event,true)
		await process_frame
	if controller._table.inventory_panel._drag_active:
		var panel:=controller._table.inventory_panel
		_check(panel._ghost.size.x<=400 and panel._ghost.size.y<=160,"drag preview remains compact")
		_check(panel.get_global_rect().encloses(panel._ghost.get_global_rect()),"drag preview remains within screen")
		await _shot("drag-touch" if touch else "drag-mouse")
	_pointer(destination,false,touch)
	await _frames()

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
