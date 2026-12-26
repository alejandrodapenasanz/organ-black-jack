extends SceneTree

var samples: Array[Dictionary] = []
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Performance requires real rendering; headless is not a GPU measurement.")
		quit(1); return
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(450,800)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for tier: int in range(5):
		var started := Time.get_ticks_usec()
		var hub := (load("res://world_hub.tscn") as PackedScene).instantiate() as WorldHub
		hub.persistence_enabled = false
		hub.transition_seconds = .001
		root.add_child(hub)
		# Preferences may set a player-selected cap; this diagnostic explicitly
		# measures uncapped desktop rendering in both before/after runs.
		Engine.max_fps = 0
		if tier > 0:
			hub.controller.run_config = WorldCatalog.production().casino(StringName("casino_%02d" % tier))
			hub.controller.intro_seconds = .001
			hub.controller.request_run_start()
			while hub.controller.busy: await process_frame
		await RenderingServer.frame_post_draw
		var load_ms := (Time.get_ticks_usec() - started) / 1000.0
		await measure("map" if tier == 0 else "casino_%02d" % tier, load_ms)
		if tier == 0:
			# Inventory rows are built lazily on first opening. Compare steady
			# state with steady state, including deferred frees/layout passes.
			hub.table_ui.inventory_panel.present()
			await process_frame
			hub.table_ui.inventory_panel.hide()
			await process_frame
			await process_frame
			var memory_before := int(Performance.get_monitor(Performance.MEMORY_STATIC))
			var nodes_before := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			for cycle: int in range(25):
				hub.table_ui.inventory_panel.present()
				await process_frame
				hub.table_ui.inventory_panel.hide()
				await process_frame
			await process_frame
			samples.append({"scenario":"25_workshop_cycles", "memory_before":memory_before,
				"memory_after":int(Performance.get_monitor(Performance.MEMORY_STATIC)),
				"nodes_before":nodes_before,"nodes_after":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))})
			expect(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) == nodes_before, "Workshop cycles retain no extra nodes")
		if tier == 1:
			hub.table_ui._settings.show()
			await measure("settings", 0)
		hub.queue_free()
		await process_frame
		await process_frame
	var suffix := "before" if "--before" in OS.get_cmdline_user_args() else "after"
	var report := {"environment":"Windows desktop; 450x800 window; 1080x1920 logical; Mobile/D3D12; vsync off, uncapped; no mobile claim",
		"godot":Engine.get_version_info(), "gpu":RenderingServer.get_video_adapter_name(),
		"method":"1s warmup, at least 3s and 180 rendered frame intervals; process CPU and Godot static/video allocation; GPU duration unavailable",
		"samples":samples}
	FileAccess.open("res://.godot/h12-performance-"+suffix+".json", FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print("H12 PERFORMANCE RESULT: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

func measure(label: String, load_ms: float) -> void:
	var warmup_end := Time.get_ticks_msec() + 1000
	while Time.get_ticks_msec() < warmup_end: await RenderingServer.frame_post_draw
	var intervals: Array[float] = []
	var process_ms: Array[float] = []
	var draw_calls: Array[float] = []
	var before := Time.get_ticks_usec()
	var sample_end := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < sample_end or intervals.size() < 180:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		intervals.append((now-before)/1000.0)
		before = now
		process_ms.append(Performance.get_monitor(Performance.TIME_PROCESS)*1000.0)
		draw_calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	intervals.sort(); process_ms.sort(); draw_calls.sort()
	var total := 0.0
	for value: float in intervals: total += value
	var median_index := intervals.size() / 2
	var p95_index := mini(intervals.size() - 1, int(intervals.size() * .95))
	samples.append({"scenario":label, "frames":intervals.size(), "mean_fps":intervals.size()*1000.0/total,
		"frame_ms_median":intervals[median_index], "frame_ms_p95":intervals[p95_index],
		"process_ms_median":process_ms[median_index], "draw_calls_median":draw_calls[median_index], "load_to_first_draw_ms":load_ms,
		"static_bytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"video_bytes":int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))})
	expect(intervals[0] > 0, "Measured rendered intervals for " + label)
	print("MEASURED ", label, " median frame ms=", intervals[median_index], " draw calls=", draw_calls[median_index])
