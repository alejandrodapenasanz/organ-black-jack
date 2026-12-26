extends SceneTree

var checks: int = 0
var failures: int = 0
var hub: WorldHub
var c: GameController
var path: String = "res://.godot/h7-hub-check/profile.json"
var dev_catalog: WorldCatalog

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func open(payload: Dictionary = {}) -> void:
	if not payload.is_empty(): expect(SaveStore.new(path).write(payload).is_empty(), "Isolated fixture saved")
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.transition_seconds = .001
	hub.save_path = path
	hub.catalog = dev_catalog
	root.add_child(hub)
	c = hub.controller
	c.deal_delay = .01
	c.dealer_delay = .01
	c.intro_seconds = .02
	hub.table_ui.result_hold_seconds = .1
	hub.table_ui.collection_seconds = .1
	hub.table_ui.collection_fade_seconds = .05
	await idle()
	expect(c.save_path != SaveStore.DEFAULT_PATH, "Never use player profile")

func close() -> void:
	var result := SaveCodec.decode(SaveStore.new(path).read().data)
	expect(not result.has("error"), "Every hub state remains resumable: " + str(result.get("error", "OK")))
	hub.queue_free()
	await process_frame
	await process_frame

func idle() -> void:
	for i: int in range(1600):
		if hub.table_ui.presentation.sequences.active: hub.table_ui.presentation.sequences.finish()
		if (not c.busy and not hub._transitioning) or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(), "Hub action finished: " + c.save_error)
	await process_frame
	await process_frame

func snapshot(credits: int = 0) -> Dictionary:
	var run := RunFixtures.lobby()
	run.profile.credits = credits
	return SaveCodec.encode(run.profile, run.engine, run.organs, OrganAbilitySystem.new(), run)

func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h7-hub-" + name + ".png") == OK, "Actual hub screenshot " + name)

