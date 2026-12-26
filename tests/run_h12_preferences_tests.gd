extends SceneTree

var checks: int = 0
var failures: int = 0
const DIRECTORY: String = "res://.godot/h12-preferences"

func _initialize() -> void: _run.call_deferred()
func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIRECTORY)
	var path := DIRECTORY + "/legacy.cfg"
	var config := ConfigFile.new()
	config.set_value("presentation", "reduced_motion", true)
	config.set_value("presentation", "sound", false)
	config.set_value("future", "preserved", "keep")
	expect(config.save(path) == OK, "Legacy preferences fixture saved")
	var prefs := PresentationPreferences.new()
	prefs.load_from(path)
	expect(prefs.reduced_motion and not prefs.sound and prefs.ambience_volume == 1, "Existing H5 settings migrate without reset")
	prefs.effects_volume = .21; prefs.ambience_volume = 0; prefs.frame_limit = 30
	expect(prefs.complete("loss"), "Acknowledged tutorial saved independently")
	expect(not prefs.complete("not_a_topic"), "Unknown tutorial topic rejected")
	var restored := PresentationPreferences.new()
	restored.load_from(path)
	expect(restored.effects_volume == .21 and restored.ambience_volume == 0 and restored.frame_limit == 30, "Independent mix and limit reopen")
	expect(restored.completed_topics == PackedStringArray(["loss"]), "Tutorial completion is durable")
	expect(PlayerGuide.next_topic(restored, PackedStringArray(["loss", "organs"])) == "organs", "Completed topic not repeated contextually")
	config.load(path)
	expect(config.get_value("future", "preserved") == "keep", "Unknown sections preserved")
	expect(not FileAccess.file_exists(path + ".tmp"), "Successful commit has no pending temporary")
	var bytes := FileAccess.get_file_as_bytes(path)
	DirAccess.make_dir_recursive_absolute(path + ".tmp")
	prefs.effects_volume = .5
	expect(not prefs.save() and not prefs.error.is_empty(), "Real write failure reported")
	expect(FileAccess.get_file_as_bytes(path) == bytes, "Failed preferences write preserves last durable data")
	DirAccess.remove_absolute(path + ".tmp")
	expect(prefs.save() and prefs.error.is_empty(), "Retry stores intended preferences")
	var corrupt := DIRECTORY + "/corrupt.cfg"
	var corrupt_file := FileAccess.open(corrupt, FileAccess.WRITE)
	# Syntactically accepted but truncated preferences must also be preserved.
	corrupt_file.store_string("; truncated preferences\n")
	corrupt_file.close()
	var bad := PresentationPreferences.new(); bad.load_from(corrupt)
	expect(not bad.error.is_empty() and not bad.save(), "Corrupt preferences are read-only, not silently replaced")
	expect(FileAccess.get_file_as_string(corrupt) == "; truncated preferences\n", "Original corruption remains recoverable")
	config = ConfigFile.new()
	config.set_value("presentation", "effects_volume", "not numeric")
	config.set_value("presentation", "ambience_volume", -5.0)
	config.set_value("presentation", "frame_limit", 9999)
	config.set_value("guide", "completed", PackedStringArray(["loss", "loss", "unknown"]))
	config.save(DIRECTORY + "/invalid-values.cfg")
	bad = PresentationPreferences.new(); bad.load_from(DIRECTORY + "/invalid-values.cfg")
	expect(bad.effects_volume == 1 and bad.ambience_volume == 0 and bad.frame_limit == 60, "Invalid preferences cannot set extreme rendering/audio values")
	expect(bad.completed_topics == PackedStringArray(["loss"]), "Guide progress filtered and deduplicated")
	var control := Control.new(); root.add_child(control); control.size = Vector2(1080,1920)
	expect(MobileSafeArea.bounds(control, 0, Rect2(50,100,980,1700)) == Rect2(50,100,980,1700), "Logical cutout bounds retained")
	var margin := MarginContainer.new(); control.add_child(margin)
	MobileSafeArea.apply_margins(control, margin, Vector4(20,30,20,30), Rect2(50,100,980,1700))
	expect(margin.get_theme_constant("margin_top") == 130 and margin.get_theme_constant("margin_bottom") == 150, "Notch and system bar plus padding applied")
	control.queue_free(); await process_frame
	print("H12 PREFERENCES RESULT: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
