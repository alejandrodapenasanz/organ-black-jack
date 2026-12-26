class_name GameController
extends Node

signal state_changed

@export var table_path: NodePath = NodePath("../Interface/TableUI")
@export_range(0.0, 2.0) var deal_delay: float = 0.28
@export_range(0.0, 2.0) var dealer_delay: float = 0.55
@export_range(0.0, 1.0) var push_keep_probability: float = 0.5
@export var development_controls: bool = true
@export var persistence_enabled: bool = false
@export var save_path: String = SaveStore.DEFAULT_PATH
@export var development_shop_controls: bool = false
@export var runs_enabled: bool = false
@export var world_enabled: bool = false
@export var world_progress_enabled: bool = false
@export var development_encounters: bool = false
@export var run_config: RunCasinoConfig = preload("res://resources/runs/casino_01.tres")
@export_range(0.0, 2.0) var intro_seconds: float = 0.8

var engine: BlackjackEngine
var organs: OrganWagerSystem
var profile: PlayerProfile
var shop: OrganShop
var ability: OrganAbilitySystem = OrganAbilitySystem.new()
var eye: OrganInstance # Compatibility reference for H2 review fixtures.
var busy: bool = false
var save_error: String = ""
var focused_organ_id: StringName = &""
var _table: TableUI
var _store: SaveStore
var _failed_write: bool = false
var run: RunSession
var _presenting_encounter: bool = false
var _action_epoch:int=0
var _clock_msec:int=-1
var _clock_updating:bool=false
var _clock_hud_msec:int=0
var _owns_pause:bool=false
var _ordinary_paused: bool = false


func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	_table = get_node_or_null(table_path) as TableUI
	if _table != null:
		_table.bet_requested.connect(request_bet)
		_table.deal_requested.connect(request_deal)
		_table.hit_requested.connect(request_hit)
		_table.stand_requested.connect(request_stand)
		_table.restart_requested.connect(request_restart)
		_table.organ_selection_requested.connect(request_organ_selection)
		_table.organ_choice_requested.connect(request_organ_choice)
		_table.organ_ability_requested.connect(request_organ_ability)
		_table.development_encounter_requested.connect(request_development_encounter)
		_table.inventory_panel.equip_requested.connect(request_equip)
		_table.inventory_panel.unequip_requested.connect(request_unequip)
		_table.inventory_panel.replacement_requested.connect(request_replacement)
		_table.inventory_panel.shop_requested.connect(request_shop_open)
		_table.shop_panel.selection_requested.connect(request_shop_selection)
		_table.shop_panel.confirmation_requested.connect(request_shop_confirmation)
		_table.shop_panel.back_requested.connect(request_shop_back)
		_table.shop_panel.development_requested.connect(request_development_shop)
		_table.recovery_retry_requested.connect(request_recovery_retry)
		_table.recovery_empty_requested.connect(request_recovery_empty)
		_table.run_panel.start_requested.connect(request_run_start)
		_table.run_panel.continue_requested.connect(request_run_continue)
		_table.run_panel.extract_requested.connect(request_run_extract)
		_table.run_panel.risk_requested.connect(request_risk)
		_table.run_panel.workshop_requested.connect(request_run_workshop)
		_table.encounter_offer_panel.decided.connect(request_encounter_decision)
		_table.encounter_offer_panel.cancelled.connect(request_encounter_cancel)
		_table.encounter_hud.family_action_requested.connect(request_family_action)
	if persistence_enabled:
		_store = SaveStore.new(save_path)
		_load_profile()
		return
	# Existing deterministic H2 fixtures inject their inventory/wager.
	if profile == null and organs != null:
		profile = PlayerProfile.new()
		profile.inventory = organs.inventory
		profile.bind_inventory()
		profile.equipment = OrganEquipment.new(profile.inventory)
		profile.replacements = OrganReplacementSystem.new(profile.inventory, profile.equipment, profile.definitions)
		for unit: OrganInstance in profile.inventory.units():
			if profile.equipment.unit_at(unit.definition.body_part) == null:
				profile.equipment.equip(unit.instance_id, unit.definition.body_part)
		organs.equipment = profile.equipment
	if profile == null:
		profile = PlayerProfile.create_initial()
	if engine == null:
		engine = BlackjackEngine.new()
	if organs == null:
		_start_organ_session(EncounterContext.new())
	if runs_enabled and run == null:
		run = RunSession.new()
		run.attach(profile, engine, organs, false)
	_bind_models()
	_render()


