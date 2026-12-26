extends SceneTree

var checks: int = 0
var failures: int = 0
var completed: int = 0
var capture: bool = false
var directory: String


func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	directory = "res://.godot/h3-integration-%d" % Time.get_ticks_usec()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(360, 640)
	await _inventory()
	await _selection()
	await _resume()
	await _resume_phases()
	await _recovery()
	_check(completed == 5, "all integration groups completed")
	print("INVENTORY UI RESULT: %d groups, %d checks, %d failures" % [completed, checks, failures])
	quit(0 if failures == 0 else 1)


func _new_table(path: String) -> GameController:
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var controller: GameController = table.get_node("GameController")
	controller.runs_enabled = false # Preserve this pre-H6 fixture.
	controller.development_controls = true
	controller.save_path = path
	controller.deal_delay = 0.03
	controller.dealer_delay = 0.03
	var ui: TableUI = table.get_node("Interface/TableUI")
	if not capture:
		ui.result_hold_seconds = 0.1
		ui.collection_seconds = 0.1
		ui.collection_fade_seconds = 0.05
	root.add_child(table)
	return controller


func _dispose(controller: GameController) -> void:
	controller.get_parent().queue_free()
	await process_frame


func _inventory() -> void:
	var path := directory + "/inventory.json"
	var c := _new_table(path)
	await _frames()
	_check(c.save_error.is_empty() and not c.busy, "missing profile creates a playable table")
	_check(c.profile.inventory.units().size() == 1, "one initial special")
	var id: StringName = c.eye.instance_id
	var ui: TableUI = c._table
	_click(ui.get_node("%InventoryAction"))
	await _frames()
	_check(ui.inventory_panel.visible, "real click opens inventory")
	_check(ui.inventory_panel.find_child("Unit_" + String(id), true, false) != null, "owned instance shown")
	_click(ui.inventory_panel.find_child("Unequip_eye", true, false))
	await _frames()
	_check(c.profile.inventory.units().size() == 1 and c.profile.equipment.unit_at(&"eye") == null, "unequip stores the same instance")
	_click(ui.inventory_panel.find_child("Replace_eye", true, false))
	await _frames()
	var basic := c.profile.equipment.unit_at(&"eye")
	_check(basic != null and basic.definition.is_basic, "manual free basic equips")
	c.request_replacement(&"eye")
	_check(c.profile.inventory.units().size() == 2 and c.engine.balance == 100, "duplicate replacement has no effect or cost")
	var unit_button: Button = ui.inventory_panel.find_child("Unit_" + String(id), true, false)
	ui.inventory_panel._scroll.ensure_control_visible(unit_button)
	await _frames()
	_click(unit_button)
	await _frames()
	var equip: Button = ui.inventory_panel.find_child("EquipSelected", true, false)
	# H5 keeps the selected organ's action beside the fixed mannequin.
	if ui.inventory_panel._scroll.is_ancestor_of(equip):ui.inventory_panel._scroll.ensure_control_visible(equip)
	await _frames()
	_click(equip)
	await _frames()
	_check(c.profile.equipment.unit_at(&"eye").instance_id == id, "real UI equips selected stored special")
	_check(c.profile.inventory.find(basic.instance_id) == basic, "replaced basic remains stored")
	for dimensions: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(450, 800), Vector2i(768, 1024), Vector2i(1280, 720)]:
		root.size = dimensions
		await _frames()
		var panel := ui.inventory_panel
		var close: Button = panel.find_child("CloseInventory", true, false)
		_check(ui.get_global_rect().encloses(panel.get_global_rect()), "inventory inside viewport " + str(dimensions))
		_check(panel.get_global_rect().encloses(close.get_global_rect()) and close.size.y >= 132, "large close target inside panel")
		_check(panel._body.size.x <= panel._scroll.size.x, "no horizontal inventory overflow")
		panel._scroll.scroll_vertical = 0
		await _frames()
		await _screenshot("inventory-%dx%d" % [dimensions.x, dimensions.y])
	_click(ui.inventory_panel.find_child("CloseInventory", true, false))
	c.request_organ_selection(true)
	await _idle(c)
	c.request_unequip(&"eye")
	c.request_replacement(&"heart")
	_check(c.profile.equipment.unit_at(&"eye").instance_id == id and c.profile.equipment.unit_at(&"heart") == null, "pending selection locks equipment and replacements")
	c.request_organ_selection(false)
	await _idle(c)
	var before := SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	_check(SaveCodec.encode(c.profile, c.engine, c.organs, c.ability) == before, "reopen preserves inventory equipment balance and IDs")
	_check(c.profile.inventory.units().size() == 2, "reopening grants no extra eye")
	await _dispose(c)
	completed += 1


