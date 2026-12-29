class_name HorrorHeart
extends Control

## Life gauge: a beating heart with the remaining HP inside. It fills with
## blood from the bottom up and beats faster as life runs out.

var hp: int = HorrorRules.MAX_HP
var max_hp: int = HorrorRules.MAX_HP
## Extra agitation fed from hidden tension (0..1). Only affects the beat.
var agitation: float = 0.0
var _shown_hp: float = HorrorRules.MAX_HP
var _clock: float = 0.0
var _hurt: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(190, 236)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_hp(value: int, animate: bool = true) -> void:
	if value < hp and animate: _hurt = 1.0
	hp = value
	if not animate: _shown_hp = value


func _process(delta: float) -> void:
	_clock += delta * (1.0 + 1.6 * (1.0 - float(hp) / max_hp) + agitation)
	_shown_hp = move_toward(_shown_hp, hp, delta * 60.0)
	_hurt = maxf(0.0, _hurt - delta * 1.5)
	queue_redraw()


func _draw() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("0d0506")
	bg.border_color = Color("5c1316").lerp(Color("ff2a2a"), _hurt)
	bg.set_border_width_all(3)
	bg.set_corner_radius_all(14)
	draw_style_box(bg, Rect2(Vector2.ZERO, size))
	var beat := pow(maxf(0.0, sin(_clock * 5.5)), 8.0)
	var scale_factor := minf(size.x, size.y - 40) / 110.0 * (1.0 + 0.06 * beat)
	var c := Vector2(size.x * 0.5, size.y * 0.47)
	var outline := _heart_shape(c, scale_factor)
	draw_colored_polygon(outline, Color("2a0608"))
	# Blood level.
	var ratio := clampf(_shown_hp / max_hp, 0.0, 1.0)
	var top := c.y + 44 * scale_factor
	var level := top - 92 * scale_factor * ratio
	var filled := PackedVector2Array()
	for p: Vector2 in _heart_shape(c, scale_factor * 0.9): filled.append(Vector2(p.x, maxf(p.y, level)))
	draw_colored_polygon(filled, Color("a3121b").lerp(Color("ff3b3b"), _hurt))
	draw_polyline(outline + PackedVector2Array([outline[0]]), Color("d8424a"), 3.0, true)
	# Vessels on top.
	draw_line(c + Vector2(-10, -42) * scale_factor, c + Vector2(-12, -58) * scale_factor, Color("7a1418"), 7 * scale_factor)
	draw_line(c + Vector2(10, -40) * scale_factor, c + Vector2(18, -56) * scale_factor, Color("7a1418"), 6 * scale_factor)
	var font := HorrorFonts.bold()
	var text := str(roundi(_shown_hp))
	var size_px := int(46 * scale_factor)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x
	draw_string_outline(font, Vector2(c.x - w * 0.5, c.y + 12 * scale_factor), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 8, Color("1a0203"))
	draw_string(font, Vector2(c.x - w * 0.5, c.y + 12 * scale_factor), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, Color("ffe6dc"))
	var label := "VIDA"
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string(font, Vector2((size.x - lw) * 0.5, size.y - 16), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("a8605a"))


func _heart_shape(c: Vector2, s: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i: int in range(48):
		var t := i * TAU / 48.0
		# Classic heart curve, flipped so the point faces down.
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
		points.append(c + Vector2(x, y) * 2.9 * s)
	return points
