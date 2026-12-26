extends SceneTree

var checks: int = 0
var failures: int = 0
const EYE = preload("res://resources/organs/cybernetic_eye.tres")


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _run() -> void:
	_identity_events()
	_restore()
	_equipment()
	_wagers()
	_basics()
	print("INVENTORY RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _identity_events() -> void:
	var inventory := OrganInventory.new()
	var events: Array[String] = []
	inventory.changed.connect(func() -> void: events.append("changed"))
	inventory.unit_removed.connect(func(id: StringName) -> void: events.append(String(id)))
	expect(inventory.add(null) == null and events.is_empty(), "Invalid addition has no event")
	var first := inventory.add(EYE)
	var second := inventory.add(EYE)
	expect(first != second and first.instance_id != second.instance_id, "Same type has independent instances")
	expect(events.size() == 2, "Exactly one notification per addition")
	expect(inventory.lose(first.instance_id), "Lose owned unit")
	expect(first.state == OrganInstance.State.LOST and inventory.find(first.instance_id) == null, "Lost unit removed from authority")
	expect(events[2] == String(first.instance_id) and events[3] == "changed", "Removal before inventory refresh")
	expect(not inventory.lose(first.instance_id) and events.size() == 4, "Repeated removal is harmless")
	expect(inventory.find(second.instance_id) == second, "Other unit survives")
	var copy := inventory.units()
	copy.clear()
	expect(inventory.units().size() == 1, "List view cannot erase ownership")
	expect(inventory.add(EYE).instance_id != first.instance_id, "ID not reused after removal")


func _restore() -> void:
	var original := OrganInventory.new()
	var lost := original.add(EYE)
	var kept := original.add(EYE)
	original.lose(lost.instance_id)
	var rebuilt := OrganInventory.new()
	var restored := OrganInstance.new(kept.instance_id, EYE)
	restored.state = OrganInstance.State.COOLDOWN
	restored.cooldown_encounter_id = 3
	expect(rebuilt.restore_units([restored], original.next_serial()), "Restore stable ID and next serial")
	expect(rebuilt.find(lost.instance_id) == null and rebuilt.find(kept.instance_id) == restored, "Restore does not resurrect loss")
	expect(rebuilt.add(EYE).instance_id == &"organ_000003", "Allocator continues after load")
	expect(not rebuilt.restore_units([], 1), "Hydration cannot overwrite live inventory")
	for invalid: Array in [[restored, restored], [OrganInstance.new(&"bad", EYE)], [lost]]:
		var target := OrganInventory.new()
		var typed: Array[OrganInstance] = []
		typed.assign(invalid)
		expect(not target.restore_units(typed, 4), "Invalid hydration rejected")
		expect(target.units().is_empty() and target.next_serial() == 1, "Failed hydration is atomic")
	var target := OrganInventory.new()
	expect(not target.restore_units([restored], 2), "Reject allocator collision")
	expect(target.restore_units([], 8), "Empty after all losses retains serial")
	expect(target.add(EYE).instance_id == &"organ_000008", "All-loss load does not reuse an old ID")


func _special(part: StringName) -> OrganDefinition:
	var definition := OrganDefinition.new()
	definition.type_id = StringName("test_%s" % part)
	definition.body_part = part
	definition.display_name = "Fixture %s" % part
	return definition


func _equipment() -> void:
	var inventory := OrganInventory.new()
	var equipment := OrganEquipment.new(inventory)
	var eye := inventory.add(EYE)
	var heart := inventory.add(_special(&"heart"))
	expect(equipment.slots().size() == 5, "Five approved body slots")
	expect(not equipment.equip(eye.instance_id, &"heart"), "Reject incompatible organ")
	expect(equipment.equip(eye.instance_id, &"eye"), "Equip compatible eye")
	expect(equipment.equip(heart.instance_id, &"heart"), "Equip another organ simultaneously")
	expect(equipment.is_eligible(eye.instance_id) and equipment.is_eligible(heart.instance_id), "Any equipped available special eligible")
	var other := inventory.add(EYE)
	expect(not equipment.is_eligible(other.instance_id), "Stored special not eligible")
	expect(equipment.equip(other.instance_id, &"eye") and inventory.find(eye.instance_id) == eye, "Replacing stores previous unit")
	inventory.change_state(other.instance_id, OrganInstance.State.COOLDOWN, 2)
	expect(equipment.unequip(&"eye") and other.cooldown_encounter_id == 2, "Unequip retains cooldown")
	expect(equipment.equip(other.instance_id, &"eye") and not equipment.is_eligible(other.instance_id), "Reequip cannot evade cooldown")
	inventory.lose(other.instance_id)
	expect(equipment.unit_at(&"eye") == null and equipment.unit_at(&"heart") == heart, "Loss clears only corresponding slot")
	# Two compatible slots are a test fixture, not production anatomy.
	var fixture := OrganEquipment.new(inventory, {&"left_test": &"eye", &"right_test": &"eye"})
	expect(fixture.equip(eye.instance_id, &"left_test"), "Fixture compatible first slot")
	expect(not fixture.equip(eye.instance_id, &"right_test"), "Cannot equip same instance twice")


func _wagers() -> void:
	for part: StringName in [&"eye", &"brain", &"heart", &"arm", &"leg"]:
		var inventory := OrganInventory.new()
		var equipment := OrganEquipment.new(inventory)
		var first := inventory.add(EYE)
		var chosen := first if part == &"eye" else inventory.add(_special(part))
		equipment.equip(first.instance_id, &"eye")
		equipment.equip(chosen.instance_id, part)
		var wager := OrganWagerSystem.new(inventory, EncounterContext.new(), null, equipment)
		expect(wager.select([chosen.instance_id]) and wager.begin_hand(1), "Select any equipped type, one per hand")
		expect(wager.committed == chosen, "Exact chosen organ committed, not always eye")
		expect(not equipment.unequip(part), "Committed unit cannot be unequipped")
		expect(not wager.select([first.instance_id]), "Cannot change chosen organ during hand")
		wager.settle(1, BlackjackEngine.Outcome.PLAYER_WIN)
		expect(equipment.unit_at(part) == chosen and chosen.state == OrganInstance.State.COOLDOWN, "Winner stays equipped in cooldown")
		expect(not wager.select([chosen.instance_id]), "Cooldown prevents wager")
		wager.advance_encounter()
		expect(wager.select([chosen.instance_id]) and wager.begin_hand(2), "Next dealer releases cooldown")
		wager.settle(2, BlackjackEngine.Outcome.DEALER_WIN)
		expect(equipment.unit_at(part) == null and inventory.find(chosen.instance_id) == null, "Loss removes chosen organ from inventory and equipment")
		wager.advance_encounter()
		expect(inventory.find(chosen.instance_id) == null, "Next dealer cannot restore it")


func _basics() -> void:
	var profile := PlayerProfile.create_initial()
	var special := profile.equipment.unit_at(&"eye")
	profile.inventory.lose(special.instance_id)
	for part: StringName in OrganEquipment.BODY_PARTS:
		var basic := profile.replacements.request(part)
		expect(basic != null and basic.definition.is_basic and basic.definition.body_part == part, "Basic matches empty body part")
		expect(basic.definition.ability_id == &"" and not profile.equipment.is_eligible(basic.instance_id), "Basic has no ability and cannot be wagered")
		expect(profile.equipment.unit_at(part) == basic, "Basic automatically equipped")
		expect(profile.replacements.request(part) == null, "Repeated request grants nothing")
		var serial := profile.inventory.next_serial()
		profile.equipment.unequip(part)
		expect(profile.replacements.request(part) == basic and profile.inventory.next_serial() == serial, "Reuse stored basic instead of creating reserves")
	expect(profile.inventory.find(special.instance_id) == null, "Basic does not restore special identity")
	var wager := OrganWagerSystem.new(profile.inventory, EncounterContext.new(), null, profile.equipment)
	expect(not wager.select([profile.equipment.unit_at(&"eye").instance_id]), "Wager model rejects basic")
	expect(profile.replacements.request(&"unknown") == null, "Unknown body slot rejected")
