class_name RunSession
extends RefCounted

enum Phase { LOBBY, INTRO, PLAYING, DECISION, LOST, EXTRACTED, COMPLETED, LEGACY }
var phase: Phase = Phase.LOBBY
var serial: int = 0
var config: RunCasinoConfig
var profile: PlayerProfile
var engine: BlackjackEngine
var organs: OrganWagerSystem
var risk: RunRiskOffer = RunRiskOffer.new()
var dealer_index: int = 0
var defeated: int = 0
var initial_units: int = 0
var collected_round: int = 0
var lost_organs: Array[Dictionary] = []
var retired_reserves: Array[int] = []
var introduced_reserves:Array[int]=[]
var summary: Dictionary = {}
var encounter: EncounterController
var saved_encounter: Variant = null # Decode staging only; never a second runtime state.
var last_error:String=""

func entry_definition(settings: RunCasinoConfig, index: int) -> EncounterDefinition:
	var dealer := settings.dealers[index]
	var definition := dealer.encounter_definition
	if dealer.critical_slot == &"": return definition
	# Resolve late, after any real loss/repurchase. Preview never mutates the
	# frozen run or selects an organ on the player's behalf.
	definition = definition.copy_definition()
	var unit := profile.equipment.unit_at(dealer.critical_slot)
	(definition.objective as LastOrganObjective).critical_id = unit.instance_id if unit != null and not unit.definition.is_basic else &"missing_equipped_eye"
	return definition

func entry_error(settings:RunCasinoConfig,index:int,available:int) -> String:
	if settings==null: return "Falta configuración del casino."
	var errors:=settings.validation_errors()
	if not errors.is_empty(): return "\n".join(errors)
	var definition:=entry_definition(settings,index)
	var reserve:=available if definition.objective is CollarObjective else settings.dealers[index].starting_chips*2
	return "\n".join(definition.objective.entry_errors(definition,profile,settings,available,reserve,phase==Phase.DECISION and index==dealer_index+1))

func attach(owner: PlayerProfile, table: BlackjackEngine, wager: OrganWagerSystem, legacy: bool) -> void:
	profile = owner
	engine = table
	organs = wager
	phase = Phase.LEGACY if legacy else Phase.LOBBY
	if encounter != null: encounter.disconnect_observers()
	encounter = null
	if not legacy:
		engine.balance = 0
		engine.selected_bet = 0

func can_start(legacy_confirmed: bool = false) -> bool:
	if organs == null or organs.hand_open or organs.committed != null or organs.selected_id != &"":
		return false
	if phase == Phase.LEGACY:
		return legacy_confirmed and engine.state in [BlackjackEngine.State.BETTING, BlackjackEngine.State.GAME_OVER]
	return phase in [Phase.LOBBY, Phase.LOST, Phase.EXTRACTED, Phase.COMPLETED]

func start(settings: RunCasinoConfig, legacy_confirmed: bool = false) -> bool:
	if not can_start(legacy_confirmed): return false
	last_error=entry_error(settings,0,settings.starting_chips*2 if settings!=null else 0)
	if not last_error.is_empty(): return false
	var initial_bank:=settings.starting_chips*2 if settings.dealers[0].encounter_definition.objective is CollarObjective else settings.dealers[0].starting_chips*2
	config = settings.copy_configuration()
	if config.casino_id!=&"casino_01":
		profile.world_progress_enabled=true
		profile.world_enabled=true
	config.dealers[0].encounter_definition = entry_definition(config, 0)
	serial += 1
	dealer_index = 0
	defeated = 0
	collected_round = 0
	initial_units = config.starting_chips * RunEconomy.SCALE
	lost_organs.clear()
	retired_reserves.clear()
	introduced_reserves.assign([initial_bank])
	summary.clear()
	organs.advance_encounter()
	var context := organs.encounter
	var probability := organs.push_keep_probability
	organs = OrganWagerSystem.new(profile.inventory, context, null, profile.equipment)
	organs.push_keep_probability = probability
	engine = BlackjackEngine.new()
	engine.balance = initial_units
	engine.economy = RunEconomy.new(config,initial_bank)
	engine.selected_bet = engine.economy.minimum()
	risk = RunRiskOffer.new()
	phase = Phase.INTRO
	_prepare_encounter()
	return true

