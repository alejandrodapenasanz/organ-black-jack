extends SceneTree

var checks: int = 0
var failures: int = 0
var completed: int = 0
var directory: String
var capture: bool = false
var review: Node


func _initialize() -> void:
	directory = "res://.godot/h4-review-tests-%d" % Time.get_ticks_usec()
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(360, 640)
	await _full_loop()
	await _discovery()
	for index: int in [2, 3, 4, 5, 6, 7, 8]:
		await _outcome(index)
	_check(completed == 9, "all F6 scenarios verified")
	print("H4 REVIEW RESULT: %d scenarios, %d checks, %d failures" % [completed, checks, failures])
	quit(0 if failures == 0 else 1)


func _open(index: int, resume: bool = false) -> GameController:
	review = (load("res://tests/shop_review.tscn") as PackedScene).instantiate()
	review.scenario = index
	review.resume_saved = resume
	review.review_directory = directory
	review.fast_tests = not capture
	root.add_child(review)
	var c: GameController = review.controller
	_check(c != null and c.save_path.begins_with(directory), "F6 uses isolated profile")
	_check(c.save_error.is_empty() and c.organs.push_keep_probability == 0.5, "review loaded with real PUSH probability")
	return c


func _close() -> void:
	review.queue_free()
	await process_frame


func _reopen(index: int, c: GameController) -> GameController:
	var expected := SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)
	await _close()
	var loaded := _open(index, true)
	await _frames()
	_check(SaveCodec.encode(loaded.profile, loaded.engine, loaded.organs, loaded.ability) == expected, "Resume Saved restores full snapshot")
	return loaded


func _full_loop() -> void:
	var c := _open(0)
	await _frames()
	_check(c.profile.credits == 0 and c.profile.inventory.units().size() == 1, "new review has H3 eye and zero credits")
	await _open_shop(c)
	await _shop_click(c, "DevShop_credits")
	_check(c.profile.credits == 300, "explicit 300 review credits")
	await _purchase(c)
	var id: StringName = c.profile.inventory.units().back().instance_id
	_check(c.profile.credits == 225 and c.profile.inventory.units().size() == 2, "purchase one at 75")
	_check(c._table.shop_panel._message.text.contains("COMPRA GUARDADA"), "success receipt displayed")
	await _screenshot("receipt")
	await _equip_and_return(c, id)
	c = await _reopen(0, c)
	_click(c._table.get_node("%PrimaryAction"))
	await _idle(c)
	_click(c._table._organ_panel._action)
	await _idle(c)
	_check(c.organs.committed.instance_id == id, "late commitment of purchased unit")
	_click(c._table._organ_panel._action)
	await _idle(c)
	_check(c.ability.revealed_card.id() == 1 and c.engine.deck.remaining() == 48, "query shows next real 2 without drawing")
	c = await _reopen(0, c)
	_check(c._table._organ_panel._action.disabled, "used query cannot repeat after reopen")
	_click(c._table.get_node("%Stand"))
	await _idle(c)
	_check(c.engine.balance == 80 and c.profile.credits == 225, "loss affects chips not credits")
	_check(c.profile.inventory.find(id) == null and c.profile.equipment.unit_at(&"eye") == null, "purchased unit gone")
	_click(c._table.get_node("%InventoryAction"))
	await _frames()
	await _inventory_click(c, "Replace_eye")
	var basic := c.profile.equipment.unit_at(&"eye")
	_check(basic.definition.is_basic and basic.definition.ability_id == &"", "free basic has no skill")
	c.request_replacement(&"eye")
	_check(c.profile.inventory.units().size() == 2 and c.profile.credits == 225, "no duplicate basic or charge")
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	c.request_organ_selection(true)
	await _idle(c)
	c.request_organ_ability()
	await _idle(c)
	_check(c.organs.selected_id == &"" and c.ability.revealed_card == null, "basic cannot wager or query")
	await _open_shop(c)
	await _purchase(c)
	var new_id: StringName = c.profile.inventory.units().back().instance_id
	await _equip_and_return(c, new_id)
	_check(new_id != id and c.profile.credits == 150 and c.profile.inventory.find(basic.instance_id) == basic, "repurchase distinct unit, stores basic")
	c = await _reopen(0, c)
	_click(c._table.get_node("%PrimaryAction"))
	await _idle(c)
	_click(c._table._organ_panel._action)
	await _idle(c)
	_click(c._table._organ_panel._action)
	await _idle(c)
	_check(c.organs.committed.instance_id == new_id and c.ability.revealed_card.id() == 5, "repurchased eye restores next-card ability")
	c = await _reopen(0, c)
	_check(c.profile.progress.record(&"cybernetic_eye").purchases == 2 and c.profile.progress.record(&"cybernetic_eye").losses == 1,
		"history survives with a different unit committed")
	await _screenshot("repurchased-query")
	await _close()
	completed += 1


