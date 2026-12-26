class_name InventoryPanel
extends PanelContainer

signal equip_requested(instance_id: StringName, slot: StringName)
signal unequip_requested(slot: StringName)
signal replacement_requested(slot: StringName)
signal shop_requested
signal cards_requested
signal feedback_requested(sound_id: String)

var _profile: PlayerProfile
var _editable: bool=false
var _selected_id: StringName=&""
var _selected_slot: StringName=&"eye"
var _body: VBoxContainer
var _scroll: ScrollContainer
var _detail: Label
var _equip: Button
var _unequip: Button
var _replace: Button
var _title: Label
var _shop_button: Button
var _cards_button: Button
var _credits: Label
var _hint: Label
var _margin: MarginContainer
var mannequin: AnatomicalStation
var _unit_buttons: Dictionary[StringName,Button]={}
var _ghost: PanelContainer
var _ghost_label: Label
var _ghost_emblem: OrganEmblem
var _pressed_source: Dictionary={}
var _press_position: Vector2
var _drag_active: bool=false
var _touch_index: int=-1
var _pan_active: bool=false
var _pressed_at: int=0
var _last_pointer: Vector2
var _suppress_mouse_until: int=0
var last_feedback: String=""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel",OperatingTheme.plate("panel"))
	_margin=MarginContainer.new()
	for side: String in ["left","right","top","bottom"]:_margin.add_theme_constant_override("margin_"+side,28)
	add_child(_margin)
	var layout:=VBoxContainer.new()
	layout.add_theme_constant_override("separation",12)
	_margin.add_child(layout)
	var header:=HBoxContainer.new()
	layout.add_child(header)
	var headings:=VBoxContainer.new()
	headings.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(headings)
	_title=_label("TALLER · IMPLANTES",34)
	headings.add_child(_title)
	_credits=_label("",26)
	headings.add_child(_credits)
	var close:=_button("VOLVER")
	close.name="CloseInventory"
	close.custom_minimum_size=Vector2(240,132)
	close.pressed.connect(hide)
	header.add_child(close)
	_shop_button=_button("CATÁLOGO Y TIENDA")
	_shop_button.name="OpenShop"
	_shop_button.pressed.connect(func() -> void:shop_requested.emit())
	var commerce_row := HBoxContainer.new()
	layout.add_child(commerce_row)
	commerce_row.add_child(_shop_button)
	_cards_button = _button("CARTAS · DUELO")
	_cards_button.pressed.connect(func() -> void: cards_requested.emit())
	commerce_row.add_child(_cards_button)
	_cards_button.hide()
	_hint=_label("",28)
	layout.add_child(_hint)
	mannequin=AnatomicalStation.new()
	mannequin.name="AnatomicalStation"
	mannequin.slot_pressed.connect(_slot_clicked)
	layout.add_child(mannequin)
	_detail=_label("",30)
	_detail.name="SelectedDetail"
	_detail.custom_minimum_size.y=108
	layout.add_child(_detail)
	var actions:=HBoxContainer.new()
	actions.add_theme_constant_override("separation",12)
	layout.add_child(actions)
	_equip=_button("EQUIPAR")
	_equip.name="EquipSelected"
	_equip.pressed.connect(_equip_selected)
	actions.add_child(_equip)
	_unequip=_button("GUARDAR PIEZA")
	_unequip.pressed.connect(func() -> void:_store_selected_slot())
	actions.add_child(_unequip)
	_replace=_button("BÁSICO GRATIS")
	_replace.pressed.connect(func() -> void:
		if _editable:replacement_requested.emit(_selected_slot)
		else:_message("Equipo bloqueado durante la mano o selección."))
	actions.add_child(_replace)
	layout.add_child(_label("BANDEJA · TUS ÓRGANOS",30))
	_scroll=ScrollContainer.new()
	_scroll.name="OrganTray"
	_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size.y=260
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(_scroll)
	_body=VBoxContainer.new()
	_body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation",12)
	_scroll.add_child(_body)
	_ghost=PanelContainer.new()
	_ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_ghost.add_theme_stylebox_override("panel",OperatingTheme.plate("active"))
	_ghost.custom_minimum_size=Vector2(260,132)
	_ghost.size=Vector2(360,132)
	var ghost_row:=HBoxContainer.new()
	_ghost.add_child(ghost_row)
	_ghost_emblem=OrganEmblem.new()
	ghost_row.add_child(_ghost_emblem)
	_ghost_label=_label("",30)
	_ghost_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	_ghost_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_ghost_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ghost_row.add_child(_ghost_label)
	# A free overlay prevents PanelContainer from stretching the dragged piece.
	var overlay:=Control.new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.add_child(_ghost)
	_ghost.hide()
	visibility_changed.connect(func() -> void:
		if not visible:cancel_drag())
	get_window().focus_exited.connect(cancel_drag)
	resized.connect(_fit_width)
	_fit_width()
	hide()

