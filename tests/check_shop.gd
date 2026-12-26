extends SceneTree

var checks: int = 0
var failures: int = 0
var groups: int = 0
var capture: bool = false
var directory: String


func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	directory = "res://.godot/h4-ui-%d" % Time.get_ticks_usec()
	_run.call_deferred()


func _run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(360, 640)
	await _navigation_and_purchase()
	await _discovery()
	await _catalog_fixture_display()
	await _blackjack_roundtrip()
	await _recovery_and_migration()
	_check(groups == 5, "all shop UI groups completed")
	print("SHOP UI RESULT: %d groups, %d checks, %d failures" % [groups, checks, failures])
	quit(0 if failures == 0 else 1)


func _new_table(path: String, development: bool = true) -> GameController:
	var table := (load("res://casino_table.tscn") as PackedScene).instantiate()
	var c: GameController = table.get_node("GameController")
	c.runs_enabled = false # Preserve this pre-H6 fixture.
	c.development_controls = true
	c.save_path = path
	c.development_shop_controls = development
	c.deal_delay = 0.01
	c.dealer_delay = 0.01
	var ui: TableUI = table.get_node("Interface/TableUI")
	ui.result_hold_seconds = 0.1
	ui.collection_seconds = 0.1
	ui.collection_fade_seconds = 0.05
	root.add_child(table)
	return c


func _navigation_and_purchase() -> void:
	var path := directory + "/purchases.json"
	var c := _new_table(path, false)
	await _frames()
	var ui := c._table
	_click(ui.get_node("%InventoryAction"))
	await _frames()
	_check(ui.inventory_panel.visible, "table opens workshop")
	_click(ui.inventory_panel.find_child("OpenShop", true, false))
	await _frames()
	_check(ui.shop_panel.visible and not ui.inventory_panel.visible, "workshop opens shop")
	_check(ui.shop_panel.find_child("ShopDevelopment", true, false) == null, "normal game has no credit buttons")
	_check(c.profile.credits == 0, "no initial credits")
	c.request_development_shop(&"credits")
	_check(c.profile.credits == 0, "DEV intent rejected unless explicitly enabled")
	var choose: Button = ui.shop_panel.find_child("Choose_cybernetic_eye", true, false)
	_check(choose.disabled, "insufficient credits disables purchase")
	c.development_shop_controls = true
	c._render()
	await _shop_click(c, "DevShop_credits")
	_check(c.profile.credits == 300 and c.engine.balance == 100, "explicit credit grant leaves chips untouched")
	var original: StringName = c.profile.equipment.unit_at(&"eye").instance_id
	await _shop_click(c, "Choose_cybernetic_eye")
	_check(ui.shop_panel._confirm.text.contains("75"), "displayed confirmation price")
	var token := ui.shop_panel._token
	_click(ui.shop_panel._confirm)
	# Replayed event and direct request must both be harmless.
	ui.shop_panel._confirm.pressed.emit()
	c.request_shop_confirmation(token)
	await _frames()
	_check(c.profile.credits == 225 and c.profile.inventory.units().size() == 2, "double input produces one purchase")
	_check(c.profile.equipment.unit_at(&"eye").instance_id == original, "purchase does not autoequip")
	_check(ui.shop_panel._confirm.disabled, "another purchase requires choosing again")
	_check(ui.shop_panel._message.text.contains("75") or ui.shop_panel._message.text.contains("confirmación"), "receipt or replay reason visible")
	var stored := SaveStore.new(path).read()
	_check(stored.data.profile.commerce.credits == 225 and stored.data.profile.units.size() == 2, "purchase persisted before next action")
	for size: Vector2i in [Vector2i(360, 640), Vector2i(390, 844), Vector2i(450, 800), Vector2i(768, 1024), Vector2i(1280, 720)]:
		root.size = size
		await _frames()
		var panel := ui.shop_panel
		var close: Button = panel.find_child("CloseShop", true, false)
		_check(ui.get_global_rect().encloses(panel.get_global_rect()), "shop within viewport " + str(size))
		_check(panel.get_global_rect().encloses(close.get_global_rect()) and close.size.y >= 132, "close target fits")
		var caption_width: float=close.get_theme_font("font").get_string_size(close.text,HORIZONTAL_ALIGNMENT_LEFT,-1,close.get_theme_font_size("font_size")).x
		_check(close.size.x>=caption_width+close.get_theme_stylebox("normal").get_minimum_size().x,"back label fits in one readable line")
		_check(panel.get_global_rect().encloses(panel._confirm.get_global_rect()) and panel._confirm.size.y >= 132, "confirm target fits")
		_check(panel._body.size.x <= panel._scroll.size.x, "no shop horizontal overflow")
		panel._scroll.scroll_vertical = 0
		await _frames()
		await _screenshot("shop-%dx%d" % [size.x, size.y])
	root.size = Vector2i(360, 640)
	await _frames()
	for repeat: int in range(3):
		_click(ui.shop_panel.find_child("CloseShop", true, false))
		await _frames()
		_click(ui.inventory_panel.find_child("OpenShop", true, false))
		await _frames()
	_check(c.profile.inventory.units().size() == 2 and c.profile.credits == 225, "navigation does not duplicate or reset")
	await _shop_click(c, "Choose_cybernetic_eye")
	var stale := ui.shop_panel._token
	_click(ui.shop_panel.find_child("CloseShop", true, false))
	c.request_shop_confirmation(stale)
	_check(c.profile.credits == 225, "leaving cancels pending order")
	_click(ui.inventory_panel.find_child("OpenShop", true, false))
	await _frames()
	await _buy(c)
	_check(c.profile.credits == 150 and c.profile.inventory.units().size() == 3, "intentional second purchase")
	var before := SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	_check(SaveCodec.encode(c.profile, c.engine, c.organs, c.ability) == before, "reload same credits units catalogue and table")
	c.development_shop_controls = true
	var saved_path := c.save_path
	c.save_path = SaveStore.DEFAULT_PATH
	_check(not c.can_use_shop_development(), "DEV cannot target actual player save")
	c.save_path = saved_path
	await _dispose(c)
	groups += 1