func request_bet(amount: int) -> void:
	if run!=null and run.encounter!=null and not run.encounter.objective.allows_wager(amount,run.encounter.public_state(),false): return
	if run!=null and run.encounter!=null and run.encounter.offer.status==EncounterOffer.Status.ACCEPTED \
		and run.encounter.offer.definition.wager_units>0: return
	if not _gameplay_blocked() and engine.select_bet(amount):
		_checkpoint()


func request_deal() -> void:
	_advance_clock_now()
	if _gameplay_blocked() or engine.state != BlackjackEngine.State.BETTING:
		return
	if not engine.is_valid_bet(engine.selected_bet) or not organs.can_begin(engine.round_number + 1):
		return
	_set_busy(true)
	var started: bool = run.begin_hand() if run != null and run.phase == RunSession.Phase.PLAYING else engine.begin_hand()
	if not started:
		_set_busy(false)
		return
	var committed: bool = organs.hand_open or organs.begin_hand(engine.round_number)
	assert(committed, "Commitment validated before starting.")
	ability.clear_reveal()
	if _checkpoint():
		await _resume_action()


func request_hit() -> void:
	_advance_clock_now()
	if _gameplay_blocked() or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return
	_set_busy(true)
	var epoch:=_action_epoch
	ability.clear_reveal()
	engine.hit()
	if not _checkpoint():
		return
	await _pause(deal_delay)
	if epoch!=_action_epoch: return
	await _finish_action()


func request_stand() -> void:
	_advance_clock_now()
	if _gameplay_blocked() or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return
	_set_busy(true)
	ability.clear_reveal()
	engine.stand()
	if _checkpoint():
		await _finish_action()


func request_restart() -> void:
	if run != null and run.phase != RunSession.Phase.LEGACY:
		return
	if busy or engine.state != BlackjackEngine.State.GAME_OVER:
		return
	engine.changed.disconnect(_render)
	var context := organs.encounter
	organs.advance_encounter()
	engine = BlackjackEngine.new()
	_start_organ_session(context)
	if run != null:
		run.attach(profile, engine, organs, true)
	engine.changed.connect(_render)
	_checkpoint()


func request_organ_choice(instance_id: StringName) -> void:
	if _gameplay_blocked() or organs.committed != null or organs.selected_id != &"":
		return
	if engine.state not in [BlackjackEngine.State.BETTING, BlackjackEngine.State.PLAYER_TURN]:
		return
	var unit := profile.inventory.find(instance_id)
	if unit == null or unit.definition.is_basic or profile.equipment.slot_of(instance_id) == &"":
		return
	focused_organ_id = instance_id
	_render()


func request_organ_selection(selected: bool) -> void:
	_advance_clock_now()
	var unit := displayed_organ()
	if _gameplay_blocked() or unit == null:
		return
	var changed: bool = false
	if engine.state == BlackjackEngine.State.BETTING:
		if selected == (organs.selected_id == unit.instance_id):
			return
		var ids: Array[StringName] = []
		if selected:
			ids.append(unit.instance_id)
		changed = organs.select(ids)
	elif selected:
		changed = organs.commit_during_turn(engine, unit.instance_id, busy)
	if changed and _checkpoint():
		await _play_organ_sequence(&"wager" if selected else &"return", unit)


func request_organ_ability() -> void:
	_advance_clock_now()
	if ability.activate(engine, organs, _gameplay_blocked()) != null:
		if _checkpoint():
			await _play_organ_sequence(&"ability", organs.committed, ability.revealed_card)


func _play_organ_sequence(sequence: StringName, unit: OrganInstance, card: PlayingCard=null) -> void:
	if _table == null or _table.presentation == null:
		return
	_set_busy(true)
	var epoch:=_action_epoch
	var player := _table.presentation.sequences
	player.play(sequence, unit, card)
	_render()
	while is_instance_valid(player) and player.active:
		await get_tree().process_frame
		if epoch!=_action_epoch: return
	_set_busy(false)


