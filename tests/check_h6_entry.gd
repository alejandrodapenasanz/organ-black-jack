extends SceneTree

# Retain the accepted H6 scene as a legacy regression after the H7 entry change.
const PATH := "res://.godot/h6-entry-check/profile.json"
var checks: int = 0
var failures: int = 0
var table: Node
var c: GameController
var ui: TableUI

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func open() -> void:
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	expect(main == "res://world_hub.tscn", "F5 is the explicitly authorized H7 hub")
	table = (load("res://casino_table.tscn") as PackedScene).instantiate()
	c = table.get_node("GameController")
	ui = table.get_node("Interface/TableUI")
	c.save_path = PATH
	c.run_config = RunFixtures.fast_config()
	c.intro_seconds = .02
	c.deal_delay = .001
	c.dealer_delay = .001
	ui.result_hold_seconds = .05
	ui.collection_seconds = .05
	ui.collection_fade_seconds = .01
	root.add_child(table)
	await idle()
	expect(not c.world_enabled and not ui.run_panel.return_to_world and not c.development_shop_controls, "F5 keeps H6 behavior and no DEV grants")
	expect(table.find_children("*", "WorldHub", true, false).is_empty(), "No world instance hidden behind H6")

func idle() -> void:
	for i: int in range(1000):
		if ui.presentation.sequences.active: ui.presentation.sequences.finish()
		if not c.busy or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	expect(not c.busy and c.save_error.is_empty(), "H6 entry is playable: " + c.save_error)
	await process_frame
	await process_frame

func close() -> void:
	table.queue_free()
	await process_frame
	await process_frame

func shot(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png("res://.godot/h6-entry-" + label + ".png") == OK, "Real H6 capture " + label)

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450,800)
	var run := RunFixtures.lobby()
	expect(SaveStore.new(PATH).write(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)).is_empty(), "Prepare isolated H6 lobby")
	await open()
	expect(c.run.phase == RunSession.Phase.LOBBY and c.run.serial == 0 and ui.run_panel.primary.text == "INICIAR RUN", "F5 opens H6 start, no automatic run")
	expect(SaveStore.new(PATH).read().data.version == 3 and not c.profile.world_enabled, "Normal H6 profile stays v3")
	await shot("start")
	ui.run_panel.workshop.pressed.emit()
	expect(ui.inventory_panel.visible and c.run.serial == 0, "H6 workshop does not start run")
	ui.inventory_panel.hide()
	ui.run_panel.primary.pressed.emit()
	expect(c.run.phase == RunSession.Phase.INTRO and c.busy, "H6 introduction precedes betting")
	ui.run_panel.primary.pressed.emit()
	await idle()
	expect(c.run.serial == 1 and c.engine.round_number == 0 and c.engine.state == BlackjackEngine.State.BETTING, "One run, manual first deal")
	await shot("table")
	RunFixtures.prime(c.run,[1,10,13,7])
	c.request_bet(c.engine.maximum_bet())
	c.request_deal()
	await idle()
	c.request_run_extract()
	c.request_run_extract()
	expect(c.profile.credits == 1 and c.run.phase == RunSession.Phase.EXTRACTED and ui.run_panel.primary.text == "INICIAR NUEVA RUN", "H6 receipt pays once and keeps approved next-run flow")
	await shot("receipt")
	# Read an already written prototype v4 without downgrading or losing fields.
	c.profile.world_enabled = true
	c.profile.world_unlocked.append(&"dev_workshop_access")
	c._checkpoint()
	var legacy:Dictionary=SaveStore.new(PATH).read().data
	legacy.version=4
	legacy.run.erase("encounter")
	for dealer:Dictionary in legacy.run.config.dealers: dealer.erase("encounter")
	expect(SaveStore.new(PATH).write(legacy).is_empty(),"Explicit pre-H8 v4 fixture")
	await close()
	await open()
	expect(c.profile.credits == 1 and c.run.phase == RunSession.Phase.EXTRACTED and c.run.serial == 1, "v4 terminal reload cannot repeat reward")
	expect(c.profile.world_enabled and &"dev_workshop_access" in c.profile.world_unlocked and SaveStore.new(PATH).read().data.version == 8, "Compatibility migrates v4 encounter to v8 without replacing it with H10 or losing fields")
	expect(ui.run_panel.primary.text == "INICIAR NUEVA RUN", "Existing v4 still uses H6 navigation")
	await close()
	var prototype := (load("res://world_hub.tscn") as PackedScene).instantiate() as WorldHub
	expect(prototype.save_path == SaveStore.DEFAULT_PATH, "Production hub uses the existing profile path")
	prototype.free()
	print("H6 ENTRY RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
