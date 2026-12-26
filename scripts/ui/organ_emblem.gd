class_name OrganEmblem
extends Control

var body_part: StringName=&"eye"
var accent:=Color("bdad8f")
var compact: bool=false
var instance_id: StringName=&""
var is_basic: bool=false

func _ready() -> void:
	custom_minimum_size=Vector2.ZERO if compact else Vector2(96,96)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func bind_unit(unit: OrganInstance) -> void:
	instance_id=unit.instance_id if unit!=null else &""
	if unit!=null:
		body_part=unit.definition.body_part
		is_basic=unit.definition.is_basic
		accent=Color("c5ad8a") if is_basic else Color("afc5bc")
	queue_redraw()

func _draw() -> void:
	if not compact:draw_style_box(OperatingTheme.plate("button"),Rect2(Vector2.ZERO,size))
	draw_set_transform(Vector2.ZERO,0,size/96.0)
	var c:=Vector2(48,48)
	match body_part:
		&"eye":
			if not is_basic:
				draw_circle(c,34,Color("253d36"))
				draw_arc(c,32,0,TAU,12,Color("bdb599"),4)
			draw_circle(c,24,accent)
			draw_circle(c,13,Color("366b6c"))
			draw_circle(c,6,Color("101611"))
			draw_circle(c+Vector2(-5,-6),3,Color("e3e7cf"))
		&"brain":
			for i: int in range(7):
				var p:=c+Vector2(cos(i*TAU/7)*17,sin(i*TAU/7)*14)
				draw_circle(p,12,accent)
				draw_arc(p,7,0,PI,8,Color("5b4940"),2)
		&"heart":
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,27),c+Vector2(-25,-3),c+Vector2(-20,-21),c+Vector2(-7,-23),c,c+Vector2(11,-23),c+Vector2(24,-14),c+Vector2(23,1)]),accent)
		&"arm",&"leg":
			draw_line(c+Vector2(-12,-26),c+Vector2(3,0),accent,15)
			draw_line(c+Vector2(3,0),c+Vector2(1,23),accent,12)
			draw_circle(c+Vector2(1,24),9,accent)
			if body_part==&"arm":
				for i: int in range(4):draw_line(c+Vector2(-7+i*5,21),c+Vector2(-8+i*6,33),accent,3)