func can_manage_equipment() -> bool:
	if competitive_active(): return false
	return profile != null and engine != null and organs != null and not busy and not _owns_pause \
		and (engine.state in [BlackjackEngine.State.BETTING, BlackjackEngine.State.GAME_OVER] \
			or (run != null and run.phase in [RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED])) \
		and (run == null or run.phase not in [RunSession.Phase.INTRO, RunSession.Phase.DECISION] and run.risk.status != RunRiskOffer.Status.PENDING) \
		and (run==null or run.encounter==null or run.encounter.state!=EncounterController.State.SPECIAL_OFFER) \
		and organs.selected_id == &"" and organs.committed == null and not organs.hand_open


func request_equip(instance_id: StringName, slot: StringName) -> void:
	if can_manage_equipment() and profile.equipment.equip(instance_id, slot):
		focused_organ_id = instance_id
		_checkpoint()


func request_unequip(slot: StringName) -> void:
	if can_manage_equipment() and profile.equipment.unequip(slot):
		_checkpoint()


func request_replacement(slot: StringName) -> void:
	if not can_manage_equipment():
		return
	var unit := profile.replacements.request(slot)
	if unit != null:
		profile.progress.discover(unit.definition.type_id)
		_checkpoint()


func request_development_encounter() -> void:
	if run != null or not development_controls or not OS.is_debug_build() or busy \
		or engine.state != BlackjackEngine.State.BETTING:
		return
	if organs.advance_encounter():
		_checkpoint()


func request_shop_open() -> void:
	if not can_manage_equipment() or _table == null:
		return
	shop.cancel()
	_table.inventory_panel.hide()
	_table.shop_panel.present()


func request_shop_back() -> void:
	if shop != null:
		shop.cancel()
	if _table != null:
		_table.shop_panel.clear_confirmation()
		_table.shop_panel.hide()
		if not busy:
			_table.inventory_panel.present()


func request_shop_selection(type_id: StringName) -> void:
	if not can_manage_equipment() or shop == null:
		return
	var order := shop.prepare(type_id)
	if _table != null:
		_table.shop_panel.show_quote(order)


func request_shop_confirmation(token: int) -> void:
	if not can_manage_equipment() or shop == null:
		return
	var result := shop.confirm(token)
	if not result.has("error") and not _checkpoint():
		return # Retry only writes this completed state; never executes the buy again.
	if _table != null:
		_table.shop_panel.show_result(result)


func can_use_shop_development() -> bool:
	return development_shop_controls and OS.is_debug_build() \
		and (not persistence_enabled or save_path != SaveStore.DEFAULT_PATH)


func request_development_shop(action: StringName) -> void:
	if not can_use_shop_development() or not can_manage_equipment() or shop == null:
		return
	shop.cancel()
	if _table != null:
		_table.shop_panel.clear_confirmation()
	var changed: bool = false
	match action:
		&"credits": changed = shop.grant_development_credits(300)
		&"discover": changed = profile.progress.discover(&"cybernetic_eye")
		&"unlock": changed = profile.progress.unlock(&"cybernetic_eye")
	if changed:
		_checkpoint()


func displayed_organ() -> OrganInstance:
	if organs == null:
		return null
	if organs.committed != null:
		return organs.committed
	if engine.state == BlackjackEngine.State.RESOLUTION and organs.last_organ != null:
		return organs.last_organ
	if organs.selected_id != &"":
		return profile.inventory.find(organs.selected_id)
	var focused := profile.inventory.find(focused_organ_id)
	if focused != null and profile.equipment.slot_of(focused.instance_id) != &"" and not focused.definition.is_basic:
		return focused
	for slot: StringName in profile.equipment.slots():
		var unit := profile.equipment.unit_at(slot)
		if unit != null and not unit.definition.is_basic:
			focused_organ_id = unit.instance_id
			return unit
	# Preserve feedback without putting a lost unit back into the inventory.
	if organs.last_organ != null and organs.last_organ.state == OrganInstance.State.LOST:
		return organs.last_organ
	return null


func _start_organ_session(context: EncounterContext) -> void:
	organs = OrganWagerSystem.new(profile.inventory, context, null, profile.equipment)
	organs.push_keep_probability = push_keep_probability
	ability = OrganAbilitySystem.new()
	focused_organ_id = &""
	eye = profile.equipment.unit_at(&"eye")