func _discovery() -> void:
	var p := PlayerProfile.new()
	var path := directory + "/discovery.json"
	_seed(path, p, _engine([9, 22, 6, 8, 1]))
	var c := _new_table(path)
	await _frames()
	c.request_shop_open()
	await _shop_click(c, "DevShop_credits")
	_check(c.profile.inventory.units().is_empty(), "unknown catalogue not ownership")
	_check(c._table.shop_panel.find_child("Choose_cybernetic_eye", true, false).disabled, "unknown disabled")
	await _shop_click(c, "DevShop_discover")
	_check(c.profile.progress.record(&"cybernetic_eye").discovered and not c.profile.progress.record(&"cybernetic_eye").unlocked, "discovery separate from unlock")
	_check(c.profile.inventory.units().is_empty() and c._table.shop_panel.find_child("Choose_cybernetic_eye", true, false).disabled, "discovery does not grant purchase")
	await _shop_click(c, "DevShop_unlock")
	await _buy(c)
	_check(c.profile.inventory.units().size() == 1 and c.profile.credits == 225, "explicit unlock enables commercial purchase")
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	var state := c.profile.progress.record(&"cybernetic_eye")
	_check(state.discovered and state.unlocked and state.purchases == 1, "catalogue survives reopening")
	await _dispose(c)
	groups += 1


func _catalog_fixture_display() -> void:
	# These metadata-only definitions never enter the production catalogue/save.
	var table := (load("res://casino_table.tscn") as PackedScene).instantiate()
	var c: GameController = table.get_node("GameController")
	c.runs_enabled = false # Preserve this pre-H6 fixture.
	c.development_controls = true
	c.persistence_enabled = false
	c.profile = PlayerProfile.new()
	for rarity: int in [OrganDefinition.Rarity.RARE, OrganDefinition.Rarity.UNIQUE]:
		var definition := OrganDefinition.new()
		definition.type_id = StringName("fixture_%d" % rarity)
		definition.display_name = "TIPO DE PRUEBA %d" % rarity
		definition.body_part = &"eye"
		definition.rarity = rarity as OrganDefinition.Rarity
		definition.base_price = 100
		definition.commercial_available = true
		definition.boss_exclusive = rarity == OrganDefinition.Rarity.UNIQUE
		c.profile.definitions[definition.type_id] = definition
		c.profile.progress.discover(definition.type_id)
		c.profile.progress.unlock(definition.type_id)
	c.profile.credits = 150
	root.add_child(table)
	await _frames()
	c.request_shop_open()
	await _frames()
	var panel := c._table.shop_panel
	var rare: Button = panel.find_child("Choose_fixture_2", true, false)
	var exclusive: Button = panel.find_child("Choose_fixture_3", true, false)
	_check(rare != null and not rare.disabled and rare.text.contains("75"), "RARE fixture displays eligible discounted offer")
	_check(exclusive != null and exclusive.disabled, "exclusive fixture visibly unavailable")
	var labels: String = ""
	for label: Node in panel.find_children("*", "Label", true, false):
		labels += (label as Label).text + "\n"
	_check(labels.contains("RARE") and labels.contains("UNIQUE") and labels.contains("EXCLUSIVO"), "catalogue communicates category and exclusivity")
	_check(panel.find_child("Choose_organic_eye", true, false) == null, "basic has information but no purchase action")
	c.request_shop_selection(&"fixture_3")
	_check(panel._confirm.disabled and c.profile.credits == 150, "exclusive request cannot reach confirmation")
	await _dispose(c)
	groups += 1


