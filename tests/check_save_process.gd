extends SceneTree

# Run the three phases in separate Godot processes, in this order.
const PATH: String = "res://.godot/h3-process/profile.json"
var failures: int = 0
var checks: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arguments := OS.get_cmdline_user_args()
	if "--prepare" in arguments:
		var p := PlayerProfile.create_initial()
		var cards: Array[PlayingCard] = []
		for id: int in [9, 21, 30, 46, 1]:
			cards.append(SaveCodec._card(id))
		for id: int in range(52):
			if id not in [9, 21, 30, 46, 1]:
				cards.append(SaveCodec._card(id))
		var e := BlackjackEngine.new(Deck.new(cards))
		var w := OrganWagerSystem.new(p.inventory, EncounterContext.new(), null, p.equipment)
		var a := OrganAbilitySystem.new()
		e.select_bet(20)
		e.begin_hand()
		w.begin_hand(1)
		while e.state == BlackjackEngine.State.DEALING:
			e.deal_next_card()
		w.commit_during_turn(e, p.equipment.unit_at(&"eye").instance_id, false)
		a.activate(e, w, false)
		w.push_keep_probability = 0.0
		_check(e.player_hand.total() == 15 and a.revealed_card.id() == 1, "prepare committed query with 15")
		_check(SaveStore.new(PATH).write(SaveCodec.encode(p, e, w, a)) == "", "prepare checkpoint")
	elif "--resume" in arguments or "--verify" in arguments:
		var c := GameController.new()
		c.persistence_enabled = true
		c.save_path = PATH
		c.table_path = NodePath("")
		c.deal_delay = 0.001
		c.dealer_delay = 0.001
		root.add_child(c)
		_check(c.save_error.is_empty() and not c.busy, "new process loads saved profile")
		if "--resume" in arguments:
			_check(c.engine.state == BlackjackEngine.State.PLAYER_TURN and c.engine.balance == 80, "resume exact phase and balance")
			_check(c.organs.committed.instance_id == &"organ_000001" and c.ability.used_hand_id == 1, "commitment and used query survive exit")
			_check(c.ability.revealed_card.id() == 1 and c.engine.deck.remaining() == 48, "query and deck cursor survive exit")
			c.request_organ_ability()
			await _idle(c)
			c.request_hit()
			await _idle(c)
			_check(c.engine.player_hand.card_at(2).id() == 1, "hit receives saved query")
			c.request_stand()
			await _idle(c)
			_check(c.engine.balance == 100 and c.organs.push_draws == 1, "PUSH refunds once")
			_check(c.profile.inventory.units().is_empty(), "lost organ removed before process exits")
		else:
			_check(c.engine.state == BlackjackEngine.State.BETTING and c.engine.round_number == 1, "final phase survives second exit")
			_check(c.engine.balance == 100 and c.organs.push_draws == 1 and c.engine.deck.remaining() == 47, "no payout reroll or deck reset on new process")
			_check(c.profile.inventory.units().is_empty() and c.profile.equipment.unit_at(&"eye") == null, "new process does not resurrect eye")
		c.queue_free()
		await process_frame
	else:
		_check(false, "specify --prepare, --resume or --verify")
	print("PROCESS SAVE RESULT: %s, %d checks, %d failures" % [arguments, checks, failures])
	quit(0 if failures == 0 else 1)


func _idle(c: GameController) -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while c.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not c.busy, "controller completes action")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