func _discovery() -> void:
	var c := _open(1)
	await _frames()
	await _open_shop(c)
	_check(c.profile.inventory.units().is_empty(), "unknown review starts with no organs")
	await _shop_click(c, "DevShop_credits")
	_check(c._table.shop_panel.find_child("Choose_cybernetic_eye", true, false).disabled, "unknown cannot buy")
	await _shop_click(c, "DevShop_discover")
	_check(c.profile.progress.record(&"cybernetic_eye").discovered and not c.profile.progress.record(&"cybernetic_eye").unlocked,
		"discover does not unlock")
	_check(c.profile.inventory.units().is_empty(), "discover does not grant unit")
	_check(c._table.shop_panel.find_child("Choose_cybernetic_eye", true, false).disabled, "locked cannot buy")
	await _screenshot("discovered-locked")
	await _shop_click(c, "DevShop_unlock")
	await _purchase(c)
	_check(c.profile.credits == 225 and c.profile.inventory.units().size() == 1, "unlock then buy")
	c = await _reopen(1, c)
	_check(c.profile.equipment.unit_at(&"eye") == null and c.profile.progress.record(&"cybernetic_eye").unlocked,
		"discovery and purchase persist without autoequip")
	await _close()
	completed += 1


func _outcome(index: int) -> void:
	var c := _open(index)
	await _frames()
	var id: StringName = &""
	if index not in [6, 8]:
		await _open_shop(c)
		await _shop_click(c, "DevShop_credits")
		await _purchase(c)
		id = c.profile.inventory.units().back().instance_id
		await _equip_and_return(c, id)
	if index == 6:
		_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN and c.engine.player_hand.total() == 15, "migration resumes H3 decision with 15")
		_check(c.profile.credits == 0 and c.ability.revealed_card.id() == 1 and c.ability.used_hand_id == 1, "migration preserves used peek and gives no credits")
		_check(c._table._organ_panel._action.disabled, "migrated query remains used")
		var backup_found: bool = false
		for name: String in DirAccess.get_files_at(directory):
			if name.begins_with("case-6.json.v1-"):
				var data := SaveStore.new(directory.path_join(name)).read()
				backup_found = data.has("data") and data.data.version == 1 and not data.data.profile.has("commerce")
		_check(backup_found, "migration fixture preserved v1 backup")
		c = await _reopen(index, c)
		_click(c._table.get_node("%Hit"))
		await _idle(c)
		_check(c.engine.player_hand.card_at(2).id() == 1 and c.engine.player_hand.total() == 17, "Hit draws migrated query exactly")
	else:
		if index == 7:
			_click(c._table._organ_panel._action)
			await _idle(c)
		_click(c._table.get_node("%PrimaryAction"))
		await _idle(c)
		if index != 7:
			_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN, "fixture reaches player turn")
			if index != 8:
				_click(c._table._organ_panel._action)
				await _idle(c)
			if index == 2:
				_click(c._table._organ_panel._action)
				await _idle(c)
				var next_id: int = c.ability.revealed_card.id()
				_click(c._table.get_node("%Hit"))
				await _idle(c)
				_check(next_id == 3 and c.engine.player_hand.card_at(2).id() == next_id, "win fixture draws queried four")
	if index != 7:
		_click(c._table.get_node("%Stand"))
		await _idle(c)
	var chips: int = {2: 120, 3: 100, 4: 100, 5: 0, 6: 100, 7: 130, 8: 120}[index]
	var credits: int = 0 if index in [6, 8] else 225
	_check(c.engine.balance == chips and c.profile.credits == credits, "outcome preserves independent currencies")
	_check(c._table._player_cards.get_child_count() == 0 and c._table._dealer_cards.get_child_count() == 0, "cards fully collected")
	if index in [2, 7]:
		_check(c.profile.inventory.find(id).state == OrganInstance.State.COOLDOWN, "win or natural cools purchased unit")
		c.request_unequip(&"eye")
		c = await _reopen(index, c)
		c.request_equip(id, &"eye")
		c.request_organ_selection(true)
		await _idle(c)
		_check(c.organs.selected_id == &"", "storing/reopening/reequipping does not bypass cooldown")
		c.request_development_encounter()
		_check(c.profile.inventory.find(id).state == OrganInstance.State.AVAILABLE, "next dealer releases cooldown")
	elif index == 3:
		_check(c.profile.inventory.find(id).state == OrganInstance.State.AVAILABLE and c.organs.push_draws == 1, "favorable PUSH immediately available, one roll")
		c.request_organ_selection(true)
		await _idle(c)
		_check(c.organs.selected_id == id, "same unit can be selected this dealer")
		c.request_organ_selection(false)
		await _idle(c)
	elif index in [4, 5, 6]:
		_check(c.profile.equipment.unit_at(&"eye") == null and c.profile.progress.record(&"cybernetic_eye").losses == 1, "loss clears slot and retains history")
		if index in [4, 6]:
			_check(c.organs.push_draws == 1, "unfavorable PUSH one roll")
		if index == 5:
			_check(c.engine.state == BlackjackEngine.State.GAME_OVER, "zero chips GAME OVER")
			await _open_shop(c)
			await _purchase(c)
			_check(c.profile.credits == 150 and c.engine.balance == 0, "GAME OVER allows purchase with credits only")
			c.request_shop_back()
			c._table.inventory_panel.hide()
			c.request_restart()
			_check(c.profile.credits == 150 and c.profile.inventory.units().size() == 2 and c.engine.balance == 100,
				"restart retains purchases and no new gift")
	else:
		_check(c.organs.last_result == OrganWagerSystem.Result.NO_ORGAN and c.organs.push_draws == 0, "no organ means no organ settlement")
		_check(c.profile.equipment.unit_at(&"eye").state == OrganInstance.State.AVAILABLE, "uncommitted eye unaffected")
	c = await _reopen(index, c)
	_check(not c.busy, "review resumes ready for input")
	await _close()
	completed += 1