func _fit_width() -> void:
	if _margin==null:return
	var usable := MobileSafeArea.bounds(self, 0, get_meta("safe_area_override", Rect2()))
	var side: int=maxi(28,int((usable.size.x-1100)*.5))
	MobileSafeArea.apply_margins(self, _margin, Vector4(side,28,side,28), get_meta("safe_area_override", Rect2()))

func present() -> void:
	show()
	_refresh()

func render(profile: PlayerProfile, editable: bool) -> void:
	_profile=profile
	if _editable and not editable and not _pressed_source.is_empty():
		cancel_drag()
		_message("La mesa ha cambiado de estado. Operación cancelada.")
	_editable=editable
	if visible:_refresh()

func _refresh() -> void:
	if _profile==null:return
	_title.text="TALLER · IMPLANTES" if _editable else "INVENTARIO · CONSULTA"
	_credits.text="CRÉDITOS  %d  ·  SOPORTE SINTÉTICO" % _profile.credits
	_shop_button.disabled=not _editable
	_cards_button.disabled=not _editable
	_hint.text="Arrastra al cuerpo, o selecciona pieza y ranura y pulsa INSTALAR. En táctil: mantén para arrastrar; desliza la bandeja." if _editable else "SOLO CONSULTA · termina la mano y retira cualquier selección."
	_hint.add_theme_color_override("font_color",TableUI.MUTED)
	mannequin.render(_profile,_selected_slot,_editable)
	for child: Node in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_unit_buttons.clear()
	var grid:=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",12)
	_body.add_child(grid)
	for unit: OrganInstance in _profile.inventory.units():
		var equipped: bool=_profile.equipment.slot_of(unit.instance_id)!=&""
		var button:=_button("%s\n%s · #%s" % [unit.definition.display_name,"EQUIPADO" if equipped else "ALMACENADO",String(unit.instance_id).trim_prefix("organ_")])
		button.name="Unit_"+String(unit.instance_id)
		button.custom_minimum_size.y=148
		button.pressed.connect(_select_unit.bind(unit.instance_id))
		if unit.instance_id==_selected_id:button.add_theme_stylebox_override("normal",OperatingTheme.plate("active"))
		grid.add_child(button)
		_unit_buttons[unit.instance_id]=button
	if _profile.inventory.units().is_empty():_body.add_child(_label("Bandeja vacía. Selecciona una ranura para instalar un básico gratis.",30))
	_show_selection()

func _select_unit(id: StringName) -> void:
	_selected_id=id
	var unit:=_profile.inventory.find(id)
	if unit!=null:_selected_slot=unit.definition.body_part
	_refresh()
	feedback_requested.emit("relay")

