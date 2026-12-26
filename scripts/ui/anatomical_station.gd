class_name AnatomicalStation
extends Control

signal slot_pressed(slot: StringName)

const BODY_ART: Texture2D=preload("res://assets/ui/anatomical_body_v1.png")
# Normalized in the illustration; only the five real H3/H4 slots exist.
const SOCKETS: Dictionary={
	&"eye":Vector2(.466,.081), &"brain":Vector2(.498,.040),
	&"heart":Vector2(.569,.245), &"arm":Vector2(.260,.405), &"leg":Vector2(.604,.767)
}
const TARGETS: Dictionary={
	&"eye":Vector2(0,.15), &"brain":Vector2(1,.015), &"heart":Vector2(1,.34),
	&"arm":Vector2(0,.53), &"leg":Vector2(1,.82)
}
const ICON_SIZES: Dictionary={&"eye":54.0,&"brain":64.0,&"heart":82.0,&"arm":66.0,&"leg":70.0}
var slot_buttons: Dictionary[StringName,Button]={}
var specimens: Dictionary[StringName,OrganEmblem]={}
var illustration: TextureRect
var _ids: Dictionary={}
var _wires: Control
var _profile: PlayerProfile
var _selected: StringName=&"eye"
var _motions: Dictionary={}
var _target_colors: Dictionary={}
var _editable: bool=true

func _ready() -> void:
	custom_minimum_size.y=830
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	illustration=TextureRect.new()
	illustration.name="AnatomicalIllustration"
	illustration.texture=BODY_ART
	illustration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	illustration.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(illustration)
	_wires=Control.new()
	_wires.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_wires.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_wires)
	_wires.draw.connect(_draw_links)
	for slot: StringName in OrganEquipment.BODY_PARTS:
		var specimen:=OrganEmblem.new()
		specimen.name="Equipped_"+String(slot)
		specimen.compact=true
		specimen.body_part=slot
		add_child(specimen)
		specimen.hide()
		specimens[slot]=specimen
		var button:=Button.new()
		button.name="Slot_"+String(slot)
		button.custom_minimum_size=Vector2(230,132)
		button.add_theme_font_override("font",ThemeDB.fallback_font)
		button.add_theme_font_size_override("font_size",30)
		button.pressed.connect(func() -> void:slot_pressed.emit(slot))
		add_child(button)
		slot_buttons[slot]=button
	resized.connect(_layout_targets)
	_layout_targets.call_deferred()

func render(profile: PlayerProfile, selected: StringName, editable: bool=true) -> void:
	_profile=profile
	_selected=selected
	_editable=editable
	for slot: StringName in slot_buttons:
		var unit:=profile.equipment.unit_at(slot)
		var id: StringName=unit.instance_id if unit!=null else &""
		var specimen: OrganEmblem=specimens[slot]
		specimen.visible=unit!=null
		specimen.bind_unit(unit)
		if _ids.has(slot) and _ids[slot]!=id:
			if _motions.has(slot) and (_motions[slot] as Tween).is_valid():(_motions[slot] as Tween).kill()
			specimen.scale=Vector2.ONE
			specimen.modulate=Color.WHITE
			if unit!=null:
				specimen.scale=Vector2.ONE*1.35
				specimen.modulate=Color("c1ffd4")
				var motion:=create_tween().set_parallel(true)
				motion.tween_property(specimen,"scale",Vector2.ONE,.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				motion.tween_property(specimen,"modulate",Color.WHITE,.25)
				_motions[slot]=motion
		_ids[slot]=id
		var state: String="VACÍO" if unit==null else ("BÁSICO" if unit.definition.is_basic else "CIBERNÉTICO")
		if unit!=null and unit.state==OrganInstance.State.COOLDOWN:state="COOLDOWN"
		if unit!=null and unit.state==OrganInstance.State.COMMITTED:state="APOSTADO"
		slot_buttons[slot].text="%s\n%s"%[OrganEquipment.SLOT_NAMES[slot],state]
		slot_buttons[slot].tooltip_text="Ranura vacía" if unit==null else unit.definition.display_name+" · "+state
		slot_buttons[slot].modulate=Color.WHITE if editable else Color("89938b")
	clear_targets()
	_layout_targets()

func highlight_targets(id: StringName, editable: bool) -> void:
	if _profile==null:return
	for slot: StringName in slot_buttons:
		var color:=Color("63746e") if not editable else (Color("98d7ab") if _profile.equipment.can_equip(id,slot) else Color("ce7868"))
		_target_colors[slot]=color
		slot_buttons[slot].add_theme_stylebox_override("normal",OperatingTheme.plate("active",color))
	_wires.queue_redraw()

func clear_targets() -> void:
	_target_colors.clear()
	for slot: StringName in slot_buttons:
		slot_buttons[slot].add_theme_stylebox_override("normal",OperatingTheme.plate("active" if slot==_selected else "button"))
	if _wires!=null:_wires.queue_redraw()

func socket_center(slot: StringName) -> Vector2:
	return global_position+illustration.position+SOCKETS[slot]*illustration.size

func slot_at(point: Vector2) -> StringName:
	for slot: StringName in slot_buttons:
		if slot_buttons[slot].get_global_rect().has_point(point):return slot
	var nearest: StringName=&""
	var distance: float=58
	for slot: StringName in slot_buttons:
		var next: float=socket_center(slot).distance_to(point)
		if next<distance:
			distance=next
			nearest=slot
	return nearest

func _layout_targets() -> void:
	if illustration==null:return
	var height: float=minf(size.y,(size.x-400)*1.5)
	illustration.size=Vector2(height*2.0/3.0,height)
	illustration.position=(size-illustration.size)*.5
	for slot: StringName in slot_buttons:
		var at: Vector2=TARGETS[slot]
		slot_buttons[slot].position=Vector2(12 if at.x==0 else size.x-242,at.y*(size.y-132))
		var specimen: OrganEmblem=specimens[slot]
		var edge: float=ICON_SIZES[slot]*height/830.0
		specimen.size=Vector2.ONE*edge
		specimen.pivot_offset=specimen.size*.5
		specimen.position=socket_center(slot)-global_position-specimen.size*.5
	_wires.queue_redraw()

func _draw_links() -> void:
	if illustration==null:return
	for slot: StringName in slot_buttons:
		var center: Vector2=socket_center(slot)-global_position
		var edge: Vector2=slot_buttons[slot].position+Vector2(230 if TARGETS[slot].x==0 else 0,66)
		var color: Color=_target_colors.get(slot,Color("d1b97f") if slot==_selected else Color("648578"))
		var bend:=Vector2(lerpf(edge.x,center.x,.62),edge.y)
		_wires.draw_polyline(PackedVector2Array([edge,bend,center]),color,2)
		var radius: float=ICON_SIZES[slot]*illustration.size.y/830.0*.5+5
		_wires.draw_arc(center,radius,0,TAU,24,color,3 if slot==_selected or _target_colors.has(slot) else 1)