func _open_shop(c: GameController) -> void:
	var name: String = "%GameOverInventory" if c.engine.state == BlackjackEngine.State.GAME_OVER else "%InventoryAction"
	_click(c._table.get_node(name))
	await _frames()
	_click(c._table.inventory_panel.find_child("OpenShop", true, false))
	await _frames()
	_check(c._table.shop_panel.visible, "shop visible from workshop")


func _purchase(c: GameController) -> void:
	await _shop_click(c, "Choose_cybernetic_eye")
	var credits := c.profile.credits
	var count := c.profile.inventory.units().size()
	_click(c._table.shop_panel._confirm)
	c._table.shop_panel._confirm.pressed.emit()
	await _frames()
	_check(c.profile.credits == credits - 75 and c.profile.inventory.units().size() == count + 1, "one purchase despite repeated button signal")


func _equip_and_return(c: GameController, id: StringName) -> void:
	_click(c._table.shop_panel.find_child("CloseShop", true, false))
	await _inventory_click(c, "Unit_" + String(id))
	await _inventory_click(c, "EquipSelected")
	_check(c.profile.equipment.unit_at(&"eye").instance_id == id, "workshop equips chosen real unit")
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	await _frames()


func _shop_click(c: GameController, name: String) -> void:
	await _frames()
	var panel := c._table.shop_panel
	var button: Button = panel.find_child(name, true, false)
	if button != null:
		panel._scroll.ensure_control_visible(button)
	await _frames()
	_click(button)
	await _frames()


func _inventory_click(c: GameController, name: String) -> void:
	await _frames()
	var panel := c._table.inventory_panel
	var button: Button = panel.find_child(name, true, false)
	if button != null and panel._scroll.is_ancestor_of(button):
		panel._scroll.ensure_control_visible(button)
	await _frames()
	_click(button)
	await _frames()


func _idle(c: GameController) -> void:
	var deadline := Time.get_ticks_msec() + 8000
	while c.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not c.busy, "controller completes animation")
	await _frames()


func _frames() -> void:
	for count: int in range(6):
		await process_frame


func _click(button: Button) -> void:
	_check(button != null and not button.disabled and button.is_visible_in_tree(), "clickable review button " + (String(button.name) if button != null else "missing"))
	if button == null or button.disabled:
		return
	var motion := InputEventMouseMotion.new()
	motion.position = button.get_global_rect().get_center()
	root.push_input(motion, true)
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = motion.position
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)


func _screenshot(label: String) -> void:
	if not capture:
		return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h4-review-%s.png" % label) == OK, "capture " + label)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

