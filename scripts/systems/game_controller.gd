class_name GameController
extends Node

@export var table_path: NodePath = NodePath("../Interface/TableUI")
@export_range(0.0, 2.0) var deal_delay: float = 0.28
@export_range(0.0, 2.0) var dealer_delay: float = 0.55

var engine: BlackjackEngine
var busy: bool = false
var _table: TableUI


func _ready() -> void:
	_table = get_node_or_null(table_path) as TableUI
	if _table != null:
		_table.bet_requested.connect(request_bet)
		_table.deal_requested.connect(request_deal)
		_table.hit_requested.connect(request_hit)
		_table.stand_requested.connect(request_stand)
		_table.restart_requested.connect(request_restart)
	if engine == null:
		engine = BlackjackEngine.new()
	engine.changed.connect(_render)
	_render()


func request_bet(amount: int) -> void:
	if not busy:
		engine.select_bet(amount)


func request_deal() -> void:
	if busy or engine.state != BlackjackEngine.State.BETTING:
		return
	_set_busy(true)
	if not engine.begin_hand():
		_set_busy(false)
		return
	while engine.state == BlackjackEngine.State.DEALING:
		engine.deal_next_card()
		await _pause(deal_delay)
	await _finish_action()


func request_hit() -> void:
	if busy or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return
	_set_busy(true)
	engine.hit()
	await _pause(deal_delay)
	await _finish_action()


func request_stand() -> void:
	if busy or engine.state != BlackjackEngine.State.PLAYER_TURN:
		return
	_set_busy(true)
	engine.stand()
	await _finish_action()


func request_restart() -> void:
	if busy or engine.state != BlackjackEngine.State.GAME_OVER:
		return
	engine.changed.disconnect(_render)
	engine = BlackjackEngine.new()
	engine.changed.connect(_render)
	_render()


func _finish_action() -> void:
	if engine.state == BlackjackEngine.State.DEALER_TURN:
		await _pause(dealer_delay)
		while engine.state == BlackjackEngine.State.DEALER_TURN:
			engine.advance_dealer()
			await _pause(deal_delay if engine.state == BlackjackEngine.State.RESOLUTION else dealer_delay)
	if engine.state == BlackjackEngine.State.RESOLUTION:
		if _table != null:
			await _table.play_resolution(engine)
		# Post-hand routing belongs here, independently of the table animation.
		engine.next_hand()
	_set_busy(false)


func _pause(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.001)).timeout


func _set_busy(value: bool) -> void:
	busy = value
	_render()


func _render() -> void:
	if _table != null:
		_table.render(engine, busy)
