extends SceneTree

# This external script is run against the exported pack in an empty directory.
# Persistence is disabled before entering the tree: never opens the real profile.
var failures := 0
var checks := 0

func _initialize() -> void:
	create_timer(30).timeout.connect(func() -> void: push_error("Pack smoke timed out"); quit(1))
	_run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)

func _run() -> void:
	var scene = load("res://world_hub.tscn")
	expect(scene != null, "Pack contains main scene")
	var hub = scene.instantiate()
	hub.persistence_enabled = false
	hub.save_path = "res://.godot/unused-pack-smoke.json"
	root.add_child(hub)
	await process_frame; await process_frame
	expect(hub.controller.save_error.is_empty(), "Fresh offline lobby in memory")
	expect(hub.catalog.locations.size() == 5, "All production locations packaged")
	for path in ["res://resources/casino_01/dialogues.json", "res://resources/casino_01/audio_events.json", "res://resources/world_expansion/dialogues.json", "res://resources/world_expansion/audio_events.json"]:
		expect(JSON.parse_string(FileAccess.get_file_as_string(path)) is Dictionary, "Pack has dynamic JSON: " + path)
	for index in range(1, 5):
		var casino = hub.catalog.casino(StringName("casino_%02d" % index))
		expect(casino != null and casino.validation_errors().is_empty(), "Pack resolves casino and scene dependencies")
	expect(not FileAccess.file_exists("res://tests/fixtures/run_fixtures.gd"), "Development fixtures excluded")
	hub.queue_free(); await process_frame; await process_frame
	print("H12 PACK RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