func enter_table() -> bool:
	if phase != Phase.INTRO:
		return false
	if encounter == null or not encounter.enter(): return false
	phase = Phase.PLAYING
	consume_encounter_result()
	return true

func can_play() -> bool:
	return (phase == Phase.LEGACY or (phase == Phase.PLAYING and encounter != null and encounter.can_play())) \
		and risk.status != RunRiskOffer.Status.PENDING and (clock()==null or not clock().paused)

func begin_hand() -> bool:
	if phase != Phase.PLAYING or not can_play() or not encounter.can_begin_hand() or not organs.can_begin(engine.round_number + 1):
		return false
	if not encounter.objective.allows_wager(engine.selected_bet,encounter.public_state()): return false
	if clock()!=null and clock().mode==CollarObjective.ClockMode.RUNNING and clock().remaining_ms==0: return false
	if encounter.offer.status==EncounterOffer.Status.ACCEPTED:
		if not encounter.offer.eligible(encounter.phases.active().phase_id,encounter.pressure.value,encounter.condition_view(),encounter.point_facts):
			encounter.cancel_offer()
			return false
		if encounter.offer.definition.wager_units>0 and engine.selected_bet!=encounter.offer.definition.wager_units: return false
	# Preflight covers every supported payout, including a possible risk offer.
	var possible_multiplier:=2 if config.risk_probability>0 else encounter.effects.ordinary_win
	if not engine.economy.covers_hand(engine.selected_bet,engine.balance,possible_multiplier): return false
	if not engine.begin_hand():
		return false
	encounter.hand_modifier=encounter.effects.ordinary_win
	engine.economy.win_multiplier=encounter.hand_modifier
	organs.begin_hand(engine.round_number)
	risk.begin_hand(engine.round_number)
	var observed:=encounter.hand_started()
	assert(observed, "Validated hand must be observed exactly once.")
	return true

func after_collection() -> bool:
	# Presentation calls this only after result, organ sequence and cards have
	# finished. The token also protects recovery or repeated completion events.
	if phase != Phase.PLAYING or engine.state != BlackjackEngine.State.RESOLUTION \
			or organs.hand_open or organs.hand_id != engine.round_number \
			or collected_round >= engine.round_number:
		return false
	if encounter == null or not encounter.after_collection(): return false
	collected_round = engine.round_number
	if organs.last_result in [OrganWagerSystem.Result.LOST, OrganWagerSystem.Result.PUSH_LOST] \
			and organs.last_organ != null:
		lost_organs.append({"id": String(organs.last_organ.instance_id),
			"type": String(organs.last_organ.definition.type_id),
			"name": organs.last_organ.definition.display_name, "round": collected_round})
	if encounter.result == EncounterEvent.Result.VICTORY:
		defeated = dealer_index + 1
		phase = Phase.DECISION
		if defeated == 4:
			_extract(true)
	elif encounter.result == EncounterEvent.Result.DEFEAT:
		engine.next_hand()
		phase = Phase.LOST
		_finish(0)
	else:
		if not engine.next_hand(): engine.refresh_family_betting()
		encounter.advance_resolution()
		consume_encounter_result()
	if clock()!=null: clock().collected()
	return true

func consume_encounter_result() -> void:
	if phase!=Phase.PLAYING or encounter==null or encounter.result==EncounterEvent.Result.NONE: return
	encounter.finish()
	if encounter.result==EncounterEvent.Result.VICTORY:
		defeated=dealer_index+1
		phase=Phase.DECISION
		if defeated==4: _extract(true)
	else:
		phase=Phase.LOST
		_finish(0)

