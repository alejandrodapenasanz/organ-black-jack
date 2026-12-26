extends SceneTree

const PATH := "res://.godot/h7-recovery/profile.json"
var checks: int = 0
var failures: int = 0
var hub: WorldHub
var c: GameController

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func open(data: Dictionary = {}) -> void:
	if not data.is_empty(): expect(SaveStore.new(PATH).write(data).is_empty(), "Isolated fixture saved")
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.transition_seconds = .001
	hub.save_path = PATH
	hub.catalog = load("res://tests/run_world_tests.gd").development_catalog()
	root.add_child(hub)
	c = hub.controller
	c.deal_delay = .001
	c.dealer_delay = .001
	c.intro_seconds = .001
	hub.table_ui.result_hold_seconds = .05
	hub.table_ui.collection_seconds = .05
	hub.table_ui.collection_fade_seconds = .01
	await idle()

func idle() -> void:
	for i: int in range(1000):
		if hub.table_ui.presentation.sequences.active: hub.table_ui.presentation.sequences.finish()
		if (not c.busy and not hub._transitioning) or not c.save_error.is_empty(): break
		await create_timer(.005).timeout
	await process_frame
	await process_frame

func close() -> void:
	hub.queue_free()
	await process_frame
	await process_frame

func _run() -> void:
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(390,844)
	await legacy()
	await write_failure()
	await corrupt_profile()
	await resume_cuts()
	print("WORLD RECOVERY RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)

func legacy() -> void:
	var source: Dictionary = load("res://tests/run_review.gd").create_snapshot(7)
	expect(SaveStore.new(PATH).write(source).is_empty(), "Seed v2 legacy")
	var digest := FileAccess.get_sha256(PATH)
	await open()
	expect(c.save_error.is_empty() and not c.busy and hub.screen == WorldHub.Screen.TABLE, "Active legacy resumes table")
	expect(c.engine.balance == 90 and c.engine.player_hand.total() == 15 and c.organs.committed != null, "Legacy preserves cards, wager and eye")
	expect(c.ability.revealed_card.id() == c.engine.peek_next_card().id(), "Legacy preserves used real peek")
	expect(FileAccess.get_sha256(PATH + ".v2-" + digest + ".bak") == digest, "Original H5 bytes preserved")
	expect(SaveStore.new(PATH).read().data.version == 4, "Legacy upgraded to v4 once")
	hub.return_to_map()
	await idle()
	expect(hub.screen == WorldHub.Screen.TABLE, "Cannot abandon legacy mid-hand")
	c.request_hit()
	await idle()
	c.request_stand()
	await idle()
	expect(c.engine.state == BlackjackEngine.State.BETTING and c.profile.inventory.units().is_empty(), "Legacy loss applies exactly once")
	hub.return_to_map()
	await idle()
	expect(hub.map_view.visible and hub.map_view.legacy_button.visible, "Idle legacy offers explicit resume from map")
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	expect(c.run.phase == RunSession.Phase.LEGACY and hub.table_ui.run_panel._mode == &"legacy", "Casino requires approved legacy confirmation")
	hub.table_ui.run_panel.secondary.pressed.emit()
	expect(c.run.phase == RunSession.Phase.LEGACY and c.engine.balance == 90, "Cancel preserves remaining legacy chips")
	hub.return_to_map()
	await idle()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	await idle()
	c.run_config = RunFixtures.fast_config()
	hub.table_ui.run_panel.primary.pressed.emit()
	await idle()
	await idle()
	expect(c.run.phase == RunSession.Phase.PLAYING and c.engine.balance == 20 and c.profile.credits == 0 and c.profile.inventory.units().is_empty(), "Confirmed new run neither converts legacy nor restores eye")
	await close()

func write_failure() -> void:
	var run := RunFixtures.lobby()
	run.profile.credits = 175
	var source := SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	expect(SaveStore.new(PATH).write(source).is_empty(), "Seed v3 lobby")
	var digest := FileAccess.get_sha256(PATH)
	await open()
	expect(FileAccess.get_sha256(PATH + ".v3-" + digest + ".bak") == digest, "Original H6 bytes preserved")
	var blocked := "res://.godot/h7-recovery/write-block"
	DirAccess.make_dir_recursive_absolute(blocked)
	c._store.path = blocked
	hub.select_location(&"dev_workshop_access")
	hub.confirm_unlock()
	expect(c.busy and not c.save_error.is_empty() and not hub.map_view.visible and hub.table_ui.visible, "Write error shows recovery, blocks map")
	expect(c.profile.credits == 75 and c.profile.world_unlocked.size() == 3, "Debit and unlock occur together once in memory")
	hub.confirm_unlock()
	hub.select_location(&"casino_01")
	hub.activate_selected()
	c.request_world_unlock(hub.catalog.find(&"dev_workshop_access"))
	expect(c.profile.credits == 75 and c.run.serial == 0, "Blocked double input cannot debit or start run")
	var disk: Dictionary = SaveStore.new(PATH).read().data
	expect(disk.profile.commerce.credits == 175 and disk.profile.world.unlocked.size() == 2, "Failed replacement leaves complete previous disk snapshot")
	c._store.path = PATH
	c.request_recovery_retry()
	await idle()
	expect(c.save_error.is_empty() and not c.busy and hub.map_view.visible, "Retry restores map")
	await close()
	await open()
	expect(c.profile.credits == 75 and c.profile.world_unlocked.size() == 3, "Restart sees one complete purchase, no second debit")
	await close()

func corrupt_profile() -> void:
	var run := RunFixtures.lobby()
	run.profile.world_enabled = true
	var data := SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	data.profile.world.unlocked = ["workshop", "workshop"]
	expect(SaveStore.new(PATH).write(data).is_empty(), "Seed invalid v4")
	var digest := FileAccess.get_sha256(PATH)
	await open()
	expect(c.busy and not c.save_error.is_empty() and hub.table_ui.visible and not hub.map_view.visible, "Invalid world state requires explicit recovery")
	expect(FileAccess.get_sha256(PATH) == digest, "Invalid original unchanged")
	c.request_recovery_retry()
	expect(FileAccess.get_sha256(PATH) == digest and c.busy, "Retry never silently resets profile")
	c.request_recovery_empty() # Represents the existing explicit second confirmation.
	await idle()
	expect(c.save_error.is_empty() and hub.map_view.visible and c.profile.inventory.units().is_empty() and c.profile.credits == 0, "Explicit empty recovery grants no special or credits")
	expect(c.profile.world_unlocked == WorldUnlocks.INITIAL, "Free destinations remain accessible")
	var preserved := false
	for file: String in DirAccess.get_files_at(PATH.get_base_dir()):
		if file.begins_with("profile.json.recovery-") and FileAccess.get_sha256(PATH.get_base_dir().path_join(file)) == digest: preserved = true
	expect(preserved, "Explicit recovery archives invalid original")
	await close()

func resume_cuts() -> void:
	for cut: int in range(5):
		var run := RunFixtures.start()
		RunFixtures.prime(run, [1,10,13,7])
		run.engine.select_bet(run.engine.maximum_bet())
		run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
		run.begin_hand()
		for i: int in range(cut): run.engine.deal_next_card()
		if cut == 4: run.organs.settle(run.engine.round_number, run.engine.outcome)
		await open(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))
		expect(c.save_error.is_empty() and not c.busy and hub.screen == WorldHub.Screen.TABLE, "Resume cut %d stays in active run" % cut)
		expect(c.run.phase == RunSession.Phase.DECISION and c.engine.balance == 24 and c.engine.economy.reserve == 0 and c.profile.credits == 0, "Resume cut %d settles once" % cut)
		expect(c.organs.last_result == OrganWagerSystem.Result.WIN_COOLDOWN and c.engine.deck._cursor == 4, "Resume cut %d preserves eye and deck" % cut)
		await close()