func _selection() -> void:
	root.size = Vector2i(360, 640)
	var scene: PackedScene = load("res://casino_table.tscn")
	var table := scene.instantiate()
	var c: GameController = table.get_node("GameController")
	c.runs_enabled = false # Preserve this pre-H6 fixture.
	c.development_controls = true
	c.persistence_enabled = false
	c.profile = PlayerProfile.create_initial()
	var fixture := OrganDefinition.new()
	fixture.type_id = &"test_heart"
	fixture.body_part = &"heart"
	fixture.display_name = "CORAZÓN · FIXTURE"
	fixture.description = "Pieza de prueba sin habilidad implementada."
	var heart := c.profile.inventory.add(fixture)
	c.profile.equipment.equip(heart.instance_id, &"heart")
	c.engine = _engine([9, 21, 30, 46, 1])
	c.deal_delay = 0.01
	c.dealer_delay = 0.01
	root.add_child(table)
	var ui: TableUI = c._table
	await _frames()
	var choice: OptionButton = ui.get_node("%OrganPanel").get_node("Layout/OrganChoice")
	_check(choice.visible and choice.item_count == 2, "selector lists both equipped specials")
	_check(choice.size.y >= 132, "organ selector is a full touch target")
	_check(root.get_visible_rect().encloses(ui.get_node("%RoundLabel").get_global_rect()), "multiple choices keep header within real viewport")
	_check(root.get_visible_rect().encloses(ui.get_node("%InventoryAction").get_global_rect()), "multiple choices keep footer within real viewport")
	_check(ui.get_global_rect().encloses(ui.get_node("%OrganPanel").get_global_rect()), "multi-organ panel stays in portrait viewport")
	choice.select(1)
	choice.item_selected.emit(1)
	_check(c.displayed_organ() == heart, "choice routes instance ID instead of hardcoded eye")
	await _frames()
	await _screenshot("choose-heart")
	_click(ui.get_node("%OrganPanel").get_node("%OrganAction"))
	c.request_organ_choice(c.eye.instance_id)
	_check(c.organs.selected_id == heart.instance_id and c.displayed_organ() == heart, "only one selection pending")
	await _idle(c)
	c.request_deal()
	await _idle(c)
	c.request_equip(c.eye.instance_id, &"eye")
	c.request_unequip(&"heart")
	c.request_organ_selection(true)
	await _idle(c)
	c.request_organ_ability()
	await _idle(c)
	_check(c.organs.committed == heart and c.ability.revealed_card == null, "single chosen organ with no invented ability")
	_check(not c.can_manage_equipment(), "equipment locked during hand")
	c.request_stand()
	await _until(func() -> bool: return c.engine.state == BlackjackEngine.State.RESOLUTION, "selected organ reaches resolution")
	_check(c.displayed_organ() == heart, "result shows lost selected organ even when another is available")
	await _idle(c)
	_check(c.profile.equipment.unit_at(&"heart") == null and c.profile.inventory.find(heart.instance_id) == null, "loss removes selected heart and equipment")
	_check(c.profile.inventory.find(c.eye.instance_id) == c.eye, "unwagered eye retained")
	await _dispose(c)
	completed += 1


