class_name SaveCodec
extends RefCounted

# v2 adds commerce to the H3 profile. v1 is validated with the same session
# invariants before applying the explicit APP-012 migration, without gameplay.
const VERSION: int = 11
const ENGINE_INTS: Array[String] = ["state", "balance", "selected_bet", "committed_bet",
	"last_bet", "last_return", "outcome", "round_number", "_dealt"]
const ENGINE_BOOLS: Array[String] = ["dealer_revealed", "reshuffled"]


static func encode(profile: PlayerProfile, engine: BlackjackEngine,
		wager: OrganWagerSystem, ability: OrganAbilitySystem, run: RunSession = null) -> Dictionary:
	var owned: Array = []
	var states: Dictionary = {}
	var equipped: Dictionary = {}
	for unit: OrganInstance in profile.inventory.units():
		owned.append({"id": String(unit.instance_id), "type": String(unit.definition.type_id)})
		states[String(unit.instance_id)] = [int(unit.state), unit.cooldown_encounter_id]
	for slot: StringName in profile.equipment.slots():
		var unit := profile.equipment.unit_at(slot)
		if unit != null:
			equipped[String(slot)] = String(unit.instance_id)
	var table: Dictionary = {}
	for key: String in ENGINE_INTS + ENGINE_BOOLS:
		table[key] = engine.get(key)
	table["deck"] = _card_ids(engine.deck._cards)
	table["cursor"] = engine.deck._cursor
	table["player"] = _card_ids(engine.player_hand.cards())
	table["dealer"] = _card_ids(engine.dealer_hand.cards())
	var last: Dictionary = {}
	if wager.last_organ != null:
		last = {"id": String(wager.last_organ.instance_id), "type": String(wager.last_organ.definition.type_id)}
	var payload := {"version": 4 if profile.world_enabled else (3 if run != null else 2),
		"profile": {"units": owned, "next_id": profile.inventory.next_serial(), "equipped": equipped,
			"commerce": {"credits": profile.credits, "catalog": profile.progress.snapshot()}},
		"session": {"table": table, "states": states, "encounter": wager.encounter.current_id,
			"selected": String(wager.selected_id),
			"committed": String(wager.committed.instance_id) if wager.committed != null else "",
			"last": last, "result": int(wager.last_result), "hand_id": wager.hand_id,
			"hand_open": wager.hand_open, "push_draws": wager.push_draws,
			"probability": wager.push_keep_probability, "rng": str(wager._random.state),
			"decisive_policy":wager.decisive_policy.duplicate(),
			"used_hand": ability.used_hand_id,
			"revealed": ability.revealed_card.id() if ability.revealed_card != null else -1}}
	if run != null: payload["run"] = RunSaveCodec.encode(run)
	if run != null and run.encounter != null:
		payload.version = 9 if run.config.content_id != &"" else 8
	if profile.world_progress_enabled:payload.version=10
	if not profile.casino_progress.is_empty() or int(payload.version) >= 9:
		payload.profile["casino_progress"] = profile.casino_progress.duplicate(true)
	if profile.world_enabled:
		payload.profile["world"] = {"unlocked": Array(profile.world_unlocked)}
		if profile.world_progress_enabled:payload.profile.world["flags"]=Array(profile.world_flags)
	if profile.v2_enabled:
		return {"version": 11, "legacy": payload, "competitive": profile.competitive.duplicate(true)}
	return payload


