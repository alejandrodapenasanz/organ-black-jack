class_name WorldMapView
extends Control

signal location_selected(location_id: StringName)
signal legacy_requested

var catalog: WorldCatalog = preload("res://resources/world/world_map.tres")
var viewport: SubViewport
var camera: Camera3D
var landmarks: Dictionary[StringName, Node3D] = {}
var points: Dictionary[StringName, Button] = {}
var icons: Dictionary[StringName, WorldMarkerIcon] = {}
var credits_label: Label
var legacy_button: Button
var caption: Label
var _container: SubViewportContainer
var _header: PanelContainer
var _footer: PanelContainer
var _road_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _concrete_mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _highlight: Node3D
var _camera_tween: Tween
var _focus_offset: Vector3 = Vector3.ZERO
var _zoom: float = 1.0
var selected_id: StringName
var input_blocked: bool = false
var safe_area_override: Rect2 # Isolated layout tests; empty uses the device.

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = OperatingTheme.create()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_container = SubViewportContainer.new()
	_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_container.stretch = true
	_container.stretch_shrink = 2
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.handle_input_locally = false
	_container.add_child(viewport)
	_build_world()
	_build_interface()
	resized.connect(_fit)
	visibility_changed.connect(func() -> void:
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE if is_visible_in_tree() else SubViewport.UPDATE_DISABLED)
	_fit.call_deferred()
	set_process(false)