func prepare_win() -> void:
	RunFixtures.prime(c.run, [1, 10, 13, 7])
	c.request_bet(c.engine.maximum_bet())
	c.request_deal()
	await idle()

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(390,844)
	dev_catalog = load("res://tests/run_world_tests.gd").development_catalog()
	await open(snapshot())
	expect(ProjectSettings.get_setting("application/run/main_scene") == "res://world_hub.tscn", "D-064 activates WorldHub in F5")
	expect(hub.map_view.is_visible_in_tree() and not hub.table_ui.visible and c.run.serial == 0, "Launch map without starting blackjack")
	expect(c.profile.credits == 0 and c.profile.inventory.units().size() == 1, "Only initial eye, zero credits")
	expect(SaveStore.new(path).read().data.version == 4, "Controller writes migrated v4")
	await shot("initial")
	hub.select_location(&"dev_workshop_access")
	expect(hub._confirm.disabled and hub._dialog_text.text.contains("suficientes"), "Cannot afford unlock")
	hub.confirm_unlock()
	expect(c.profile.credits == 0 and c.profile.world_unlocked.size() == 2, "Insufficient UI confirmation inert")
	hub.close_dialog()
	await close()
	await open(snapshot(300))
	for trip: int in range(3):
		hub.select_location(&"workshop")
		hub.activate_selected()
		await idle()
		await process_frame
		expect(hub.table_ui.inventory_panel.is_visible_in_tree() and not hub.map_view.visible, "Workshop reuses real visible panel")
		expect(c.run.serial == 0 and c.profile.inventory.units().size() == 1, "Workshop never creates run or duplicates organ")
		var back: Button = hub.table_ui.inventory_panel.find_child("CloseInventory", true, false)
		expect(back.text == "VOLVER AL MAPA", "Visible return to map")
		back.pressed.emit()
		await idle()
		await process_frame
		await process_frame
		expect(hub.map_view.visible, "Workshop return restores map")
	hub.select_location(&"workshop")
	hub.activate_selected()
	await idle()
	c.request_shop_open()
	c.request_shop_selection(&"cybernetic_eye")
	var token: int = c.shop._pending.token
	c.request_shop_confirmation(token)
	c.request_shop_confirmation(token)
	expect(c.profile.credits == 225 and c.profile.inventory.units().size() == 2, "Shared shop purchase only once")
	c.request_shop_back()
	var purchased: StringName = c.profile.inventory.units().back().instance_id
	c.request_equip(purchased, &"eye")
	expect(c.profile.equipment.unit_at(&"eye").instance_id == purchased, "Workshop prepares actual run equipment")
	await shot("workshop")
	hub.table_ui.inventory_panel.hide()
	await process_frame
	await process_frame
	hub.select_location(&"sector_03")
	expect(hub._dialog.visible and not hub._confirm.visible and c.profile.credits == 225, "Unimplemented destination has no purchase")
	await shot("unavailable")
	hub.close_dialog()
	hub.select_location(&"dev_workshop_access")
	expect(hub._confirm.visible and not hub._confirm.disabled, "Implemented DEV destination has explicit confirmation")
	for dimensions: Vector2i in [Vector2i(360,640), Vector2i(390,844), Vector2i(450,800), Vector2i(768,1024), Vector2i(1280,720)]:
		root.size = dimensions
		await create_timer(.1).timeout
		expect(Rect2(Vector2.ZERO, hub._surface.size).encloses(hub._dialog.get_rect()), "Unlock dialog fits " + str(dimensions))
		expect(hub._dialog.size.y < hub._surface.size.y * .8 and hub._confirm.get_global_rect().end.y <= hub._dialog.get_global_rect().end.y, "Readable compact unlock dialog " + str(dimensions))
		hub.map_view.safe_area_override = Rect2(Vector2(0,100),hub.map_view.size-Vector2(0,220))
		hub._fit_dialog()
		expect(hub.map_view.safe_bounds(0).encloses(hub._dialog.get_rect()),"Location panel respects simulated mobile insets " + str(dimensions))
		hub.map_view.safe_area_override = Rect2()
		hub._fit_dialog()
		await shot("unlock-%dx%d" % [dimensions.x, dimensions.y])
	root.size = Vector2i(390,844)
	hub.confirm_unlock()
	hub.confirm_unlock()
	expect(c.profile.credits == 125 and &"dev_workshop_access" in c.profile.world_unlocked, "Unlock paid once")
	await close()
	await open()
	expect(c.profile.credits == 125 and c.profile.inventory.units().size() == 2 \
		and c.profile.equipment.unit_at(&"eye").instance_id == purchased, "Restart retains purchases and equipment")
	expect(&"dev_workshop_access" in c.profile.world_unlocked, "Restart retains permanent location")
	hub.select_location(&"dev_workshop_access")
	hub.activate_selected()
	await idle()
	expect(hub.table_ui.inventory_panel.visible and c.profile.credits == 125, "Owned location visits without charging")
	hub.table_ui.inventory_panel.hide()
	await process_frame
	await process_frame
	c.run_config = RunFixtures.fast_config()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	await idle()
	expect(c.run.serial == 1 and c.engine.balance == 20 and hub.screen == WorldHub.Screen.TABLE, "Casino starts exactly one configured run")
	expect(c.profile.equipment.unit_at(&"eye").instance_id == purchased and c.engine.round_number == 0, "Prepared gear unchanged, no automatic cards")
	hub.return_to_map()
	await idle()
	expect(hub.screen == WorldHub.Screen.TABLE, "Cannot leave an active run implicitly")
	await shot("casino")
	await close()
	await open()
	expect(hub.screen == WorldHub.Screen.TABLE and c.run.serial == 1 and c.engine.round_number == 0, "Active run resumes, no duplicate start")
	await prepare_win()
	expect(c.run.phase == RunSession.Phase.DECISION, "Victory opens existing H6 decision")
	c.request_run_extract()
	c.request_run_extract()
	expect(c.run.phase == RunSession.Phase.EXTRACTED and c.profile.credits == 126, "Extraction grants net reward once")
	expect(hub.table_ui.run_panel.primary.text == "VOLVER AL MAPA" and not hub.table_ui.run_panel.workshop.visible, "Result has one unambiguous return flow")
	await shot("extracted")
	hub.table_ui.run_panel.primary.pressed.emit()
	await idle()
	expect(hub.map_view.visible and c.profile.inventory.units().size() == 2, "Run end keeps all unlost purchased organs")
	await close()
	await open()
	expect(hub.map_view.visible and c.profile.credits == 126 and c.run.serial == 1, "Terminal restart shows map without paying again")
	await close()
	await _loss_and_boss()
	print("WORLD HUB RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func _loss_and_boss() -> void:
	await open(snapshot(81))
	c.run_config = (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	c.run_config.starting_chips = 10
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	await idle()
	RunFixtures.prime(c.run, [10,1,7,13])
	c.request_organ_selection(true)
	await idle()
	c.request_deal()
	await idle()
	expect(c.run.phase == RunSession.Phase.LOST and c.profile.credits == 81 and c.profile.inventory.units().is_empty(), "Loss preserves prior credits and removes organ")
	await shot("lost")
	hub.table_ui.run_panel.primary.pressed.emit()
	await idle()
	hub.select_location(&"workshop")
	hub.activate_selected()
	await idle()
	c.request_replacement(&"eye")
	expect(c.profile.equipment.unit_at(&"eye").definition.is_basic and c.profile.credits == 81, "Map workshop installs free basic without reviving special")
	await close()
	await open()
	expect(hub.map_view.visible and c.profile.inventory.units().size() == 1 and c.profile.equipment.unit_at(&"eye").definition.is_basic, "Lost special stays lost after restart")
	await close()
	await open(snapshot(41))
	c.run_config = RunFixtures.fast_config()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	await idle()
	for rival: int in range(4):
		await prepare_win()
		if rival < 3:
			c.request_run_continue()
			await idle()
	expect(c.run.phase == RunSession.Phase.COMPLETED and c.profile.credits == 51, "Boss auto-extracts once in hub flow")
	await shot("boss")
	hub.return_to_map()
	await idle()
	hub.return_to_map()
	await idle()
	expect(hub.map_view.visible and c.profile.credits == 51 and c.run.serial == 1, "Repeated return never rewards or starts new run")
	await close()
