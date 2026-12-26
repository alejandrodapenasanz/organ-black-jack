class_name RunSaveCodec
extends RefCounted

const CONFIG_INTS: Array[String] = ["starting_chips", "minimum_bet", "maximum_bet", "bet_step", "credit_numerator", "chip_denominator"]
const RUN_INTS: Array[String] = ["serial", "dealer_index", "defeated", "initial_units", "collected_round"]
const LIMIT: int = RunCasinoConfig.MAX_AMOUNT * 10

static func encode(run: RunSession) -> Dictionary:
	var data := {"phase": int(run.phase), "config": {}, "economy": {},
		"risk": {"hand_id": run.risk.hand_id, "status": int(run.risk.status), "draws": run.risk.draws, "rng": str(run.risk.random.state)},
		"lost_organs": run.lost_organs.duplicate(true), "summary": run.summary.duplicate(true)}
	for key: String in RUN_INTS: data[key] = run.get(key)
	data.retired_reserves=Array(run.retired_reserves)
	data.introduced_reserves=Array(run.introduced_reserves)
	if run.encounter != null: data["encounter"] = EncounterSaveCodec.encode(run.encounter)
	if run.config != null:
		var settings: Dictionary = {"casino_id": String(run.config.casino_id), "display_name": run.config.display_name,
			"provisional_balance": run.config.provisional_balance, "risk_probability": run.config.risk_probability, "dealers": []}
		for key: String in CONFIG_INTS: settings[key] = run.config.get(key)
		if run.config.content_id != &"":
			settings["content_id"] = String(run.config.content_id)
			settings["first_clear_credits"] = run.config.first_clear_credits
			if run.config.casino_id!=&"casino_01":settings["completion_flag"]=String(run.config.completion_flag)
		for dealer: RunDealerDefinition in run.config.dealers:
			settings.dealers.append({"id": String(dealer.dealer_id), "name": dealer.display_name,
				"chips": dealer.starting_chips, "variant": dealer.visual_variant, "accent": dealer.accent.to_html(),
				"encounter": dealer.encounter_definition.snapshot()})
			if dealer.critical_slot != &"": settings.dealers[-1]["critical_slot"] = String(dealer.critical_slot)
		data.config = settings
		data.economy = {"reserve": run.engine.economy.reserve, "multiplier": run.engine.economy.win_multiplier,
			"receipt": run.engine.economy.receipt.duplicate(true),"family_payments":run.engine.economy.family_payments.duplicate(true),"cancellations":run.engine.economy.cancellations.duplicate(true)}
	return data