func _blackjack_roundtrip() -> void:
	var path := directory + "/blackjack.json"
	var p := PlayerProfile.create_initial()
	_seed(path, p, _engine([9, 22, 6, 8, 1, 3, 17, 20, 5]))
	var c := _new_table(path)
	await _frames()
	c.request_shop_open()
	await _shop_click(c, "DevShop_credits")
	await _buy(c)
	var bought: OrganInstance = c.profile.inventory.units().back()
	_click(c._table.shop_panel.find_child("CloseShop", true, false))
	await _equip(c, bought.instance_id)
	_check(c.profile.equipment.unit_at(&"eye") == bought, "real workshop equips purchased eye")
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	c.request_organ_selection(true)
	await _idle(c)
	c.request_shop_open()
	_check(not c._table.shop_panel.visible, "pending organ selection blocks workshop shop")
	c.request_organ_selection(false)
	await _idle(c)
	c.request_deal()
	await _idle(c)
	_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN, "normal player turn after buying")
	c.request_shop_open()
	c.request_shop_selection(&"cybernetic_eye")
	c.request_development_shop(&"credits")
	_check(not c._table.shop_panel.visible and c.profile.credits == 225 and c.shop._pending.is_empty(), "turn rejects shop operations and DEV")
	_click(c._table.get_node("%InventoryAction"))
	await _frames()
	_check(c._table.inventory_panel.visible and c._table.inventory_panel.find_child("OpenShop", true, false).disabled, "turn retains read-only inventory")
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	c.request_organ_selection(true)
	await _idle(c)
	var next := c.engine.peek_next_card()
	c.request_organ_ability()
	await _idle(c)
	_check(c.ability.revealed_card == next and c.engine.deck.remaining() == 48, "purchased eye peeks real next card without drawing")
	c.request_stand()
	await _idle(c)
	_check(c.engine.balance == 80 and c.profile.credits == 225, "blackjack loss affects chips only")
	_check(c.profile.inventory.find(bought.instance_id) == null and c.profile.equipment.unit_at(&"eye") == null, "lost purchase removed from equipment and inventory")
	_check(c.profile.progress.record(&"cybernetic_eye").losses == 1 and c.profile.progress.record(&"cybernetic_eye").unlocked, "loss retained without locking type")
	_check(c._table._player_cards.get_child_count() == 0 and c._table._dealer_cards.get_child_count() == 0, "old cards collected")
	_click(c._table.get_node("%InventoryAction"))
	await _frames()
	await _inventory_click(c, "Replace_eye")
	var basic := c.profile.equipment.unit_at(&"eye")
	_check(basic.definition.is_basic and basic.definition.ability_id == &"" and c.profile.credits == 225, "free basic has no ability")
	c.request_replacement(&"eye")
	_check(c.profile.inventory.units().size() == 2, "basic request cannot duplicate")
	await _screenshot("workshop-after-loss")
	_click(c._table.inventory_panel.find_child("OpenShop", true, false))
	await _frames()
	await _buy(c)
	var repurchased: OrganInstance = c.profile.inventory.units().back()
	_click(c._table.shop_panel.find_child("CloseShop", true, false))
	await _equip(c, repurchased.instance_id)
	_check(c.profile.credits == 150 and c.profile.inventory.find(basic.instance_id) == basic, "repurchase retains stored basic")
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	c.request_deal()
	await _idle(c)
	c.request_organ_selection(true)
	await _idle(c)
	c.request_organ_ability()
	await _idle(c)
	_check(c.ability.revealed_card != null and c.organs.committed == repurchased, "new bought unit restores real eye ability")
	var snapshot := SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)
	await _dispose(c)
	c = _new_table(path)
	await _frames()
	_check(SaveCodec.encode(c.profile, c.engine, c.organs, c.ability) == snapshot, "query and commerce survive same resume")
	await _dispose(c)
	groups += 1


