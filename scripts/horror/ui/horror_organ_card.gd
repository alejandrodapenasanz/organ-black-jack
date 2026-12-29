class_name HorrorOrganCard
extends Control

## A Clash-Royale style organ card for the bottom bar: framed portrait, name,
## the power it gives when wagered and its level as pips.

signal pressed(slot: StringName)

const TIER_FRAME: Array[Color] = [Color("7a2a2c"), Color("4fa7a4"), Color("c08a3a"), Color("8f5cc2")]

var slot: StringName = &"eye"
var organ: HorrorOrgan
## Marked as the organ wagered this hand.
var wagered: bool = false
## Not interactive right now (e.g. dealer turn).
var locked: bool = false
var caption: String = ""
var _icon: HorrorOrganIcon
## Drawn above the portrait so tags and dimming are not hidden by it.
var _overlay: Control
var _shake: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(150, 236)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_icon = HorrorOrganIcon.new()
	add_child(_icon)
	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	_overlay.draw.connect(_draw_overlay)
	resized.connect(_layout)
	_layout()


func bind(slot_type: StringName, value: HorrorOrgan) -> void:
	slot = slot_type
	organ = value
	if _icon != null: _icon.show_organ(organ, slot)
	queue_redraw()


func queue_redraw_all() -> void:
	queue_redraw()
	if _overlay != null: _overlay.queue_redraw()


func flash_lost() -> void:
	_shake = 1.0
	var tween := create_tween()
	tween.tween_property(self, "_shake", 0.0, 0.6)
	tween.parallel().tween_method(func(_v: float) -> void: queue_redraw_all(), 0.0, 1.0, 0.6)


## The wagered organ comes back: a springy bounce.
func pop() -> void:
	pivot_offset = size * 0.5
	scale = Vector2(1.25, 1.25)
	var tween := create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2.ONE, 0.7)


func _layout() -> void:
	if _icon == null: return
	var w := size.x
	_icon.position = Vector2(w * 0.12, 40)
	_icon.size = Vector2(w * 0.76, w * 0.76)


func _gui_input(event: InputEvent) -> void:
	# Touch arrives as emulated mouse input on mobile, so one path is enough.
	var tap: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed
	if tap and not locked and Rect2(Vector2.ZERO, size).has_point(event.position):
		pressed.emit(slot)
		accept_event()


func _draw() -> void:
	var offset := Vector2(sin(Time.get_ticks_msec() * 0.07) * 6.0 * _shake, 0)
	var rect := Rect2(offset, size)
	var frame: Color = TIER_FRAME[organ.tier] if organ != null else Color("2a1414")
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("120809") if organ != null else Color("0b0606")
	bg.border_color = Color("e0303a") if wagered else frame
	bg.set_border_width_all(6 if wagered else 3)
	bg.set_corner_radius_all(14)
	bg.shadow_color = Color(0.85, 0.05, 0.08, 0.55) if wagered else Color(0, 0, 0, 0.6)
	bg.shadow_size = 14 if wagered else 6
	draw_style_box(bg, rect)
	var font := HorrorFonts.regular()
	var name_text: String = HorrorOrgan.TYPE_NAMES[slot]
	_center(font, name_text, offset.y + 30, 22, Color("e4d2b8") if organ != null else Color("5a3a36"), offset.x)
	if organ == null:
		_center(font, "ARRANCADO", size.y - 30, 18, Color("8a2a28"), offset.x)
		return
	if organ.tier > 0:
		_center(font, HorrorOrgan.tier_name(organ.tier), size.y - 58, 14, frame.lightened(0.3), offset.x)
	# Power badge: its name and one pip per level.
	var band := Rect2(Vector2(6, size.y - 52) + offset, Vector2(size.x - 12, 46))
	draw_rect(band, Color(0, 0, 0, 0.55))
	_center(font, HorrorRules.POWER_NAMES[slot], band.position.y + 20, 14, Color("ffcfb8") if wagered else Color("c9a890"), offset.x)
	var level := organ.power_level()
	for i: int in range(3):
		var pip := Vector2(size.x * 0.5 + (i - 1) * 20 + offset.x, band.position.y + 34)
		draw_circle(pip, 6, Color("1c0c0d"))
		if i < level: draw_circle(pip, 5, frame.lightened(0.35))


func _draw_overlay() -> void:
	if organ == null: return
	var font := HorrorFonts.regular()
	var offset := Vector2(sin(Time.get_ticks_msec() * 0.07) * 6.0 * _shake, 0)
	var canvas := _overlay
	if locked and not wagered:
		canvas.draw_rect(Rect2(offset + Vector2(3, 3), size - Vector2(6, 6)), Color(0, 0, 0, 0.45))
	if wagered:
		var tag := Rect2(Vector2(8, 44) + offset, Vector2(size.x - 16, 28))
		canvas.draw_rect(tag, Color(0.6, 0.02, 0.05, 0.9))
		_center_on(canvas, font, "EN JUEGO", tag.position.y + 21, 18, Color("ffd9d0"), offset.x)
	if not caption.is_empty():
		_center_on(canvas, font, caption, size.y * 0.5, 18, Color("e0c0a0"), offset.x)


func _center_on(canvas: CanvasItem, font: Font, text: String, baseline: float, font_size: int, color: Color, x_offset: float = 0.0) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string_outline(font, Vector2((size.x - width) * 0.5 + x_offset, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color.BLACK)
	canvas.draw_string(font, Vector2((size.x - width) * 0.5 + x_offset, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _center(font: Font, text: String, baseline: float, font_size: int, color: Color, x_offset: float = 0.0) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) * 0.5 + x_offset, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
