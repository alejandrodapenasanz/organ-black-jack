class_name HandView
extends Control

var _views: Array[CardView] = []
var _round: int = -1
var _collected: bool = false
var _deal_tweens: Array[Tween] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_arrange)


func show_hand(hand: Hand, hide_second: bool, round_id: int) -> void:
	if _round != round_id or hand.count() < _views.size():
		_stop_deal_tweens()
		for view: CardView in _views:
			remove_child(view)
			view.queue_free()
		_views.clear()
		_round = round_id
		_collected = false
	# Engine hands remain available for the result; never rebuild retired visuals.
	if _collected:
		return
	for index: int in range(hand.count()):
		var added: bool = index >= _views.size()
		if added:
			var view := CardView.new()
			add_child(view)
			_views.append(view)
		_views[index].set_card(hand.card_at(index), hide_second and index == 1)
		if added:
			_views[index].modulate.a = 0.0
			var tween := create_tween()
			tween.tween_property(_views[index], "modulate:a", 1.0, 0.22)
			_deal_tweens.append(tween)
	_arrange()
	queue_redraw()


func release_cards() -> Array[CardView]:
	_stop_deal_tweens()
	var cards: Array[CardView] = _views.duplicate()
	_views.clear()
	_collected = true
	queue_redraw()
	return cards


func _stop_deal_tweens() -> void:
	for tween: Tween in _deal_tweens:
		if tween.is_valid():
			tween.kill()
	_deal_tweens.clear()


func _arrange() -> void:
	if _views.is_empty() or size.x <= 0.0 or size.y <= 12.0:
		return
	var count: int = _views.size()
	var card_height: float = minf(size.y - 12.0, 244.0)
	# Smaller overlapping cards keep even an eleven-card hand inside the table.
	var card_width: float = minf(card_height * 0.69, size.x / (1.0 + (count - 1) * 0.48))
	card_height = card_width / 0.69
	var spacing: float = minf(card_width + 18.0, (size.x - card_width) / maxi(1, count - 1))
	var row_width: float = card_width + spacing * (count - 1)
	for index: int in range(count):
		_views[index].size = Vector2(card_width, card_height)
		_views[index].position = Vector2((size.x - row_width) * 0.5 + spacing * index, (size.y - card_height) * 0.5)


func _draw() -> void:
	if not _views.is_empty():
		return
	var font: Font = ThemeDB.fallback_font
	var text: String = "ESPERANDO REPARTO"
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	draw_string(font, Vector2((size.x - width) * 0.5, size.y * 0.5 + 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("71847f"))