static func decode(data: Variant, catalog: Dictionary = {}) -> Dictionary:
	if data is Dictionary and data.get("version") == 11:
		if not data.get("legacy") is Dictionary or not _integer(data.legacy.get("version"), 1, 10):
			return _bad("Falta la sesión clásica compatible del perfil v2.")
		var legacy := decode(data.legacy, catalog)
		if legacy.has("error"): return legacy
		var validation := CompetitiveSave.validate(data.get("competitive"), legacy.profile)
		if not validation.is_empty(): return _bad(validation)
		legacy.profile.v2_enabled = true
		legacy.profile.competitive = data.competitive.duplicate(true)
		legacy.source_version = 11
		return legacy
	# Build isolated objects; failure cannot partially mutate the running game.
	if not data is Dictionary or not _integer(data.get("version"), 1, VERSION):
		return _bad("Versión de guardado no compatible.")
	if not data.get("profile") is Dictionary or not data.get("session") is Dictionary:
		return _bad("Faltan el perfil o la sesión.")
	var p: Dictionary = data.profile
	var s: Dictionary = data.session
	if int(data.version)>=8 and not s.get("decisive_policy") is Dictionary: return _bad("Falta contrato orgánico v8.")
	if not p.get("units") is Array or not p.get("equipped") is Dictionary \
		or not _integer(p.get("next_id"), 1) or not s.get("states") is Dictionary \
		or not _integer(s.get("encounter"), 1):
		return _bad("Inventario incompleto.")
	var profile := PlayerProfile.new(catalog)
	if int(data.version) >= 9 and not p.has("casino_progress"): return _bad("Falta progreso de casinos.")
	if p.has("casino_progress") and not CasinoProgress.restore(profile, p.casino_progress): return _bad("Progreso de casino inválido.")
	var saved_config: Variant = data.run.get("config", {}) if data.get("run") is Dictionary else {}
	if not saved_config is Dictionary: return _bad("Configuración de run inválida.")
	if int(data.version) < 9 and saved_config.has("content_id"):
		return _bad("Contenido H10 requiere esquema9.")
	if int(data.version) == 9 and saved_config.get("content_id") != "casino01_h10":
		return _bad("Esquema9 sin contenido H10.")
	if int(data.version)==10 and (not p.get("world") is Dictionary or not p.world.has("flags")):return _bad("Falta progreso del mundo.")
	if int(data.version)<10:
		if p.get("world") is Dictionary and p.world.has("flags"):return _bad("Progreso de mundo requiere esquema10.")
		for key:String in profile.casino_progress:
			if key!="casino_01":return _bad("Casinos nuevos requieren esquema10.")
	if (int(data.version) == 4 or (int(data.version) >=5 and p.has("world"))) and not WorldUnlocks.restore(profile, p.get("world")):
		return _bad("Desbloqueos del mapa inválidos.")
	if int(data.version)==10 and not WorldUnlocks.valid_flags(profile):return _bad("Hito narrativo sin casino completado.")
	var units: Array[OrganInstance] = []
	var basics: Dictionary = {}
	for row: Variant in p.units:
		if not row is Dictionary or not row.get("id") is String or not row.get("type") is String:
			return _bad("Identidad de órgano inválida.")
		var definition: OrganDefinition = profile.definitions.get(StringName(row.type))
		if definition == null or not s.states.get(row.id) is Array or s.states[row.id].size() != 2:
			return _bad("Tipo o disponibilidad desconocidos.")
		var state: Array = s.states[row.id]
		if not _integer(state[0], 0, 2) or not _integer(state[1], -1):
			return _bad("Estado de órgano inválido.")
		var unit := OrganInstance.new(StringName(row.id), definition)
		unit.state = int(state[0]) as OrganInstance.State
		unit.cooldown_encounter_id = int(state[1])
		if unit.state == OrganInstance.State.COOLDOWN and unit.cooldown_encounter_id != int(s.encounter):
			return _bad("Cooldown de otro encuentro.")
		if definition.is_basic:
			if basics.has(definition.body_part) or unit.state != OrganInstance.State.AVAILABLE:
				return _bad("Básico duplicado o comprometido.")
			basics[definition.body_part] = true
		units.append(unit)
	if s.states.size() != units.size() or not profile.inventory.restore_units(units, int(p.next_id)):
		return _bad("IDs o contador de inventario incoherentes.")
	# Equip before restoring COMMITTED: the structural model rejects changing it.
	for slot: Variant in p.equipped:
		if not slot is String or not p.equipped[slot] is String:
			return _bad("Espacio inválido.")
		var unit := profile.inventory.find(StringName(p.equipped[slot]))
		if unit == null:
			return _bad("Equipo sin propiedad.")
		var previous := unit.state
		unit.state = OrganInstance.State.AVAILABLE
		var accepted := profile.equipment.equip(unit.instance_id, StringName(slot))
		unit.state = previous
		if not accepted:
			return _bad("Equipo incompatible o duplicado.")
	var run_data: Dictionary = {}
	var outside_run:bool=int(data.version)==10 and data.get("run") is Dictionary and _integer(data.run.get("phase"),0,RunSession.Phase.LEGACY) and int(data.run.phase) in [RunSession.Phase.LOBBY,RunSession.Phase.LEGACY]
	if int(data.version) >=5 and not outside_run and (not data.get("run") is Dictionary or not data.run.get("encounter") is Dictionary):
		return _bad("Falta estado de Encounter Engine.")
	if int(data.version)>=7 and not outside_run:
		var schema_error:=EncounterSaveCodec.check_schema(data.run,int(data.version))
		if not schema_error.is_empty(): return _bad(schema_error)
	if int(data.version)==3 or int(data.version)>=5 or (int(data.version) == 4 and data.has("run")):
		run_data = RunSaveCodec.prepare(data.get("run"))
		if run_data.has("error"): return run_data
	var table_result := _decode_table(s.get("table"), run_data.get("economy"), run_data.get("dormant", false))
	if not table_result.has("engine"):
		return table_result
	var engine: BlackjackEngine = table_result.engine
	if not _integer(s.get("hand_id"), 0) or int(s.hand_id) != engine.round_number \
		or not s.get("hand_open") is bool or not _integer(s.get("result"), 0, OrganWagerSystem.Result.CANCELLED_RETURNED) \
		or not _integer(s.get("push_draws"), 0, engine.round_number) \
		or not _integer(s.get("used_hand"), -1, engine.round_number) \
		or not _integer(s.get("revealed"), -1, 51):
		return _bad("Token o resultado de mano incoherente.")
	for key: String in ["selected", "committed", "rng"]:
		if not s.get(key) is String:
			return _bad("Referencia de sesión inválida.")
	if not s.rng.is_valid_int() or str(s.rng.to_int()) != s.rng \
		or not (s.get("probability") is float or s.get("probability") is int) \
		or not is_finite(float(s.probability)) or s.probability < 0 or s.probability > 1:
		return _bad("Estado aleatorio inválido.")
	var context := EncounterContext.new()
	context.current_id = int(s.encounter)
	var random := RandomNumberGenerator.new()
	random.state = s.rng.to_int()
	var wager := OrganWagerSystem.new(profile.inventory, context, random, profile.equipment)
	wager.hand_id = int(s.hand_id)
	wager.hand_open = s.hand_open
	wager.selected_id = StringName(s.selected)
	wager.committed = profile.inventory.find(StringName(s.committed))
	wager.last_result = int(s.result) as OrganWagerSystem.Result
	wager.push_draws = int(s.push_draws)
	wager.push_keep_probability = float(s.probability)
	if not s.get("decisive_policy",{}) is Dictionary: return _bad("Contrato decisivo de órgano inválido.")
	wager.decisive_policy=EncounterSaveCodec._numbers(s.get("decisive_policy",{}))
	if not wager.decisive_policy.is_empty():
		var policy:=wager.decisive_policy
		if not policy.get("id") is String or policy.get("hand")!=engine.round_number or not _integer(policy.get("cooldown"),-1,int(s.encounter)):
			return _bad("Origen de órgano decisivo inválido.")
	var active: bool = engine.state in [BlackjackEngine.State.DEALING, BlackjackEngine.State.PLAYER_TURN, BlackjackEngine.State.DEALER_TURN]
	var cancelled:=engine.economy!=null and not engine.economy.cancellation(engine.round_number).is_empty()
	if wager.hand_open != active or (active and wager.last_result != OrganWagerSystem.Result.NONE) \
		or (not active and engine.round_number > 0 and wager.last_result == OrganWagerSystem.Result.NONE) \
		or (engine.round_number == 0 and wager.last_result != OrganWagerSystem.Result.NONE):
		return _bad("La liquidación no coincide con la fase.")
	var critical_selection:=false
	if not run_data.is_empty() and run_data.run.config!=null:
		var goal:EncounterObjective=run_data.run.config.dealers[run_data.run.dealer_index].encounter_definition.objective
		critical_selection=goal is LastOrganObjective and goal.critical_id==wager.selected_id
	if s.selected != "" and (engine.state != BlackjackEngine.State.BETTING or profile.equipment.slot_of(wager.selected_id)==&"" \
		or (not profile.equipment.is_eligible(wager.selected_id) and not critical_selection)):
		return _bad("Selección no elegible.")
	var committed_count: int = 0
	for unit: OrganInstance in units:
		if unit.state == OrganInstance.State.COMMITTED:
			committed_count += 1
	if s.committed != "":
		if wager.committed == null or wager.committed.state != OrganInstance.State.COMMITTED \
			or profile.equipment.slot_of(wager.committed.instance_id) == &"" or not active or committed_count != 1:
			return _bad("Compromiso incoherente.")
	elif committed_count != 0:
		return _bad("Órgano comprometido sin mano.")
	if not s.get("last") is Dictionary:
		return _bad("Falta el resultado orgánico.")
	if not s.last.is_empty():
		if active or not s.last.get("id") is String or not s.last.get("type") is String:
			return _bad("Resultado anterior incompatible.")
		var definition: OrganDefinition = profile.definitions.get(StringName(s.last.type))
		var serial: int = s.last.id.trim_prefix("organ_").to_int()
		if definition == null or definition.is_basic or serial < 1 or serial >= int(p.next_id) \
			or s.last.id != "organ_%06d" % serial:
			return _bad("Referencia de resultado inválida.")
		wager.last_organ = profile.inventory.find(StringName(s.last.id))
		var lost: bool = wager.last_result in [OrganWagerSystem.Result.LOST, OrganWagerSystem.Result.PUSH_LOST]
		if lost:
			if wager.last_organ != null:
				return _bad("Una pieza perdida sigue poseída.")
			wager.last_organ = OrganInstance.new(StringName(s.last.id), definition)
			wager.last_organ.state = OrganInstance.State.LOST
		elif wager.last_organ == null or wager.last_organ.definition.type_id != definition.type_id \
			or wager.last_result not in [OrganWagerSystem.Result.WIN_COOLDOWN, OrganWagerSystem.Result.PUSH_AVAILABLE,OrganWagerSystem.Result.CANCELLED_RETURNED]:
			return _bad("Resultado sin órgano conservado.")
	elif wager.last_result not in [OrganWagerSystem.Result.NONE, OrganWagerSystem.Result.NO_ORGAN]:
		return _bad("Resultado sin referencia.")
	if cancelled and wager.last_result not in [OrganWagerSystem.Result.NO_ORGAN,OrganWagerSystem.Result.CANCELLED_RETURNED]: return _bad("Cancelación con pérdida o sorteo de órgano.")
	if not active and not cancelled and engine.round_number > 0 and not _matches_result(engine.outcome, wager.last_result):
		return _bad("Resultados económicos y orgánicos incompatibles.")
	var ability := OrganAbilitySystem.new()
	ability.used_hand_id = int(s.used_hand)
	if int(s.revealed) >= 0:
		if engine.state != BlackjackEngine.State.PLAYER_TURN or wager.committed == null \
			or int(wager.decisive_policy.get("cooldown",-1))>=0 \
			or wager.committed.definition.ability_id != &"peek_next_card" \
			or ability.used_hand_id != engine.round_number or engine.peek_next_card() == null \
			or engine.peek_next_card().id() != int(s.revealed):
			return _bad("Consulta incompatible con el mazo.")
		ability.revealed_card = engine.peek_next_card()
	if int(data.version) == 1:
		_migrate_h3(profile, wager)
	else:
		if not p.get("commerce") is Dictionary or not _integer(p.commerce.get("credits"), 0, ShopPricing.MAX_EXACT_INTEGER) \
			or not profile.progress.restore(p.commerce.get("catalog")):
			return _bad("Créditos o catálogo del perfil inválidos.")
		profile.credits = int(p.commerce.credits)
	var decoded := {"profile": profile, "engine": engine, "organs": wager, "ability": ability, "migrated": int(data.version) == 1, "source_version": int(data.version)}
	if not run_data.is_empty():
		var checked := RunSaveCodec.finish(run_data.run, profile, engine, wager)
		if checked.has("error"): return checked
		decoded["run"] = checked.run
	return decoded


