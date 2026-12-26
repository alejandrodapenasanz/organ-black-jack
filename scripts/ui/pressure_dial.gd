class_name PressureDial
extends Control

var value: int = 0
var minimum: int = 0
var maximum: int = 100
var thresholds: Array[int] = []

func _ready() -> void:
	custom_minimum_size = Vector2(112,106)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func render(pressure: PressureSystem) -> void:
	value = pressure.value
	minimum = pressure.profile.minimum
	maximum = pressure.profile.maximum
	thresholds = pressure.profile.thresholds
	queue_redraw()

func _draw() -> void:
	var center := size * .5
	var radius := minf(size.x,size.y)*.42
	draw_circle(center,radius+3,Color("142525"))
	draw_arc(center,radius,PI*.75,PI*2.25,24,Color("819588"),3)
	for i: int in range(11):
		var angle := lerpf(PI*.75,PI*2.25,float(i)/10.0)
		var direction := Vector2(cos(angle),sin(angle))
		draw_line(center+direction*radius*.82,center+direction*radius,Color("819588"),2)
	for threshold: int in thresholds:
		var angle := lerpf(PI*.75,PI*2.25,float(threshold-minimum)/maxi(1,maximum-minimum))
		draw_circle(center+Vector2(cos(angle),sin(angle))*radius,3,Color("cbae71"))
	var angle := lerpf(PI*.75,PI*2.25,float(value-minimum)/maxi(1,maximum-minimum))
	draw_line(center,center+Vector2(cos(angle),sin(angle))*radius*.74,Color("d7bd87"),3)
	draw_circle(center,4,Color("d7bd87"))
