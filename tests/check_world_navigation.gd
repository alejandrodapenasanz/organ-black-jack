extends SceneTree

const PATH := "res://.godot/h7-navigation/profile.json"
var checks: int = 0
var failures: int = 0
var hub: WorldHub
var c: GameController

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func open(fresh: bool = true) -> void:
	if fresh:
		var run := RunFixtures.lobby()
		expect(SaveStore.new(PATH).write(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)).is_empty(),"Isolated navigation profile")
	hub = (load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate()
	# This historical case specifically exercises an unavailable H7 sector.
	# Current production destinations are covered by check_h11_world.
	hub.catalog=load("res://resources/world/world_map_h7.tres")
	hub.save_path = PATH
	root.add_child(hub)
	c = hub.controller
	c.run_config = RunFixtures.fast_config()
	c.intro_seconds = .4
	await process_frame
	await process_frame

func close() -> void:
	hub.queue_free()
	await process_frame
	await process_frame

func idle() -> void:
	for i: int in range(1000):
		if not hub._transitioning and not c.busy: break
		await create_timer(.005).timeout
	expect(not hub._transitioning and not c.busy and c.save_error.is_empty(),"Navigation completes")
	await process_frame
	await process_frame

func click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion,true)
	for down: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event,true)

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h7-navigation-"+name+".png") == OK,"Real selected location capture")

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(390,844)
	await open()
	expect(hub.navigation_state() == WorldHub.Navigation.WORLD_MAP and c.run.serial == 0,"F5 launch map without run")
	click(hub.map_view.points[&"workshop"])
	await process_frame
	expect(hub.navigation_state() == WorldHub.Navigation.LOCATION_SELECTED and not hub.table_ui.inventory_panel.visible and c.run.serial == 0,"Selecting workshop only opens information")
	expect(hub._dialog_text.text.contains("implantes") and hub._confirm.text == "ENTRAR AL TALLER","Real description and contextual action")
	await create_timer(.35).timeout
	await capture("workshop-selected")
	click(hub._confirm)
	hub.activate_selected()
	hub.select_location(&"casino_01")
	expect(hub._transitioning and hub._cancel.disabled and c.run.serial == 0,"Double actions and keyboard cancel blocked during travel")
	await idle()
	expect(hub.navigation_state() == WorldHub.Navigation.WORKSHOP and hub.table_ui.inventory_panel.is_visible_in_tree() and c.run.serial == 0,"One workshop, no run")
	var back: Button = hub.table_ui.inventory_panel.find_child("CloseInventory",true,false)
	click(back)
	expect(hub.navigation_state() == WorldHub.Navigation.RETURNING_TO_MAP,"Workshop return is a short transition")
	await idle()
	click(hub.map_view.points[&"casino_01"])
	await create_timer(.35).timeout
	expect(c.run.serial == 0 and hub._confirm.text == "INICIAR RUN","Casino selection cannot start until confirmed")
	await capture("casino-selected")
	click(hub._cancel)
	expect(hub.navigation_state() == WorldHub.Navigation.WORLD_MAP and c.run.serial == 0,"Cancelling location is not a run")
	hub.select_location(&"sector_02")
	hub.activate_selected()
	expect(not hub._confirm.visible and c.run.serial == 0 and c.profile.credits == 0,"Absent content cannot be entered or purchased")
	hub.close_dialog()
	hub.select_location(&"casino_01")
	click(hub._confirm)
	hub.activate_selected()
	await idle()
	expect(hub.navigation_state() == WorldHub.Navigation.IN_RUN and c.run.serial == 1 and c.engine.round_number == 0,"Explicit confirmation starts one run without cards")
	hub.return_to_map()
	expect(hub.screen == WorldHub.Screen.TABLE,"Active run cannot silently abandon to map")
	await close()
	# Cancel scene before and after transition's command point.
	await open()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await close()
	await open(false)
	expect(c.run.serial == 0 and hub.screen == WorldHub.Screen.MAP,"Leaving before command writes no run")
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await create_timer(.20).timeout
	expect(c.run.serial == 1,"Command committed before curtain fades out")
	await close()
	await open(false)
	await idle()
	expect(c.run.serial == 1 and c.engine.round_number == 0 and hub.screen == WorldHub.Screen.TABLE,"Leaving after command resumes same run once")
	await close()
	print("WORLD NAVIGATION RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures == 0 else 1)