func _resume() -> void:
	var path := directory + "/resume.json"
	var p := PlayerProfile.create_initial()
	var e := _engine([9, 21, 30, 46, 1])
	var w := OrganWagerSystem.new(p.inventory, EncounterContext.new(), null, p.equipment)
	_check(SaveStore.new(path).write(SaveCodec.encode(p, e, w, OrganAbilitySystem.new())) == "", "seed deterministic saved table")
	var c := _new_table(path)
	c.request_bet(20)
	c.request_deal()
	await _idle(c)
	_check(c.engine.player_hand.total() == 15, "player sees 15 before committing")
	c.request_organ_selection(true)
	await _idle(c)
	c.request_organ_ability()
	await _idle(c)
	var next_id: int = c.ability.revealed_card.id()
	var committed_id: StringName = c.organs.committed.instance_id
	await _screenshot("peek-15")
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	_check(c.organs.committed.instance_id == committed_id and c.ability.revealed_card.id() == next_id, "reopen restores commitment and query")
	c.request_organ_ability()
	await _idle(c)
	c.request_hit()
	await _idle(c)
	_check(c.engine.player_hand.card_at(2).id() == next_id and c.ability.used_hand_id == 1, "same next card and no second query after reload")
	# Force each PUSH branch in this isolated fixture; normal game stays at 0.5.
	c.organs.push_keep_probability = 0.0
	c.request_stand()
	await _until(func() -> bool: return c.engine.state == BlackjackEngine.State.RESOLUTION, "reaches saved resolution")
	var bytes := FileAccess.get_file_as_string(path)
	var settled: Dictionary = SaveStore.new(path).read().data
	var snapshot := SaveCodec.decode(settled)
	_check(not snapshot.has("error") and snapshot.organs.push_draws == 1, "resolution snapshot has one finalized PUSH")
	await _idle(c)
	var ending_balance: int = c.engine.balance
	await _dispose(c)
	# Reload a checkpoint from the result animation, never re-run economic effects.
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(bytes)
	file.close()
	c = _new_table(path)
	await _idle(c)
	_check(c.engine.balance == ending_balance and c.organs.push_draws == 1, "resume result neither pays nor draws PUSH twice")
	_check(c.profile.inventory.units().is_empty(), "lost eye stays lost after result resume")
	_check(c._table.get_node("%PlayerCards").get_child_count() == 0 and c._table.get_node("%DealerCards").get_child_count() == 0, "resumed result clears every visual card")
	c.request_replacement(&"eye")
	var basic_id: StringName = c.profile.equipment.unit_at(&"eye").instance_id
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	_check(c.profile.inventory.units().size() == 1 and c.profile.equipment.unit_at(&"eye").instance_id == basic_id, "basic survives restart without restored special")
	_check(c._table.get_node("%PlayerCards").get_child_count() == 0, "BETTING reload does not redisplay old cards")
	await _screenshot("basic-after-loss")
	await _dispose(c)
	completed += 1


func _resume_phases() -> void:
	for phase: int in range(6):
		var path := directory + "/phase-%d.json" % phase
		var p := PlayerProfile.create_initial()
		var e := _engine([9, 21, 30, 46, 1])
		var w := OrganWagerSystem.new(p.inventory, EncounterContext.new(), null, p.equipment)
		if phase == 5:
			e.balance = 10
			w.select([p.equipment.unit_at(&"eye").instance_id])
		e.begin_hand()
		w.begin_hand(1)
		for card: int in range(mini(phase, 4)):
			e.deal_next_card()
		if phase >= 4:
			e.stand()
		if phase == 5:
			while e.state == BlackjackEngine.State.DEALER_TURN:
				e.advance_dealer()
			w.settle(1, e.outcome)
			e.next_hand()
		_check(SaveStore.new(path).write(SaveCodec.encode(p, e, w, OrganAbilitySystem.new())) == "", "save phase checkpoint")
		var c := _new_table(path)
		await _idle(c)
		_check(c.save_error.is_empty() and c.engine.round_number == 1, "load phase without duplicate deal")
		if phase < 4:
			_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN and c.engine.player_hand.total() == 15 \
				and c.engine.dealer_hand.total() == 17 and c.engine.deck.remaining() == 48, "partial deal resumes remaining cards exactly")
		elif phase == 4:
			_check(c.engine.state == BlackjackEngine.State.BETTING and c.engine.balance == 90, "dealer turn resumes and settles once")
		else:
			_check(c.engine.state == BlackjackEngine.State.GAME_OVER and c.profile.inventory.units().is_empty(), "GAME_OVER loads without restored eye")
			_check(c._table.get_node("%PlayerCards").get_child_count() == 0, "GAME_OVER load has no old visual cards")
			_click(c._table.get_node("%GameOverInventory"))
			await _frames()
			_click(c._table.inventory_panel.find_child("Replace_eye", true, false))
			await _frames()
			var basic_id: StringName = c.profile.equipment.unit_at(&"eye").instance_id
			_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
			_click(c._table.get_node("%Restart"))
			await _frames()
			_check(c.engine.balance == 100 and c.organs.encounter.current_id == 2, "new game starts next encounter")
			_check(c.profile.inventory.units().size() == 1 and c.profile.equipment.unit_at(&"eye").instance_id == basic_id, "new game preserves basic and never restores special")
			_check(not SaveCodec.decode(SaveStore.new(path).read().data).has("error"), "new game checkpoint is coherent")
		await _dispose(c)
	completed += 1