func cancel_unresolved() -> bool:
	if phase!=Phase.PLAYING or encounter.hand.stage!=HandTransaction.Stage.ACTIVE or not organs.hand_open: return false
	if not engine.cancel_unresolved(): return false
	var returned:=organs.cancel_unresolved(engine.round_number)
	var cancelled:=encounter.cancel_unresolved()
	assert(returned and cancelled)
	if risk.status==RunRiskOffer.Status.PENDING:
		risk.status=RunRiskOffer.Status.REJECTED
		encounter.observed_risk_status=int(risk.status)
	collected_round=engine.round_number
	if not engine.next_hand(): engine.refresh_family_betting()
	return true

func family_action_available(action:StringName) -> bool:
	return phase==Phase.PLAYING and encounter.can_play() and engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER] \
		and not organs.hand_open and organs.selected_id==&"" and not encounter.objective.action_cost(action,encounter.public_state()).is_empty()

func family_action(action:StringName) -> bool:
	if not family_action_available(action): return false
	var cost:=encounter.objective.action_cost(action,encounter.public_state())
	var available:int=profile.credits if cost.currency=="credits" else engine.balance
	var token:=String(encounter.encounter_id)+"/"+String(action)
	var paid:=engine.economy.record_payment(token,cost.currency,int(cost.amount),available,engine.round_number)
	if paid.is_empty(): return false
	# No signals or awaits between debit and objective receipt.
	if cost.currency=="credits": profile.credits=int(paid.after)
	else: engine.balance=int(paid.after)
	engine.refresh_family_betting()
	var completed:=encounter.objective.complete_action(action,paid)
	assert(completed)
	encounter.evaluate_objective()
	consume_encounter_result()
	return true

func continue_run() -> bool:
	if phase != Phase.DECISION or defeated != dealer_index + 1 or defeated >= 4 \
			or encounter == null or encounter.result != EncounterEvent.Result.VICTORY or organs.hand_open:
		return false
	last_error=entry_error(config,dealer_index+1,engine.balance)
	if not last_error.is_empty(): return false
	var next_goal:=config.dealers[dealer_index+1].encounter_definition.objective
	config.dealers[dealer_index+1].encounter_definition = entry_definition(config, dealer_index+1)
	var next_bank:=engine.balance if next_goal is CollarObjective else config.dealers[dealer_index+1].starting_chips*2
	dealer_index += 1
	# Unclaimed rival chips remain that rival's property. A non-bankruptcy
	# outcome never awards them implicitly when moving to another encounter.
	retired_reserves.append(engine.economy.reserve)
	# Engine/inventory signals may refresh the view synchronously. Publish the
	# destination phase before changing either model, never a fifth-rival choice.
	phase = Phase.INTRO
	organs.advance_encounter()
	engine.economy.reserve = next_bank
	introduced_reserves.append(next_bank)
	engine.economy.dealer_index = dealer_index
	engine.next_hand()
	_prepare_encounter()
	if engine.state == BlackjackEngine.State.GAME_OVER:
		# A residual victory can leave insufficient funds for the next rival.
		phase = Phase.LOST
		encounter.evaluate_objective()
		encounter.finish()
		_finish(0)
	else:
		phase = Phase.INTRO
	return true

func extract() -> bool:
	if phase != Phase.DECISION or defeated < 1 or defeated > 3:
		return false
	return _extract(false)

func estimated_credits() -> int:
	if engine == null or engine.economy == null:
		return 0
	return engine.economy.extraction_credits(engine.balance + engine.committed_bet, initial_units)

func _extract(boss: bool) -> bool:
	if not summary.is_empty():
		return false
	var earned := estimated_credits()
	profile.credits += earned
	phase = Phase.COMPLETED if boss else Phase.EXTRACTED
	_finish(earned)
	if config.content_id != &"":
		summary["first_clear_bonus"] = CasinoProgress.award_first_clear(profile, config, serial) if boss else 0
	return true

