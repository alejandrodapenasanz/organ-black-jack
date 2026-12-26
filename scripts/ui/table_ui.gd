class_name TableUI
extends Control

signal bet_requested(amount: int)
signal deal_requested
signal hit_requested
signal stand_requested
signal restart_requested
signal organ_selection_requested(selected: bool)
signal organ_ability_requested
signal development_encounter_requested
signal organ_choice_requested(instance_id: StringName)
signal recovery_retry_requested
signal recovery_empty_requested

const CREAM := Color("e3ddcd")
const MUTED := Color("a2afaa")
const GOLD := Color("c7a66a")
const GREEN := Color("8cbaa1")
const RED := Color("d58c7b")

enum ResolutionPhase { NONE, RESULT, COLLECTING, CLEARED }

@export_range(0.1, 3.0) var result_hold_seconds: float = 1.0
@export_range(0.1, 1.0) var collection_seconds: float = 0.42
@export_range(0.05, 0.5) var collection_fade_seconds: float = 0.18

@onready var _margin: MarginContainer = %ContentMargin
@onready var _dealer_cards: HandView = %DealerCards
@onready var _player_cards: HandView = %PlayerCards
@onready var _balance: Label = %Balance
@onready var _round_label: Label = %RoundLabel
@onready var _dealer_total: Label = %DealerTotal
@onready var _player_total: Label = %PlayerTotal
@onready var _status: Label = %Status
@onready var _detail: Label = %Detail
@onready var _bet_value: Label = %BetValue
@onready var _bet_caption: Label = %BetCaption
@onready var _minus: Button = %DecreaseBet
@onready var _plus: Button = %IncreaseBet
@onready var _primary: Button = %PrimaryAction
@onready var _hit: Button = %Hit
@onready var _stand: Button = %Stand
@onready var _turn_actions: HBoxContainer = %TurnActions
@onready var _game_over: ColorRect = %GameOver
@onready var _final_balance: Label = %FinalBalance
@onready var _final_result: Label = %FinalResult
@onready var _restart: Button = %Restart
@onready var _deck_info: Label = %DeckInfo
@onready var _net_change: Label = %NetChange
@onready var _net_motion: Control = %NetChangeMotion
@onready var _collection_layer: Control = %CollectionLayer
@onready var _organ_panel: OrganPanel = %OrganPanel
@onready var _bet_panel: PanelContainer = $ContentMargin/Layout/BetPanel

var presentation: TablePresentation
var _sequence_overlay: Control
var _world_view: SubViewportContainer
var _world_area: Control
var _dealer_overlay: Label
var _player_overlay: Label
var _credits_hud: Label
var _stake_hud: Label
var _settings: PanelContainer
var _presentation_settings_path: String = ""
var preferences := PresentationPreferences.new()
var safe_area_override: Rect2
var _pause_overlay: PanelContainer
var _guide_hint: Button

var _selected_bet: int = BlackjackEngine.MIN_BET
var _animation_epoch:int=0
var _result_motion:Tween
var _collection_motion:Tween

func abort_hand_presentation(engine:BlackjackEngine) -> void:
	_animation_epoch+=1
	for motion:Tween in [_result_motion,_collection_motion]:
		if motion!=null and motion.is_valid():
			motion.kill();motion.finished.emit()
	if presentation!=null:
		presentation.sequences.cancel()
		if presentation._collection!=null and presentation._collection.is_valid(): presentation._collection.kill()
	for child:Node in _collection_layer.get_children():
		_collection_layer.remove_child(child);child.queue_free()
	_collection_layer.modulate.a=1
	_net_motion.hide()
	restore_presentation(engine,true)
var _state: BlackjackEngine.State = BlackjackEngine.State.BETTING
var _round: int = -1
var resolution_phase: ResolutionPhase = ResolutionPhase.NONE
var inventory_panel: InventoryPanel
var shop_panel: ShopPanel
var _recovery: PanelContainer
var _recovery_text: Label
var _recovery_empty: Button
var _recovery_cancel: Button
var _recovery_confirming: bool = false
var _recovery_message: String = ""
var run_panel: RunPanel
var encounter_hud: EncounterHUD
var encounter_offer_panel: EncounterOfferPanel
var encounter_notice: EncounterNotice
var _bet_increment: int = BlackjackEngine.BET_STEP
var casino_dialogue: Label
var casino_performance: CasinoPerformance = CasinoPerformance.new()
var _half_chips: bool = false
var _world_visible: bool = true


