class_name EncounterHUD
extends VBoxContainer

signal family_action_requested(action:StringName)

var objective_label: Label
var pressure_row: HBoxContainer
var bar: PressureBar
var pressure_label: Label
var phase_label: Label
var family_action:Button
var clock_label:Label
var _action:StringName=&"pay_exit"

func _draw() -> void:
	if has_theme_stylebox("panel"): draw_style_box(get_theme_stylebox("panel"),Rect2(Vector2(-10,-6),size+Vector2(20,12)))

func _notification(what:int) -> void:
	if what==NOTIFICATION_RESIZED: queue_redraw()

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation",2)
	objective_label = Label.new()
	objective_label.add_theme_font_size_override("font_size",26)
	objective_label.add_theme_color_override("font_color",Color("c7b37e"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(objective_label)
	pressure_row = HBoxContainer.new()
	add_child(pressure_row)
	pressure_label = Label.new()
	pressure_label.add_theme_font_size_override("font_size",34)
	pressure_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pressure_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pressure_row.add_child(pressure_label)
	bar=PressureBar.new()
	add_child(bar)
	phase_label=Label.new()
	phase_label.add_theme_font_size_override("font_size",26)
	phase_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(phase_label)
	family_action=Button.new()
	family_action.text="PAGAR Y SALIR"
	family_action.custom_minimum_size.y=132
	family_action.add_theme_font_size_override("font_size",32)
	family_action.pressed.connect(func() -> void: family_action_requested.emit(_action))
	add_child(family_action)
	family_action.hide()
	clock_label=Label.new();clock_label.add_theme_font_size_override("font_size",46);clock_label.add_theme_color_override("font_color",Color("e5bc78"))
	add_child(clock_label);clock_label.hide()
	hide()

func render(encounter: EncounterController, reduced:bool=false) -> void:
	visible = encounter != null and encounter.state != EncounterController.State.FINISHED
	if not visible: return
	var progress := encounter.objective.progress(encounter.public_state())
	var timer:=encounter.objective as CollarObjective
	_action=&"toggle_pause" if timer!=null else &"pay_exit"
	family_action.text="PAGAR Y SALIR"
	family_action.visible=encounter.objective.objective_id==&"price_of_freedom" and encounter.engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER]
	family_action.disabled=not encounter.can_play() or encounter.organs.selected_id!=&"" or encounter.objective.action_cost(&"pay_exit",encounter.public_state()).is_empty()
	clock_label.visible=timer!=null
	if timer!=null:
		family_action.visible=timer.first_hand>0;family_action.disabled=false
		render_clock(timer)
	objective_label.text = str(progress.title) + " · " + str(progress.get("text",""))
	# Tension (pressure) is internal only: it still drives thresholds and
	# phases, but the player never sees the counter.
	pressure_row.visible = false
	bar.visible = false
	phase_label.visible=encounter.definition.phases.size()>1 or not encounter.abilities.entries.is_empty()
	if phase_label.visible:
		phase_label.text="FASE · " + encounter.phases.active().display_name
		var active_count:=0
		for ability:EncounterAbility in encounter.abilities.entries:
			if ability.remaining>0: active_count+=1
		if active_count>0: phase_label.text+=" · HABILIDADES ACTIVAS %d" % active_count
		phase_label.modulate=Color("8ee6bd") if active_count>0 else Color.WHITE
	if pressure_row.visible:
		bar.render(encounter.pressure,encounter.queue.discovered,reduced)
		pressure_label.text = "PRESIÓN %d / 100" % encounter.pressure.value
		if encounter.engine.state==BlackjackEngine.State.RESOLUTION:
			var delta:=encounter.pressure.last_delta
			pressure_label.text+=" · %s%d ESTA MANO" % ["+" if delta>0 else "",delta]
			if encounter.objective.objective_id==&"bankruptcy":
				objective_label.text="EL CRUPIER ACUSA LA VICTORIA" if delta>0 else ("EL CRUPIER RECUPERA LA CALMA" if delta<0 else "SIN CAMBIO DE PRESIÓN")

func render_clock(timer:CollarObjective) -> void:
	if timer==null or clock_label==null: return
	var seconds:=(timer.remaining_ms+999)/1000
	clock_label.text="MUERTE SÚBITA" if timer.mode==CollarObjective.ClockMode.SUDDEN_DEATH else "%02d:%02d" % [seconds/60,seconds%60]
	if timer.decision_key!="": clock_label.text+=" · DECIDE %.1fs" % (timer.decision_ms/1000.0)
	elif timer.wait_ms>=0: clock_label.text+=" · REPARTO %.1fs" % (timer.wait_ms/1000.0)
	family_action.text="REANUDAR" if timer.paused else "PAUSAR"