func _mat(color: String, glow: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = 0.85
	if glow:
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 1.1
	return mat

func _build_world() -> void:
	var world := Node3D.new()
	world.name = "District"
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("111b1c")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("8caa9e")
	settings.ambient_light_energy = 0.65
	environment.environment = settings
	world.add_child(environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-55, -25, 0)
	key.light_color = Color("c4b895")
	key.light_energy = 1.35
	key.shadow_enabled = true
	world.add_child(key)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = 18.5
	var center:=Vector3(0,0,-3.5) if catalog.content_version>=11 else Vector3.ZERO
	camera.position = Vector3(5, 24, 26)+center
	camera.far = 90
	world.add_child(camera)
	camera.look_at(center)
	camera.current = true
	_road_mat = _mat("263633")
	_metal_mat = SurgicalMesh.material(1, Color("82918b"))
	_concrete_mat = _mat("43534d")
	_glass_mat = _mat("101c1c")
	var ground := Node3D.new()
	ground.name = "IndustrialStreets"
	world.add_child(ground)
	SurgicalMesh.box(ground, Vector3(0, -0.7, center.z), Vector3(16, 1.2, 46 if catalog.content_version>=11 else 40), _metal_mat)
	SurgicalMesh.box(ground, Vector3(0, -0.06, center.z), Vector3(15.6, 0.2, 45.6 if catalog.content_version>=11 else 39.6), _road_mat)
	var stripe := _mat("88714d")
	for z: int in range(-19, 20, 2):
		SurgicalMesh.box(ground, Vector3(0, 0.06, z), Vector3(.15, .035, .75), stripe)
		for x: float in [-7.5, 7.5]:
			SurgicalMesh.box(ground, Vector3(x, .18, z), Vector3(.22, .32, 1.75), _concrete_mat)
	for x: float in [-1.2, 1.2]:
		SurgicalMesh.box(ground, Vector3(x, .1, 0), Vector3(.15, .18, 39), _metal_mat)
	for location: WorldLocation in catalog.locations:
		var building := Node3D.new()
		building.name = String(location.location_id)
		building.position = location.map_position
		world.add_child(building)
		landmarks[location.location_id] = building
		_build_landmark(building, location)
		SurgicalMesh.bake_static(building)
	# Distant silhouettes belong to the district, never selectable destinations.
	for i: int in range(13):
		var z := -18.0 + i * 3.0
		for x: float in [-10.2, 10.2]:
			var height := 1.5 + float(i % 4) * .7
			SurgicalMesh.box(ground, Vector3(x, height / 2.0, z), Vector3(2.4, height, 2.2), _glass_mat)
	SurgicalMesh.bake_static(ground)
	_highlight = Node3D.new()
	world.add_child(_highlight)
	var selected_material := _mat("95c9a7", true)
	for x: float in [-2.2, 2.2]:
		SurgicalMesh.box(_highlight, Vector3(x, .24, 0), Vector3(.12,.06,4.4), selected_material)
	for z: float in [-2.2, 2.2]:
		SurgicalMesh.box(_highlight, Vector3(0,.24,z), Vector3(4.4,.06,.12), selected_material)
	SurgicalMesh.bake_static(_highlight)
	_highlight.hide()
	# Utilities and alleys give the compact district depth without extra lights.
	var utilities := Node3D.new()
	world.add_child(utilities)
	for z: float in [-8, 2, 10]:
		for x: float in [-6.5,6.5]:
			SurgicalMesh.box(utilities,Vector3(x,.3,z),Vector3(1,.5,1.8),_metal_mat)
			SurgicalMesh.cylinder(utilities,Vector3(x,1,z),.25,1.4,_metal_mat,6)
		SurgicalMesh.box(utilities,Vector3(0,.04,z),Vector3(12,.04,.4),stripe)
	SurgicalMesh.bake_static(utilities)

func _build_landmark(parent: Node3D, location: WorldLocation) -> void:
	var tint := _mat(location.accent.to_html(false), true)
	SurgicalMesh.box(parent, Vector3(0, .18, 0), Vector3(4.1, .35, 4), _metal_mat)
	if location.kind == WorldLocation.Kind.WORKSHOP:
		SurgicalMesh.box(parent, Vector3(0, 1.05, 0), Vector3(3.4, 1.7, 2.9), _concrete_mat)
		SurgicalMesh.box(parent, Vector3(0, 2, -.1), Vector3(3.9, .25, 3.5), _metal_mat)
		SurgicalMesh.box(parent, Vector3(0, 1, 1.48), Vector3(1.8, 1.35, .08), _glass_mat)
		for y: float in [.5, .8, 1.1, 1.4]:
			SurgicalMesh.box(parent, Vector3(0, y, 1.54), Vector3(1.65, .045, .07), _metal_mat)
		SurgicalMesh.box(parent, Vector3(0, 1.86, 1.65), Vector3(2.5, .13, .22), tint)
		for x: float in [-1.35, 1.35]:
			SurgicalMesh.cylinder(parent, Vector3(x, 2.35, -.55), .28, .6, _metal_mat, 8)
		# Medical cross on the workshop roof, distinct from the casino tower.
		SurgicalMesh.box(parent, Vector3(0, 2.17, .25), Vector3(1.35, .09, .3), tint)
		SurgicalMesh.box(parent, Vector3(0, 2.18, .25), Vector3(.3, .09, 1.35), tint)
	elif location.visual_id in [&"debt_factory",&"red_market",&"black_chapel"]:
		WorldExpansionScenery.landmark(parent,location.visual_id,_metal_mat,_glass_mat,tint)
	elif location.kind == WorldLocation.Kind.CASINO:
		SurgicalMesh.box(parent, Vector3(0, 1.25, 0), Vector3(3.3, 2.2, 3), _concrete_mat)
		SurgicalMesh.box(parent, Vector3(0, 2.75, -.25), Vector3(2.6, 1.1, 2.4), _metal_mat)
		SurgicalMesh.cylinder(parent, Vector3(0, 3.6, -.35), .85, .6, _metal_mat, 8)
		SurgicalMesh.cylinder(parent, Vector3(0, 3.94, -.35), .72, .08, tint, 8)
		SurgicalMesh.box(parent, Vector3(0, 1.1, 1.53), Vector3(1.15, 1.8, .1), _glass_mat)
		for x: float in [-1.35, 1.35]:
			SurgicalMesh.box(parent, Vector3(x, 1.55, 1.56), Vector3(.15, 2.5, .15), tint)
		for y: float in [.7, 1.25, 1.8]:
			SurgicalMesh.box(parent, Vector3(-1.68, y, 0), Vector3(.08, .17, 2.4), tint)
		SurgicalMesh.box(parent, Vector3(0, .1, 2.3), Vector3(1.6, .2, 1.6), _metal_mat)
	else:
		SurgicalMesh.box(parent, Vector3(0, 1.4, 0), Vector3(3.2, 2.4, 2.7), _glass_mat)
		SurgicalMesh.box(parent, Vector3(0, 2.7, 0), Vector3(3.5, .2, 3), _metal_mat)
		for x: float in [-1.5, 1.5]:
			SurgicalMesh.box(parent, Vector3(x, .85, 1.85), Vector3(.14, 1.5, .16), _metal_mat)
		SurgicalMesh.box(parent, Vector3(0, 1.15, 1.85), Vector3(3.1, .18, .18), tint)
		SurgicalMesh.box(parent, Vector3(0, .65, 1.85), Vector3(3.1, .18, .18), _metal_mat)

func _build_interface() -> void:
	_header = PanelContainer.new()
	add_child(_header)
	var top := VBoxContainer.new()
	_header.add_child(top)
	var title := Label.new()
	title.text = "DISTRITO QUIRÚRGICO"
	title.add_theme_font_override("font", load("res://assets/fonts/terminal.fnt"))
	title.add_theme_font_size_override("font_size", 42)
	top.add_child(title)
	credits_label = Label.new()
	credits_label.add_theme_font_size_override("font_size", 32)
	top.add_child(credits_label)
	for location: WorldLocation in catalog.locations:
		var point := Button.new()
		point.name = String(location.location_id)
		point.custom_minimum_size = Vector2(350, 145)
		point.add_theme_font_size_override("font_size", 30)
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			var plate := OperatingTheme.plate("active" if state in ["hover", "pressed"] else "button")
			plate.content_margin_left = 76
			plate.content_margin_right = 16
			point.add_theme_stylebox_override(state, plate)
		point.pressed.connect(func() -> void: location_selected.emit(location.location_id))
		point.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventScreenTouch and event.pressed and not point.disabled:
				point.accept_event()
				location_selected.emit(location.location_id))
		add_child(point)
		points[location.location_id] = point
		var icon := WorldMarkerIcon.new()
		icon.kind = location.kind
		icon.position = Vector2(16, 45)
		icon.size = Vector2(50, 54)
		point.add_child(icon)
		icons[location.location_id] = icon
	_footer = PanelContainer.new()
	add_child(_footer)
	var bottom := VBoxContainer.new()
	_footer.add_child(bottom)
	caption = Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.text = "Selecciona un edificio o su icono.\nPrepara tus implantes antes de iniciar una run."
	caption.add_theme_font_size_override("font_size", 30)
	bottom.add_child(caption)
	legacy_button = Button.new()
	legacy_button.text = "REANUDAR MESA HEREDADA"
	legacy_button.custom_minimum_size.y = 105
	legacy_button.pressed.connect(func() -> void: legacy_requested.emit())
	bottom.add_child(legacy_button)
	legacy_button.hide()
	render(0, [&"workshop", &"casino_01"], false, false)