func _bind_models() -> void:
	shop = OrganShop.new(profile)
	engine.changed.connect(_render)
	profile.inventory.changed.connect(_render)
	profile.equipment.changed.connect(_render)
	eye = profile.equipment.unit_at(&"eye")


func _resume_action() -> void:
	var epoch:=_action_epoch
	_set_busy(true)
	while engine.state == BlackjackEngine.State.DEALING:
		engine.deal_next_card()
		if not _checkpoint():
			return
		await _pause(deal_delay)
		if epoch!=_action_epoch: return
	await _finish_action()


func _finish_action() -> void:
	var epoch:=_action_epoch
	if engine.state == BlackjackEngine.State.DEALER_TURN:
		await _pause(dealer_delay)
		if epoch!=_action_epoch: return
		while engine.state == BlackjackEngine.State.DEALER_TURN:
			engine.advance_dealer()
			if not _checkpoint():
				return
			await _pause(deal_delay if engine.state == BlackjackEngine.State.RESOLUTION else dealer_delay)
			if epoch!=_action_epoch: return
	if engine.state == BlackjackEngine.State.RESOLUTION:
		if not _checkpoint():
			return
		if _table != null:
			await _table.play_resolution(engine)
		if epoch!=_action_epoch: return
		if run != null and run.phase != RunSession.Phase.LEGACY:
			run.after_collection()
		else:
			engine.next_hand()
		if not _checkpoint():
			return
	if run != null and run.phase == RunSession.Phase.PLAYING and run.risk.consider(engine):
		if not _checkpoint(): return
	await _present_encounter_events()
	if epoch!=_action_epoch: return
	if save_error.is_empty(): _set_busy(false)


func _checkpoint() -> bool:
	# Persist complete commands, never an intermediate engine.changed signal.
	# Both settlements precede every persisted RESOLUTION (natural/bust included).
	if engine.state == BlackjackEngine.State.RESOLUTION:
		organs.settle(engine.round_number, engine.outcome)
		ability.clear_reveal()
	if run != null and run.encounter != null: run.encounter.observe(ability,run.risk)
	if run!=null and run.clock()!=null: run.clock().sync(run.encounter.public_state())
	if world_enabled: profile.world_enabled = true
	if world_progress_enabled:profile.world_progress_enabled=true
	if persistence_enabled:
		save_error = _store.write(SaveCodec.encode(profile, engine, organs, ability, run))
		if not save_error.is_empty():
			_failed_write = true
			busy = true
			_render()
			return false
	_render()
	if not busy and not _presenting_encounter and _table!=null and run!=null and run.encounter!=null and run.encounter.presentation_pending():
		_set_busy(true)
		_present_and_release.call_deferred()
	return true

func _present_and_release() -> void:
	var epoch:=_action_epoch
	await _present_encounter_events()
	if epoch!=_action_epoch: return
	if save_error.is_empty(): _set_busy(false)

func _present_encounter_events() -> void:
	if _presenting_encounter or _table==null or run==null or run.encounter==null: return
	_presenting_encounter=true
	var encounter:=run.encounter
	while encounter==run.encounter and encounter.presentation_pending():
		var index:=encounter.notice_cursor
		await _table.encounter_notice.present(encounter.effects.notices[index])
		if not is_inside_tree() or encounter!=run.encounter: break
		encounter.acknowledge_notice(index)
		if not _checkpoint(): break
	_presenting_encounter=false


