class_name DuelBridge
extends RefCounted

signal changed
var controller: GameController
var model: DuelSession
var metadata: Dictionary = {}
var error: String = ""

func _init(owner_controller: GameController) -> void:
	controller = owner_controller
	resume()

func resume() -> void:
	model = null
	metadata = controller.profile.competitive.session.duplicate(true)
	if not metadata.is_empty(): model = DuelSession.restore(metadata.snapshot)

func start(difficulty: int, tutorial: String = "", seed_value: int = -1) -> bool:
	if model != null or controller.busy or not controller.save_error.is_empty() or difficulty < 0 or difficulty > 2: return false
	if controller.run != null and controller.run.phase in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.DECISION]: return false
	if controller.organs.hand_open: return false
	if not tutorial.is_empty() and (tutorial not in CompetitiveSave.TUTORIALS or StringName(tutorial) not in controller.profile.world_unlocked): return false
	var draft := _candidate(true)
	if draft.has("error"): return _fail(draft.error)
	var profile: PlayerProfile = draft.profile
	var human_organs: Array[String] = []
	var bot_organs: Array[String] = []
	var eye := profile.equipment.unit_at(&"eye")
	if tutorial != "casino_01" and eye != null and eye.definition.type_id == &"cybernetic_eye" and eye.state == OrganInstance.State.AVAILABLE:
		human_organs.append(String(eye.instance_id))
		bot_organs.append("bot-eye")
	if seed_value < 0:
		var random := RandomNumberGenerator.new()
		random.randomize()
		seed_value = int(random.randi() & 0x7fffffff)
	var next := DuelSession.new()
	var settings := {"seed": seed_value, "participants": [
		{"id": "human", "kind": "HUMAN", "organs": human_organs}, {"id": "bot", "kind": "BOT", "organs": bot_organs}],
		"cards_enabled": tutorial not in ["casino_01", "casino_02"]}
	if not next.configure(settings): return _fail("Configuración de duelo inválida.")
	var meta := {"id": int(profile.competitive.next_id), "difficulty": difficulty, "tutorial": tutorial, "recorded": false}
	profile.competitive.next_id = int(profile.competitive.next_id) + 1
	return _commit(draft, next, meta)

func submit(id: String, action: String, data: Dictionary, expected_revision: int) -> bool:
	if model == null or expected_revision != model.revision: return false
	var next := DuelSession.restore(model.snapshot())
	if next == null or not next.apply(id, action, data, expected_revision): return false
	var draft := _candidate()
	if draft.has("error"): return _fail(draft.error)
	return _commit(draft, next, metadata.duplicate(true))

func close_finished() -> bool:
	if model == null or model.phase != DuelSession.Phase.FINISHED: return false
	var draft := _candidate()
	if draft.has("error"): return _fail(draft.error)
	draft.profile.competitive.session = {}
	if not _write_install(draft): return false
	model = null
	metadata.clear()
	changed.emit()
	return true

func _candidate(reset_table: bool = false) -> Dictionary:
	var encoded := SaveCodec.encode(controller.profile, controller.engine, controller.organs, controller.ability, controller.run)
	var draft := SaveCodec.decode(JSON.parse_string(JSON.stringify(encoded)))
	if draft.has("error"): return draft
	if reset_table:
		# Only at a stable map boundary; active classic runs cannot reach here.
		draft.engine = BlackjackEngine.new()
		draft.organs = OrganWagerSystem.new(draft.profile.inventory, EncounterContext.new(), null, draft.profile.equipment)
		draft.ability = OrganAbilitySystem.new()
		var run := RunSession.new()
		run.attach(draft.profile, draft.engine, draft.organs, false)
		draft.run = run
	return draft

func _commit(draft: Dictionary, next: DuelSession, meta: Dictionary) -> bool:
	var profile: PlayerProfile = draft.profile
	profile.v2_enabled = true
	for id: String in next.participants.human.organs:
		if next.participants.human.organs[id] == "lost" and profile.inventory.find(StringName(id)) != null:
			profile.inventory.lose(StringName(id))
	if next.phase == DuelSession.Phase.FINISHED and not meta.recorded:
		var stats: Dictionary = profile.competitive.statistics
		stats.completed = int(stats.completed) + 1
		var key := "draws" if next.winner.is_empty() else ("wins" if next.winner == "human" else "losses")
		stats[key] = int(stats[key]) + 1
		if not str(meta.tutorial).is_empty() and next.finish_reason != "abandoned" and meta.tutorial not in profile.competitive.tutorials:
			profile.competitive.tutorials.append(meta.tutorial)
		meta.recorded = true
	meta.snapshot = next.snapshot()
	profile.competitive.session = meta
	if not _write_install(draft): return false
	model = next
	metadata = meta
	changed.emit()
	return true

func _write_install(draft: Dictionary) -> bool:
	var payload := SaveCodec.encode(draft.profile, draft.engine, draft.organs, draft.ability, draft.get("run"))
	var verified := SaveCodec.decode(JSON.parse_string(JSON.stringify(payload)))
	if verified.has("error"): return _fail(verified.error)
	if controller.persistence_enabled:
		if not controller.profile.v2_enabled:
			var read := controller._store.read()
			if read.has("error"): return _fail(read.error)
			if read.has("data"):
				var backup := controller._store.preserve_version(int(read.data.version))
				if not backup.is_empty(): return _fail(backup)
		var message := controller._store.write(payload)
		if not message.is_empty(): return _fail(message)
	controller.profile = verified.profile
	controller.engine = verified.engine
	controller.organs = verified.organs
	controller.ability = verified.ability
	controller.run = verified.get("run")
	controller.focused_organ_id = &""
	controller._bind_models()
	controller._render()
	error = ""
	return true

func _fail(message: String) -> bool:
	error = message
	changed.emit()
	return false
