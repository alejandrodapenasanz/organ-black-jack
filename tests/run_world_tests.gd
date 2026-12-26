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

static func development_catalog(cost: int = 100) -> WorldCatalog:
	var catalog := (load("res://resources/world/world_map_h7.tres") as WorldCatalog).duplicate(true) as WorldCatalog
	var entry := WorldLocation.new()
	entry.location_id = &"dev_workshop_access"
	entry.display_name = "ACCESO DEV"
	entry.description = "Prueba aislada de acceso al taller existente. Precio provisional; no es un casino nuevo."
	entry.kind = WorldLocation.Kind.WORKSHOP
	entry.destination = &"workshop"
	entry.content_available = true
	entry.unlock_cost = cost
	entry.map_position = Vector3(-4, 0, -12.5)
	catalog.locations[2] = entry
	return catalog

func _run() -> void:
	var catalog := development_catalog()
	expect(catalog.validation_errors().is_empty(), "Development destination is existing workshop, never invented casino")
	var access := catalog.find(&"dev_workshop_access")
	var run := RunFixtures.lobby()
	var profile := run.profile
	profile.world_enabled = true
	var eye := profile.equipment.unit_at(&"eye").instance_id
	expect(profile.world_unlocked == WorldUnlocks.INITIAL, "Only workshop and casino initially owned")
	for credits: int in [0, 1, 99]:
		profile.credits = credits
		expect(not WorldUnlocks.purchase(profile, access).is_empty() and profile.credits == credits, "Insufficient credits never debit")
	profile.credits = 175
	expect(WorldUnlocks.purchase(profile, access).is_empty() and profile.credits == 75, "Single confirmed unlock debits permanent wallet")
	for i: int in range(4):
		expect(not WorldUnlocks.purchase(profile, access).is_empty() and profile.credits == 75, "Repeated unlock never charges again")
	expect(profile.inventory.units().size() == 1 and profile.equipment.unit_at(&"eye").instance_id == eye and run.engine.balance == 0, "Unlock cannot create inventory or temporary chips")
	var future := catalog.find(&"sector_03")
	future.unlock_cost = 10
	expect(not WorldUnlocks.purchase(profile, future).is_empty() and profile.credits == 75, "Unavailable content cannot be purchased even with price")
	var no_price := access.duplicate() as WorldLocation
	no_price.location_id = &"dev_no_price"
	no_price.unlock_cost = -1
	expect(not WorldUnlocks.purchase(profile, no_price).is_empty() and profile.credits == 75, "Missing price never becomes free purchase")
	expect(not WorldUnlocks.purchase(profile, catalog.find(&"casino_01")).is_empty() and profile.credits == 75, "Default location never charged")
	var payload := SaveCodec.encode(profile, run.engine, run.organs, OrganAbilitySystem.new(), run)
	expect(payload.version == 4, "World profile uses version four")
	var decoded := SaveCodec.decode(JSON.parse_string(JSON.stringify(payload)))
	expect(not decoded.has("error"), "World snapshot decodes: " + str(decoded.get("error", "OK")))
	if not decoded.has("error"):
		expect(decoded.profile.world_unlocked == profile.world_unlocked and decoded.profile.credits == 75, "Unlock and debit restore together")
		expect(decoded.profile.equipment.unit_at(&"eye").instance_id == eye, "Migration keeps exact equipped unit")
		var restored := SaveCodec.encode(decoded.profile, decoded.engine, decoded.organs, decoded.ability, decoded.run)
		expect(JSON.stringify(restored) == JSON.stringify(payload), "Roundtrip changes no economic or organ state")
	for invalid: Variant in [null, {}, {"unlocked": []}, {"unlocked": ["workshop", "casino_01", "workshop"]}, {"unlocked": ["workshop", "casino_01", "../bad"]}, {"unlocked": ["workshop", "casino_01", 7]}]:
		var corrupt := payload.duplicate(true)
		corrupt.profile.world = invalid
		expect(SaveCodec.decode(corrupt).has("error"), "Corrupt unlock data rejected without partial profile")
	profile.world_enabled = false
	var old := SaveCodec.encode(profile, run.engine, run.organs, OrganAbilitySystem.new(), run)
	expect(old.version == 3 and not old.profile.has("world"), "H6 fixtures retain version three")
	decoded = SaveCodec.decode(old)
	expect(not decoded.has("error") and decoded.profile.credits == 75 and decoded.profile.world_unlocked == WorldUnlocks.INITIAL, "H6 migration adds only free initial locations")
	print("WORLD MODEL RESULT: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