static func prepare(value: Variant) -> Dictionary:
	if not value is Dictionary or not SaveCodec._integer(value.get("phase"), 0, RunSession.Phase.LEGACY):
		return SaveCodec._bad("Estado de run inválido.")
	var run := RunSession.new()
	run.phase = int(value.phase) as RunSession.Phase
	run.saved_encounter = value.get("encounter")
	if value.has("encounter") and not value.encounter is Dictionary: return SaveCodec._bad("Encuentro guardado inválido.")
	for key: String in RUN_INTS:
		if not SaveCodec._integer(value.get(key), 0, LIMIT): return SaveCodec._bad("Contexto de run incompleto.")
		run.set(key, int(value[key]))
	if run.dealer_index > 3 or run.defeated > 4 or not value.get("summary") is Dictionary \
			or not value.get("lost_organs") is Array or not value.get("config") is Dictionary or not value.get("economy") is Dictionary:
		return SaveCodec._bad("Progresión de run inválida.")
	run.summary = value.summary.duplicate(true)
	if not value.get("retired_reserves",[]) is Array: return SaveCodec._bad("Reservas anteriores inválidas.")
	for amount:Variant in value.get("retired_reserves",[]):
		if not SaveCodec._integer(amount,0,LIMIT): return SaveCodec._bad("Reserva anterior fuera de límites.")
		run.retired_reserves.append(int(amount))
	if not value.has("retired_reserves"):
		for i:int in range(run.dealer_index): run.retired_reserves.append(0)
	if run.retired_reserves.size()!=run.dealer_index: return SaveCodec._bad("Historial de reservas incompleto.")
	if not run.summary.is_empty():
		for key: String in ["run_id", "initial_units", "final_units", "net_units", "credits", "defeated", "phase"]:
			if not SaveCodec._integer(run.summary.get(key), -LIMIT if key == "net_units" else 0, LIMIT * 1000):
				return SaveCodec._bad("Valor de recibo final inválido.")
			run.summary[key] = int(run.summary[key])
	for row: Variant in value.lost_organs:
		if not row is Dictionary or not row.get("id") is String or not row.get("type") is String \
				or not row.get("name") is String or not SaveCodec._integer(row.get("round"), 1, run.collected_round):
			return SaveCodec._bad("Historial de pérdidas inválido.")
		var loss: Dictionary = row.duplicate(true)
		loss.round = int(row.round)
		run.lost_organs.append(loss)
	if not run.summary.is_empty():
		# Validate the complete loss list before normalizing JSON number types.
		if not run.summary.get("lost_organs") is Array or JSON.stringify(run.summary.lost_organs) != JSON.stringify(value.lost_organs):
			return SaveCodec._bad("Pérdidas del resumen incoherentes.")
		run.summary.lost_organs = run.lost_organs.duplicate(true)
	if not value.get("risk") is Dictionary: return SaveCodec._bad("Falta la decisión de riesgo.")
	var risk: Dictionary = value.risk
	if not SaveCodec._integer(risk.get("hand_id"), 0) or not SaveCodec._integer(risk.get("status"), 0, 4) \
			or not SaveCodec._integer(risk.get("draws"), 0, int(risk.hand_id)) \
			or not risk.get("rng") is String or not risk.rng.is_valid_int() or str(risk.rng.to_int()) != risk.rng:
		return SaveCodec._bad("RNG o decisión de riesgo inválidos.")
	run.risk.hand_id = int(risk.hand_id)
	run.risk.status = int(risk.status) as RunRiskOffer.Status
	run.risk.draws = int(risk.draws)
	run.risk.random.state = risk.rng.to_int()
	if run.phase in [RunSession.Phase.LOBBY, RunSession.Phase.LEGACY]:
		if run.saved_encounter != null: return SaveCodec._bad("Encuentro activo fuera de run.")
		if not value.config.is_empty() or not value.economy.is_empty() or run.serial != 0 \
				or run.initial_units != 0 or run.dealer_index != 0 or run.defeated != 0 \
				or run.collected_round != 0 or not run.summary.is_empty() or not run.lost_organs.is_empty() \
				or run.risk.hand_id != 0 or run.risk.status != RunRiskOffer.Status.UNEVALUATED or run.risk.draws != 0:
			return SaveCodec._bad("Una mesa exterior no contiene economía de run.")
		return {"run": run, "economy": null, "dormant": run.phase == RunSession.Phase.LOBBY}
	var settings: Dictionary = value.config
	if not settings.get("casino_id") is String or not WorldLocation.valid_id(settings.casino_id) or not settings.get("display_name") is String \
			or not settings.get("provisional_balance") is bool or not settings.get("dealers") is Array or settings.dealers.size() != 4:
		return SaveCodec._bad("Configuración guardada de casino inválida.")
	# Only known, local presentation/rules assets can be restored. No resource
	# paths or executable classes are taken from JSON.
	var source:RunCasinoConfig=load("res://resources/runs/casino_01.tres") if settings.casino_id=="casino_01" else WorldCatalog.production().casino(StringName(settings.casino_id))
	if source==null:return SaveCodec._bad("Casino guardado sin contenido local.")
	var config:=source.copy_configuration()
	config.display_name = settings.display_name
	config.provisional_balance = settings.provisional_balance
	if settings.has("content_id"):
		var expected_content:="casino01_h10" if settings.casino_id=="casino_01" else String(source.content_id)
		if settings.content_id != expected_content or not SaveCodec._integer(settings.get("first_clear_credits"), 0, RunCasinoConfig.MAX_AMOUNT):
			return SaveCodec._bad("Contenido o bonus guardado inválido.")
		config.content_id = StringName(settings.content_id)
		config.first_clear_credits = int(settings.first_clear_credits)
	if settings.casino_id!="casino_01":
		if not settings.has("content_id") or settings.get("completion_flag")!=String(source.completion_flag):return SaveCodec._bad("Falta identidad de progreso del casino.")
	for key: String in CONFIG_INTS:
		if not SaveCodec._integer(settings.get(key), 1, RunCasinoConfig.MAX_AMOUNT): return SaveCodec._bad("Balance guardado inválido.")
		config.set(key, int(settings[key]))
	if not (settings.get("risk_probability") is int or settings.get("risk_probability") is float):
		return SaveCodec._bad("Probabilidad guardada inválida.")
	config.risk_probability = float(settings.risk_probability)
	for i: int in range(4):
		var row: Variant = settings.dealers[i]
		if not row is Dictionary or not row.get("id") is String or not row.get("name") is String \
				or not SaveCodec._integer(row.get("chips"), 1, RunCasinoConfig.MAX_AMOUNT) \
				or not SaveCodec._integer(row.get("variant"), 0, 3) or not row.get("accent") is String or not Color.html_is_valid(row.accent):
			return SaveCodec._bad("Crupier guardado inválido.")
		config.dealers[i].dealer_id = StringName(row.id)
		config.dealers[i].display_name = row.name
		config.dealers[i].starting_chips = int(row.chips)
		config.dealers[i].visual_variant = int(row.variant)
		config.dealers[i].accent = Color.html(row.accent)
		if row.has("critical_slot"):
			if row.critical_slot != "eye" or config.content_id == &"": return SaveCodec._bad("Selección crítica desconocida.")
			config.dealers[i].critical_slot = &"eye"
		if row.has("encounter"):
			config.dealers[i].encounter_definition = EncounterDefinition.restore(row.encounter)
			if config.dealers[i].encounter_definition == null: return SaveCodec._bad("Perfil de encuentro desconocido o inválido.")
	if not config.validation_errors().is_empty() or run.serial < 1 or run.initial_units != config.starting_chips * 2:
		return SaveCodec._bad("Contrato económico de run inválido.")
	run.config = config
	if not value.get("introduced_reserves",[]) is Array: return SaveCodec._bad("Capitales de rival inválidos.")
	if value.has("introduced_reserves"):
		for amount:Variant in value.introduced_reserves:
			if not SaveCodec._integer(amount,1,LIMIT): return SaveCodec._bad("Capital rival no financiable.")
			run.introduced_reserves.append(int(amount))
	else:
		for i:int in range(run.dealer_index+1): run.introduced_reserves.append(config.dealers[i].starting_chips*2)
	if run.introduced_reserves.size()!=run.dealer_index+1: return SaveCodec._bad("Historial de capitales incompleto.")
	var account: Dictionary = value.economy
	if not SaveCodec._integer(account.get("reserve"), 0, LIMIT) or not SaveCodec._integer(account.get("multiplier"), 1, 2) \
			or not account.get("receipt") is Dictionary:
		return SaveCodec._bad("Reserva o liquidación ausentes.")
	var economy := RunEconomy.new(config, int(account.reserve))
	economy.dealer_index = run.dealer_index
	economy.win_multiplier = int(account.multiplier)
	economy.receipt = account.receipt.duplicate(true)
	if not account.get("cancellations",[]) is Array: return SaveCodec._bad("Cancelaciones inválidas.")
	var last_cancelled:=0
	for row:Variant in account.get("cancellations",[]):
		if not row is Dictionary or not SaveCodec._integer(row.get("hand"),last_cancelled+1,run.collected_round) \
			or not SaveCodec._integer(row.get("wager"),1,LIMIT) or not SaveCodec._integer(row.get("reserve"),1,LIMIT) \
			or not SaveCodec._integer(row.get("dealer"),0,run.dealer_index) or int(row.wager)>int(row.reserve): return SaveCodec._bad("Recibo de cancelación inválido.")
		last_cancelled=int(row.hand);economy.cancellations.append(EncounterSaveCodec._numbers(row))
	if not account.get("family_payments",[]) is Array: return SaveCodec._bad("Pagos de familia inválidos.")
	var tokens:Array[String]=[]
	for item:Variant in account.get("family_payments",[]):
		if not item is Dictionary or not item.get("token") is String or item.token in tokens \
			or item.get("currency") not in ["chips","credits"]: return SaveCodec._bad("Recibo de acción duplicado o inválido.")
		for key:String in ["amount","before","after","hand","dealer"]:
			if not SaveCodec._integer(item.get(key),0,LIMIT): return SaveCodec._bad("Importe de pago inválido.")
		if int(item.amount)<=0 or int(item.before)-int(item.amount)!=int(item.after) or int(item.dealer)>run.dealer_index \
			or item.token!="run_%d_dealer_%d/pay_exit" % [run.serial,int(item.dealer)]: return SaveCodec._bad("Pago no conserva recursos.")
		var goal:=config.dealers[int(item.dealer)].encounter_definition.objective
		if not goal is PriceOfFreedomObjective or item.currency!=("credits" if goal.currency==PriceOfFreedomObjective.Currency.PERSISTENT_CREDITS else "chips"):
			return SaveCodec._bad("Pago sin familia o moneda de libertad.")
		tokens.append(item.token)
		economy.family_payments.append(EncounterSaveCodec._numbers(item))
	if not economy.receipt.is_empty():
		var receipt := economy.receipt
		for key: String in ["hand_id", "outcome", "wager", "reserve_before", "reserve_after", "returned", "multiplier", "dealer_index"]:
			if not SaveCodec._integer(receipt.get(key), 0, LIMIT): return SaveCodec._bad("Recibo económico inválido.")
			receipt[key] = int(receipt[key])
		if receipt.hand_id < 1 or receipt.outcome < 1 or receipt.outcome > 4 or receipt.multiplier not in [1, 2] \
				or receipt.dealer_index > run.dealer_index or receipt.wager < 1 or receipt.wager > receipt.reserve_before:
			return SaveCodec._bad("Recibo sin apuesta financiada.")
		var before := RunEconomy.new(config, int(receipt.reserve_before))
		if not receipt.get("capped") is bool or receipt.capped != RunEconomy.is_capped(int(receipt.outcome) as BlackjackEngine.Outcome, int(receipt.wager), int(receipt.reserve_before), int(receipt.multiplier)):
			return SaveCodec._bad("Límite de pago incoherente.")
		if not before.valid_bet(int(receipt.wager), int(receipt.wager)) \
				or receipt.returned != economy.expected_return(int(receipt.outcome) as BlackjackEngine.Outcome, int(receipt.wager), int(receipt.reserve_before), int(receipt.multiplier)) \
				or receipt.reserve_after != receipt.reserve_before + receipt.wager - receipt.returned:
			return SaveCodec._bad("Recibo no conserva fichas.")
	return {"run": run, "economy": economy, "dormant": false}