static func _migrate_h3(profile: PlayerProfile, wager: OrganWagerSystem) -> void:
	# APP-012: only facts actually present in the old save; no invented purchases,
	# credits, past losses or missing units. Existing table/RNG objects stay intact.
	for unit: OrganInstance in profile.inventory.units():
		profile.progress.discover(unit.definition.type_id)
	if wager.last_organ != null:
		profile.progress.discover(wager.last_organ.definition.type_id)
		if wager.last_organ.state == OrganInstance.State.LOST:
			profile.progress.note_loss(wager.last_organ.definition.type_id)
	if profile.progress.record(&"cybernetic_eye").discovered:
		profile.progress.unlock(&"cybernetic_eye")


static func _decode_table(value: Variant, economy: RunEconomy = null, dormant: bool = false) -> Dictionary:
	if not value is Dictionary:
		return _bad("Mesa ausente.")
	var t: Dictionary = value
	for key: String in ENGINE_INTS:
		if not _integer(t.get(key), 0, RunSaveCodec.LIMIT if economy != null else 2147483647):
			return _bad("Valor de mesa inválido: %s" % key)
	for key: String in ENGINE_BOOLS:
		if not t.get(key) is bool:
			return _bad("Indicador de mesa inválido.")
	if t.state > 5 or t.outcome > 4 or t._dealt > 4 or not _integer(t.get("cursor"), 0, 52):
		return _bad("Fase o cursor inválidos.")
	if not t.get("deck") is Array or t.deck.size() != 52 or not t.get("player") is Array or not t.get("dealer") is Array:
		return _bad("Baraja o manos incompletas.")
	var seen: Dictionary = {}
	var cards: Array[PlayingCard] = []
	for id: Variant in t.deck:
		if not _integer(id, 0, 51) or seen.has(int(id)):
			return _bad("Carta inválida o duplicada.")
		seen[int(id)] = true
		cards.append(_card(int(id)))
	var engine := BlackjackEngine.new(Deck.new(cards))
	engine.economy = economy
	engine.deck._cursor = int(t.cursor)
	for key: String in ENGINE_INTS + ENGINE_BOOLS:
		engine.set(key, int(t[key]) if key in ENGINE_INTS else t[key])
	seen.clear()
	var hand_ids: Array = []
	for key: String in ["player", "dealer"]:
		var hand: Hand = engine.player_hand if key == "player" else engine.dealer_hand
		for id: Variant in t[key]:
			if not _integer(id, 0, 51) or seen.has(int(id)):
				return _bad("Cartas de mano inválidas.")
			seen[int(id)] = true
			hand_ids.append(int(id))
			hand.add(_card(int(id)))
	if hand_ids.size() > engine.deck._cursor:
		return _bad("Mano mayor que las cartas extraídas.")
	var expected: Array = []
	for index: int in range(engine.deck._cursor - hand_ids.size(), engine.deck._cursor):
		expected.append(int(t.deck[index]))
	hand_ids.sort()
	expected.sort()
	if hand_ids != expected:
		return _bad("Manos ajenas al tramo extraído del mazo.")
	var playing: bool = engine.state in [BlackjackEngine.State.DEALING, BlackjackEngine.State.PLAYER_TURN, BlackjackEngine.State.DEALER_TURN]
	if economy == null and not dormant and (engine.selected_bet < 10 or engine.selected_bet > 40 or engine.selected_bet % 2 != 0):
		return _bad("Apuesta seleccionada inválida.")
	if playing:
		if engine.round_number < 1 or engine.committed_bet != engine.last_bet or engine.last_bet != engine.selected_bet \
			or engine.outcome != BlackjackEngine.Outcome.NONE or engine.last_return != 0:
			return _bad("Apuesta comprometida incoherente.")
	elif engine.committed_bet != 0:
		return _bad("Apuesta comprometida fuera de una mano.")
	if engine.round_number == 0:
		# A receipted family cost can exhaust funds before any cards are dealt.
		# RunSaveCodec subsequently checks the payment and full conservation.
		var paid_initial:=economy!=null and not economy.family_payments.is_empty() and engine.state==BlackjackEngine.State.GAME_OVER
		if (engine.state != BlackjackEngine.State.BETTING and not paid_initial) or engine.outcome != BlackjackEngine.Outcome.NONE \
			or engine.last_bet != 0 or engine.last_return != 0 or not hand_ids.is_empty() or engine._dealt != 0:
			return _bad("Mesa inicial incoherente.")
	elif economy == null and (engine.last_bet < 10 or engine.last_bet > 40 or engine.last_bet % 2 != 0):
		return _bad("Última apuesta inválida.")
	if economy != null and playing and not economy.valid_bet(engine.selected_bet, engine.balance + engine.committed_bet):
		return _bad("Apuesta de run no financiada.")
	if engine.state == BlackjackEngine.State.DEALING:
		if engine._dealt >= 4 or engine.player_hand.count() != (engine._dealt + 1) / 2 \
			or engine.dealer_hand.count() != engine._dealt / 2 or engine.dealer_revealed:
			return _bad("Reparto incoherente.")
	elif engine.round_number > 0 and (economy==null or economy.cancellation(engine.round_number).is_empty()):
		if engine._dealt != 4 or engine.player_hand.count() < 2 or engine.dealer_hand.count() < 2:
			return _bad("Mano incompleta.")
	if engine.state == BlackjackEngine.State.PLAYER_TURN and (engine.player_hand.total() >= 21 \
		or engine.dealer_hand.is_blackjack() or engine.dealer_revealed):
		return _bad("Turno de jugador incoherente.")
	if engine.state == BlackjackEngine.State.DEALER_TURN and (not engine.dealer_revealed \
		or engine.player_hand.is_bust() or engine.player_hand.is_blackjack() or engine.dealer_hand.is_blackjack()):
		return _bad("Turno de crupier incoherente.")
	if not playing and engine.round_number > 0:
		var returned: int = 0
		if economy == null:
			returned = BlackjackEngine.payout(engine.outcome, engine.last_bet)
		elif not economy.cancellation(engine.round_number).is_empty():
			var cancelled:=economy.cancellation(engine.round_number)
			if engine.outcome!=BlackjackEngine.Outcome.NONE or engine.last_return!=engine.last_bet or int(cancelled.wager)!=engine.last_bet \
				or (int(cancelled.dealer)==economy.dealer_index and int(cancelled.reserve)!=economy.reserve): return _bad("Reembolso de cancelación incoherente.")
			return {"engine":engine} if engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER] \
				and (engine.state!=BlackjackEngine.State.BETTING or engine.is_valid_bet(engine.selected_bet)) else _bad("Cancelación fuera de mesa recogida.")
		else:
			var receipt := economy.receipt
			if receipt.is_empty() or int(receipt.hand_id) != engine.round_number or int(receipt.outcome) != engine.outcome or int(receipt.wager) != engine.last_bet:
				return _bad("Falta la liquidación de run.")
			returned = int(receipt.returned)
		if not engine.dealer_revealed or engine.outcome != BlackjackEngine.compare_hands(engine.player_hand, engine.dealer_hand) \
			or engine.last_return != returned:
			return _bad("Resultado liquidado incoherente.")
	if engine.state == BlackjackEngine.State.BETTING and not dormant and not engine.is_valid_bet(engine.selected_bet):
		return _bad("Saldo insuficiente para apostar.")
	# A positive maximum below the minimum is still not a legal wager.
	if engine.state == BlackjackEngine.State.GAME_OVER and (engine.balance>=engine.minimum_bet() if economy==null else economy.normalize_bet(engine.selected_bet,engine.balance)>0):
		return _bad("Fin de partida incompatible con el saldo.")
	return {"engine": engine}


