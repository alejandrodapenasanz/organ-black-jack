extends SceneTree

var checks: int = 0
var failures: int = 0
var test_root: String = ""

func _initialize() -> void: _run.call_deferred()
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func controller(path: String) -> GameController:
	var node := GameController.new()
	node.profile = PlayerProfile.create_initial()
	node.profile.world_enabled = true
	node.profile.world_progress_enabled = true
	node.engine = BlackjackEngine.new()
	node.organs = OrganWagerSystem.new(node.profile.inventory, EncounterContext.new(), null, node.profile.equipment)
	node.ability = OrganAbilitySystem.new()
	node.run = RunSession.new()
	node.run.attach(node.profile, node.engine, node.organs, false)
	node._store = SaveStore.new(path)
	node.persistence_enabled = true
	var saved := SaveCodec.encode(node.profile, node.engine, node.organs, node.ability, node.run)
	check(saved.version == 10 and node._store.write(saved).is_empty(), "legacy10 seed saved")
	return node

func _run() -> void:
	test_root = "user://v2-save-tests/%d" % Time.get_ticks_usec()
	var node := controller(test_root + "/profile.json")
	var bridge := DuelBridge.new(node)
	check(bridge.start(2, "", 1), "start dual session with migration")
	if bridge.model == null:
		push_error("Bridge error: " + bridge.error)
		node.free()
		quit(1)
		return
	check(node.profile.v2_enabled and node._store.read().data.version == 11, "v11 atomic wrapper")
	check(bridge.model.participants.human.organs.size() == 1 and bridge.model.participants.bot.organs.size() == 1, "parity eye")
	var legacy: Dictionary = node._store.read().data.legacy
	check(int(legacy.version) == 10 and legacy.profile.world.unlocked == ["workshop", "casino_01"], "legacy ownership intact")
	var path := node._store.path
	var state := bridge.model.snapshot()
	var profile_before := SaveCodec.encode(node.profile, node.engine, node.organs, node.ability, node.run)
	var blocked := test_root + "/blocked"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(blocked))
	node._store.path = blocked
	check(not bridge.submit("human", "buy", {"card": "peek"}, bridge.model.revision), "real write failure rejected")
	check(bridge.model.snapshot() == state and SaveCodec.encode(node.profile, node.engine, node.organs, node.ability, node.run) == profile_before, "failed write no published changes")
	node._store.path = path
	check(bridge.submit("human", "buy", {"card": "peek"}, bridge.model.revision), "same command retry commits once")
	check(bridge.model.participants.human.cards == ["peek"] and bridge.model.participants.human.budget == 25, "retry only one charge")
	var restored := SaveCodec.decode(node._store.read().data)
	check(not restored.has("error"), "wrapper reads active preparation")
	var policy := DuelBotPolicy.new(DuelBotPolicy.Difficulty.HARD)
	var guard: int = 0
	var organ_id: String = String(node.profile.equipment.unit_at(&"eye").instance_id)
	while bridge.model.phase != DuelSession.Phase.FINISHED and guard < 500:
		var advanced: bool = false
		for id: String in bridge.model.ids:
			var view := bridge.model.observation(id)
			var command := policy.choose(view)
			if command.is_empty(): continue
			check(bridge.submit(id, command.action, command.data, int(view.revision)), "bridge publishes validated action")
			advanced = true
			var read := node._store.read()
			var decoded := SaveCodec.decode(read.data)
			check(not decoded.has("error"), "every persisted boundary decodes")
			if decoded.has("error"):
				push_error(decoded.error)
				break
			var resumed := DuelSession.restore(decoded.profile.competitive.session.snapshot)
			check(resumed != null and resumed.snapshot().state_hash == bridge.model.snapshot().state_hash, "durable replay matches published")
			if bridge.model.participants.human.organs.get(organ_id) == "lost":
				check(decoded.profile.inventory.find(StringName(organ_id)) == null, "loss and duel committed together")
		if not advanced: break
		guard += 1
	check(bridge.model.phase == DuelSession.Phase.FINISHED, "integrated duel finishes")
	check(int(node.profile.competitive.statistics.completed) == 1, "single terminal receipt")
	bridge.resume()
	check(int(node.profile.competitive.statistics.completed) == 1, "resume no repeated stats")
	check(bridge.close_finished() and node.profile.competitive.session.is_empty(), "finish returns to stable map")
	check(node.profile.credits == 0, "no persistent credit conversion")
	check(bridge.start(0, "casino_01", 5), "tutorial01 starts")
	check(bridge.model.participants.human.organs.is_empty() and not bridge.model.observation("human").cards_enabled, "fundamentals disable organs and cards")
	check(not bridge.submit("human", "buy", {"card": "peek"}, bridge.model.revision), "mode incompatibility enforced in authority")
	check(bridge.submit("human", "abandon", {}, bridge.model.revision), "explicit abandon")
	check("casino_01" not in node.profile.competitive.tutorials, "abandon not tutorial completion")
	check(bridge.close_finished(), "clear terminal tutorial")
	var encoded := SaveCodec.encode(node.profile, node.engine, node.organs, node.ability, node.run)
	encoded.competitive.statistics.wins = 999
	check(SaveCodec.decode(encoded).has("error"), "bad statistics rejected")
	encoded = SaveCodec.encode(node.profile, node.engine, node.organs, node.ability, node.run)
	encoded.legacy = {"version": 11}
	check(SaveCodec.decode(encoded).has("error"), "nested wrapper rejected")
	node.free()
	print("DUEL SAVE: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