func _recovery() -> void:
	var path := directory + "/corrupt.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var c := _new_table(path)
	await _frames()
	_check(c.busy and c.profile == null and c._table.get_node("SaveRecovery").visible, "corrupt save blocks gameplay without granting profile")
	c.request_deal()
	c.request_recovery_retry()
	_check(FileAccess.get_file_as_string(path) == "{ broken", "retry preserves original")
	await _screenshot("recovery")
	_click(c._table.find_child("EmptyProfile", true, false))
	await _frames()
	_check(c.profile == null and FileAccess.get_file_as_string(path) == "{ broken", "first click only asks for confirmation")
	await _screenshot("recovery-confirm")
	_click(c._table.find_child("EmptyProfile", true, false))
	await _frames()
	_check(c.save_error.is_empty() and not c.busy and c.profile.inventory.units().is_empty(), "explicit empty profile confirmation grants no eye")
	var found_backup: bool = false
	for name: String in DirAccess.get_files_at(directory):
		if name.begins_with("corrupt.json.recovery-"):
			found_backup = FileAccess.get_file_as_string(directory + "/" + name) == "{ broken"
	_check(found_backup, "damaged original retained for manual recovery")
	# Simulate a write error with a destination directory. Accepted state is frozen
	# in memory until retry succeeds; no second commitment or settlement.
	var valid_path := c._store.path
	DirAccess.make_dir_recursive_absolute(directory + "/not-a-file")
	c._store.path = directory + "/not-a-file"
	c.request_bet(20)
	_check(c.busy and not c.save_error.is_empty(), "write failure blocks further input")
	c.request_deal()
	_check(c.engine.round_number == 0, "cannot deal after failed save")
	c._store.path = valid_path
	c.request_recovery_retry()
	await _idle(c)
	_check(c.save_error.is_empty() and c.engine.selected_bet == 20, "retry persists the accepted command once")
	await _dispose(c)
	completed += 1


func _engine(order: Array[int]) -> BlackjackEngine:
	var cards: Array[PlayingCard] = []
	for id: int in order:
		cards.append(SaveCodec._card(id))
	for id: int in range(52):
		if id not in order:
			cards.append(SaveCodec._card(id))
	return BlackjackEngine.new(Deck.new(cards))


func _idle(c: GameController) -> void:
	await _until(func() -> bool: return not c.busy, "controller returns control")
	await _frames()


func _until(condition: Callable, label: String) -> void:
	var deadline := Time.get_ticks_msec() + 8000
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(condition.call(), label)


func _frames() -> void:
	for count: int in range(6):
		await process_frame


func _click(button: Button) -> void:
	_check(button != null and not button.disabled and button.is_visible_in_tree(), "click enabled visible button")
	if button == null:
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
	_check(root.get_texture().get_image().save_png("res://.godot/h3-%s.png" % label) == OK, "screenshot " + label)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