static func _matches_result(outcome: int, result: int) -> bool:
	if result == OrganWagerSystem.Result.NO_ORGAN:
		return true
	match outcome:
		BlackjackEngine.Outcome.PLAYER_WIN, BlackjackEngine.Outcome.BLACKJACK:
			return result == OrganWagerSystem.Result.WIN_COOLDOWN
		BlackjackEngine.Outcome.DEALER_WIN:
			return result == OrganWagerSystem.Result.LOST
		BlackjackEngine.Outcome.PUSH:
			return result in [OrganWagerSystem.Result.PUSH_AVAILABLE, OrganWagerSystem.Result.PUSH_LOST]
	return false


static func _card_ids(cards: Array[PlayingCard]) -> Array[int]:
	var ids: Array[int] = []
	for card: PlayingCard in cards:
		ids.append(card.id())
	return ids


static func _card(id: int) -> PlayingCard:
	return PlayingCard.new(id % 13 + 1, (id / 13) as PlayingCard.Suit)


static func _integer(value: Variant, minimum: int, maximum: int = 2147483647) -> bool:
	return (value is int or value is float) and is_finite(float(value)) \
		and float(value) == floorf(float(value)) and value >= minimum and value <= maximum


static func _bad(message: String) -> Dictionary:
	return {"error": message}
