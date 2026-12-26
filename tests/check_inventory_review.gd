extends SceneTree

var checks: int = 0
var failures: int = 0
var completed: int = 0
var directory: String
var capture: bool = false
var review: Node


func _initialize() -> void:
	directory = "res://.godot/h3-review-tests-%d" % Time.get_ticks_usec()
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(360, 640)
	await _multiple()
	for scenario: int in range(1, 8):
		await _scenario(scenario)
	_check(completed == 8, "all review scenarios completed")
	print("H3 REVIEW RESULT: %d scenarios, %d checks, %d failures" % [completed, checks, failures])
	quit(0 if failures == 0 else 1)


func _open(scenario: int, resume: bool = false) -> GameController:
	var scene: PackedScene = load("res://tests/inventory_review.tscn")
	review = scene.instantiate()
	review.scenario = scenario
	review.resume_saved = resume
	review.review_directory = directory
	review.fast_tests = not capture
	root.add_child(review)
	var c: GameController = review.controller
	_check(c != null and c.save_path != SaveStore.DEFAULT_PATH, "review uses isolated profile")
	return c


func _close() -> void:
	review.queue_free()
	await process_frame


func _multiple() -> void:
	var c := _open(0)
	await _frames()
	_check(not c.persistence_enabled and c.profile.inventory.units().size() == 6, "five equipped types plus one stored eye fixture")
	var choice: OptionButton = c._table.get_node("%OrganPanel").get_node("Layout/OrganChoice")
	_check(choice.item_count == 5, "every equipped special can be chosen")
	for index: int in range(5):
		choice.select(index)
		choice.item_selected.emit(index)
		var chosen := c.displayed_organ()
		_check(chosen.definition.body_part == OrganEquipment.BODY_PARTS[index], "selector routes each body part")
		c.request_organ_selection(true)
		await _idle(c)
		_check(c.organs.selected_id == chosen.instance_id, "selected real equipped instance")
		c.request_organ_selection(false)
		await _idle(c)
	c._table.get_node("%InventoryAction").pressed.emit()
	await _frames()
	_check(c._table.inventory_panel.visible, "review inventory opens")
	await _screenshot("five-slots")
	c._table.inventory_panel.find_child("CloseInventory", true, false).pressed.emit()
	c.request_organ_choice(c.profile.equipment.unit_at(&"heart").instance_id)
	c.request_deal()
	await _idle(c)
	c.request_organ_selection(true)
	await _idle(c)
	var chosen_id: StringName = c.organs.committed.instance_id
	c.request_organ_choice(c.eye.instance_id)
	c.request_organ_selection(true)
	await _idle(c)
	_check(c.organs.committed.instance_id == chosen_id, "cannot commit a second organ")
	c.request_stand()
	await _idle(c)
	_check(c.profile.equipment.unit_at(&"heart") == null and c.profile.inventory.units().size() == 5, "only chosen heart lost")
	await _close()
	completed += 1


func _scenario(index: int) -> void:
	var c := _open(index)
	await _frames()
	if index == 6:
		var original := FileAccess.get_file_as_string(c.save_path)
		_check(c.busy and c.profile == null and not c.save_error.is_empty(), "invalid fixture opens recovery")
		c.request_recovery_retry()
		_check(FileAccess.get_file_as_string(c.save_path) == original, "retry preserves invalid fixture")
		await _screenshot("invalid")
		await _close()
		c = _open(index, true)
		await _frames()
		_check(c.profile == null and FileAccess.get_file_as_string(c.save_path) == original, "resume never reseeds invalid save")
		await _close()
		completed += 1
		return
	_check(c.save_error.is_empty() and not c.busy, "valid fixture loads")
	c.request_deal()
	await _idle(c)
	_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN, "fixture reaches decision")
	if index != 7:
		c.request_organ_selection(true)
		await _idle(c)
	if index == 1:
		_check(c.engine.player_hand.total() == 15, "review starts with 15")
		c.request_organ_ability()
		await _idle(c)
		var next_id: int = c.ability.revealed_card.id()
		await _screenshot("query-15")
		await _close()
		c = _open(index, true)
		await _frames()
		_check(c.ability.revealed_card.id() == next_id and not c.ability.can_activate(c.engine, c.organs, c.busy), "resume keeps query used")
		c.request_hit()
		await _idle(c)
		_check(c.engine.player_hand.card_at(2).id() == next_id and c.engine.player_hand.total() == 19, "Hit delivers exact queried card")
	c.request_stand()
	await _idle(c)
	var expected_balance: int = {1: 120, 2: 80, 3: 100, 4: 100, 5: 0, 7: 120}[index]
	_check(c.engine.balance == expected_balance, "review outcome chips")
	_check(c._table.get_node("%PlayerCards").get_child_count() == 0 and c._table.get_node("%DealerCards").get_child_count() == 0, "collection leaves no cards")
	if index == 1:
		var id: StringName = c.eye.instance_id
		c.request_unequip(&"eye")
		await _close()
		c = _open(index, true)
		await _frames()
		var stored := c.profile.inventory.find(id)
		_check(stored.state == OrganInstance.State.COOLDOWN and c.profile.equipment.unit_at(&"eye") == null, "stored cooldown survives relaunch")
		c.request_equip(id, &"eye")
		c.request_organ_selection(true)
		await _idle(c)
		_check(c.organs.selected_id == &"", "re-equipping does not bypass cooldown")
		c.request_development_encounter()
		c.request_organ_selection(true)
		await _idle(c)
		_check(c.organs.selected_id == id, "next dealer releases cooldown")
		c.request_organ_selection(false)
		await _idle(c)
	elif index == 3:
		_check(c.eye.state == OrganInstance.State.AVAILABLE and c.organs.push_draws == 1, "favorable PUSH available and single draw")
	elif index in [2, 4, 5]:
		_check(c.profile.inventory.units().is_empty() and c.profile.equipment.unit_at(&"eye") == null, "lost special removed")
		if index == 4:
			_check(c.organs.push_draws == 1, "unfavorable PUSH single draw")
		if index == 5:
			_check(c.engine.state == BlackjackEngine.State.GAME_OVER, "insufficient chips ends table")
		c.request_replacement(&"eye")
		var basic_id: StringName = c.profile.equipment.unit_at(&"eye").instance_id
		c.request_replacement(&"eye")
		_check(c.profile.inventory.units().size() == 1 and c.engine.balance == expected_balance, "free single basic without returned special")
		if index == 5:
			c.request_restart()
			_check(c.profile.inventory.units().size() == 1 and c.profile.equipment.unit_at(&"eye").instance_id == basic_id, "restart retains replacement without gift")
			expected_balance = 100
	else:
		_check(c.profile.inventory.units().is_empty(), "ordinary blackjack without organs")
	var snapshot := SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)
	await _close()
	c = _open(index, true)
	await _frames()
	_check(c.save_error.is_empty() and SaveCodec.encode(c.profile, c.engine, c.organs, c.ability) == snapshot, "review resume preserves full snapshot")
	_check(c.engine.balance == expected_balance and not c.busy, "resume neither pays nor locks betting")
	await _close()
	completed += 1


func _idle(c: GameController) -> void:
	var deadline := Time.get_ticks_msec() + 8000
	while c.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not c.busy, "animation finishes")
	await _frames()


func _frames() -> void:
	for count: int in range(6):
		await process_frame


func _screenshot(label: String) -> void:
	if not capture:
		return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h3-review-%s.png" % label) == OK, "capture " + label)


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