func _ready() -> void:
	_build_theme()
	encounter_offer_panel=EncounterOfferPanel.new()
	add_child(encounter_offer_panel)
	inventory_panel = InventoryPanel.new()
	inventory_panel.name = "InventoryPanel"
	add_child(inventory_panel)
	%InventoryAction.pressed.connect(inventory_panel.present)
	%GameOverInventory.pressed.connect(inventory_panel.present)
	shop_panel = ShopPanel.new()
	shop_panel.name = "ShopPanel"
	add_child(shop_panel)
	_build_recovery()
	_minus.pressed.connect(func() -> void: bet_requested.emit(_selected_bet - _bet_increment))
	_plus.pressed.connect(func() -> void: bet_requested.emit(_selected_bet + _bet_increment))
	_primary.pressed.connect(_on_primary)
	_hit.pressed.connect(func() -> void: hit_requested.emit())
	_stand.pressed.connect(func() -> void: stand_requested.emit())
	_restart.pressed.connect(func() -> void: restart_requested.emit())
	_organ_panel.selection_requested.connect(func(selected: bool) -> void: organ_selection_requested.emit(selected))
	_organ_panel.ability_requested.connect(func() -> void: organ_ability_requested.emit())
	_organ_panel.choice_requested.connect(func(id: StringName) -> void: organ_choice_requested.emit(id))
	%DevelopmentEncounter.pressed.connect(func() -> void: development_encounter_requested.emit())
	resized.connect(_fit_margins)
	_fit_margins()
	_setup_physical_table()
	run_panel = RunPanel.new()
	run_panel.name = "RunPanel"
	add_child(run_panel)
	move_child(run_panel, inventory_panel.get_index())
	encounter_hud = EncounterHUD.new()
	$ContentMargin/Layout.add_child(encounter_hud)
	$ContentMargin/Layout.move_child(encounter_hud,1)
	encounter_hud.add_theme_stylebox_override("panel",OperatingTheme.plate("panel"))
	encounter_notice=EncounterNotice.new()
	add_child(encounter_notice)
	_guide_hint = Button.new()
	_guide_hint.name = "ContextGuide"
	_guide_hint.custom_minimum_size.y = 132
	_guide_hint.add_theme_font_override("font", ThemeDB.fallback_font)
	_guide_hint.add_theme_font_size_override("font_size", 28)
	$ContentMargin/Layout.add_child(_guide_hint)
	$ContentMargin/Layout.move_child(_guide_hint, $ContentMargin/Layout/FooterRow.get_index())
	_guide_hint.pressed.connect(func() -> void: open_options(true))
	_fit_world.call_deferred()


func render_inventory(profile: PlayerProfile, editable: bool, busy: bool) -> void:
	inventory_panel.render(profile, editable)
	if _credits_hud!=null: _credits_hud.text="CRÉDITOS  %d" % profile.credits
	%InventoryAction.disabled = busy
	%GameOverInventory.disabled = busy
	%InventoryAction.text = "TALLER · ÓRGANOS" if editable else "INVENTARIO"
	%GameOverInventory.text = "TALLER · ÓRGANOS"
	if busy:
		inventory_panel.hide()
		shop_panel.hide()


func restore_presentation(engine: BlackjackEngine, collected: bool = false) -> void:
	_half_chips = engine.economy != null
	if collected or (engine.state in [BlackjackEngine.State.BETTING, BlackjackEngine.State.GAME_OVER] and engine.round_number > 0):
		for view: HandView in [_dealer_cards, _player_cards]:
			for card: CardView in view.release_cards():
				view.remove_child(card)
				card.queue_free()
		resolution_phase = ResolutionPhase.CLEARED
		_dealer_total.text = "—"
		_player_total.text = "—"
		if presentation != null:
			presentation.clear_cards()
			presentation._retired = true
			presentation.physical_organ.hide()
	_set_display_balance(engine.balance + engine.committed_bet)


func show_recovery(message: String, failed_write: bool) -> void:
	_recovery.visible = not message.is_empty()
	if _recovery_message != message:
		_recovery_confirming = false
	_recovery_message = message
	_recovery_text.text = "NO SE PUEDE ABRIR EL PERFIL\n\n" + message + "\n\nEl archivo se conserva. Puedes reintentar o cerrar la aplicación."
	if failed_write:
		_recovery_text.text = "NO SE PUDO GUARDAR\n\n" + message + "\n\nEl juego está detenido. Reintenta para conservar esta acción."
	_recovery_empty.visible = not failed_write
	_recovery_cancel.visible = _recovery_confirming
	_recovery_empty.text = "CONFIRMAR PERFIL VACÍO · SIN ÓRGANOS" if _recovery_confirming else "CREAR PERFIL VACÍO…"
	if _recovery_confirming:
		_recovery_text.text += "\n\nSe guardará una copia del original. Empezarás sin órganos especiales; no se recuperan piezas perdidas."


func _build_recovery() -> void:
	_recovery = PanelContainer.new()
	_recovery.name = "SaveRecovery"
	_recovery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_recovery)
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 64)
	_recovery.add_child(margin)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 30)
	margin.add_child(layout)
	_recovery_text = Label.new()
	_recovery_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_recovery_text)
	var retry := Button.new()
	retry.name = "RetrySave"
	retry.text = "REINTENTAR"
	retry.custom_minimum_size.y = 144
	retry.pressed.connect(func() -> void: recovery_retry_requested.emit())
	layout.add_child(retry)
	_recovery_empty = Button.new()
	_recovery_empty.name = "EmptyProfile"
	_recovery_empty.custom_minimum_size.y = 144
	_recovery_empty.add_theme_font_size_override("font_size", 25)
	_recovery_empty.pressed.connect(func() -> void:
		if _recovery_confirming:
			recovery_empty_requested.emit()
		else:
			_recovery_confirming = true
			show_recovery(_recovery_message, false))
	layout.add_child(_recovery_empty)
	_recovery_cancel = Button.new()
	_recovery_cancel.text = "CANCELAR"
	_recovery_cancel.custom_minimum_size.y = 144
	_recovery_cancel.pressed.connect(func() -> void:
		_recovery_confirming = false
		show_recovery(_recovery_message, false))
	layout.add_child(_recovery_cancel)
	_recovery.hide()


