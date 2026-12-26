class_name CardView
extends Control

var card: PlayingCard
var face_down: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func set_card(value: PlayingCard, hidden_face: bool) -> void:
	card = value
	face_down = hidden_face
	queue_redraw()


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0:
		return
	if card == null and not face_down:
		return
	var scale_factor: float = size.x / 170.0
	var rect := Rect2(Vector2.ZERO, size)
	var shadow := StyleBoxFlat.new()
	shadow.bg_color = Color(0, 0, 0, 0.32)
	shadow.set_corner_radius_all(9)
	draw_style_box(shadow, Rect2(Vector2(3, 8) * scale_factor, size))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("263437") if face_down else Color("ded7c3")
	paper.border_color = Color("647272") if face_down else Color("f6edda")
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(9)
	draw_style_box(paper, rect)
	var inset: float = 10.0 * scale_factor
	var inner := Rect2(Vector2.ONE * inset, size - Vector2.ONE * inset * 2.0)
	var font: Font = ThemeDB.fallback_font
	if face_down:
		draw_rect(inner, Color("596360"), false, 1.5)
		for line: int in range(1, 9):
			var y: float = inner.position.y + inner.size.y * float(line) / 9.0
			draw_line(Vector2(inner.position.x, y), Vector2(inner.end.x, y), Color("354648"), 2)
		var center := size * 0.5
		var radius: float = 40.0 * scale_factor
		var diamond := PackedVector2Array([
			center + Vector2(0, -radius), center + Vector2(radius, 0),
			center + Vector2(0, radius), center + Vector2(-radius, 0), center + Vector2(0, -radius),
		])
		draw_polyline(diamond, Color("b49a64"), 2.5, true)
		_center_text(font, "OB", center.y + 9 * scale_factor, int(25 * scale_factor), Color("b49a64"))
		return
	var ink := Color("9d3f35") if card.is_red() else Color("263235")
	draw_rect(inner, Color("b7af9b"), false, 1)
	var rank_size: int = maxi(14, int(33 * scale_factor))
	draw_string(font, Vector2(18, 43) * scale_factor, card.rank_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, rank_size, ink)
	draw_string(font, Vector2(18, 72) * scale_factor, card.suit_symbol(), HORIZONTAL_ALIGNMENT_LEFT, -1, int(25 * scale_factor), ink)
	_center_text(font, card.suit_symbol(), size.y * 0.59, int(64 * scale_factor), ink)
	var bottom := card.rank_text() + " " + card.suit_symbol()
	var bottom_size: int = int(21 * scale_factor)
	var width: float = font.get_string_size(bottom, HORIZONTAL_ALIGNMENT_LEFT, -1, bottom_size).x
	draw_string(font, Vector2(size.x - inset - width - 5, size.y - inset - 8), bottom, HORIZONTAL_ALIGNMENT_LEFT, -1, bottom_size, ink)


func _center_text(font: Font, text: String, baseline: float, font_size: int, color: Color) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) * 0.5, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
