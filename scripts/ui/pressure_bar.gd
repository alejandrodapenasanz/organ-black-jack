class_name PressureBar
extends Control

var value:int=0
var displayed:float=0.0
var marks:Array[int]=[]
var _motion:Tween

func _ready() -> void:
	custom_minimum_size=Vector2(0,48)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func render(pressure:PressureSystem, discovered:Array[int], reduced:bool) -> void:
	marks=discovered.duplicate()
	var changed:=value!=pressure.value
	value=pressure.value
	if reduced:
		if _motion!=null and _motion.is_valid(): _motion.kill()
		_set_display(value)
	elif changed:
		if _motion!=null and _motion.is_valid(): _motion.kill()
		_motion=create_tween()
		_motion.tween_method(_set_display,displayed,float(value),.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	queue_redraw()

func _set_display(amount:float) -> void:
	displayed=amount
	queue_redraw()

func _draw() -> void:
	var track:=Rect2(2,3,maxf(0,size.x-4),25)
	draw_rect(track,Color("132521"))
	draw_rect(Rect2(track.position,Vector2(track.size.x*displayed/100.0,track.size.y)),Color("a2b68a"))
	draw_rect(track,Color("b4b8a0"),false,2)
	for i:int in range(1,10):
		var x:=track.position.x+track.size.x*i/10.0
		draw_line(Vector2(x,track.position.y),Vector2(x,track.end.y),Color("273c32"),1)
	for mark:int in marks:
		var x:=track.position.x+track.size.x*mark/100.0
		draw_line(Vector2(x,0),Vector2(x,33),Color("efcb86"),3)
		draw_string(ThemeDB.fallback_font,Vector2(clampf(x-13,0,size.x-30),47),str(mark),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("efcb86"))
