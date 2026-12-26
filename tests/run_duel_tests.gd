extends SceneTree

var checks: int = 0
var failures: int = 0

func _initialize() -> void: _run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func create(seed_value: int = 1, rules: Dictionary = {}) -> DuelSession:
	var model := DuelSession.new()
	check(model.configure({"seed": seed_value, "rules": rules, "participants": [
		{"id": "a", "kind": "HUMAN", "organs": ["eye-a"]}, {"id": "b", "kind": "REMOTE", "organs": ["eye-b"]}]}), "configure independent participant kinds")
	return model

func act(model: DuelSession, id: String, action: String, data: Dictionary = {}) -> bool:
	var ok := model.apply(id, action, data, model.revision)
	check(ok, "valid command %s %s %s at phase%d" % [id, action, str(data), model.phase])
	return ok

func start(model: DuelSession, loadout: Array[String] = []) -> void:
	for id: String in model.ids:
		for card: String in loadout: act(model, id, "buy", {"card": card})
		act(model, id, "ready")
	for id: String in model.ids: act(model, id, "bet", {"amount": 10})

func replay(model: DuelSession) -> void:
	var decoded: Variant = JSON.parse_string(JSON.stringify(model.snapshot()))
	var restored := DuelSession.restore(decoded)
	check(restored != null, "JSON replay validates")
	if restored != null:
		check(restored.snapshot().state_hash == model.snapshot().state_hash, "replay exact state")
		check(restored.observation("a") == model.observation("a"), "replay same private observation")

func _run() -> void:
	var model := create()
	var before := model.snapshot()
	check(not model.apply("intruder", "buy", {"card": "peek"}, 0), "unknown participant rejected")
	check(not model.apply("a", "buy", {"card": "unknown"}, 0), "unknown card rejected")
	check(model.snapshot() == before, "invalid commands no mutation")
	act(model, "a", "buy", {"card": "peek"})
	act(model, "a", "buy", {"card": "peek"})
	check(not model.apply("a", "buy", {"card": "peek"}, model.revision), "max2copies")
	act(model, "a", "remove", {"card": "peek"})
	check(model.participants.a.budget == 25, "preparation refund exact")
	act(model, "a", "buy", {"card": "switch"})
	act(model, "a", "buy", {"card": "shield"})
	check(not model.apply("a", "buy", {"card": "cleanup"}, model.revision), "max3loadout")
	check(model.observation("b").cards.is_empty() and not model.observation("b").players.a.has("cards"), "loadout and preparation private")
	var old_revision := model.revision
	act(model, "a", "ready")
	check(not model.apply("a", "ready", {}, old_revision), "duplicate command rejected")
	act(model, "b", "ready")
	check(not model.apply("a", "bet", {"amount": 11}, model.revision), "odd wager denied")
	act(model, "a", "organ", {"organ": "eye-a"})
	act(model, "a", "unselect_organ")
	act(model, "a", "bet", {"amount": 20})
	check(model.observation("b").players.a.wager == -1, "sealed opponent wager")
	replay(model)
	act(model, "b", "bet", {"amount": 10})
	replay(model)
	# Each card has a valid window and a concrete observable consequence.
	for special: String in ["peek", "switch", "second_chance", "sabotage", "shield", "false_signal", "lock", "cleanup"]:
		model = create(1)
		var loadout: Array[String] = [special]
		if special in ["shield", "cleanup"]: loadout.append("lock")
		start(model, loadout)
		check(model.phase == DuelSession.Phase.BEFORE_TURN, "fixture opens turn")
		if model.phase != DuelSession.Phase.BEFORE_TURN: continue
		var attacker := model.active_participant()
		var target := model.opponent(attacker)
		if special in SpecialCardCatalog.ATTACKS or special in ["shield", "cleanup"]:
			var attack := special if special in SpecialCardCatalog.ATTACKS else "lock"
			act(model, attacker, "use", {"card": attack})
			var private_view := model.observation(target)
			check(private_view.interference and not private_view.has("pending_attack") and not private_view.has("effects"), "generic defense hides identity")
			if special == "shield":
				act(model, target, "use", {"card": "shield"})
				check(not model.observation(target).hit_locked, "shield cancels attack")
			else:
				act(model, target, "pass")
				if special == "cleanup":
					act(model, target, "use", {"card": "cleanup"})
					check(not model.observation(target).negative_effect, "cleanup removes active effect")
				elif special == "lock":
					check(not model.apply(target, "prepare", {"action": "hit"}, model.revision), "lock denies hit")
					act(model, target, "prepare", {"action": "stand"})
				elif special == "false_signal":
					check(not str(model.observation(target).signal).is_empty(), "false signal appears only as untrusted hint")
		else:
			act(model, attacker, "pass")
			if special == "second_chance":
				act(model, target, "prepare", {"action": "stand"})
			var cursor := model.round_model.deck._cursor
			act(model, target, "use", {"card": special, "index": 0})
			if special == "peek": check(model.observation(target).peek == model.round_model.deck.peek().id() and model.round_model.deck._cursor == cursor, "peek true and nonconsuming")
			if special == "switch": check(model.round_model.discard.size() == 1 and model.round_model.deck._cursor == cursor + 1, "switch single real draw and discard")
			if special == "second_chance": check(model.pending_intent.is_empty() and model.round_model.deck._cursor == cursor, "secondchance only cancels intention")
		replay(model)
	# Run both seats through the same observation-only interface at each difficulty.
	for seed_value: int in range(60):
		model = create(seed_value)
		var policy_a := DuelBotPolicy.new((seed_value % 3) as DuelBotPolicy.Difficulty)
		var policy_b := DuelBotPolicy.new(((seed_value + 1) % 3) as DuelBotPolicy.Difficulty)
		var guard: int = 0
		while model.phase != DuelSession.Phase.FINISHED and guard < 1200:
			var advanced: bool = false
			for id: String in model.ids:
				var view := model.observation(id)
				var policy := policy_a if id == "a" else policy_b
				var command := policy.choose(view)
				if command.is_empty(): continue
				if not act(model, id, command.action, command.data): break
				advanced = true
				var committed: int = 0
				if model.phase in [DuelSession.Phase.BEFORE_TURN, DuelSession.Phase.TURN, DuelSession.Phase.DEFENSE]:
					committed = int(model.participants.a.wager) + int(model.participants.b.wager)
				check(int(model.participants.a.credits) + int(model.participants.b.credits) + committed + model.bank_net == 200, "bank ledger conservation")
				if seed_value < 2: replay(model)
			if not advanced: break
			guard += 1
		check(model.phase == DuelSession.Phase.FINISHED, "duel terminates with legal policies")
		replay(model)
		var tampered := model.snapshot()
		tampered.state_hash = "invalid"
		check(DuelSession.restore(tampered) == null, "modified state rejected")
	# Configurable one-round ties exercise sudden death and bounded termination.
	model = create(4, {"rounds": 1, "sudden_rounds": 1})
	start(model)
	for _i: int in range(100):
		if model.phase == DuelSession.Phase.FINISHED: break
		for id: String in model.ids:
			var command := DuelBotPolicy.new().choose(model.observation(id))
			if not command.is_empty(): act(model, id, command.action, command.data)
	check(model.phase == DuelSession.Phase.FINISHED and model.completed_rounds <= 2, "configured terminal bound")
	model = create()
	start(model)
	act(model, "a", "abandon")
	check(model.participants.a.credits == 100 and model.participants.b.credits == 100 and model.winner == "b", "abandon cancels unresolved stake once")
	replay(model)
	print("DUEL: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
