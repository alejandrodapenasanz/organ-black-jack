extends SceneTree

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _fixture(id: StringName, rarity: OrganDefinition.Rarity, price: int = 100) -> OrganDefinition:
	var definition := OrganDefinition.new()
	definition.type_id = id
	definition.body_part = &"eye"
	definition.rarity = rarity
	definition.base_price = price
	definition.commercial_available = true
	return definition


func _run() -> void:
	_progress_and_categories()
	_transactions()
	_pricing()
	print("SHOP MODEL RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _progress_and_categories() -> void:
	var common := _fixture(&"fixture_common", OrganDefinition.Rarity.COMMON)
	var rare := _fixture(&"fixture_rare", OrganDefinition.Rarity.RARE)
	var unique := _fixture(&"fixture_unique", OrganDefinition.Rarity.UNIQUE)
	var exclusive := _fixture(&"fixture_exclusive", OrganDefinition.Rarity.RARE)
	exclusive.boss_exclusive = true
	var profile := PlayerProfile.new({common.type_id: common, rare.type_id: rare, unique.type_id: unique, exclusive.type_id: exclusive})
	var shop := OrganShop.new(profile)
	expect(profile.credits == 0 and profile.inventory.units().is_empty(), "No ownership or credits from catalogue")
	expect(not profile.progress.discover(&"absent"), "Unknown type rejected")
	for definition: OrganDefinition in [common, rare, unique, exclusive]:
		var id := definition.type_id
		expect(not profile.progress.unlock(id), "Cannot unlock an undiscovered type")
		expect(profile.progress.discover(id), "Discover known definition")
		expect(profile.inventory.units().is_empty(), "Discovery does not grant ownership")
		expect(not profile.progress.record(id).unlocked, "Discovery does not unlock")
		var commercial := definition in [common, rare]
		expect(profile.progress.unlock(id) == commercial, "Only commercial category unlocks")
		if commercial:
			expect(shop.offer(id).error == "Créditos insuficientes.", "Unlocked but insufficient")
		else:
			expect(shop.offer(id).error.begins_with("Exclusivo"), "Exclusive blocked even discovered")
	expect(shop.grant_development_credits(400), "Explicit development grant")
	for id: StringName in [common.type_id, rare.type_id]:
		var quote := shop.prepare(id)
		expect(quote.price == 75, "Both COMMON and RARE discount")
		var result := shop.confirm(quote.token)
		expect(result.has("unit"), "Both commercial categories purchasable")
		var unit: OrganInstance = result.unit
		expect(profile.equipment.equip(unit.instance_id, &"eye"), "Purchase can be equipped")
		expect(profile.inventory.lose(unit.instance_id), "Lose purchased unit")
		expect(profile.equipment.unit_at(&"eye") == null, "Loss clears equipment")
		var record := profile.progress.record(id)
		expect(record.discovered and record.unlocked and record.losses == 1 and record.purchases == 1, "Loss retains discovery/unlock/history")
		expect(not profile.inventory.lose(unit.instance_id), "Cannot record same loss twice")
		expect(profile.progress.record(id).losses == 1, "Single loss count")
	var snapshot := profile.progress.snapshot()
	var copy := CatalogProgress.new(profile.catalog)
	expect(copy.restore(JSON.parse_string(JSON.stringify(snapshot))), "Progress JSON roundtrip")
	expect(copy.snapshot() == snapshot, "All flags/counts persisted independently")
	var detached := copy.record(common.type_id)
	detached.losses = 999
	expect(copy.record(common.type_id).losses == 1, "View cannot mutate authority")
	var broken := snapshot.duplicate(true)
	broken[String(common.type_id)].losses = -1
	expect(not copy.restore(broken) and copy.snapshot() == snapshot, "Failed hydration atomic")
	broken = snapshot.duplicate(true)
	broken[String(common.type_id)].discovered = false
	expect(not copy.restore(broken), "Reject unlocked but undiscovered")
	expect(not copy.restore({"missing": snapshot[String(common.type_id)]}), "Reject unknown catalogue id")


func _transactions() -> void:
	var profile := PlayerProfile.create_initial()
	var shop := OrganShop.new(profile)
	var eye_id := &"cybernetic_eye"
	expect(shop.offer(eye_id).price == 75, "Approved production price")
	expect(shop.prepare(eye_id).has("error"), "Zero credits cannot prepare")
	expect(shop.grant_development_credits(300), "Explicit grant adds credits only")
	expect(not shop.grant_development_credits(0) and not shop.grant_development_credits(-1), "Reject invalid grants")
	expect(profile.inventory.units().size() == 1, "Grant does not add units")
	var first_id := profile.equipment.unit_at(&"eye").instance_id
	var quote := shop.prepare(eye_id)
	expect(quote.has("token"), "Prepare valid order")
	expect(profile.credits == 300 and profile.inventory.units().size() == 1, "Preparing changes no ownership/currency")
	var reentrant: Array[Dictionary] = []
	var replay := func() -> void: reentrant.append(shop.confirm(int(quote.token)))
	profile.inventory.changed.connect(replay)
	var bought := shop.confirm(quote.token)
	profile.inventory.changed.disconnect(replay)
	expect(bought.has("unit") and bought.price == 75 and profile.credits == 225, "One exact debit")
	expect(profile.inventory.units().size() == 2 and profile.progress.record(eye_id).purchases == 1, "Exactly one physical purchase")
	expect(profile.equipment.unit_at(&"eye").instance_id == first_id, "Purchase stores without autoequip")
	expect(reentrant.size() == 1 and reentrant[0].has("error"), "Reentrant replay rejected")
	expect(shop.confirm(quote.token).has("error") and profile.credits == 225, "Duplicate confirmation rejected")
	var second := shop.prepare(eye_id)
	var second_result := shop.confirm(second.token)
	expect(second_result.has("unit") and profile.credits == 150, "Intentional repeated purchase accepted")
	expect(second_result.unit.instance_id != bought.unit.instance_id, "Repeated type has unique identities")
	var cancelled := shop.prepare(eye_id)
	shop.cancel()
	expect(shop.confirm(cancelled.token).has("error") and profile.credits == 150, "Cancelled quote cannot purchase")
	var expired := shop.prepare(eye_id)
	var latest := shop.prepare(eye_id)
	expect(shop.confirm(expired.token).has("error"), "Old selection cannot confirm newer order")
	expect(shop.confirm(latest.token).has("unit") and profile.credits == 75, "Latest selection accepted")
	var changed := shop.prepare(eye_id)
	shop.pricing = ShopPricing.new()
	shop.pricing.repurchase_discount_percent = 10
	expect(shop.confirm(changed.token).has("error") and profile.credits == 75, "Price change requires review and no debit")
	shop.pricing.repurchase_discount_percent = 25
	var insufficient := shop.prepare(eye_id)
	profile.credits = 74
	expect(shop.confirm(insufficient.token).has("error") and profile.credits == 74, "Funds revalidated at confirmation")
	expect(shop.prepare(&"organic_eye").has("error"), "Basic cannot be bought")
	expect(shop.prepare(&"unknown").has("error"), "Missing catalogue type rejected")
	profile.credits = ShopPricing.MAX_EXACT_INTEGER
	expect(not shop.grant_development_credits(1), "Reject numeric overflow")
	var locked_profile := PlayerProfile.new()
	var locked_shop := OrganShop.new(locked_profile)
	locked_shop.grant_development_credits(300)
	expect(locked_shop.prepare(eye_id).has("error"), "Undiscovered unavailable")
	locked_profile.progress.discover(eye_id)
	expect(locked_shop.prepare(eye_id).has("error"), "Discovered but locked unavailable")
	expect(locked_profile.inventory.units().is_empty(), "Discovery/failed buys never grant units")


func _pricing() -> void:
	var policy := ShopPricing.new()
	var definition := _fixture(&"price_fixture", OrganDefinition.Rarity.COMMON, 101)
	expect(policy.price(definition, true) == 76, "Integer ceiling")
	expect(policy.price(definition, false) == 101, "Undiscovered base quote")
	definition.base_price = 1
	expect(policy.price(definition, true) == 1, "Minimum one credit")
	policy.repurchase_discount_percent = 100
	expect(policy.price(definition, true) == 1, "Even full discount respects minimum")
	policy.repurchase_discount_percent = -1
	expect(policy.price(definition, true) == -1, "Invalid config rejected")
	policy.repurchase_discount_percent = 25
	definition.base_price = 0
	expect(policy.price(definition, true) == -1, "Invalid base rejected")

