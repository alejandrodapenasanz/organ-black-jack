class_name WorldMarkerIcon
extends Control

var kind: WorldLocation.Kind = WorldLocation.Kind.FUTURE
var locked: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var ink := Color("c9ae77") if locked else Color("a0ccad")
	if locked:
		draw_arc(Vector2(24, 22), 12, PI, TAU, 9, ink, 5)
		draw_rect(Rect2(6, 22, 36, 27), ink, false, 4)
		draw_circle(Vector2(24, 34), 4, ink)
		draw_line(Vector2(24, 34), Vector2(24, 42), ink, 3)
	elif kind == WorldLocation.Kind.WORKSHOP:
		draw_rect(Rect2(19, 6, 12, 44), ink)
		draw_rect(Rect2(3, 22, 44, 12), ink)
	else:
		draw_rect(Rect2(4, 5, 29, 37), ink, false, 3)
		draw_rect(Rect2(15, 15, 29, 37), Color("182320"))
		draw_rect(Rect2(15, 15, 29, 37), ink, false, 3)
		draw_colored_polygon(PackedVector2Array([Vector2(29, 22),Vector2(37, 33),Vector2(29, 44),Vector2(21, 33)]), ink)