func render_organs(engine: BlackjackEngine, wager: OrganWagerSystem, ability: OrganAbilitySystem,
		unit: OrganInstance, busy: bool, show_development: bool) -> void:
	_organ_panel.render(engine, wager, ability, unit, busy)
	if presentation!=null: presentation.sync_organ(wager,unit)
	if presentation!=null: presentation.sync_ability(ability)
	# Reserve room for a full touch target when several organs can be chosen.
	# Single-organ hands keep their original card sizes and deal animation.
	var multiple: bool = _organ_panel.get_node("Layout/OrganChoice").visible
	for view: HandView in [_dealer_cards, _player_cards]:
		view.custom_minimum_size.y = 190 if multiple else 260
	for panel_path: String in ["ContentMargin/Layout/DealerPanel", "ContentMargin/Layout/PlayerPanel"]:
		get_node(panel_path).custom_minimum_size.y = 280 if multiple else 350
	var development: Button = %DevelopmentEncounter
	development.visible = show_development
	development.disabled = busy or engine.state != BlackjackEngine.State.BETTING
	%DealerCaption.text = "%02d   /   CRUPIER" % wager.encounter.current_id
	_round_label.text = "MESA 01   /   MANO %02d" % engine.round_number
	if _game_over.visible and wager.last_organ != null and wager.last_organ.state == OrganInstance.State.LOST:
		_final_result.text += "\nÓrgano perdido. Nueva partida no lo recupera."


func render(engine: BlackjackEngine, busy: bool) -> void:
	_half_chips = engine.economy != null
	_bet_increment = engine.bet_increment()
	if _round != engine.round_number:
		_round = engine.round_number
		resolution_phase = ResolutionPhase.NONE
		_net_motion.hide()
	_state = engine.state
	_selected_bet = engine.selected_bet
	if _state not in [BlackjackEngine.State.RESOLUTION, BlackjackEngine.State.GAME_OVER]:
		# Include the reserved stake so the result counter moves by the NET gain/loss.
		_set_display_balance(engine.balance + engine.committed_bet)
		_balance.add_theme_color_override("font_color", CREAM)
	if _state == BlackjackEngine.State.BETTING:
		_net_motion.hide()
	_round_label.text = "MESA 01   /   MANO %02d" % engine.round_number
	_deck_info.text = "%02d / 52 CARTAS" % engine.deck.remaining()
	_dealer_cards.show_hand(engine.dealer_hand, not engine.dealer_revealed, engine.round_number)
	_player_cards.show_hand(engine.player_hand, false, engine.round_number)
	_dealer_total.text = _hand_text(engine.dealer_hand, not engine.dealer_revealed)
	_player_total.text = _hand_text(engine.player_hand, false)
	if resolution_phase == ResolutionPhase.CLEARED:
		_dealer_total.text = "—"
		_player_total.text = "—"
	_player_total.add_theme_color_override("font_color", RED if engine.player_hand.is_bust() else CREAM)
	_dealer_total.add_theme_color_override("font_color", RED if engine.dealer_revealed and engine.dealer_hand.is_bust() else CREAM)
	var betting: bool = _state == BlackjackEngine.State.BETTING
	_minus.disabled = busy or not betting or not engine.is_valid_bet(_selected_bet - _bet_increment)
	_plus.disabled = busy or not betting or not engine.is_valid_bet(_selected_bet + _bet_increment)
	_bet_value.text = engine.format_chips(_selected_bet if betting else engine.last_bet)
	_bet_caption.text = "ELIGE TU APUESTA" if betting else "APUESTA COMPROMETIDA"
	if _state in [BlackjackEngine.State.RESOLUTION, BlackjackEngine.State.GAME_OVER]:
		_bet_caption.text = "APUESTA LIQUIDADA"
	_primary.visible = _state in [BlackjackEngine.State.BETTING, BlackjackEngine.State.DEALING]
	_primary.disabled = busy or _state == BlackjackEngine.State.DEALING
	_turn_actions.visible = _state in [BlackjackEngine.State.PLAYER_TURN, BlackjackEngine.State.DEALER_TURN]
	_hit.disabled = busy or _state != BlackjackEngine.State.PLAYER_TURN
	_stand.disabled = _hit.disabled
	_game_over.visible = _state == BlackjackEngine.State.GAME_OVER
	_restart.disabled = busy
	_update_status(engine, busy)
	if presentation!=null:
		presentation.render(engine)
		if presentation.sequences.active:
			_status.text="VISIÓN CIBERNÉTICA" if presentation.sequences.kind==&"ability" else "TRANSFIRIENDO IMPLANTE"
			_detail.text="La consulta no consume la carta." if presentation.sequences.kind==&"ability" else "Puedes omitir la animación."
		_dealer_overlay.text="CRUPIER  "+_dealer_total.text
		_player_overlay.text="TU MANO  "+_player_total.text
		var cleared: bool=engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER] or resolution_phase==ResolutionPhase.CLEARED
		presentation.dealer_display.set_reading("—" if cleared else _dealer_total.text)
		presentation.player_display.set_reading("—" if cleared else _player_total.text)
		_bet_panel.visible=betting
		_stake_hud.visible=not betting and _state!=BlackjackEngine.State.GAME_OVER
		_stake_hud.text="APUESTA\n%s" % engine.format_chips(engine.last_bet if _state==BlackjackEngine.State.RESOLUTION else engine.committed_bet)
		_fit_world.call_deferred()
	if _game_over.visible:
		_final_balance.text = "%s FICHAS" % engine.format_chips(engine.balance)
		_final_result.text = "%s\nNo tienes las 10 fichas de la apuesta mínima." % _result_title(engine)


