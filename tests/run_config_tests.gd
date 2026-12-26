extends SceneTree

var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	_run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	var original := load("res://resources/runs/casino_01.tres") as RunCasinoConfig
	expect(original != null and original.validation_errors().is_empty(), "Casino resource loads and validates")
	expect(original.provisional_balance, "Test balance explicitly provisional")
	for index: int in range(4):
		var dealer := original.dealers[index]
		expect(dealer.position == index + 1 and dealer.presentation_scene != null, "Ordered rival has physical presentation")
		expect(dealer.rules.validation_errors().is_empty() and dealer.special_conditions.is_empty(), "All rivals keep approved blackjack, no hidden modifiers")
	var cases: Array[Dictionary] = [
		{"starting_chips": 0}, {"minimum_bet": -1}, {"maximum_bet": 1},
		{"bet_step": 0}, {"credit_numerator": 0}, {"chip_denominator": 0},
		{"risk_probability": -0.1}, {"risk_probability": 1.1},
		{"minimum_bet": 11}, {"maximum_bet": RunCasinoConfig.MAX_AMOUNT + 1}]
	for changes: Dictionary in cases:
		var config := original.copy_configuration()
		for key: String in changes: config.set(key, changes[key])
		expect(not config.validation_errors().is_empty(), "Invalid config rejected: " + str(changes))
	for defect: int in range(5):
		var config := original.copy_configuration()
		match defect:
			0: config.dealers.remove_at(3)
			1: config.dealers[1].dealer_id = config.dealers[0].dealer_id
			2: config.dealers[2].starting_chips = config.dealers[1].starting_chips
			3: config.dealers[0].rules.stands_soft_17 = false
			4: config.dealers[0].special_conditions = ["unapproved"]
		expect(not config.validation_errors().is_empty(), "Invalid progression or unapproved rule rejected")
	expect(original.validation_errors().is_empty(), "Validation fixtures never mutate production resource")
	print("RUN CONFIG RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