func _slot_clicked(slot: StringName) -> void:
	_selected_slot=slot
	var selected:=_profile.inventory.find(_selected_id)
	if selected!=null and _profile.equipment.slot_of(selected.instance_id)==&"":
		_refresh()
		mannequin.highlight_targets(selected.instance_id,_editable)
		if not _editable:_message("Equipo bloqueado durante la mano o selección.")
		elif _profile.equipment.can_equip(selected.instance_id,slot):_message("Destino seleccionado. Pulsa INSTALAR para confirmar.",false)
		else:_message("Ranura incompatible. Selecciona la zona indicada en verde.")
	else:
		var installed:=_profile.equipment.unit_at(slot)
		_selected_id=installed.instance_id if installed!=null else &""
		_refresh()

func _show_selection() -> void:
	var unit:=_profile.inventory.find(_selected_id)
	var installed:=_profile.equipment.unit_at(_selected_slot)
	if unit==null:unit=installed
	_detail.text="%s · VACÍO\nReemplazo orgánico gratuito, sin habilidad ni apuesta." % OrganEquipment.SLOT_NAMES[_selected_slot] if unit==null else "%s · %s\n%s" % [unit.definition.display_name,_state_text(unit),"Sin habilidad ni apuesta." if unit.definition.is_basic else "Consulta la próxima carta real. Una vez por mano."]
	_equip.visible=unit!=null and _selected_id!=&"" and _profile.equipment.slot_of(_selected_id)==&""
	_equip.text="INSTALAR EN %s" % OrganEquipment.SLOT_NAMES[_selected_slot]
	_equip.disabled=not _editable or unit==null or not _profile.equipment.can_equip(unit.instance_id,_selected_slot)
	_unequip.name="Unequip_"+String(_selected_slot)
	_unequip.visible=installed!=null
	_unequip.disabled=not _editable or (installed!=null and installed.state==OrganInstance.State.COMMITTED)
	_replace.name="Replace_"+String(_selected_slot)
	_replace.visible=installed==null
	_replace.disabled=not _editable

func _equip_selected() -> void:
	var unit:=_profile.inventory.find(_selected_id)
	if unit!=null:_try_equip(unit.instance_id,_selected_slot)

func _try_equip(id: StringName, slot: StringName) -> void:
	if not _editable:
		_message("Equipo bloqueado durante la mano o selección.")
		return
	var unit:=_profile.inventory.find(id)
	if unit==null:
		_message("Esta pieza ya no está disponible.")
		return
	if not _profile.equipment.can_equip(id,slot):
		_message("Ranura incompatible o pieza comprometida.")
		return
	_selected_slot=slot
	# Only a request. GameController validates again and persists the real model.
	equip_requested.emit(id,slot)
	if _profile.equipment.slot_of(id)==slot:
		_message("Implante instalado.",false)
		feedback_requested.emit("servo")
	else:_message("La operación ya no está permitida.")

func _store_selected_slot() -> void:
	if not _editable:
		_message("Equipo bloqueado durante la mano o selección.")
		return
	unequip_requested.emit(_selected_slot)
	_message("Pieza guardada en la bandeja.",false)

func _message(text: String, error: bool=true) -> void:
	last_feedback=text
	if _hint==null:return
	_hint.text=text
	_hint.add_theme_color_override("font_color",TableUI.RED if error else TableUI.GREEN)

func _source_at(point: Vector2) -> Dictionary:
	for id: StringName in _unit_buttons:
		var button: Button=_unit_buttons[id]
		if _scroll.get_global_rect().has_point(point) and button.get_global_rect().has_point(point):return {"id":id,"slot":&"","origin":button.get_global_rect().get_center()}
	var slot: StringName=mannequin.slot_at(point)
	if slot!=&"":
		var unit:=_profile.equipment.unit_at(slot)
		return {"id":unit.instance_id if unit!=null else &"","slot":slot,"origin":mannequin.slot_buttons[slot].get_global_rect().get_center()}
	return {}