func play_resolution(engine: BlackjackEngine) -> void:
	if resolution_phase != ResolutionPhase.NONE or engine.state != BlackjackEngine.State.RESOLUTION:
		return
	resolution_phase = ResolutionPhase.RESULT
	var epoch:=_animation_epoch
	if presentation!=null: presentation.result(engine)
	var net: int = engine.last_return - engine.last_bet
	var color: Color = _result_color(net)
	_net_change.text = _net_text(net)
	_net_change.add_theme_color_override("font_color", color)
	_balance.add_theme_color_override("font_color", color)
	_net_motion.show()
	_net_change.modulate.a = 0.0
	_net_change.position.y = 18.0
	var before_hand: int = engine.balance - net
	_set_display_balance(before_hand)
	var result_tween := create_tween().set_parallel(true)
	_result_motion=result_tween
	var count_seconds: float = minf(0.65, result_hold_seconds)
	result_tween.tween_method(_set_display_balance, float(before_hand), float(engine.balance), count_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	result_tween.tween_property(_net_change, "modulate:a", 1.0, minf(0.14, result_hold_seconds))
	result_tween.tween_property(_net_change, "position:y", 0.0, count_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	result_tween.tween_interval(result_hold_seconds)
	await result_tween.finished
	if epoch!=_animation_epoch: return
	_set_display_balance(engine.balance)
	if presentation!=null:await presentation.play_organ_resolution()
	if epoch!=_animation_epoch: return
	resolution_phase = ResolutionPhase.COLLECTING
	await _collect_cards()
	if epoch!=_animation_epoch: return
	resolution_phase = ResolutionPhase.CLEARED
	_dealer_total.text = "—"
	_player_total.text = "—"


func _collect_cards() -> void:
	var epoch:=_animation_epoch
	var physical_collection: Tween
	if presentation!=null: physical_collection=presentation.collect_cards(collection_seconds,collection_fade_seconds)
	var cards: Array[CardView] = _dealer_cards.release_cards()
	cards.append_array(_player_cards.release_cards())
	if cards.is_empty():
		return
	var collection := create_tween().set_parallel(true)
	_collection_motion=collection
	for index: int in range(cards.size()):
		var card: CardView = cards[index]
		card.reparent(_collection_layer, true)
		if presentation!=null: card.hide()
		card.modulate.a = 1.0
		card.pivot_offset = card.size * 0.5
		var start: Vector2 = (card.position + card.pivot_offset) / _collection_layer.size
		var delay: float = minf(index * 0.025, 0.12)
		collection.tween_method(_move_collection_card.bind(card, start, index), 0.0, 1.0, collection_seconds).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		collection.tween_property(card, "scale", Vector2.ONE * 0.8, collection_seconds).set_delay(delay)
		collection.tween_property(card, "rotation", float(index % 3 - 1) * 0.045, collection_seconds).set_delay(delay)
	collection.chain().tween_interval(0.08)
	collection.chain().tween_property(_collection_layer, "modulate:a", 0.0, collection_fade_seconds)
	await collection.finished
	if epoch!=_animation_epoch: return
	for card: CardView in cards:
		_collection_layer.remove_child(card)
		card.queue_free()
	_collection_layer.modulate.a = 1.0
	if physical_collection!=null and physical_collection.is_running(): await physical_collection.finished
	if _dealer_overlay!=null:
		_dealer_overlay.text="CRUPIER  —"
		_player_overlay.text="TU MANO  —"


func _move_collection_card(progress: float, card: CardView, start: Vector2, index: int) -> void:
	# Recompute the target while moving so a window resize cannot strand the stack.
	var target: Vector2 = _bet_value.get_global_rect().get_center() - _collection_layer.global_position
	target += Vector2(index % 3 - 1, index % 4 - 2) * 4.0
	card.position = (start * _collection_layer.size).lerp(target, progress) - card.pivot_offset


func _set_display_balance(value: float) -> void:
	_balance.text = RunEconomy.format_chips(roundi(value)) if _half_chips else "%03d" % roundi(value)


func _net_text(net: int) -> String:
	if _half_chips:
		return ("+" if net > 0 else "") + RunEconomy.format_chips(net)
	if net > 0:
		return "+%d" % net
	return "−%d" % -net if net < 0 else "0"


func _result_color(net: int) -> Color:
	return GREEN if net > 0 else (RED if net < 0 else GOLD)


func _update_status(engine: BlackjackEngine, busy: bool) -> void:
	_status.add_theme_color_override("font_color", CREAM)
	match engine.state:
		BlackjackEngine.State.BETTING:
			_status.text = "TODO EMPIEZA CON UNA APUESTA"
			_detail.text = "De 10 a 40 fichas · incrementos de 2"
			if engine.economy != null:
				_detail.text = "De %s a %s fichas · paso %s" % [engine.format_chips(engine.minimum_bet()), engine.format_chips(engine.maximum_bet()), engine.format_chips(engine.bet_increment())]
			if engine.economy != null:
				_detail.text += "\nGanancia limitada a la reserva: %s" % engine.format_chips(engine.economy.reserve)
				if engine.economy.residual():
					_detail.text = "ALL-IN DEL CRUPIER · apuesta obligatoria %s" % engine.format_chips(engine.selected_bet)
		BlackjackEngine.State.DEALING:
			_status.text = "REPARTIENDO"
			_detail.text = "Nueva baraja mezclada." if engine.reshuffled else "La suerte ya está sobre la mesa."
		BlackjackEngine.State.PLAYER_TURN:
			_status.text = "CARTA EN CAMINO" if busy else "TU TURNO"
			_detail.text = "Acércate a 21. Tú decides cuándo parar."
		BlackjackEngine.State.DEALER_TURN:
			_status.text = "TURNO DEL CRUPIER"
			_detail.text = "Pide hasta 16. Se planta con 17, también blando."
		BlackjackEngine.State.RESOLUTION, BlackjackEngine.State.GAME_OVER:
			_status.text = _result_title(engine)
			var profit: int = engine.last_return - engine.last_bet
			_status.add_theme_color_override("font_color", _result_color(profit))
			_detail.text = "%s · Cambio neto: %s fichas" % [_result_reason(engine), _net_text(profit)]
			if engine.economy != null and engine.economy.receipt.get("capped", false):
				_detail.text += " · limitado por reserva"


func _result_title(engine: BlackjackEngine) -> String:
	match engine.outcome:
		BlackjackEngine.Outcome.BLACKJACK: return "BLACKJACK"
		BlackjackEngine.Outcome.PUSH: return "PUSH"
		BlackjackEngine.Outcome.PLAYER_WIN: return "WIN"
		BlackjackEngine.Outcome.DEALER_WIN: return "LOSE"
	return ""


func _result_reason(engine: BlackjackEngine) -> String:
	match engine.outcome:
		BlackjackEngine.Outcome.BLACKJACK: return "Natural · Premio 3:2"
		BlackjackEngine.Outcome.PUSH: return "Empate"
		BlackjackEngine.Outcome.PLAYER_WIN:
			return "El crupier se pasa" if engine.dealer_hand.is_bust() else "Ganas la mano"
		BlackjackEngine.Outcome.DEALER_WIN:
			if engine.player_hand.is_bust():
				return "Te has pasado"
			return "Blackjack del crupier" if engine.dealer_hand.is_blackjack() else "Gana el crupier"
	return ""


func _hand_text(hand: Hand, hidden_card: bool) -> String:
	if hand.count() == 0:
		return "—"
	if hidden_card:
		return "%d + ?" % hand.card_at(0).value()
	if hand.is_blackjack():
		return "21 / BLACKJACK"
	return "%d%s" % [hand.total(), " / BLANDO" if hand.is_soft() else ""]


func _on_primary() -> void:
	if _state == BlackjackEngine.State.BETTING:
		deal_requested.emit()


func _fit_margins() -> void:
	var side: int = maxi(24, int((size.x - 1032.0) * 0.5))
	MobileSafeArea.apply_margins(self, _margin, Vector4(side,16,side,12), safe_area_override)


func _build_theme() -> void:
	theme=OperatingTheme.create()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for button: Button in [_primary,_restart]:
		button.add_theme_stylebox_override("normal",OperatingTheme.plate("active"))
		button.add_theme_stylebox_override("hover",OperatingTheme.plate("active",Color("fff1c5")))
		button.add_theme_stylebox_override("pressed",OperatingTheme.plate("button"))


func render_run(run: RunSession, defaults: RunCasinoConfig, busy: bool, can_workshop: bool) -> void:
	if casino_dialogue == null:
		casino_dialogue=Label.new()
		casino_dialogue.name="DealerDialogue"
		casino_dialogue.mouse_filter=Control.MOUSE_FILTER_IGNORE
		casino_dialogue.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		casino_dialogue.max_lines_visible=2
		casino_dialogue.add_theme_font_size_override("font_size",30)
		casino_dialogue.add_theme_color_override("font_color",Color("ccc3aa"))
		$ContentMargin/Layout.add_child(casino_dialogue)
		$ContentMargin/Layout.move_child(casino_dialogue,encounter_hud.get_index()+1)
	var performance_event:=casino_performance.sync(run)
	casino_dialogue.text=casino_performance.text
	casino_dialogue.visible=not casino_dialogue.text.is_empty()
	if performance_event and presentation != null: presentation.casino_event(casino_performance.category)
	encounter_hud.render(run.encounter if run != null else null,presentation!=null and presentation.room.camera.reduced_motion)
	if busy and (run==null or run.clock()==null): encounter_hud.family_action.disabled=true
	encounter_offer_panel.render(run.encounter if run!=null else null,busy)
	run_panel.render(run, defaults, busy, can_workshop)
	if _guide_hint != null:
		var controller := get_node_or_null("../../GameController") as GameController
		var next_topic := PlayerGuide.next_topic(preferences, PlayerGuide.context(controller))
		_guide_hint.visible = not next_topic.is_empty() and not busy and engine_allows_guide(controller)
		if not next_topic.is_empty(): _guide_hint.text = "CONSEJO · " + str(PlayerGuide.TOPICS[next_topic][0])
	if run!=null and run.clock()!=null and run.clock().paused:
		_status.text="EN PAUSA · REANUDAR ARRIBA"
	if presentation != null: presentation.render_run(run)
	if run == null: return
	if run.encounter!=null and run.engine.state==BlackjackEngine.State.BETTING:
		var goal:=run.encounter.objective
		var view:=run.encounter.public_state()
		_minus.disabled=_minus.disabled or not goal.allows_wager(run.engine.selected_bet-run.engine.bet_increment(),view,false)
		_plus.disabled=_plus.disabled or not goal.allows_wager(run.engine.selected_bet+run.engine.bet_increment(),view,false)
		_primary.disabled=_primary.disabled or not goal.allows_wager(run.engine.selected_bet,view)
	if run.encounter!=null and run.encounter.offer.status==EncounterOffer.Status.ACCEPTED and run.encounter.offer.definition.wager_units>0:
		_minus.disabled=true
		_plus.disabled=true
		_bet_caption.text="APUESTA DECISIVA FIJADA"
	if run.phase == RunSession.Phase.LEGACY:
		_round_label.text = "CASINO 01 · MESA HEREDADA · MANO %02d" % run.engine.round_number
		return
	_game_over.hide()
	if run.config != null:
		%Title.text = run.config.display_name
		_round_label.text = "%s · %d/4 · MANO %02d" % [run.config.dealers[run.dealer_index].display_name, run.dealer_index + 1, run.engine.round_number]
		_credits_hud.text = "CRÉDITOS %d  ·  EXTRACCIÓN EST. +%d" % [run.profile.credits, run.estimated_credits()]
		if run.risk.status == RunRiskOffer.Status.ACCEPTED and run.phase == RunSession.Phase.PLAYING \
				and run.engine.state != BlackjackEngine.State.BETTING:
			_detail.text += " · RIESGO ×2 ACEPTADO"
	else:
		%Title.text = defaults.display_name
		_round_label.text = "CASINO 01 · ESTACIÓN DE ACCESO"
	if run.phase not in [RunSession.Phase.PLAYING, RunSession.Phase.LEGACY]:
		restore_presentation(run.engine, true)
		_bet_panel.hide()
		_primary.hide()
		_turn_actions.hide()
		_stake_hud.hide()
		_status.text = "PREPARANDO ENFRENTAMIENTO" if run.phase == RunSession.Phase.INTRO else ""
		_detail.text = ""
	if run.phase in [RunSession.Phase.LOBBY, RunSession.Phase.LOST, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED]:
		_balance.text = "—"


func reset_run_presentation(engine: BlackjackEngine) -> void:
	_round = -1
	resolution_phase = ResolutionPhase.NONE
	_net_motion.hide()
	if presentation != null:
		presentation.clear_cards()
		presentation._round = -1
		presentation._state = -1
		presentation._organ_key = ""
		presentation._peek_key = ""
		presentation._resolved_round = -1
		presentation.physical_organ.hide()
		presentation.sequences.blood.hide()
		presentation.room.camera.reset()
	restore_presentation(engine, true)


func play_run_intro() -> void:
	run_panel.intro_motion()
	if presentation != null: presentation.room.camera.cue(SurgicalCamera.Pose.REVEAL)


func _box(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	return style


# H5 presentation adapter. Models remain owned and settled by GameController.
func _setup_physical_table() -> void:
	_world_area=Control.new()
	_world_area.name="WorldArea"
	_world_area.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_world_area.size_flags_vertical=Control.SIZE_EXPAND_FILL
	$ContentMargin/Layout.add_child(_world_area)
	$ContentMargin/Layout.move_child(_world_area,1)
	_world_view=SubViewportContainer.new()
	_world_view.name="RetroWorld"
	_world_view.stretch=true
	_world_view.stretch_shrink=RetroSettings.WORLD_SHRINK
	_world_view.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	_world_view.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_world_view)
	move_child(_world_view,1)
	var viewport:=SubViewport.new()
	viewport.name="WorldViewport"
	viewport.size=Vector2i(540,700)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	_world_view.add_child(viewport)
	var room: CasinoEnvironment=(load("res://scenes/visual/casino_01.tscn") as PackedScene).instantiate()
	viewport.add_child(room)
	presentation=TablePresentation.new()
	add_child(presentation)
	presentation.configure(room)
	_sequence_overlay=Control.new()
	_sequence_overlay.name="OrganCinematicLayer"
	_sequence_overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_sequence_overlay)
	move_child(_sequence_overlay,_world_view.get_index()+1)
	presentation.sequences=OrganSequencePlayer.new()
	presentation.add_child(presentation.sequences)
	presentation.sequences.configure(presentation,_sequence_overlay)
	$Background.color=Color("0a100e")
	for item: CanvasItem in [$ContentMargin/Layout/DealerPanel,$ContentMargin/Layout/PlayerPanel,$ContentMargin/Layout/Rules,$ContentMargin/Layout/HeaderLine,$ContentMargin/Layout/Header/Brand/Subtitle]:
		item.hide()
	$ContentMargin/Layout/Header.custom_minimum_size.y=96
	%Title.text="THE OPERATING ROOM"
	%Title.add_theme_font_override("font",load("res://assets/fonts/terminal.fnt"))
	%Title.add_theme_font_size_override("font_size",36)
	_round_label.add_theme_font_size_override("font_size",23)
	%Balance.add_theme_font_override("font",load("res://assets/fonts/terminal.fnt"))
	%Balance.add_theme_font_size_override("font_size",48)
	$ContentMargin/Layout/Header/Bank.custom_minimum_size.x=170
	_credits_hud=Label.new()
	_credits_hud.name="PermanentCredits"
	_credits_hud.add_theme_font_size_override("font_size",24)
	$ContentMargin/Layout/Header/Brand.add_child(_credits_hud)
	$ContentMargin/Layout/StatusLayout.custom_minimum_size.y=0
	$ContentMargin/Layout/StatusLayout.add_theme_constant_override("separation",2)
	_status.add_theme_font_override("font",load("res://assets/fonts/terminal.fnt"))
	_status.add_theme_font_size_override("font_size",52)
	_detail.add_theme_font_size_override("font_size",23)
	_bet_panel.custom_minimum_size.y=0
	_bet_panel.get_node("BetLayout").add_theme_constant_override("separation",0)
	_bet_caption.hide()
	_minus.custom_minimum_size=Vector2(132,132)
	_plus.custom_minimum_size=Vector2(132,132)
	_bet_value.add_theme_font_override("font",load("res://assets/fonts/terminal.fnt"))
	_bet_value.add_theme_font_size_override("font_size",50)
	$ContentMargin/Layout/Actions.custom_minimum_size.y=132
	for button: Button in [_primary,_hit,_stand]:
		button.custom_minimum_size.y=132
		button.add_theme_font_size_override("font_size",42)
	_organ_panel.add_theme_stylebox_override("panel",OperatingTheme.plate("panel"))
	_organ_panel.get_node("Layout/OrganDetail").add_theme_font_size_override("font_size",22)
	# Small bitmap glyphs lose strokes after mobile scaling; navigation and the
	# organ action use the same readable face as workshop controls.
	for button: Button in [%InventoryAction,%DevelopmentEncounter,_organ_panel.get_node("Layout/Header/OrganAction")]:
		button.add_theme_font_override("font",ThemeDB.fallback_font)
		button.add_theme_font_size_override("font_size",32)
	%DevelopmentEncounter.text="DEV →"
	%DevelopmentEncounter.custom_minimum_size=Vector2(152,132)
	%DevelopmentEncounter.tooltip_text="Simular siguiente crupier (desarrollo)."
	_deck_info.hide()
	var settings:=Button.new()
	settings.name="PresentationSettings"
	settings.text="AJUSTES"
	settings.custom_minimum_size=Vector2(210,132)
	settings.add_theme_font_size_override("font_size",30)
	$ContentMargin/Layout/FooterRow.add_child(settings)
	_build_presentation_settings()
	# Overlay the wager on the empty tabletop. Hiding it for the turn must not
	# resize the world and create an unintended camera jump during the deal.
	_bet_panel.reparent(self)
	move_child(_bet_panel,_margin.get_index()+1)
	_bet_panel.size=Vector2(440,156)
	settings.pressed.connect(func() -> void: open_options();presentation.sound("relay"))
	_world_area.resized.connect(_fit_world)
	_world_area.item_rect_changed.connect(_fit_world)
	# A wider window can move Layout inside the margin without resizing
	# WorldArea. Wait for that parent layout pass before aligning its sibling.
	_margin.sort_children.connect(_fit_world.call_deferred)
	_fit_world.call_deferred()
	for button: Button in [_primary,_hit,_stand,_minus,_plus,%InventoryAction]:
		button.pressed.connect(func() -> void: presentation.sound("relay"))
	inventory_panel.visibility_changed.connect(_panel_camera)
	shop_panel.visibility_changed.connect(_panel_camera)
	_settings.visibility_changed.connect(_panel_camera)
	inventory_panel.feedback_requested.connect(presentation.sound)
	shop_panel.feedback_requested.connect(presentation.sound)
	# The empty ContentMargin covers the world area for layout. Put OMITIR
	# above that sibling so real pointer/touch events reach it.
	move_child(_sequence_overlay,get_child_count()-1)
	$GameOver/Center/Panel/Layout/Title.text="GAME OVER"

func _fit_world() -> void:
	if _world_area==null or _world_view==null:return
	_world_view.position=_world_area.global_position-global_position
	_world_view.size=_world_area.size
	# At landscape sizes preserve the intended portrait composition centrally.
	var target_width: float=minf(_world_area.size.x,_world_area.size.y*.94)
	_world_view.size.x=target_width
	_world_view.position.x+=(_world_area.size.x-target_width)*.5
	if encounter_notice!=null:
		encounter_notice.position=_world_view.position+Vector2(16,_world_view.size.y*.62)
		encounter_notice.size=Vector2(maxf(100,_world_view.size.x-32),0)
	if _sequence_overlay!=null:
		_sequence_overlay.position=_world_view.position
		_sequence_overlay.size=_world_view.size
	_bet_panel.position=_world_view.position+Vector2((_world_view.size.x-_bet_panel.size.x)*.5,_world_view.size.y-_bet_panel.size.y-30)
	if _stake_hud!=null:
		# Long hands span the side of the table too. Move the stake into the
		# upper wall area so no rank or suit can be hidden behind its plate.
		var long_hand: bool=presentation.player_cards.size()>4 or presentation.dealer_cards.size()>4
		_stake_hud.position=_world_view.position+Vector2(14,14 if long_hand else _world_view.size.y*.81)
	if _dealer_overlay!=null:
		_dealer_overlay.position=_world_view.position+Vector2(_world_view.size.x*.5-150,_world_view.size.y*.71)
		_player_overlay.position=_world_view.position+Vector2(_world_view.size.x*.5-150,_world_view.size.y*.93)
		# Preserve the hidden labels as an internal UI contract, never duplicate
		# the physical meters over the table.
		_dealer_overlay.hide()
		_player_overlay.hide()

func _build_presentation_settings() -> void:
	var controller := get_node_or_null("../../GameController") as GameController
	if controller != null and controller.persistence_enabled:
		_presentation_settings_path = controller.save_path + ".presentation.cfg"
	preferences.load_from(_presentation_settings_path)
	var options := PresentationOptions.new()
	options.preferences = preferences
	_settings = options
	add_child(options)
	options.options_changed.connect(_apply_presentation_options)
	options.pause_requested.connect(func() -> void:
		options.hide()
		if controller != null: controller.request_pause())
	_apply_presentation_options()
	_build_pause_overlay(controller)
	# Totals remain crisp outside the low-resolution world, linked to original labels.
	for is_player: bool in [false,true]:
		var overlay:=Label.new()
		overlay.custom_minimum_size=Vector2(300,54)
		overlay.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		overlay.add_theme_stylebox_override("normal",OperatingTheme.plate("panel"))
		overlay.add_theme_font_override("font",ThemeDB.fallback_font)
		overlay.add_theme_font_size_override("font_size",32)
		overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(overlay)
		move_child(overlay,_world_view.get_index()+1)
		if is_player:_player_overlay=overlay
		else:_dealer_overlay=overlay
	_stake_hud=Label.new()
	_stake_hud.custom_minimum_size=Vector2(230,100)
	_stake_hud.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_stake_hud.add_theme_stylebox_override("normal",OperatingTheme.plate("panel"))
	_stake_hud.add_theme_font_size_override("font_size",32)
	_stake_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_stake_hud)
	move_child(_stake_hud,_world_view.get_index()+1)
	_stake_hud.hide()