func _recovery_and_migration() -> void:
	var path := directory + "/legacy.json"
	var p := PlayerProfile.create_initial()
	var e := _engine([9, 22, 6, 8, 1])
	e.balance = 20
	var w := OrganWagerSystem.new(p.inventory, EncounterContext.new(), null, p.equipment)
	var legacy := SaveCodec.encode(p, e, w, OrganAbilitySystem.new())
	legacy.version = 1
	legacy.profile.erase("commerce")
	_check(SaveStore.new(path).write(legacy) == "", "seed legacy save")
	var digest := FileAccess.get_sha256(path)
	var c := _new_table(path)
	await _frames()
	_check(c.save_error.is_empty() and SaveStore.new(path).read().data.version == 2, "controller migrates and saves v2")
	_check(FileAccess.get_sha256("%s.v1-%s.bak" % [path, digest]) == digest, "controller preserves original H3")
	_check(c.profile.credits == 0 and c.profile.progress.record(&"cybernetic_eye").unlocked, "approved migration without credits")
	c.request_shop_open()
	await _shop_click(c, "DevShop_credits")
	await _shop_click(c, "Choose_cybernetic_eye")
	var token := c._table.shop_panel._token
	var destination := c._store.path
	var bad_path := directory + "/not-a-file"
	DirAccess.make_dir_recursive_absolute(bad_path)
	c._store.path = bad_path
	_click(c._table.shop_panel._confirm)
	await _frames()
	_check(c.busy and not c.save_error.is_empty(), "failed purchase save blocks inputs")
	_check(c.profile.credits == 225 and c.profile.inventory.units().size() == 2, "accepted purchase retained once in memory")
	c.request_shop_confirmation(token)
	c.request_deal()
	_check(c.profile.credits == 225 and c.engine.round_number == 0, "blocked actions cannot repeat transaction")
	c._store.path = destination
	c.request_recovery_retry()
	await _idle(c)
	_check(c.save_error.is_empty() and c.profile.credits == 225 and c.profile.progress.record(&"cybernetic_eye").purchases == 1, "retry saves without another purchase")
	c.request_deal()
	await _idle(c)
	c.request_stand()
	await _idle(c)
	_check(c.engine.state == BlackjackEngine.State.GAME_OVER and c.profile.credits == 225, "game over preserves permanent credits")
	_click(c._table.get_node("%GameOverInventory"))
	await _frames()
	_click(c._table.inventory_panel.find_child("OpenShop", true, false))
	await _frames()
	_check(c._table.shop_panel.visible, "shop accessible at GAME OVER")
	await _buy(c)
	_check(c.profile.credits == 150 and c.engine.balance == 0, "GAME OVER purchase does not convert chips")
	c.request_shop_back()
	_click(c._table.inventory_panel.find_child("CloseInventory", true, false))
	c.request_restart()
	_check(c.engine.balance == 100 and c.profile.credits == 150 and c.profile.inventory.units().size() == 3, "restart retains commerce and no extra eye")
	await _dispose(c)
	groups += 1


func _seed(path: String, p: PlayerProfile, e: BlackjackEngine) -> void:
	var w := OrganWagerSystem.new(p.inventory, EncounterContext.new(), null, p.equipment)
	_check(SaveStore.new(path).write(SaveCodec.encode(p, e, w, OrganAbilitySystem.new())) == "", "seed isolated profile")


func _engine(order: Array[int]) -> BlackjackEngine:
	var cards: Array[PlayingCard] = []
	for id: int in order:
		cards.append(SaveCodec._card(id))
	for id: int in range(52):
		if id not in order:
			cards.append(SaveCodec._card(id))
	var engine := BlackjackEngine.new(Deck.new(cards))
	engine.select_bet(20)
	return engine


func _buy(c: GameController) -> void:
	await _shop_click(c, "Choose_cybernetic_eye")
	_click(c._table.shop_panel._confirm)
	await _frames()


func _shop_click(c: GameController, node_name: String) -> void:
	await _frames()
	var panel := c._table.shop_panel
	var button: Button = panel.find_child(node_name, true, false)
	if button != null:
		panel._scroll.ensure_control_visible(button)
	await _frames()
	_click(button)
	await _frames()


func _inventory_click(c: GameController, node_name: String) -> void:
	await _frames()
	var panel := c._table.inventory_panel
	var button: Button = panel.find_child(node_name, true, false)
	if button != null and panel._scroll.is_ancestor_of(button):
		panel._scroll.ensure_control_visible(button)
	await _frames()
	_click(button)
	await _frames()


func _equip(c: GameController, id: StringName) -> void:
	await _inventory_click(c, "Unit_" + String(id))
	await _inventory_click(c, "EquipSelected")


func _idle(c: GameController) -> void:
	var deadline := Time.get_ticks_msec() + 8000
	while c.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not c.busy, "controller returns control")
	await _frames()


func _dispose(c: GameController) -> void:
	c.get_parent().queue_free()
	await process_frame


func _frames() -> void:
	for count: int in range(6):
		await process_frame


func _click(button: Button) -> void:
	_check(button != null and not button.disabled and button.is_visible_in_tree(), "enabled visible click target: " + (String(button.name) if button != null else "missing"))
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
	_check(root.get_texture().get_image().save_png("res://.godot/h4-%s.png" % label) == OK, "screenshot " + label)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