func _input(event: InputEvent) -> void:
	if not visible or _profile==null:return
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and not _pressed_source.is_empty():
		cancel_drag()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouse and Time.get_ticks_msec()<_suppress_mouse_until:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index==-1:
			var source:=_source_at(event.position)
			if source.is_empty():return
			_touch_index=event.index
			_begin_pointer(event.position,source)
		elif event.index==_touch_index and not event.pressed:
			_end_pointer(event.position)
			_touch_index=-1
		else:return
		_suppress_mouse_until=Time.get_ticks_msec()+350
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index==_touch_index:
		_move_pointer(event.position)
		_suppress_mouse_until=Time.get_ticks_msec()+350
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			var source:=_source_at(event.position)
			if source.is_empty():return
			_begin_pointer(event.position,source)
		elif not _pressed_source.is_empty():_end_pointer(event.position)
		else:return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not _pressed_source.is_empty():
		_move_pointer(event.position)
		get_viewport().set_input_as_handled()

func _begin_pointer(point: Vector2, source: Dictionary) -> void:
	_pressed_source=source
	_press_position=point
	_drag_active=false
	_pan_active=false
	_pressed_at=Time.get_ticks_msec()
	_last_pointer=point

func _move_pointer(point: Vector2) -> void:
	if _pressed_source.is_empty():return
	var offset: Vector2=point-_press_position
	if _touch_index>=0 and not _drag_active and _scroll.get_global_rect().has_point(_press_position):
		# A quick vertical swipe scrolls long inventories; a short hold picks up
		# a piece. Mouse dragging and touches on the body remain immediate.
		if not _pan_active and Time.get_ticks_msec()-_pressed_at<180 and absf(offset.y)>22 and absf(offset.y)>absf(offset.x):_pan_active=true
		if _pan_active:
			_scroll.scroll_vertical-=roundi(point.y-_last_pointer.y)
			_last_pointer=point
			return
	if not _drag_active and point.distance_to(_press_position)>22 and _pressed_source.id!=&"":
		if not _editable:
			_message("Equipo bloqueado: solo puedes consultar.")
			return
		var unit:=_profile.inventory.find(_pressed_source.id)
		if unit==null:return
		_drag_active=true
		_ghost_label.text=unit.definition.display_name.replace(" ","\n")
		_ghost_emblem.bind_unit(unit)
		_ghost.show()
		mannequin.highlight_targets(unit.instance_id,_editable)
	if _drag_active:
		_ghost.global_position=(point+Vector2(26,-70)).clamp(global_position,global_position+size-_ghost.size)

func _end_pointer(point: Vector2) -> void:
	var source:=_pressed_source.duplicate()
	var dragging: bool=_drag_active
	var panning: bool=_pan_active
	cancel_drag()
	if source.is_empty() or panning:return
	if dragging:
		var slot: StringName=mannequin.slot_at(point)
		if slot!=&"":_try_equip(source.id,slot)
		elif _scroll.get_global_rect().has_point(point) and source.slot!=&"":
			_selected_slot=source.slot
			_store_selected_slot()
		else:_message("Movimiento cancelado: suelta en una ranura compatible o en la bandeja.")
	elif point.distance_to(_press_position)<22:
		if source.slot!=&"":_slot_clicked(source.slot)
		elif source.id!=&"":_select_unit(source.id)

func cancel_drag() -> void:
	_pressed_source.clear()
	_drag_active=false
	_pan_active=false
	_touch_index=-1
	if _ghost!=null:_ghost.hide()
	if mannequin!=null:mannequin.clear_targets()

func _state_text(unit: OrganInstance) -> String:
	if unit.definition.is_basic:return "BÁSICO"
	match unit.state:
		OrganInstance.State.COMMITTED:return "APOSTADO"
		OrganInstance.State.COOLDOWN:return "COOLDOWN"
		OrganInstance.State.LOST:return "PERDIDO"
	return "DISPONIBLE"

func _button(caption: String) -> Button:
	var button:=Button.new()
	button.text=caption
	button.custom_minimum_size.y=132
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font",ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size",32)
	button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(func() -> void:feedback_requested.emit("relay"))
	return button

func _label(caption: String, font_size: int) -> Label:
	var label:=Label.new()
	label.text=caption
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",font_size)
	return label
