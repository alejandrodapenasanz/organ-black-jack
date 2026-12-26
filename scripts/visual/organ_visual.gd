class_name OrganVisual
extends Node3D

var type_id: StringName
var instance_id: StringName
var state: OrganInstance.State = OrganInstance.State.AVAILABLE
var body: Node3D
var _motion: Tween
var _definition_key: StringName
var _pulse: Tween

func _ready() -> void:
	body=Node3D.new()
	body.name="CyberneticEye"
	add_child(body)
	var shell:=SurgicalMesh.material(2,Color("b5b6a0"))
	var metal:=SurgicalMesh.material(3)
	SurgicalMesh.sphere(body,Vector3.ZERO,Vector3(.34,.30,.32),shell,16)
	var socket:=SurgicalMesh.cylinder(body,Vector3(0,.025,.142),.10,.045,metal,16)
	socket.rotation.x=PI*.5
	var iris:=SurgicalMesh.cylinder(body,Vector3(0,.025,.17),.076,.018,SurgicalMesh.material(13,Color("72c3cf"),.35),16)
	iris.rotation.x=PI*.5
	var pupil:=SurgicalMesh.cylinder(body,Vector3(0,.025,.182),.037,.01,metal,12)
	pupil.rotation.x=PI*.5
	for j: int in range(5):
		var a: float=TAU*j/5
		var bolt:=SurgicalMesh.cylinder(body,Vector3(cos(a)*.11,sin(a)*.11+.015,.115),.012,.022,SurgicalMesh.material(7),6)
		bolt.rotation.x=PI*.5
	for j: int in range(3):
		SurgicalMesh.link(body,Vector3((j-1)*.06,-.08,-.06),Vector3((j-1)*.08,-.18,-.20),.012,metal)
		SurgicalMesh.link(body,Vector3((j-1)*.08,-.18,-.20),Vector3((j-1)*.08+.06,-.18,-.26),.012,metal)
	body.rotation.x=-.32

func bind_unit(unit: OrganInstance) -> void:
	type_id=unit.definition.type_id
	instance_id=unit.instance_id
	state=unit.state
	show_definition(unit.definition)
	if _motion != null and _motion.is_valid(): _motion.kill()
	scale=Vector3.ONE
	if state==OrganInstance.State.COOLDOWN:
		scale=Vector3.ONE*.94

func show_definition(definition: OrganDefinition) -> void:
	if _definition_key==definition.type_id:return
	_definition_key=definition.type_id
	# Catalog previews are descriptions, never owned/usable inventory instances.
	body.visible=definition.body_part==&"eye" and not definition.is_basic
	var previous:=get_node_or_null("BasicSpecimen")
	if previous!=null:
		remove_child(previous)
		previous.queue_free()
	if body.visible:return
	var basic:=Node3D.new()
	basic.name="BasicSpecimen"
	add_child(basic)
	var tissue:=SurgicalMesh.material(6,Color("a88373"))
	match definition.body_part:
		&"eye":
			SurgicalMesh.sphere(basic,Vector3.ZERO,Vector3(.30,.28,.30),SurgicalMesh.material(2),16)
			var iris:=SurgicalMesh.cylinder(basic,Vector3(0,.03,.14),.065,.01,SurgicalMesh.material(12),14)
			iris.rotation.x=PI*.5
			var pupil:=SurgicalMesh.cylinder(basic,Vector3(0,.03,.15),.025,.012,SurgicalMesh.material(3),12)
			pupil.rotation.x=PI*.5
		&"brain":
			for side: float in [-1,1]:
				SurgicalMesh.sphere(basic,Vector3(side*.08,0,0),Vector3(.19,.22,.30),tissue,10)
				for j: int in range(5):
					SurgicalMesh.sphere(basic,Vector3(side*.09,.07,-.10+j*.05),Vector3(.18,.10,.045),tissue,8)
		&"heart":
			SurgicalMesh.profile(basic,[Vector4(-.19,.015,.025,0),Vector4(-.10,.10,.09,0),Vector4(.03,.15,.11,0),Vector4(.12,.10,.08,0)],12,Vector3.ZERO,SurgicalMesh.material(10,Color("986e60")))
			for j: int in range(3):SurgicalMesh.link(basic,Vector3((j-1)*.07,.09,0),Vector3((j-1)*.10,.21,-.03),.028,tissue)
		&"arm",&"leg":
			SurgicalMesh.profile(basic,[Vector4(-.19,.04,.04,0),Vector4(-.03,.045,.04,0),Vector4(.06,.065,.055,0),Vector4(.21,.055,.05,0)],10,Vector3.ZERO,tissue)
			SurgicalMesh.sphere(basic,Vector3(0,-.23,.025),Vector3(.13,.09,.13),tissue)
			if definition.body_part==&"arm":
				for j: int in range(4):SurgicalMesh.link(basic,Vector3(-.045+j*.03,-.24,.04),Vector3(-.047+j*.032,-.30,.10),.012,tissue)

func enter() -> void:
	if _motion != null and _motion.is_valid(): _motion.kill()
	position=Vector3(0,.35,.2)
	_motion=create_tween()
	_motion.tween_property(self,"position",Vector3(0,.20,0),.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func pulse() -> void:
	if _pulse!=null and _pulse.is_valid():_pulse.kill()
	body.scale=Vector3.ONE
	_pulse=create_tween()
	_pulse.tween_property(body,"scale",Vector3.ONE*1.08,.10)
	_pulse.tween_property(body,"scale",Vector3.ONE,.18)

func remove_lost() -> void:
	if _motion != null and _motion.is_valid(): _motion.kill()
	_motion=create_tween().set_parallel(true)
	_motion.tween_property(self,"position",Vector3(0,.05,-.32),.34)
	_motion.tween_property(self,"scale",Vector3.ONE*.02,.34)
	_motion.chain().tween_callback(hide)