func _load_profile() -> void:
	busy = true
	var read := _store.read()
	if read.has("error"):
		_show_load_error(read.error)
		return
	if read.has("missing"):
		profile = PlayerProfile.create_initial()
		engine = BlackjackEngine.new()
		_start_organ_session(EncounterContext.new())
		if runs_enabled:
			run = RunSession.new()
			run.attach(profile, engine, organs, false)
	else:
		var decoded := SaveCodec.decode(read.data)
		if decoded.has("error"):
			_show_load_error(decoded.error)
			return
		if decoded.has("run") and decoded.run.config != null:
			for dealer: RunDealerDefinition in decoded.run.config.dealers:
				if dealer.encounter_definition.development_only and not can_use_encounter_development():
					_show_load_error("El perfil de encuentros DEV solo puede abrirse en su escena aislada.")
					return
		if decoded.migrated or (runs_enabled and int(decoded.source_version) < 3) \
				or (world_enabled and int(decoded.source_version) < 4) \
				or (int(decoded.source_version) < SaveCodec.VERSION and decoded.has("run") and decoded.run.encounter != null):
			var backup_error := _store.preserve_version(int(decoded.source_version))
			if not backup_error.is_empty():
				_show_load_error(backup_error)
				return
		profile = decoded.profile
		engine = decoded.engine
		organs = decoded.organs
		ability = decoded.ability
		if decoded.has("run"):
			run = decoded.run
			if run.abandon_reopened_collar(): ability.clear_reveal()
			runs_enabled = true
		elif runs_enabled:
			run = RunSession.new()
			run.attach(profile, engine, organs, true)
	save_error = ""
	_failed_write = false
	_bind_models()
	if not _checkpoint():
		return
	if _table != null:
		_table.restore_presentation(engine, _run_collected())
	if engine.state in [BlackjackEngine.State.DEALING, BlackjackEngine.State.DEALER_TURN, BlackjackEngine.State.RESOLUTION] \
			or (run != null and run.phase == RunSession.Phase.INTRO) \
			or (run != null and run.phase == RunSession.Phase.PLAYING and engine.state == BlackjackEngine.State.PLAYER_TURN):
		_resume_current.call_deferred()
	else:
		await _present_encounter_events()
		if save_error.is_empty(): _set_busy(false)


func _show_load_error(message: String) -> void:
	save_error = message
	_failed_write = false
	busy = true
	_render()


func request_recovery_retry() -> void:
	if save_error.is_empty():
		return
	if _failed_write:
		if _checkpoint():
			_failed_write = false
			_resume_current.call_deferred()
	else:
		_load_profile()


func request_recovery_empty() -> void:
	# Only emitted after the UI's explicit second confirmation.
	if save_error.is_empty() or _failed_write:
		return
	var error := _store.preserve_invalid()
	if not error.is_empty():
		_show_load_error(error)
		return
	var empty := PlayerProfile.new()
	empty.world_enabled = world_enabled
	var fresh := BlackjackEngine.new()
	var wager := OrganWagerSystem.new(empty.inventory, EncounterContext.new(), null, empty.equipment)
	var empty_run: RunSession
	if runs_enabled:
		empty_run = RunSession.new()
		empty_run.attach(empty, fresh, wager, false)
	error = _store.write(SaveCodec.encode(empty, fresh, wager, OrganAbilitySystem.new(), empty_run))
	if not error.is_empty():
		_show_load_error(error)
		return
	_load_profile()


func _pause(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.001),false).timeout


func _set_busy(value: bool) -> void:
	busy = value
	if value and shop != null:
		shop.cancel()
	_render()


func _render() -> void:
	if _table == null:
		state_changed.emit()
		return
	_table.show_pause(_ordinary_paused)
	_table.show_recovery(save_error, _failed_write)
	if engine == null or organs == null or profile == null:
		state_changed.emit()
		return
	_table.render(engine, _gameplay_blocked())
	_table.render_organs(engine, organs, ability, displayed_organ(), _gameplay_blocked(), run == null and development_controls and OS.is_debug_build())
	_table.render_inventory(profile, can_manage_equipment(), busy)
	if shop != null:
		var can_trade := can_manage_equipment()
		if not can_trade:
			shop.cancel()
			_table.shop_panel.hide()
		_table.shop_panel.render(profile, shop, can_trade, can_use_shop_development())
	_table.render_run(run, run_config, busy, can_manage_equipment())
	state_changed.emit()


func request_world_unlock(location: WorldLocation) -> String:
	if not world_enabled or not can_manage_equipment() or run == null \
			or run.phase in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.DECISION]:
		return "Desbloqueo disponible fuera de una run activa."
	var error := WorldUnlocks.purchase(profile, location)
	if not error.is_empty(): return error
	if not _checkpoint(): return save_error
	return ""


func _gameplay_blocked() -> bool:
	return competitive_active() or _owns_pause or busy or engine == null or (run != null and not run.can_play())

func competitive_active() -> bool:
	return profile != null and not profile.competitive.session.is_empty()


func _run_collected() -> bool:
	return run != null and run.phase not in [RunSession.Phase.PLAYING, RunSession.Phase.LEGACY]