func _save_presentation_options(reduced: bool, sound: bool) -> void:
	preferences.reduced_motion = reduced
	preferences.sound = sound
	preferences.save()
	_apply_presentation_options()


func _apply_presentation_options() -> void:
	presentation.room.camera.set_reduced(preferences.reduced_motion)
	presentation.room.dealer.reduced_motion = preferences.reduced_motion
	presentation.set_mix(preferences.ambience_volume, preferences.effects_volume)
	presentation.set_sound(preferences.sound)
	presentation.set_audio_visible(_world_visible)
	if DisplayServer.get_name() != "headless": Engine.max_fps = preferences.frame_limit


func engine_allows_guide(controller: GameController) -> bool:
	# Contextual invitations never cover a timed decision or mandatory offer.
	return controller != null and controller.engine != null and controller.engine.state == BlackjackEngine.State.BETTING \
		and (controller.run == null or controller.run.clock() == null) and not encounter_offer_panel.visible


func open_options(guide: bool = false, on_map: bool = false) -> void:
	var controller := get_node_or_null("../../GameController") as GameController
	var pause_button: Button = _settings.find_child("PauseGame", true, false)
	pause_button.disabled = controller == null or controller.run == null or controller.run.phase not in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.DECISION, RunSession.Phase.LEGACY]
	(_settings as PresentationOptions).present(PlayerGuide.context(controller, on_map), guide)