func render(credits: int, unlocked: Array[StringName], blocked: bool, legacy: bool, profile:PlayerProfile=null) -> void:
	input_blocked = blocked
	credits_label.text = "CRÉDITOS PERMANENTES  %d" % credits
	legacy_button.visible = legacy
	legacy_button.disabled = blocked
	for location: WorldLocation in catalog.locations:
		var point: Button = points[location.location_id]
		var owned := location.initially_unlocked or location.location_id in unlocked
		var label := "PREPARAR" if location.kind == WorldLocation.Kind.WORKSHOP else "INICIAR RUN"
		if not location.has_destination():
			label = "NO DISPONIBLE"
		elif not owned:
			label = "%d CRÉDITOS" % location.unlock_cost if location.unlock_cost >= 0 else "SIN PRECIO"
			if profile!=null and location.requirement!=null and not location.requirement.matches(profile):label="REQUISITO PENDIENTE"
		elif profile!=null and profile.casino_progress.has(String(location.destination)):label="SUPERADO · VOLVER"
		point.text = location.display_name + "\n" + label
		icons[location.location_id].locked = not owned or not location.has_destination()
		icons[location.location_id].queue_redraw()
		point.disabled = blocked
		point.modulate = Color.WHITE if owned and location.has_destination() else Color("b9a797")
	_fit.call_deferred()

