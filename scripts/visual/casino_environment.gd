class_name CasinoEnvironment
extends Node3D

@export var room_name: String = "THE OPERATING ROOM"
var camera: SurgicalCamera
var dealer: DealerVisual
var table_root: Node3D
var eye_tray: Node3D
var wager_root: Node3D
var monitors: Array[MedicalMonitor]=[]
var _scenery:Node3D
var _expansion:Node3D
var environment_id:StringName=&"operating_room"

func _ready() -> void:
	_scenery=Node3D.new();_scenery.name="OperatingRoomScenery";add_child(_scenery)
	_room()
	_table()
	_lamp()
	SurgicalMesh.bake_static(_scenery)
	SurgicalMesh.bake_static(table_root)
	dealer=(load("res://scenes/visual/dealer.tscn") as PackedScene).instantiate()
	dealer.position=Vector3(0,.70,-1.45)
	dealer.scale=Vector3.ONE*1.4
	add_child(dealer)
	camera=SurgicalCamera.new()
	camera.name="PlayerCamera"
	add_child(camera)
	camera.current=true
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color("070c0b")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("8da791")
	environment.ambient_light_energy=.42
	environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled=true
	environment.fog_light_color=Color("172b24")
	environment.fog_density=.025
	world.environment=environment
	add_child(world)
	var key := SpotLight3D.new()
	key.position=Vector3(-.3,3.8,.4)
	key.light_color=Color("ffecd3")
	key.light_energy=2.9
	key.spot_range=8
	key.spot_angle=66
	key.shadow_enabled=true
	add_child(key)
	key.look_at(Vector3(0,.9,-.4))
	var fill := OmniLight3D.new()
	fill.position=Vector3(-2,1.9,-1.5)
	fill.light_color=Color("5dba99")
	fill.light_energy=1.0
	fill.omni_range=4.5
	add_child(fill)
	var red := OmniLight3D.new()
	red.position=Vector3(1.8,2.2,-1.0)
	red.light_color=Color("ed3b1f")
	red.light_energy=.9
	red.omni_range=3
	add_child(red)

func _room() -> void:
	var walls := SurgicalMesh.material(8,Color("878c79"))
	var steel := SurgicalMesh.material(1)
	var black := SurgicalMesh.material(3)
	var floor := SurgicalMesh.material(11,Color("696f64"))
	SurgicalMesh.box(_scenery,Vector3(0,-.16,-.5),Vector3(7,.2,7),floor,"Floor")
	SurgicalMesh.box(_scenery,Vector3(0,1.8,-3),Vector3(6,4.4,.18),walls,"TiledBackWall")
	for side: float in [-1,1]:
		SurgicalMesh.box(_scenery,Vector3(side*3,1.8,-.5),Vector3(.16,4.4,5),walls)
		for j: int in range(3):
			var x: float=side*(2.2+j*.22)
			SurgicalMesh.link(_scenery,Vector3(x,.05,-2.86),Vector3(x,3.7,-2.86),.045,steel)
			for y: float in [.5,1.5,2.7]:
				SurgicalMesh.cylinder(_scenery,Vector3(x,y,-2.86),.066,.04,black)
		# Cable runs form hanging curves instead of flat decorative lines.
		for line: int in range(2):
			for i: int in range(9):
				var a: float=float(i)/9
				var b: float=float(i+1)/9
				SurgicalMesh.link(_scenery,Vector3(side*(.5+a*2),3.5-sin(a*PI)*(.4+line*.1),-2.4),
					Vector3(side*(.5+b*2),3.5-sin(b*PI)*(.4+line*.1),-2.4),.025,black)
		_monitor(Vector3(side*1.30,2.22 if side<0 else 2.16,-1.72),-.14*side,side>0)
		var warning := SurgicalMesh.box(_scenery,Vector3(side*2.32,2.38,-2.82),Vector3(.15,.28,.10),SurgicalMesh.material(10,Color("ff4b24"),2))
		SurgicalMesh.box(warning,Vector3(0,0,.06),Vector3(.04,.2,.02),black)
		SurgicalMesh.box(_scenery,Vector3(side*2.0,.45,-2.05),Vector3(1.0,.9,.55),steel)
		for j: int in range(4):
			SurgicalMesh.box(_scenery,Vector3(side*2.0,.18+j*.17,-1.755),Vector3(.92,.145,.025),SurgicalMesh.material(12))
			SurgicalMesh.link(_scenery,Vector3(side*2-.12,.18+j*.17,-1.72),Vector3(side*2+.12,.18+j*.17,-1.72),.018,black)
	# Old surgical equipment, gas bottles and a hanging fluid bag.
	for j: int in range(2):
		SurgicalMesh.cylinder(_scenery,Vector3(-2.45,.65,-1.6+j*.38),.18,1.2,SurgicalMesh.material(0),10)
		SurgicalMesh.cylinder(_scenery,Vector3(-2.45,1.31,-1.6+j*.38),.04,.15,steel)
	SurgicalMesh.link(_scenery,Vector3(2.1,.0,-1),Vector3(2.1,2.9,-1),.022,steel)
	SurgicalMesh.link(_scenery,Vector3(2.1,2.9,-1),Vector3(1.78,2.9,-1),.022,steel)
	SurgicalMesh.profile(_scenery,[Vector4(-.18,.07,.035,0),Vector4(-.10,.12,.045,0),Vector4(.22,.12,.045,0),Vector4(.28,.08,.025,0)],
		8,Vector3(1.78,2.5,-1),SurgicalMesh.material(10,Color("986f54")))
	SurgicalMesh.link(_scenery,Vector3(1.78,2.3,-1),Vector3(1.92,1.25,-1.1),.009,SurgicalMesh.material(12))