func request_run_start(legacy_confirmed: bool = false) -> void:
	if competitive_active(): return
	if _ordinary_paused: return
	if busy or run == null or not run.can_start(legacy_confirmed): return
	for dealer: RunDealerDefinition in run_config.dealers:
		if dealer.encounter_definition.development_only and not can_use_encounter_development(): return
	var old_engine := engine
	if not run.start(run_config, legacy_confirmed):
		if _table!=null: _table.run_panel.detail.text=run.last_error
		return
	_set_busy(true)
	if old_engine.changed.is_connected(_render): old_engine.changed.disconnect(_render)
	engine = run.engine
	organs = run.organs
	ability = OrganAbilitySystem.new()
	focused_organ_id = &""
	eye = profile.equipment.unit_at(&"eye")
	engine.changed.connect(_render)
	if _table != null: _table.reset_run_presentation(engine)
	if _checkpoint(): await _run_intro()


func request_run_continue() -> void:
	if _ordinary_paused: return
	if busy or run == null: return
	if not run.continue_run():
		if _table!=null: _table.run_panel.detail.text=run.last_error+"\nPuedes extraer el beneficio de la run."
		return
	_set_busy(true)
	ability.clear_reveal()
	if _checkpoint(): await _resume_current()


func can_use_encounter_development() -> bool:
	return OS.is_debug_build() and development_encounters and persistence_enabled and save_path.begins_with("res://.godot/")


func request_encounter_pressure(delta: int, consume: bool = false) -> bool:
	if not can_use_encounter_development() or _gameplay_blocked() or run.encounter == null: return false
	var pressure := run.encounter.pressure
	var changed := pressure.consume(delta,pressure.last_command+1) if consume else pressure.adjust(delta,pressure.last_command+1)
	return _checkpoint() if changed else false


func request_encounter_phase() -> bool:
	if not can_use_encounter_development() or _gameplay_blocked() or run.encounter==null: return false
	var e := run.encounter
	return _checkpoint() if e.change_phase(e.phases.active().next_id) else false


func request_encounter_ability(active: bool = true) -> bool:
	if not can_use_encounter_development() or _gameplay_blocked() or run.encounter==null: return false
	var e := run.encounter
	var changed := e.activate_encounter_ability() if active else (e.encounter_ability.definition!=null and e.abilities.deactivate(e.encounter_ability.definition.ability_id,&"manual",e.pressure,e._apply_effects))
	return _checkpoint() if changed else false


func request_encounter_offer() -> bool:
	if not can_use_encounter_development() or _gameplay_blocked() or run.encounter==null: return false
	return _checkpoint() if run.encounter.present_offer() else false


func request_encounter_decision(accepted: bool) -> bool:
	if _ordinary_paused: return false
	_advance_clock_now()
	if run!=null and run.clock()!=null and run.clock().paused: return false
	if busy or run==null or run.encounter==null or not save_error.is_empty(): return false
	if not run.encounter.decide_offer(accepted): return false
	run.consume_encounter_result()
	return _checkpoint()


func request_encounter_cancel() -> bool:
	if _ordinary_paused: return false
	_advance_clock_now()
	if run!=null and run.clock()!=null and run.clock().paused: return false
	if busy or run==null or run.encounter==null or not save_error.is_empty(): return false
	if not run.encounter.cancel_offer(): return false
	run.consume_encounter_result()
	return _checkpoint()


func request_run_extract() -> void:
	if _ordinary_paused: return
	if busy or run == null or not run.extract(): return
	_set_busy(true)
	if _checkpoint(): _set_busy(false)


func request_family_action(action:StringName) -> void:
	if _ordinary_paused and action != &"toggle_pause": return
	if action==&"toggle_pause":
		request_collar_pause()
		return
	if busy or run==null or not save_error.is_empty() or not run.family_action_available(action): return
	_set_busy(true)
	if run.family_action(action):
		if not _checkpoint(): return
	_set_busy(false)

