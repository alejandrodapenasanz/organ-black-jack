extends SceneTree

var checks: int = 0
var failures: int = 0
var view: WorldMapView
var chosen: Array[StringName] = []

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450, 800)
	view = WorldMapView.new()
	# Historical H7 four-location layout. Current H11 content is covered by
	# check_h11_world; retain this regression against its original catalog.
	view.catalog = load("res://resources/world/world_map_h7.tres")
	root.add_child(view)
	view.location_selected.connect(func(id: StringName) -> void: chosen.append(id))
	expect(view.catalog.validation_errors().is_empty(), "Production locations valid")
	expect(view.landmarks.size() == 4 and view.points.size() == 4, "Four physical landmarks with controls")
	view.render(81, [&"workshop", &"casino_01"], false, false)
	for dimensions: Vector2i in [Vector2i(360,640), Vector2i(390,844), Vector2i(450,800), Vector2i(768,1024), Vector2i(1280,720)]:
		root.size = dimensions
		await create_timer(.25).timeout
		var bounds := Rect2(Vector2.ZERO, view.size)
		for id: StringName in view.points:
			var point: Button = view.points[id]
			expect(bounds.encloses(point.get_rect()), "Location fits " + String(id) + str(dimensions))
			expect(point.size.y >= 130, "Large touch target")
			for other: StringName in view.points:
				if other != id: expect(not point.get_rect().intersects(view.points[other].get_rect()), "Locations never overlap " + String(id) + "/" + String(other) + str(dimensions))
		view.focus_location(&"casino_01")
		await create_timer(.35).timeout
		expect(view._highlight.visible and view.selected_id == &"casino_01" and view._focus_offset.length() > 0, "Selected physical building and camera focus " + str(dimensions))
		for id: StringName in view.points:
			expect(bounds.encloses(view.points[id].get_rect()), "Focused controls fit " + str(dimensions))
		view.focus_location(&"",true)
		await create_timer(.03).timeout
		view.safe_area_override = Rect2(Vector2(0,100),view.size-Vector2(0,220))
		view._fit()
		var safe := view.safe_bounds(0)
		expect(safe.encloses(view._header.get_rect()) and safe.encloses(view._footer.get_rect()),"HUD respects simulated mobile safe area " + str(dimensions))
		for id: StringName in view.points: expect(safe.encloses(view.points[id].get_rect()),"Safe location target " + String(id))
		view.safe_area_override = Rect2()
		view._fit()
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			expect(root.get_texture().get_image().save_png("res://.godot/h7-map-%dx%d.png" % [dimensions.x, dimensions.y]) == OK, "Actual map capture")
	expect(view.credits_label.text.contains("81"), "Permanent wallet shown")
	expect(view.points[&"casino_01"].text.contains("INICIAR RUN"), "Casino explicitly announces starting run")
	expect(view.points[&"sector_02"].text.contains("NO DISPONIBLE") and view.icons[&"sector_02"].locked, "Future destination explicitly unavailable with padlock")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(30, 30)
	view.points[&"workshop"].gui_input.emit(touch)
	expect(chosen == [&"workshop"], "Touch selects exact location once")
	view.points[&"casino_01"].pressed.emit()
	expect(chosen.back() == &"casino_01", "Button selects casino")
	var building_point := view.camera.unproject_position(view.catalog.find(&"workshop").map_position + Vector3(0,2.2,0)) * view.size / Vector2(view.viewport.size)
	for down: bool in [true,false]:
		var mouse := InputEventMouseButton.new()
		mouse.position = building_point
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = down
		root.push_input(mouse,true)
	await process_frame
	expect(chosen.back() == &"workshop", "Actual viewport input hits physical workshop")
	var physical_touch := InputEventScreenTouch.new()
	var touches_before := chosen.size()
	physical_touch.pressed = true
	physical_touch.position = building_point
	root.push_input(physical_touch,true)
	await process_frame
	expect(chosen.size() == touches_before + 1 and chosen.back() == &"workshop", "Touch hits same physical building once")
	view.hide()
	expect(view.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED, "Hidden map stops rendering")
	view.queue_free()
	await process_frame
	print("WORLD MAP RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