func _finish(earned: int) -> void:
	summary = {"run_id": serial, "initial_units": initial_units, "final_units": engine.balance,
		"net_units": engine.balance - initial_units, "credits": earned,
		"defeated": defeated, "phase": int(phase), "lost_organs": lost_organs.duplicate(true)}
	if config.content_id != &"": summary["first_clear_bonus"] = 0
	organs.advance_encounter()
	# Final funds exist only in the receipt. The terminal phase prevents any
	# further bet; start() always installs the configured initial capital.

func _prepare_encounter() -> void:
	if encounter != null:
		encounter.disconnect_observers()
	encounter = EncounterController.new()
	var dealer := config.dealers[dealer_index]
	var id := StringName("run_%d_dealer_%d" % [serial,dealer_index])
	var prepared:=encounter.prepare(id,dealer.dealer_id,dealer.encounter_definition,engine,organs)
	assert(prepared, "Valid encounter configuration required.")
	encounter.profile=profile
	encounter.hand_modifier=engine.economy.win_multiplier
	encounter.offers.bind(profile,engine)
	encounter.risk_offer = risk
	risk.decision_confirmed.connect(encounter.observe)
	encounter.objective.initialize(introduced_reserves[dealer_index])
	if clock()!=null: organs.push_keep_probability=0.5

func clock() -> CollarObjective:
	return encounter.objective as CollarObjective if encounter!=null else null

func automatic_wager() -> int:
	var timer:=clock()
	if timer==null or timer.paused or timer.wait_ms!=0 or phase!=Phase.PLAYING: return 0
	var amount:=timer.sudden_wager_units if timer.mode==CollarObjective.ClockMode.SUDDEN_DEATH else engine.last_bet
	if timer.mode!=CollarObjective.ClockMode.SUDDEN_DEATH and not engine.is_valid_bet(amount): amount=engine.minimum_bet()
	return amount if engine.is_valid_bet(amount) else 0

func advance_clock(milliseconds:int) -> Dictionary:
	var timer:=clock()
	if phase!=Phase.PLAYING or timer==null: return {}
	var action:=timer.advance(milliseconds,encounter.public_state())
	if action.has("timeout"):
		if engine.state==BlackjackEngine.State.RESOLUTION:
			organs.settle(engine.round_number,engine.outcome);encounter.observe()
			after_collection()
		else: cancel_unresolved()
		if phase==Phase.PLAYING:
			# Expired offers never carry deposits into the sudden-death wager.
			encounter.offers.finish();organs.select([])
			encounter.state=EncounterController.State.PLAYING
			encounter.resolution_open=false;encounter.point_facts.clear()
			timer.expire(encounter.public_state());encounter.evaluate_objective();consume_encounter_result()
	elif action.has("stand"):
		if risk.status==RunRiskOffer.Status.PENDING: risk.decide(engine,false)
		if not engine.stand(): return {}
	return action

func abandon_reopened_collar() -> bool:
	var timer:=clock()
	if phase!=Phase.PLAYING or timer==null or timer.first_hand==0 or timer._finished: return false
	if engine.state==BlackjackEngine.State.RESOLUTION:
		organs.settle(engine.round_number,engine.outcome);encounter.observe()
		# Record a confirmed organ loss before producing the defeat summary.
		if collected_round<engine.round_number:
			collected_round=engine.round_number
			if organs.last_result in [OrganWagerSystem.Result.LOST,OrganWagerSystem.Result.PUSH_LOST] and organs.last_organ!=null:
				lost_organs.append({"id":String(organs.last_organ.instance_id),"type":String(organs.last_organ.definition.type_id),"name":organs.last_organ.definition.display_name,"round":collected_round})
	else: cancel_unresolved()
	if timer._finished:
		# A confirmed terminal before close is authoritative; never undo it.
		consume_encounter_result()
		return true
	var abandoned:=timer.abandon()
	if not abandoned: return false
	encounter.evaluate_objective();consume_encounter_result()
	return true