func _monitor(at: Vector3, turn: float, secondary: bool) -> void:
	var monitor:=MedicalMonitor.new()
	monitor.name="ImplantTerminal" if secondary else "VitalMonitor"
	monitor.implant_terminal=secondary
	monitor.position=at
	monitor.rotation.y=turn
	# Tilt only the physical CRT towards the seated camera; keep world rendering unchanged.
	monitor.rotation.x=-.18
	_scenery.add_child(monitor)
	monitors.append(monitor)

func _table() -> void:
	table_root=Node3D.new()
	table_root.name="OperatingTable"
	add_child(table_root)
	SurgicalMesh.box(table_root,Vector3(0,.79,.20),Vector3(3.75,.18,3.5),SurgicalMesh.material(1),"RivetedFrame")
	SurgicalMesh.box(table_root,Vector3(0,.90,.20),Vector3(3.50,.07,3.31),SurgicalMesh.material(0,Color("548371")),"SurgicalSurface")
	# Three surface panels and raised steel rails, not a floating flat rectangle.
	for x: float in [-.63,.63]:
		SurgicalMesh.box(table_root,Vector3(x,.94,.20),Vector3(.009,.008,3.3),SurgicalMesh.material(3))
	for side: float in [-1,1]:
		SurgicalMesh.box(table_root,Vector3(side*1.81,.97,.20),Vector3(.08,.08,3.55),SurgicalMesh.material(1))
		SurgicalMesh.box(table_root,Vector3(0,.97,.20+side*1.7),Vector3(3.7,.08,.06),SurgicalMesh.material(1))
		for j: int in range(12):
			SurgicalMesh.cylinder(table_root,Vector3(side*1.81,1.02,-1.35+j*.28),.018,.012,SurgicalMesh.material(7),6)
	SurgicalMesh.tray(table_root,Vector3(-1.35,1.02,.67),Vector2(.72,.96))
	eye_tray=SurgicalMesh.tray(table_root,Vector3(1.35,1.02,.67),Vector2(.72,.96))
	eye_tray.name="OrganTray"
	for side: float in [-1,1]:
		SurgicalMesh.tray(table_root,Vector3(side*1.45,.99,-.9),Vector2(.50,.40))
		SurgicalMesh.cylinder(table_root,Vector3(side*1.56,1.12,-1.18),.10,.29,SurgicalMesh.material(1))
		# Surgical tools left near the dealer.
		SurgicalMesh.link(table_root,Vector3(side*1.38,1.06,-.91),Vector3(side*1.53,1.06,-.74),.012,SurgicalMesh.material(7))
	wager_root=Node3D.new()
	wager_root.name="PhysicalWager"
	add_child(wager_root)

func _lamp() -> void:
	var lamp:=Node3D.new()
	lamp.name="FiveReflectorSurgicalLamp"
	lamp.position=Vector3(0,3.54,-1.85)
	lamp.rotation.x=-.65
	_scenery.add_child(lamp)
	var base:=SurgicalMesh.cylinder(lamp,Vector3.ZERO,.72,.12,SurgicalMesh.material(12),20)
	# Five independently modelled reflector wells and ivory glass.
	for j: int in range(5):
		var angle: float=TAU*j/5
		var pos:=Vector3(cos(angle)*.43,-.08,sin(angle)*.43)
		SurgicalMesh.cylinder(lamp,pos,.235,.055,SurgicalMesh.material(1),12)
		SurgicalMesh.cylinder(lamp,pos+Vector3(0,-.035,0),.196,.025,SurgicalMesh.material(15,Color("fff1b3"),1.15),12)
	SurgicalMesh.cylinder(lamp,Vector3(0,-.12,0),.13,.18,SurgicalMesh.material(1))
	SurgicalMesh.cylinder(lamp,Vector3(0,-.27,0),.04,.23,SurgicalMesh.material(3))
	SurgicalMesh.link(_scenery,Vector3(0,3.64,-1.98),Vector3(.45,3.96,-2.1),.07,SurgicalMesh.material(1))
	SurgicalMesh.link(_scenery,Vector3(.45,3.96,-2.1),Vector3(1.65,3.96,-2.6),.065,SurgicalMesh.material(1))


func apply_environment(settings:RunCasinoConfig)->void:
	room_name=settings.display_name
	if environment_id==settings.environment_id:return
	environment_id=settings.environment_id
	_scenery.visible=environment_id==&"operating_room"
	if is_instance_valid(_expansion):
		remove_child(_expansion);_expansion.queue_free()
	if not _scenery.visible:
		_expansion=Node3D.new();_expansion.name="ExpansionScenery";add_child(_expansion)
		WorldExpansionScenery.build(_expansion,environment_id)
	for node:Node in get_children():
		if node is WorldEnvironment:
			node.environment.ambient_light_color={&"operating_room":Color("8da791"),&"debt_factory":Color("b47a61"),&"red_market":Color("87b498"),&"black_chapel":Color("9990af")}[environment_id]
