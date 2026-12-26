extends "res://tests/check_organ_sequences.gd"

## Real Godot Movie Maker capture; isolated profile, no invented/concept frames.
func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	await _open(0)
	await create_timer(.4).timeout
	c.request_deal()
	await _idle()
	c.request_organ_selection(true)
	await _idle()
	c.request_organ_ability()
	await _idle()
	c.request_stand()
	await _idle()
	await create_timer(.4).timeout
	await _close()
	print("EYE MOVIE RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
