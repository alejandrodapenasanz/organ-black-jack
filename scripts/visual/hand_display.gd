class_name HandDisplay
extends Node3D

## Receives the UI's PUBLIC reading only. It never receives a Hand or Deck.
var caption: String="JUGADOR"
var reading: String="—"
var viewport: SubViewport
var screen: MeshInstance3D
var _digits: Label
var _note: Label
var _flash: Tween

func _ready() -> void:
	SurgicalMesh.box(self,Vector3(0,0,-.045),Vector3(.94,.39,.10),SurgicalMesh.material(1),"MeterHousing")
	SurgicalMesh.box(self,Vector3(0,0,.011),Vector3(.85,.32,.016),SurgicalMesh.material(3))
	for x: float in [-.44,.44]:
		for y: float in [-.16,.16]:SurgicalMesh.sphere(self,Vector3(x,y,.015),Vector3(.023,.023,.013),SurgicalMesh.material(7),8)
	viewport=SubViewport.new()
	viewport.size=Vector2i(384,160)
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(viewport)
	var background:=ColorRect.new()
	background.size=Vector2(384,160)
	background.color=Color("09120f")
	viewport.add_child(background)
	var title:=_label(caption,25,Vector2(4,1),Vector2(376,32))
	title.add_theme_color_override("font_color",Color("8aa08c"))
	_digits=_label("--",80,Vector2(4,25),Vector2(376,94))
	# Vector glyphs survive perspective/downsampling without missing pixel strokes.
	_digits.add_theme_font_override("font",ThemeDB.fallback_font)
	_note=_label("",24,Vector2(4,127),Vector2(376,30))
	var material:=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture=viewport.get_texture()
	material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	var face:=QuadMesh.new()
	face.size=Vector2(.82,.32)
	screen=SurgicalMesh.mesh(self,face,Vector3(0,0,.024),material,"PublicReading")

func _label(text: String, font_size: int, at: Vector2, dimensions: Vector2) -> Label:
	var label:=Label.new()
	label.text=text
	label.position=at
	label.size=dimensions
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color("dfc285"))
	viewport.add_child(label)
	return label

func set_reading(value: String) -> void:
	if value==reading:return
	reading=value
	var pieces:=value.split(" / ")
	_digits.text=pieces[0].replace("—","--")
	_note.text=pieces[1] if pieces.size()>1 else ("PARCIAL" if value.contains("?") else "")
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	if _flash!=null and _flash.is_valid():_flash.kill()
	var material: StandardMaterial3D=screen.material_override
	material.albedo_color=Color(1.6,1.6,1.4)
	_flash=create_tween()
	_flash.tween_property(material,"albedo_color",Color.WHITE,.22)
