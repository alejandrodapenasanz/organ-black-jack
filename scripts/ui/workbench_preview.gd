class_name WorkbenchPreview
extends SubViewportContainer

var specimen: OrganVisual
var _viewport: SubViewport
var _pending: OrganDefinition

func _ready() -> void:
	custom_minimum_size=Vector2(0,300)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stretch=true
	stretch_shrink=RetroSettings.WORLD_SHRINK
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_viewport=SubViewport.new()
	_viewport.size=Vector2i(480,150)
	_viewport.own_world_3d=true
	_viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	add_child(_viewport)
	var bench:=Node3D.new()
	_viewport.add_child(bench)
	SurgicalMesh.box(bench,Vector3(0,-.06,0),Vector3(5,.10,2.2),SurgicalMesh.material(0,Color("7a9581")))
	SurgicalMesh.tray(bench,Vector3.ZERO,Vector2(1.1,.75))
	for side: float in [-1,1]:
		SurgicalMesh.box(bench,Vector3(side*1.2,.10,0),Vector3(.6,.20,.7),SurgicalMesh.material(3))
		SurgicalMesh.label(bench,"OR / 01" if side<0 else "STERILE",Vector3(side*1.2,.23,.12),.0016)
		SurgicalMesh.link(bench,Vector3(side*.65,.10,-.15),Vector3(side*.82,.10,.18),.014,SurgicalMesh.material(1))
	specimen=OrganVisual.new()
	bench.add_child(specimen)
	specimen.position=Vector3(0,.23,0)
	specimen.scale=Vector3.ONE*1.2
	var camera:=Camera3D.new()
	bench.add_child(camera)
	camera.position=Vector3(0,1.25,1.75)
	camera.look_at(Vector3(0,.10,0))
	camera.fov=37
	camera.current=true
	var light:=OmniLight3D.new()
	light.position=Vector3(-.45,1.5,1)
	light.light_color=Color("ffe4b6")
	light.light_energy=2.5
	bench.add_child(light)
	var environment:=WorldEnvironment.new()
	environment.environment=Environment.new()
	environment.environment.background_mode=Environment.BG_COLOR
	environment.environment.background_color=Color("080e0c")
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color=Color("739b8b")
	environment.environment.ambient_light_energy=.5
	bench.add_child(environment)
	if _pending!=null:show_definition(_pending)
	else:specimen.hide()

func show_definition(definition: OrganDefinition) -> void:
	_pending=definition
	if specimen==null:return
	specimen.visible=definition!=null
	if definition!=null:specimen.show_definition(definition)

