class_name EncounterNotice
extends PanelContainer

var label:Label
var next:Button
var hold_seconds:float=.9
var _skip:bool=false

func _ready() -> void:
	z_index=25
	add_theme_stylebox_override("panel",OperatingTheme.plate("panel"))
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",14)
	add_child(column)
	label=Label.new()
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",34)
	column.add_child(label)
	next=Button.new()
	next.text="SEGUIR"
	next.custom_minimum_size.y=100
	next.add_theme_font_size_override("font_size",30)
	column.add_child(next)
	next.pressed.connect(func() -> void: _skip=true)
	hide()

func present(text:String) -> void:
	_skip=false
	label.text=text
	show()
	# No blink, shake or motion, including with reduced motion enabled.
	await get_tree().process_frame
	var elapsed:=0.0
	while elapsed<hold_seconds and not _skip:
		await get_tree().process_frame
		if get_tree().paused: continue
		elapsed+=get_process_delta_time()
	hide()