func focus_location(id: StringName, reduced_motion: bool = false) -> void:
	selected_id = id
	if _camera_tween != null and _camera_tween.is_valid(): _camera_tween.kill()
	var location := catalog.find(id)
	_highlight.visible = location != null
	if location != null: _highlight.position = location.map_position
	var target := location.map_position * .12 if location != null else Vector3.ZERO
	var zoom := .94 if location != null else 1.0
	_camera_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_property(self,"_focus_offset",target,.01 if reduced_motion else .28)
	_camera_tween.tween_property(self,"_zoom",zoom,.01 if reduced_motion else .28)
	_camera_tween.finished.connect(func() -> void:
		_update_camera()
		set_process(false))
	set_process(true)

func _process(_delta: float) -> void:
	_update_camera()

func _update_camera() -> void:
	var center:=Vector3(0,0,-3.5) if catalog.content_version>=11 else Vector3.ZERO
	camera.position = Vector3(5,24,26) + _focus_offset+center
	camera.look_at(_focus_offset+center)
	_fit()

func _gui_input(event: InputEvent) -> void:
	if input_blocked: return
	var pressed: bool = event is InputEventScreenTouch and event.pressed
	pressed = pressed or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed)
	if not pressed: return
	var pixel: Vector2 = event.position * Vector2(viewport.size) / size
	var origin := camera.project_ray_origin(pixel)
	var ray := camera.project_ray_normal(pixel)
	var nearest: StringName
	var distance := INF
	for location: WorldLocation in catalog.locations:
		var box := AABB(location.map_position + Vector3(-2.1,0,-2.0),Vector3(4.2,4.2 if location.kind == WorldLocation.Kind.CASINO else 2.8,4.0))
		var hit: Variant = box.intersects_ray(origin,ray)
		if hit is Vector3 and origin.distance_squared_to(hit) < distance:
			distance = origin.distance_squared_to(hit)
			nearest = location.location_id
	if nearest != &"":
		accept_event()
		location_selected.emit(nearest)

func _fit() -> void:
	if camera == null or size.x <= 0 or size.y <= 0: return
	# The map has no ambient animation. Redraw only for layout, camera or
	# selection changes; the 2D controls continue responding every frame.
	if is_visible_in_tree(): viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var safe := safe_bounds(28)
	_header.position = safe.position
	_header.size = Vector2(safe.size.x, 160)
	_footer.position = Vector2(safe.position.x, safe.end.y - (272 if legacy_button.visible else 162))
	_footer.size = Vector2(safe.size.x, 0)
	camera.size = (21.5 if size.y > size.x else 36.0) * _zoom
	if catalog.content_version>=11:camera.size=(25.0 if size.y>size.x else 72.0)*_zoom
	for location: WorldLocation in catalog.locations:
		var projected := camera.unproject_position(location.map_position + Vector3(0, .8, 0))
		var pixels := projected * size / Vector2(viewport.size)
		var point: Button = points[location.location_id]
		point.size = Vector2(350, 145)
		point.position = Vector2(clampf(pixels.x - point.size.x / 2.0, safe.position.x, safe.end.x - point.size.x),
			clampf(pixels.y + 50, safe.position.y + maxf(183, _header.size.y + 20), _footer.position.y - point.size.y - 20))

func safe_bounds(margin: float = 24) -> Rect2:
	return MobileSafeArea.bounds(self, margin, safe_area_override)