func request_risk(accepted: bool) -> void:
	if _ordinary_paused: return
	_advance_clock_now()
	if busy or run == null or run.phase != RunSession.Phase.PLAYING or run.risk.status != RunRiskOffer.Status.PENDING: return
	if run.clock()!=null and run.clock().paused: return
	var epoch:=_action_epoch
	_set_busy(true)
	ability.clear_reveal()
	if not run.risk.decide(engine, accepted):
		_set_busy(false)
		return
	if not _checkpoint(): return
	if accepted: await _pause(deal_delay)
	if epoch!=_action_epoch: return
	await _finish_action()


func request_run_workshop() -> void:
	if can_manage_equipment() and _table != null: _table.inventory_panel.present()


func _run_intro() -> void:
	_set_busy(true)
	if _table != null: _table.play_run_intro()
	await _pause(intro_seconds)
	if run != null and run.enter_table() and _checkpoint():
		await _present_encounter_events()
		if save_error.is_empty(): _set_busy(false)


func _resume_current() -> void:
	if run != null and run.phase == RunSession.Phase.INTRO:
		await _run_intro()
	elif run != null and run.phase not in [RunSession.Phase.PLAYING, RunSession.Phase.LEGACY]:
		_set_busy(false)
	elif engine.state in [BlackjackEngine.State.DEALING, BlackjackEngine.State.DEALER_TURN, BlackjackEngine.State.RESOLUTION] \
			or (run != null and engine.state == BlackjackEngine.State.PLAYER_TURN):
		await _resume_action()
	else:
		await _present_encounter_events()
		if save_error.is_empty(): _set_busy(false)

func _process(_delta:float) -> void:
	_advance_clock_now()

func _advance_clock_now() -> void:
	if _clock_updating: return
	var now:=Time.get_ticks_msec()
	var elapsed:=0 if _clock_msec<0 else maxi(0,now-_clock_msec)
	_clock_msec=now
	_advance_clock_elapsed(elapsed)

func _advance_clock_elapsed(elapsed:int) -> void:
	# One interval path for the monotonic clock and deterministic timeout tests.
	if _clock_updating or elapsed<0: return
	var now:=Time.get_ticks_msec()
	if run==null or run.clock()==null or run.phase!=RunSession.Phase.PLAYING or not save_error.is_empty(): return
	_clock_updating=true
	var timer:=run.clock()
	if not timer.paused and timer.mode==CollarObjective.ClockMode.RUNNING and elapsed>=timer.remaining_ms:
		_action_epoch+=1
		if _table!=null: _table.abort_hand_presentation(engine)
	var action:=run.advance_clock(elapsed)
	if action.has("timeout"):
		ability.clear_reveal();busy=false
		_checkpoint()
	elif action.has("stand"):
		_action_epoch+=1
		if _table!=null and _table.presentation!=null: _table.presentation.sequences.cancel()
		ability.clear_reveal();_set_busy(true)
		if _checkpoint(): _resume_current.call_deferred()
	elif action.has("deal") and not busy and run.can_play():
		var amount:=run.automatic_wager()
		if amount>0:
			organs.select([]);engine.select_bet(amount)
			request_deal()
	if _table!=null and now-_clock_hud_msec>=100:
		_clock_hud_msec=now;_table.encounter_hud.render_clock(timer)
	_clock_updating=false

func request_collar_pause(force_pause:bool=false) -> void:
	_advance_clock_now()
	if run==null or run.clock()==null or run.phase!=RunSession.Phase.PLAYING or run.clock().first_hand==0: return
	var timer:=run.clock()
	if force_pause and timer.paused: return
	timer.paused=true if force_pause else not timer.paused
	get_tree().paused=timer.paused;_owns_pause=timer.paused
	_clock_msec=Time.get_ticks_msec()
	_checkpoint()

func request_pause(force_pause: bool = false) -> void:
	if run != null and run.clock() != null and run.clock().first_hand > 0:
		request_collar_pause(force_pause)
		return
	if engine == null or not save_error.is_empty(): return
	if run != null and run.phase not in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.DECISION, RunSession.Phase.LEGACY]: return
	if force_pause and _ordinary_paused: return
	_ordinary_paused = true if force_pause else not _ordinary_paused
	_owns_pause = _ordinary_paused
	get_tree().paused = _ordinary_paused
	_clock_msec = Time.get_ticks_msec()
	_render()

func _notification(what:int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]: request_pause(true)

func _exit_tree() -> void:
	_action_epoch+=1
	if _owns_pause and get_tree()!=null: get_tree().paused=false
