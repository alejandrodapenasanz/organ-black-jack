extends SceneTree

var checks: int = 0
var failures: int = 0
var store := SaveStore.new("res://.godot/h3-save-tests/profile.json")


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)


func _fixture(order: Array[int]) -> Dictionary:
	var cards: Array[PlayingCard] = []
	for id: int in order:
		cards.append(SaveCodec._card(id))
	for id: int in range(52):
		if id not in order:
			cards.append(SaveCodec._card(id))
	var profile := PlayerProfile.create_initial()
	return {"profile": profile, "engine": BlackjackEngine.new(Deck.new(cards)),
		"organs": OrganWagerSystem.new(profile.inventory, EncounterContext.new(), null, profile.equipment),
		"ability": OrganAbilitySystem.new()}


func _snapshot(game: Dictionary) -> Dictionary:
	return SaveCodec.encode(game.profile, game.engine, game.organs, game.ability)


func _roundtrip(game: Dictionary, label: String) -> Dictionary:
	var before := _snapshot(game)
	_migration(before, label)
	_check(store.write(before) == "", label + ": write")
	var read := store.read()
	_check(read.has("data"), label + ": read")
	if not read.has("data"):
		return game
	var restored := SaveCodec.decode(read.data)
	_check(not restored.has("error"), label + ": decode " + str(restored.get("error", "")))
	if restored.has("error"):
		return game
	_check(_snapshot(restored) == before, label + ": complete snapshot identical")
	return restored


