class_name TableUI
extends Control

signal bet_requested(amount: int)
signal deal_requested
signal hit_requested
signal stand_requested
signal restart_requested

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

var _selected_bet: int = BlackjackEngine.MIN_BET
var _state: BlackjackEngine.State = BlackjackEngine.State.BETTING
var _round: int = -1
var resolution_phase: ResolutionPhase = ResolutionPhase.NONE


func _ready() -> void:
	_build_theme()
	_minus.pressed.connect(func() -> void: bet_requested.emit(_selected_bet - BlackjackEngine.BET_STEP))
	_plus.pressed.connect(func() -> void: bet_requested.emit(_selected_bet + BlackjackEngine.BET_STEP))
	_primary.pressed.connect(_on_primary)
	_hit.pressed.connect(func() -> void: hit_requested.emit())
	_stand.pressed.connect(func() -> void: stand_requested.emit())
	_restart.pressed.connect(func() -> void: restart_requested.emit())
	resized.connect(_fit_margins)
	_fit_margins()


func render(engine: BlackjackEngine, busy: bool) -> void:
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
	_minus.disabled = busy or not betting or not engine.is_valid_bet(_selected_bet - BlackjackEngine.BET_STEP)
	_plus.disabled = busy or not betting or not engine.is_valid_bet(_selected_bet + BlackjackEngine.BET_STEP)
	_bet_value.text = str(_selected_bet if betting else engine.last_bet)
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
	if _game_over.visible:
		_final_balance.text = "%d FICHAS" % engine.balance
		_final_result.text = "%s\nNo tienes las 10 fichas de la apuesta mínima." % _result_title(engine)


func play_resolution(engine: BlackjackEngine) -> void:
	if resolution_phase != ResolutionPhase.NONE or engine.state != BlackjackEngine.State.RESOLUTION:
		return
	resolution_phase = ResolutionPhase.RESULT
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
	var count_seconds: float = minf(0.65, result_hold_seconds)
	result_tween.tween_method(_set_display_balance, float(before_hand), float(engine.balance), count_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	result_tween.tween_property(_net_change, "modulate:a", 1.0, minf(0.14, result_hold_seconds))
	result_tween.tween_property(_net_change, "position:y", 0.0, count_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	result_tween.tween_interval(result_hold_seconds)
	await result_tween.finished
	_set_display_balance(engine.balance)
	resolution_phase = ResolutionPhase.COLLECTING
	await _collect_cards()
	resolution_phase = ResolutionPhase.CLEARED
	_dealer_total.text = "—"
	_player_total.text = "—"


func _collect_cards() -> void:
	var cards: Array[CardView] = _dealer_cards.release_cards()
	cards.append_array(_player_cards.release_cards())
	if cards.is_empty():
		return
	var collection := create_tween().set_parallel(true)
	for index: int in range(cards.size()):
		var card: CardView = cards[index]
		card.reparent(_collection_layer, true)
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
	for card: CardView in cards:
		_collection_layer.remove_child(card)
		card.queue_free()
	_collection_layer.modulate.a = 1.0


func _move_collection_card(progress: float, card: CardView, start: Vector2, index: int) -> void:
	# Recompute the target while moving so a window resize cannot strand the stack.
	var target: Vector2 = _bet_value.get_global_rect().get_center() - _collection_layer.global_position
	target += Vector2(index % 3 - 1, index % 4 - 2) * 4.0
	card.position = (start * _collection_layer.size).lerp(target, progress) - card.pivot_offset


func _set_display_balance(value: float) -> void:
	_balance.text = "%03d" % roundi(value)


func _net_text(net: int) -> String:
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
	var side: int = maxi(48, int((size.x - 984.0) * 0.5))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)


func _build_theme() -> void:
	var palette := Theme.new()
	palette.default_font_size = 28
	palette.set_color("font_color", "Label", CREAM)
	palette.set_color("font_color", "Button", CREAM)
	palette.set_color("font_hover_color", "Button", Color("fff3d5"))
	palette.set_color("font_pressed_color", "Button", Color("fff3d5"))
	palette.set_color("font_disabled_color", "Button", Color("6c7775"))
	palette.set_font_size("font_size", "Button", 30)
	palette.set_stylebox("normal", "Button", _box(Color("223034"), Color("62716c")))
	palette.set_stylebox("hover", "Button", _box(Color("314145"), GOLD))
	palette.set_stylebox("pressed", "Button", _box(Color("152225"), GOLD))
	palette.set_stylebox("disabled", "Button", _box(Color("1b2528"), Color("344246")))
	var focus := _box(Color(0, 0, 0, 0), CREAM)
	focus.set_border_width_all(3)
	palette.set_stylebox("focus", "Button", focus)
	palette.set_stylebox("panel", "PanelContainer", _box(Color("172428"), Color("3f514f")))
	theme = palette
	for label: Label in [%DealerCaption, %PlayerCaption, %BalanceCaption, %Rules, %Footer, _round_label, _deck_info, _bet_caption]:
		label.add_theme_color_override("font_color", MUTED)
	for button: Button in [_primary, _restart]:
		button.add_theme_stylebox_override("normal", _box(GOLD, GOLD))
		button.add_theme_stylebox_override("hover", _box(Color("dec18a"), CREAM))
		button.add_theme_stylebox_override("pressed", _box(Color("ad8b52"), GOLD))
		button.add_theme_color_override("font_color", Color("152124"))
		button.add_theme_color_override("font_hover_color", Color("152124"))
		button.add_theme_color_override("font_pressed_color", Color("152124"))
	%Title.add_theme_color_override("font_color", GOLD)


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
