extends SceneTree

var checks: int = 0
var failures: int = 0
var hub: WorldHub
var c: GameController
var ui: TableUI
const PATH: String = "res://.godot/h12-release/profile.json"

func _initialize() -> void:
	create_timer(120).timeout.connect(func() -> void: push_error("H12 release UI timed out"); quit(1))
	_run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)

func idle() -> void:
	for i: int in range(1500):
		if not c.busy and not hub._transitioning: break
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		await create_timer(.005).timeout
	expect(not c.busy and not hub._transitioning and c.save_error.is_empty(), "Navigation and controller released after authoritative operation")
	await process_frame; await process_frame

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h12-"+label+".png") == OK, "Captured actual UI: " + label)

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(390,844)
	var lobby := RunFixtures.lobby()
	expect(SaveStore.new(PATH).write(SaveCodec.encode(lobby.profile,lobby.engine,lobby.organs,OrganAbilitySystem.new(),lobby)).is_empty(), "Isolated production lobby")
	# Reset only this suite's presentation fixture, never the normal profile.
	var initial := ConfigFile.new(); initial.set_value("presentation","sound",false); initial.save(PATH+".presentation.cfg")
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.save_path = PATH; hub.transition_seconds = .001
	root.add_child(hub); c = hub.controller; ui = hub.table_ui
	c.deal_delay=.001; c.dealer_delay=.001; c.intro_seconds=.001
	ui.result_hold_seconds=.02; ui.collection_seconds=.02; ui.collection_fade_seconds=.01; ui.encounter_notice.hold_seconds=.01
	await idle()
	expect(not ui.presentation.sound_enabled and hub._menu_button.visible, "Map settings reachable and legacy mute retained")
	var snapshot := FileAccess.get_file_as_bytes(PATH)
	hub._guide_button.pressed.emit(); await process_frame
	var menu := ui._settings as PresentationOptions
	expect(menu.visible and menu.topic == "world" and menu._guide_body.visible, "First experience offers contextual world rule")
	await capture("guide")
	menu._complete.pressed.emit()
	expect(menu.topic == "workshop" and ui.preferences.completed_topics.has("world"), "Acknowledging progresses without repeating completed advice")
	hub.handle_back(); expect(not menu.visible, "Back closes guide, does not leave the game")
	hub._menu_button.pressed.emit(); await process_frame
	var volume: HSlider = menu.find_child("EffectsVolume",true,false)
	volume.value=25
	var ambience: HSlider = menu.find_child("AmbienceVolume",true,false)
	ambience.value=0
	expect(ui.presentation._effects_volume == .25 and ui.presentation._ambience_volume == 0, "Independent effects and ambience mix")
	var sound: CheckButton = menu.find_child("SoundEnabled",true,false)
	sound.button_pressed=true
	expect(not ui.presentation._audio_visible and ui.presentation._ambience_volume == 0, "Enabling sound on hidden table cannot leak ambience onto map")
	var restored := PresentationPreferences.new(); restored.load_from(PATH+".presentation.cfg")
	expect(restored.effects_volume==.25 and restored.ambience_volume==0 and restored.completed_topics.has("world"), "Mix and tutorial reload durably")
	expect(FileAccess.get_file_as_bytes(PATH)==snapshot, "Guide and audio never modify gameplay save")
	menu.find_child("OpenCredits",true,false).pressed.emit(); await process_frame
	var license_label: Label = menu.find_child("LicenseText",true,false)
	expect(license_label.is_visible_in_tree() and license_label.text.contains(Engine.get_license_text()), "Offline credits contain the license of the running engine")
	expect(license_label.text.contains("Godot") and license_label.text.length() > 1000, "Engine and third-party notices are available")
	await capture("licenses")
	menu.show_settings()
	for dimensions: Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		print("H12 layout ", dimensions)
		root.size=dimensions
		await process_frame
		await process_frame
		await process_frame
		menu.safe_area_override=Rect2(30,110,menu.size.x-60,menu.size.y-190)
		menu.fit()
		await process_frame
		await process_frame
		var bounds := MobileSafeArea.bounds(menu,0,menu.safe_area_override)
		var close: Button = menu.find_child("CloseOptions",true,false)
		expect(bounds.encloses(Rect2(close.global_position-menu.global_position,close.size)), "Menu close remains inside simulated notch and bar " + str(dimensions))
		if DisplayServer.get_name() != "headless":
			await capture("settings-%dx%d"%[dimensions.x,dimensions.y])
		print("H12 layout complete ", dimensions)
	menu.safe_area_override=Rect2(); menu.hide()
	print("H12 returning to map")
	root.size=Vector2i(390,844); await process_frame; await process_frame
	await capture("map")
	for point: Button in hub.map_view.points.values():
		expect(not point.get_rect().intersects(hub.map_view._header.get_rect()), "Map buttons do not overlap settings header")
	hub.select_location(&"workshop"); hub.activate_selected(); await idle()
	var inventory := ui.inventory_panel
	inventory.set_meta("safe_area_override",Rect2(30,110,inventory.size.x-60,inventory.size.y-190))
	inventory._fit_width(); await process_frame; await process_frame
	var inventory_safe := MobileSafeArea.bounds(inventory,0,inventory.get_meta("safe_area_override"))
	var inventory_close: Button = inventory.find_child("CloseInventory",true,false)
	expect(inventory_safe.encloses(Rect2(inventory_close.global_position-inventory.global_position,inventory_close.size)), "Workshop close clears device cutout")
	await capture("workshop-safe-area")
	c.request_shop_open(); await process_frame; await process_frame
	var shop := ui.shop_panel
	shop.set_meta("safe_area_override",Rect2(30,110,shop.size.x-60,shop.size.y-190))
	shop.resized.emit(); await process_frame; await process_frame
	var shop_safe := MobileSafeArea.bounds(shop,0,shop.get_meta("safe_area_override"))
	for button: Button in [shop.find_child("CloseShop",true,false), shop.find_child("ConfirmPurchase",true,false)]:
		expect(shop_safe.encloses(Rect2(button.global_position-shop.global_position,button.size)), "Shop fixed controls clear cutout and system bar")
	await capture("shop-safe-area")
	hub.handle_back(); hub.handle_back(); await idle()
	hub.select_location(&"casino_01"); hub.activate_selected(); await idle()
	print("H12 entered Casino01")
	expect(c.run.phase == RunSession.Phase.PLAYING, "Map enters real Casino01 once")
	ui.safe_area_override=Rect2(30,110,ui.size.x-60,ui.size.y-190); ui._fit_margins()
	await process_frame; await process_frame
	var table_bounds := MobileSafeArea.bounds(ui,0,ui.safe_area_override)
	expect(table_bounds.encloses(Rect2(ui.get_node("%InventoryAction").global_position-ui.global_position,ui.get_node("%InventoryAction").size)), "Table footer clears notch/system bar")
	await capture("table-safe-area")
	ui.safe_area_override=Rect2(); ui._fit_margins()
	RunFixtures.prime(c.run,[10,10,7,8]); c.request_deal(); await idle()
	expect(c.engine.state == BlackjackEngine.State.PLAYER_TURN, "Ordinary hand ready for pause")
	var hand_count := c.engine.player_hand.count(); var balance := c.engine.balance; var deck_left := c.engine.deck.remaining()
	hub.handle_back(); expect(paused and ui._pause_overlay.visible, "Back pauses ordinary hand and shows resume")
	c.request_hit(); c.request_stand(); c.request_organ_selection(true)
	await create_timer(.05).timeout
	expect(c.engine.player_hand.count()==hand_count and c.engine.balance==balance and c.engine.deck.remaining()==deck_left, "Paused queued actions cannot mutate hand/economy/deck")
	await capture("pause")
	ui._pause_overlay.find_child("ResumeGame",true,false).pressed.emit()
	expect(not paused and not ui._pause_overlay.visible, "Explicit resume operates while scene tree paused")
	c._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	expect(paused, "Mobile suspend notification freezes ordinary hand")
	c._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	expect(paused, "Returning from background still requires resume")
	c.request_pause(); c.request_stand(); await idle()
	expect(c.engine.state == BlackjackEngine.State.BETTING and c.engine.round_number==1, "Resumed hand settles once and returns to betting: state=%d round=%d phase=%d paused=%s ordinary=%s busy=%s" % [c.engine.state,c.engine.round_number,c.run.phase,paused,c._ordinary_paused,c.busy])
	var valid := SaveCodec.decode(SaveStore.new(PATH).read().data)
	expect(not valid.has("error"), "Release interactions leave a valid authoritative save")
	hub.queue_free(); await process_frame; await process_frame
	expect(not paused, "Teardown cannot leave global pause stuck")
	print("H12 RELEASE RESULT: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