static func finish(run: RunSession, profile: PlayerProfile, engine: BlackjackEngine, organs: OrganWagerSystem) -> Dictionary:
	run.profile = profile
	run.engine = engine
	run.organs = organs
	if run.phase == RunSession.Phase.LEGACY: return {"run": run}
	if run.phase == RunSession.Phase.LOBBY:
		if engine.round_number != 0 or engine.balance != 0 or engine.selected_bet != 0 or organs.selected_id != &"":
			return SaveCodec._bad("Vestíbulo con fichas o mano activas.")
		return {"run": run}
	var expected_total := run.initial_units
	var entry_player:=run.initial_units
	for index:int in range(run.dealer_index+1):
		var goal:=run.config.dealers[index].encounter_definition.objective
		var expected_bank:=entry_player if goal is CollarObjective else run.config.dealers[index].starting_chips*2
		if run.introduced_reserves[index]!=expected_bank: return SaveCodec._bad("Capital de encuentro no corresponde a la política.")
		if not goal.economic_errors(run.config,entry_player,expected_bank).is_empty(): return SaveCodec._bad("Entrada económica imposible.")
		expected_total+=expected_bank
		if index<run.dealer_index:
			entry_player+=expected_bank-run.retired_reserves[index]
			for payment:Dictionary in engine.economy.family_payments:
				if int(payment.dealer)==index and payment.currency=="chips": entry_player-=int(payment.amount)
	for amount:int in run.retired_reserves: expected_total-=amount
	expected_total-=engine.economy.spent_units()
	if engine.balance + engine.committed_bet + engine.economy.reserve != expected_total:
		return SaveCodec._bad("Las fichas de run no se conservan.")
	for payment:Dictionary in engine.economy.family_payments:
		if int(payment.hand)>run.collected_round: return SaveCodec._bad("Pago anterior a la recogida de mano.")
	run._prepare_encounter()
	if run.saved_encounter == null: EncounterSaveCodec.migrate(run)
	else:
		var error := EncounterSaveCodec.restore(run,run.saved_encounter)
		if not error.is_empty():
			run.encounter.disconnect_observers()
			return SaveCodec._bad(error)
	run.saved_encounter = null
	var ready: bool = engine.state == BlackjackEngine.State.BETTING
	var resolved: bool = engine.state == BlackjackEngine.State.RESOLUTION
	var terminal: bool = run.phase in [RunSession.Phase.LOST, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED]
	if run.risk.hand_id != engine.round_number or run.collected_round > engine.round_number:
		return SaveCodec._bad("Tokens de run y mano no coinciden.")
	if run.risk.status == RunRiskOffer.Status.PENDING and (engine.state != BlackjackEngine.State.PLAYER_TURN \
			or engine.player_hand.total() < 15 or engine.player_hand.total() > 19 or run.phase != RunSession.Phase.PLAYING):
		return SaveCodec._bad("Oferta fuera de turno elegible.")
	var expected_multiplier:=2 if run.risk.status==RunRiskOffer.Status.ACCEPTED else run.encounter.hand_modifier
	if engine.economy.win_multiplier != expected_multiplier \
			or (run.risk.status != RunRiskOffer.Status.UNEVALUATED and run.risk.draws == 0):
		return SaveCodec._bad("Multiplicador sin aceptación.")
	match run.phase:
		RunSession.Phase.INTRO:
			if not ready or run.collected_round != engine.round_number: return SaveCodec._bad("Introducción fuera de apuestas.")
		RunSession.Phase.PLAYING:
			if (engine.state == BlackjackEngine.State.GAME_OVER and not run.encounter.objective.has_continuation(run.encounter.public_state())) or ((ready or engine.state==BlackjackEngine.State.GAME_OVER) and run.collected_round != engine.round_number) \
					or (not ready and engine.state!=BlackjackEngine.State.GAME_OVER and run.collected_round != engine.round_number - 1): return SaveCodec._bad("Mano no recogida o repetida.")
		RunSession.Phase.DECISION, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED:
			if (not resolved and not ready and engine.state!=BlackjackEngine.State.GAME_OVER) or run.encounter.result != EncounterEvent.Result.VICTORY or run.collected_round != engine.round_number \
					or run.defeated != run.dealer_index + 1: return SaveCodec._bad("Extracción sin rival derrotado y recogido.")
		RunSession.Phase.LOST:
			if run.encounter.result != EncounterEvent.Result.DEFEAT \
					or run.collected_round != engine.round_number: return SaveCodec._bad("Derrota inconsistente.")
	if run.phase in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.LOST] and run.defeated != run.dealer_index:
		return SaveCodec._bad("Contador de rivales inconsistente.")
	if (run.phase == RunSession.Phase.COMPLETED) != (run.defeated == 4): return SaveCodec._bad("Jefe sin cierre automático.")
	var receipt := engine.economy.receipt
	var expected_round := engine.round_number if ready or resolved or terminal or engine.state==BlackjackEngine.State.GAME_OVER else engine.round_number - 1
	expected_round=engine.economy.last_settled_before(expected_round)
	if (expected_round == 0) != receipt.is_empty() or (expected_round > 0 and int(receipt.hand_id) != expected_round):
		return SaveCodec._bad("Recibo no corresponde a la última mano.")
	if not receipt.is_empty() and int(receipt.dealer_index) == run.dealer_index and receipt.reserve_after != engine.economy.reserve:
		return SaveCodec._bad("Reserva distinta del recibo.")
	var ids: Dictionary = {}
	for row: Dictionary in run.lost_organs:
		if ids.has(row.id) or profile.inventory.find(StringName(row.id)) != null or not profile.definitions.has(StringName(row.type)):
			return SaveCodec._bad("Pérdida duplicada o todavía poseída.")
		ids[row.id] = true
	if terminal:
		var expected := {"run_id": run.serial, "initial_units": run.initial_units, "final_units": engine.balance,
			"net_units": engine.balance - run.initial_units, "credits": 0 if run.phase == RunSession.Phase.LOST else run.estimated_credits(),
			"defeated": run.defeated, "phase": int(run.phase), "lost_organs": run.lost_organs}
		if run.config.content_id != &"":
			if not SaveCodec._integer(run.summary.get("first_clear_bonus"), 0, RunCasinoConfig.MAX_AMOUNT):
				return SaveCodec._bad("Falta recibo de primera victoria.")
			var bonus := int(run.summary.first_clear_bonus)
			run.summary.first_clear_bonus = bonus
			if bonus > 0 and (run.phase != RunSession.Phase.COMPLETED or bonus != run.config.first_clear_credits):
				return SaveCodec._bad("Bonus sin primera victoria válida.")
			if run.phase == RunSession.Phase.COMPLETED:
				var clear: Dictionary = profile.casino_progress.get(String(run.config.casino_id), {})
				if clear.is_empty() or int(clear.run) > run.serial or (int(clear.run) == run.serial and int(clear.bonus) != bonus):
					return SaveCodec._bad("Victoria sin progreso permanente coherente.")
				if bonus > 0 and int(clear.run) != run.serial: return SaveCodec._bad("Bonus de una run anterior repetido.")
			expected["first_clear_bonus"] = bonus
		if run.summary != expected: return SaveCodec._bad("Recibo final o conversión incoherentes.")
	elif not run.summary.is_empty(): return SaveCodec._bad("Recompensa antes de terminar.")
	return {"run": run}
