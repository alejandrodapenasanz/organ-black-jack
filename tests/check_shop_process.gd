extends SceneTree

# Four separate processes in this order: --prepare, --resume, --repurchase, --verify.
const DIRECTORY: String = "res://.godot/h4-process"
const PATH: String = DIRECTORY + "/profile.json"
const LEGACY: String = DIRECTORY + "/legacy.json"
const ARCHIVE: String = "res://tests/fixtures/h3_profile_v1.json"
const REVIEW = preload("res://tests/shop_review.gd")
var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var phase: String = args[0] if args.size() == 1 else ""
	if phase not in ["--prepare", "--resume", "--repurchase", "--verify"]:
		_check(false, "Specify exactly one process phase")
		_finish(phase)
		return
	if phase == "--prepare":
		DirAccess.make_dir_recursive_absolute(DIRECTORY)
		_check(DirAccess.copy_absolute(ARCHIVE, LEGACY) == OK, "copy authentic H3 isolated-test save")
		var old := SaveStore.new(ARCHIVE).read()
		var digest := FileAccess.get_sha256(ARCHIVE)
		var migrated := _open(LEGACY)
		_check(migrated.save_error.is_empty(), "load real archived H3 file")
		var new := SaveCodec.encode(migrated.profile, migrated.engine, migrated.organs, migrated.ability)
		var old_fields := new.duplicate(true)
		old_fields.version = 1
		old_fields.profile.erase("commerce")
		_check(old_fields.session.decisive_policy.is_empty(), "H3 migration adds no decisive organ policy")
		old_fields.session.erase("decisive_policy")
		_check(JSON.parse_string(JSON.stringify(old_fields)) == old.data, "actual H3 table/profile/RNG retained exactly")
		_check(FileAccess.get_sha256("%s.v1-%s.bak" % [LEGACY, digest]) == digest, "actual H3 file copied byte for byte before migration")
		_check(migrated.profile.credits == 0 and migrated.profile.inventory.units().is_empty(), "migration does not gift credits or resurrect lost eye")
		var record := migrated.profile.progress.record(&"cybernetic_eye")
		_check(record.discovered and record.unlocked and record.losses == 1 and record.purchases == 0, "only known H3 facts migrated")
		migrated.queue_free()
		await process_frame
		_check(SaveStore.new(PATH).write(REVIEW.create_snapshot(0)) == "", "seed normal 0.5 commercial fixture")
	var c := _open(PATH)
	_check(c.save_error.is_empty() and not c.busy, "process opens valid persisted table")
	if phase == "--prepare":
		c.request_development_shop(&"credits")
		_buy(c)
		var unit: OrganInstance = c.profile.inventory.units().back()
		c.request_equip(unit.instance_id, &"eye")
		_check(c.profile.credits == 225 and unit.instance_id == &"organ_000002", "purchase and equip once")
		c.request_deal()
		await _idle(c)
		c.request_organ_selection(true)
		await _idle(c)
		c.request_organ_ability()
		await _idle(c)
		_check(c.organs.committed == unit and c.ability.revealed_card.id() == 1, "purchased eye queried before process exits")
		_check(c.engine.balance == 80 and c.engine.deck.remaining() == 48, "chips and cursor snapshot")
		_save_expected(c, 1)
	elif phase == "--resume":
		_expect_snapshot(c, 1)
		_check(c.shop._pending.is_empty() and c.profile.credits == 225, "no pending purchase replay on process restart")
		_check(c.organs.committed.instance_id == &"organ_000002" and c.ability.revealed_card.id() == 1,
			"purchased commitment and query survive process exit")
		c.request_organ_ability()
		await _idle(c)
		c.request_stand()
		await _idle(c)
		_check(c.profile.inventory.find(&"organ_000002") == null and c.profile.equipment.unit_at(&"eye") == null, "purchased eye lost once")
		_check(c.engine.balance == 80 and c.profile.credits == 225, "blackjack loss never spends permanent credits")
		c.request_replacement(&"eye")
		_check(c.profile.equipment.unit_at(&"eye").instance_id == &"organ_000003", "basic replacement has distinct persistent identity")
		_check(c.profile.progress.record(&"cybernetic_eye").losses == 1, "single permanent loss recorded")
		_save_expected(c, 2)
	elif phase == "--repurchase":
		_expect_snapshot(c, 2)
		_check(c.profile.inventory.find(&"organ_000002") == null and c.profile.equipment.unit_at(&"eye").definition.is_basic, "lost unit stays lost and free basic survives")
		_buy(c)
		c.request_equip(&"organ_000004", &"eye")
		_check(c.profile.credits == 150 and c.profile.inventory.units().size() == 3, "repurchase once with original special and basic still stored")
		_check(c.profile.progress.record(&"cybernetic_eye").purchases == 2, "purchase history continues between processes")
		_save_expected(c, 3)
	else:
		_expect_snapshot(c, 3)
		_check(c.profile.equipment.unit_at(&"eye").instance_id == &"organ_000004", "new equipped purchase persisted")
		_check(c.profile.credits == 150 and c.profile.progress.record(&"cybernetic_eye").losses == 1, "credits and loss history survive final restart")
		c.request_shop_confirmation(1)
		_check(c.profile.credits == 150 and c.profile.inventory.units().size() == 3, "stale confirmation cannot buy after restart")
		var migrated := _open(LEGACY)
		_check(migrated.profile.credits == 0 and migrated.profile.inventory.units().is_empty(), "migrated legacy profile still has no grants")
		_check(migrated.profile.progress.record(&"cybernetic_eye").losses == 1 and migrated.organs.push_draws == 1,
			"legacy restart neither migrates loss twice nor rerolls PUSH")
		migrated.queue_free()
	c.queue_free()
	await process_frame
	_finish(phase)


func _open(path: String) -> GameController:
	var c := GameController.new()
	c.table_path = NodePath("")
	c.persistence_enabled = true
	c.save_path = path
	c.development_shop_controls = true
	c.deal_delay = 0.001
	c.dealer_delay = 0.001
	root.add_child(c)
	return c


func _buy(c: GameController) -> void:
	c.request_shop_selection(&"cybernetic_eye")
	var token: int = c.shop._pending.get("token", 0)
	_check(token > 0, "valid purchase intent")
	c.request_shop_confirmation(token)
	c.request_shop_confirmation(token)


func _save_expected(c: GameController, stage: int) -> void:
	_check(SaveStore.new(DIRECTORY + "/expected-%d.json" % stage).write(
		SaveCodec.encode(c.profile, c.engine, c.organs, c.ability)) == "", "write test expectation")


func _expect_snapshot(c: GameController, stage: int) -> void:
	var read := SaveStore.new(DIRECTORY + "/expected-%d.json" % stage).read()
	_check(read.has("data") and read.data == JSON.parse_string(JSON.stringify(
		SaveCodec.encode(c.profile, c.engine, c.organs, c.ability))), "separate process preserves entire expected snapshot")


func _idle(c: GameController) -> void:
	var deadline := Time.get_ticks_msec() + 8000
	while c.busy and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not c.busy, "controller completes animation")


func _finish(phase: String) -> void:
	print("H4 PROCESS RESULT: %s, %d checks, %d failures" % [phase, checks, failures])
	quit(0 if failures == 0 else 1)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