func _build_pause_overlay(controller: GameController) -> void:
	_pause_overlay = PanelContainer.new()
	_pause_overlay.name = "PauseOverlay"
	_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.theme = theme
	add_child(_pause_overlay)
	var margin := MarginContainer.new()
	_pause_overlay.add_child(margin)
	var fit := func() -> void: MobileSafeArea.apply_margins(_pause_overlay, margin, Vector4(48,48,48,48), safe_area_override)
	_pause_overlay.resized.connect(fit)
	fit.call()
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 32)
	margin.add_child(body)
	var label := Label.new()
	label.text = "EN PAUSA\nLa partida continuará al reanudar."
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 42)
	body.add_child(label)
	var resume := Button.new()
	resume.name = "ResumeGame"
	resume.text = "REANUDAR"
	resume.custom_minimum_size.y = 144
	body.add_child(resume)
	resume.pressed.connect(func() -> void:
		if controller != null: controller.request_pause())
	var options := Button.new()
	options.text = "AJUSTES Y REGLAS"
	options.custom_minimum_size.y = 144
	body.add_child(options)
	options.pressed.connect(open_options)
	_pause_overlay.hide()


func show_pause(paused: bool) -> void:
	if _pause_overlay != null: _pause_overlay.visible = paused


func _panel_camera() -> void:
	if presentation==null:return
	var overlay: bool=not _world_visible or inventory_panel.visible or shop_panel.visible or _settings.visible
	(_world_view.get_child(0) as SubViewport).render_target_update_mode=SubViewport.UPDATE_DISABLED if overlay else SubViewport.UPDATE_ALWAYS
	if overlay:
		presentation.sequences.cancel()
		presentation.room.camera.cue(SurgicalCamera.Pose.WORKSHOP)
	else:
		presentation.room.camera.reset()


func set_world_visible(value: bool) -> void:
	if value == _world_visible: return
	_world_visible = value
	_panel_camera()
	if presentation != null: presentation.set_audio_visible(value)
