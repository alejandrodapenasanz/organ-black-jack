extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size=Vector2i(450,800)
	var room := (load("res://scenes/visual/casino_01.tscn") as PackedScene).instantiate()
	root.add_child(room)
	await create_timer(1.5).timeout
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/h5-room-first.png")
	print("H5 ROOM PREVIEW: ", room.get_child_count(), " scene objects")
	quit()