func _run() -> void:
	_phases()
	_outcomes()
	_commerce()
	_invalid()
	_storage()
	_check(checks > 200, "all persistence scenarios reached")
	print("SAVE RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _phases() -> void:
	# 10+5=15; dealer 9+8; next card 2. Every ID is unique.
	var game := _fixture([9, 21, 30, 46, 1])
	game = _roundtrip(game, "fresh")
	var id: StringName = game.profile.equipment.unit_at(&"eye").instance_id
	var selected: Array[StringName] = [id]
	game.organs.select(selected)
	game = _roundtrip(game, "selected")
	game.engine.begin_hand()
	game.organs.begin_hand(1)
	for count: int in range(4):
		game = _roundtrip(game, "deal %d" % count)
		game.engine.deal_next_card()
	_check(game.engine.player_hand.total() == 15, "15 fixture")
	game = _roundtrip(game, "turn")
	_check(game.ability.activate(game.engine, game.organs, false) != null, "manual peek after deal")
	var peek_id: int = game.ability.revealed_card.id()
	game = _roundtrip(game, "queried")
	_check(game.ability.activate(game.engine, game.organs, false) == null, "reload cannot repeat query")
	game.ability.clear_reveal()
	game.engine.hit()
	_check(game.engine.player_hand.card_at(2).id() == peek_id, "exact peeked card after reload")
	game = _roundtrip(game, "hit")
	game.engine.stand()
	game = _roundtrip(game, "dealer")
	while game.engine.state == BlackjackEngine.State.DEALER_TURN:
		game.engine.advance_dealer()
	game.organs.settle(1, game.engine.outcome)
	game = _roundtrip(game, "resolution")
	var balance: int = game.engine.balance
	var draws: int = game.organs.push_draws
	game.organs.settle(1, game.engine.outcome)
	_check(game.engine.balance == balance and game.organs.push_draws == draws, "no repeated payout or PUSH")
	game.engine.next_hand()
	game = _roundtrip(game, "between hands")
	game.profile.replacements.request(&"heart")
	game = _roundtrip(game, "basic heart")
	_check(game.profile.equipment.unit_at(&"heart").definition.is_basic, "basic persisted")
	game.profile.equipment.unequip(&"heart")
	game = _roundtrip(game, "stored basic")
	var count: int = game.profile.inventory.units().size()
	game.profile.replacements.request(&"heart")
	_check(game.profile.inventory.units().size() == count, "reuse stored basic after reload")


func _outcomes() -> void:
	var scenarios: Array[Array] = [
		[9, 21, 33, 46], # player 18 beats 17
		[9, 22, 30, 46], # player 15 loses to 18
		[9, 22, 33, 46], # both 18
		[0, 21, 22, 46], # player natural
		[9, 13, 30, 48], # dealer natural
	]
	for index: int in range(scenarios.size()):
		for probability: float in [0.0, 1.0]:
			var order: Array[int] = []
			order.assign(scenarios[index])
			var game := _fixture(order)
			game.organs.push_keep_probability = probability
			var selected: Array[StringName] = [game.profile.equipment.unit_at(&"eye").instance_id]
			game.organs.select(selected)
			if index == 1:
				game.engine.balance = 10
			game.engine.begin_hand()
			game.organs.begin_hand(1)
			while game.engine.state == BlackjackEngine.State.DEALING:
				game.engine.deal_next_card()
			if game.engine.state == BlackjackEngine.State.PLAYER_TURN:
				game.engine.stand()
			while game.engine.state == BlackjackEngine.State.DEALER_TURN:
				game.engine.advance_dealer()
			game.organs.settle(1, game.engine.outcome)
			game = _roundtrip(game, "outcome %d %.0f" % [index, probability])
			var outcome: int = game.organs.last_result
			game.organs.settle(1, game.engine.outcome)
			_check(game.organs.last_result == outcome, "settled token restored")
			game.engine.next_hand()
			game = _roundtrip(game, "post outcome")
			if index == 1:
				_check(game.engine.state == BlackjackEngine.State.GAME_OVER, "insolvent save resumes game over")
			if outcome in [OrganWagerSystem.Result.LOST, OrganWagerSystem.Result.PUSH_LOST]:
				_check(game.profile.inventory.units().is_empty(), "lost special remains absent")
				game.profile.replacements.request(&"eye")
				game = _roundtrip(game, "replacement after loss")
				_check(game.profile.inventory.units().size() == 1 and game.profile.inventory.units()[0].definition.is_basic,
					"reload does not restore special")
			game.organs.advance_encounter()
			game = _roundtrip(game, "next encounter")


func _invalid() -> void:
	var valid := _snapshot(_fixture([9, 21, 30, 46, 1]))
	for mutation: Callable in [
		func(d: Dictionary) -> void: d.version = SaveCodec.VERSION + 1,
		func(d: Dictionary) -> void: d.profile.commerce.credits = -1,
		func(d: Dictionary) -> void: d.profile.commerce.credits = 0.5,
		func(d: Dictionary) -> void: d.profile.commerce.catalog.cybernetic_eye.discovered = false,
		func(d: Dictionary) -> void: d.profile.commerce.catalog.cybernetic_eye.losses = -1,
		func(d: Dictionary) -> void: d.profile.erase("commerce"),
		func(d: Dictionary) -> void: d.profile.next_id = 1,
		func(d: Dictionary) -> void: d.profile.units.append(d.profile.units[0].duplicate()),
		func(d: Dictionary) -> void: d.profile.units[0].type = "unknown",
		func(d: Dictionary) -> void: d.profile.equipped.heart = d.profile.equipped.eye,
		func(d: Dictionary) -> void: d.session.table.deck[0] = d.session.table.deck[1],
		func(d: Dictionary) -> void: d.session.table.balance = -1,
		func(d: Dictionary) -> void: d.session.table.cursor = "5",
		func(d: Dictionary) -> void: d.session.table.player = [9],
		func(d: Dictionary) -> void: d.session.hand_open = true,
		func(d: Dictionary) -> void: d.session.committed = "organ_999999",
		func(d: Dictionary) -> void: d.session.states.organ_000001 = [1, -1],
		func(d: Dictionary) -> void: d.session.rng = "9223372036854775808",
		func(d: Dictionary) -> void: d.session.revealed = 1,
		func(d: Dictionary) -> void: d.session.result = 3,
	]:
		var broken := valid.duplicate(true)
		mutation.call(broken)
		_check(SaveCodec.decode(broken).has("error"), "reject invalid snapshot: " + str(broken))
	_check(not SaveCodec.decode(valid).has("error"), "invalid candidates do not mutate valid data")


func _storage() -> void:
	var isolated := SaveStore.new("res://.godot/h3-save-tests/missing-%d.json" % Time.get_ticks_usec())
	_check(isolated.read().has("missing"), "absent profile distinguished")
	var file := FileAccess.open(isolated.path + ".tmp", FileAccess.WRITE)
	file.store_string("interrupted")
	file.close()
	_check(isolated.read().has("error"), "interrupted initial save never grants another eye")
	file = FileAccess.open(isolated.path, FileAccess.WRITE)
	file.store_string("{ damaged")
	file.close()
	_check(isolated.read().has("error"), "malformed file handled")
	_check(FileAccess.get_file_as_string(isolated.path) == "{ damaged", "read preserves damaged original")
	_check(isolated.preserve_invalid() == "", "explicit recovery backs up original")
	_check(FileAccess.get_file_as_string(isolated.path) == "{ damaged", "backup is non destructive")
	var empty := PlayerProfile.new()
	var engine := BlackjackEngine.new()
	var wager := OrganWagerSystem.new(empty.inventory, EncounterContext.new(), null, empty.equipment)
	_check(isolated.write(SaveCodec.encode(empty, engine, wager, OrganAbilitySystem.new())) == "", "confirmed empty profile write")
	var recovered := SaveCodec.decode(isolated.read().data)
	_check(recovered.profile.inventory.units().is_empty(), "empty recovery grants no special")
	var envelope: Variant = JSON.parse_string(FileAccess.get_file_as_string(isolated.path))
	envelope.sha256 = "invalid"
	file = FileAccess.open(isolated.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(envelope))
	file.close()
	_check(isolated.read().has("error"), "checksum mismatch blocked")


func _migration(current: Dictionary, label: String) -> void:
	var legacy := current.duplicate(true)
	legacy.version = 1
	legacy.profile.erase("commerce")
	var frozen := legacy.duplicate(true)
	var restored := SaveCodec.decode(JSON.parse_string(JSON.stringify(legacy)))
	_check(not restored.has("error"), label + ": load H3 v1")
	if restored.has("error"):
		return
	_check(restored.migrated and legacy == frozen, label + ": migration leaves input untouched")
	var migrated := _snapshot(restored)
	var old_fields := migrated.duplicate(true)
	old_fields.version = 1
	old_fields.profile.erase("commerce")
	_check(old_fields == legacy, label + ": H3 state preserved exactly (deck/RNG/payments/equipment)")
	_check(restored.profile.credits == 0, label + ": migration gives no credits")
	for record: Dictionary in restored.profile.progress.snapshot().values():
		_check(record.purchases == 0, label + ": migration invents no purchases")
	var second := SaveCodec.decode(JSON.parse_string(JSON.stringify(migrated)))
	_check(not second.has("error") and not second.migrated and _snapshot(second) == migrated,
		label + ": v2 reload does not repeat migration/loss")


func _commerce() -> void:
	var game := _fixture([9, 21, 30, 46, 1])
	var shop := OrganShop.new(game.profile)
	_check(shop.grant_development_credits(300), "commerce test grant")
	var quote := shop.prepare(&"cybernetic_eye")
	var order := shop.confirm(quote.token)
	_check(order.has("unit"), "commerce purchase")
	var id: StringName = order.unit.instance_id
	game.profile.equipment.equip(id, &"eye")
	game = _roundtrip(game, "purchased and equipped")
	_check(game.profile.credits == 225 and game.profile.inventory.units().size() == 2, "credits and physical units saved")
	_check(game.profile.equipment.unit_at(&"eye").instance_id == id, "purchased equipment saved")
	game.profile.inventory.lose(id)
	game = _roundtrip(game, "purchased and lost")
	var progress: Dictionary = game.profile.progress.record(&"cybernetic_eye")
	_check(progress.discovered and progress.unlocked and progress.purchases == 1 and progress.losses == 1, "loss registry persists independently of ownership")
	_check(game.profile.equipment.unit_at(&"eye") == null, "lost purchase not equipped on reload")
	var basic: OrganInstance = game.profile.replacements.request(&"eye")
	game.profile.progress.discover(basic.definition.type_id)
	game = _roundtrip(game, "basic after loss")
	_check(game.profile.credits == 225 and game.profile.equipment.unit_at(&"eye").definition.is_basic, "basic free and saved")
	shop = OrganShop.new(game.profile)
	quote = shop.prepare(&"cybernetic_eye")
	order = shop.confirm(quote.token)
	game.profile.equipment.equip(order.unit.instance_id, &"eye")
	game = _roundtrip(game, "repurchased and reequipped")
	_check(game.profile.credits == 150 and game.profile.progress.record(&"cybernetic_eye").purchases == 2, "repurchase saved once")
	var empty := PlayerProfile.new()
	var e := BlackjackEngine.new()
	var w := OrganWagerSystem.new(empty.inventory, EncounterContext.new(), null, empty.equipment)
	var v1 := SaveCodec.encode(empty, e, w, OrganAbilitySystem.new())
	v1.version = 1
	v1.profile.erase("commerce")
	var migrated := SaveCodec.decode(v1)
	_check(migrated.profile.progress.snapshot().is_empty() and migrated.profile.credits == 0,
		"empty legacy recovery stays empty and locked")
	var backup_store := SaveStore.new("res://.godot/h4-save-tests/v1-profile.json")
	_check(backup_store.write(v1) == "", "legacy backup fixture")
	var digest := FileAccess.get_sha256(backup_store.path)
	var backup := "%s.v1-%s.bak" % [backup_store.path, digest]
	_check(backup_store.preserve_version(1) == "", "preserve version before replacing")
	_check(FileAccess.get_sha256(backup) == digest, "legacy backup identical")
	_check(backup_store.preserve_version(1) == "" and FileAccess.get_sha256(backup) == digest, "backup retry idempotent")
	_check(backup_store.write(SaveCodec.encode(migrated.profile, migrated.engine, migrated.organs, migrated.ability)) == "",
		"write migrated profile after backup")
	_check(FileAccess.get_sha256(backup) == digest and backup_store.read().data.version == 2, "old copy survives v2 replacement")

