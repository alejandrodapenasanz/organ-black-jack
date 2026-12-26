class_name OrganSequencePlayer
extends Node

## Commands and settlement are already saved before play(). This node only owns
## temporary visual transforms. Skip/cancel apply the same terminal presentation.
signal finished

var active: bool=false
var kind: StringName=&""
var progress: float=0
var duration: float=1
var played_count: int=0
var revealed_card_id: int=-1
var _presentation: TablePresentation
var _instrument: Node3D
var blood: Node3D
var _vision: ColorRect
var _caption: Label
var _skip: Button
var _card: CardVisual
var _elapsed: float=0
var _impact: bool=false
var _destination: Vector3

func configure(presentation: TablePresentation, overlay: Control) -> void:
	_presentation=presentation
	_instrument=Node3D.new()
	_instrument.name="ImplantForceps"
	presentation.room.add_child(_instrument)
	var metal:=SurgicalMesh.material(1,Color("c4cbb5"))
	var grip:=SurgicalMesh.material(3)
	SurgicalMesh.link(_instrument,Vector3(0,.20,.16),Vector3(0,.37,.90),.065,grip)
	for side: float in [-1,1]:
		SurgicalMesh.link(_instrument,Vector3(0,.20,.18),Vector3(side*.18,.10,.02),.027,metal)
		SurgicalMesh.link(_instrument,Vector3(side*.18,.10,.02),Vector3(side*.13,-.035,-.02),.021,metal)
	SurgicalMesh.bake_static(_instrument)
	_instrument.hide()
	blood=Node3D.new()
	blood.name="LocalizedTrayStain"
	presentation.room.eye_tray.add_child(blood)
	var stain:=StandardMaterial3D.new()
	stain.albedo_color=Color("4f1714")
	stain.roughness=.7
	for i: int in range(4):
		var drop:=SurgicalMesh.cylinder(blood,Vector3((i-1.5)*.042,.030,.12+sin(i*2.0)*.03),.065-i*.008,.002,stain,9)
		drop.scale.z=.65
	SurgicalMesh.bake_static(blood)
	blood.hide()
	_vision=ColorRect.new()
	_vision.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vision.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var shader:=ShaderMaterial.new()
	shader.shader=load("res://assets/shaders/cyber_vision.gdshader")
	_vision.material=shader
	overlay.add_child(_vision)
	_vision.hide()
	_caption=Label.new()
	_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_override("font",ThemeDB.fallback_font)
	_caption.add_theme_font_size_override("font_size",32)
	_caption.add_theme_color_override("font_color",Color("b5efcd"))
	_caption.add_theme_stylebox_override("normal",OperatingTheme.plate("panel"))
	_caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_child(_caption)
	_caption.hide()
	_skip=Button.new()
	_skip.text="OMITIR"
	_skip.name="SkipOrganSequence"
	_skip.custom_minimum_size=Vector2(210,108)
	_skip.add_theme_font_override("font",ThemeDB.fallback_font)
	_skip.add_theme_font_size_override("font_size",30)
	_skip.pressed.connect(finish)
	overlay.add_child(_skip)
	_skip.hide()
	overlay.resized.connect(func() -> void:
		_skip.position=Vector2(overlay.size.x-222,12)
		_caption.position=Vector2(12,overlay.size.y*.70)
		_caption.size=Vector2(overlay.size.x-24,92))
	set_process(false)

func play(sequence: StringName, unit: OrganInstance, card: PlayingCard=null) -> void:
	if active or unit==null:return
	if sequence==&"ability" and card==null:return
	kind=sequence
	active=true
	played_count+=1
	_elapsed=0
	progress=0
	_impact=false
	duration=1.35 if kind==&"wager" else (1.8 if kind==&"ability" else .75)
	if _presentation.room.camera.reduced_motion:duration*=.65
	var organ:=_presentation.physical_organ
	organ.bind_unit(unit)
	organ.show()
	organ.position=Vector3(0,.20,0)
	_destination=organ.global_position
	_presentation.room.camera.reset()
	_skip.show()
	_caption.text="VISIÓN CIBERNÉTICA · PRÓXIMA CARTA" if kind==&"ability" else ("IMPLANTE PERDIDO" if kind==&"loss" else ("IMPLANTE CONSERVADO" if kind==&"keep" else "TRANSFERENCIA DE IMPLANTE"))
	_caption.show()
	if kind==&"ability":
		revealed_card_id=card.id()
		_card=CardVisual.new()
		_presentation.room.add_child(_card)
		_card.set_card(card,false)
		_card.position=Vector3(0,1.85,1.45)
		_card.rotation.x=1.0
		_card.scale=Vector3.ONE*1.75
		_vision.show()
		_presentation.sound("servo")
	else:
		_instrument.show()
		if kind==&"wager":blood.hide()
	set_process(true)
	_pose()

func _process(delta: float) -> void:
	if not active:return
	_elapsed+=delta
	progress=minf(1.0,_elapsed/duration)
	_pose()
	if progress>=1:finish()

func _pose() -> void:
	var organ:=_presentation.physical_organ
	var camera:=_presentation.room.camera
	var envelope: float=sin(progress*PI)
	if not camera.reduced_motion:
		camera.position=camera.base_position+Vector3(.08,-.05,-.16)*envelope
		camera._target=camera.base_target+Vector3(.06,0,.05)*envelope
	if kind==&"ability":
		var shader: ShaderMaterial=_vision.material
		shader.set_shader_parameter("strength",minf(1.0,envelope*2.4))
		shader.set_shader_parameter("clock_time",_elapsed)
		_card.position.y=1.85+sin(progress*PI)*.08
		_card.scale=Vector3.ONE*(1.65+.10*envelope)
		return
	var start: Vector3=Vector3(.18,2.10,2.25)
	var target: Vector3=_destination
	if kind!=&"wager":
		start=_destination
		target=Vector3(.9,1.65,-1.1) if kind==&"loss" else Vector3(.18,2.05,2.6)
	var travel: float=smoothstep(0,.76,progress)
	organ.global_position=start.lerp(target,travel)+Vector3(0,sin(travel*PI)*.12,0)
	_instrument.global_position=organ.global_position
	if progress>.76:
		_instrument.position+=Vector3(0,(progress-.76)*1.8,(progress-.76)*1.3)
		if not _impact:
			_impact=true
			_presentation.sound("chip" if kind==&"wager" else "servo")
			if kind==&"wager":blood.show()
	if kind!=&"wager":organ.scale=Vector3.ONE*(1.0-smoothstep(.70,1.0,progress))

func finish() -> void:
	if not active:return
	active=false
	set_process(false)
	_instrument.hide()
	_vision.hide()
	_caption.hide()
	_skip.hide()
	if is_instance_valid(_card):
		_card.queue_free()
		_card=null
	var organ:=_presentation.physical_organ
	organ.position=Vector3(0,.20,0)
	organ.scale=Vector3.ONE
	organ.visible=kind in [&"wager",&"ability"]
	if kind==&"wager":blood.show()
	_presentation.room.camera.reset()
	finished.emit()

func cancel() -> void:
	finish()

func _exit_tree() -> void:
	# Restore transient presentation even if this coordinator alone is removed.
	if is_instance_valid(_presentation) and is_instance_valid(_presentation.room) and is_instance_valid(_presentation.room.camera) and is_instance_valid(_presentation.physical_organ):
		finish()
	active=false
	if is_instance_valid(_vision):_vision.hide()
