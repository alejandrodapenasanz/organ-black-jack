class_name ShopPanel
extends PanelContainer

signal selection_requested(type_id: StringName)
signal confirmation_requested(token: int)
signal back_requested
signal development_requested(action: StringName)
signal feedback_requested(sound_id: String)

var _profile: PlayerProfile
var _shop: OrganShop
var _editable: bool = false
var _token: int = 0
var _credits: Label
var _message: Label
var _confirm: Button
var _scroll: ScrollContainer
var _body: VBoxContainer
var _development: VBoxContainer
var _preview: WorkbenchPreview
var _selected_type: StringName=&""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel",OperatingTheme.plate("panel"))
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)
	var fit := func() -> void: MobileSafeArea.apply_margins(self, margin, Vector4(40,40,40,40), get_meta("safe_area_override", Rect2()))
	resized.connect(fit)
	fit.call_deferred()
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := _label("TERMINAL DE SUMINISTROS", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var back := _button("VOLVER AL TALLER", "CloseShop")
	back.text="VOLVER"
	back.custom_minimum_size.x=240
	back.pressed.connect(func() -> void: back_requested.emit())
	header.add_child(back)
	_credits = _label("", 32)
	_credits.name = "Credits"
	layout.add_child(_credits)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 22)
	_scroll.add_child(_body)
	# Confirmation occupies a separate fixed area: double-tapping an item cannot
	# press a newly spawned confirmation button at the same screen coordinates.
	_message = _label("Elige un implante para revisar y confirmar su compra.", 25)
	_message.name = "PurchaseMessage"
	layout.add_child(_message)
	_confirm = _button("ELIGE UN IMPLANTE", "ConfirmPurchase")
	_confirm.disabled = true
	_confirm.pressed.connect(_confirm_order)
	layout.add_child(_confirm)
	hide()


func present() -> void:
	clear_confirmation()
	_message.add_theme_color_override("font_color",TableUI.CREAM)
	_message.text = "Elige un implante para revisar y confirmar su compra."
	show()
	_refresh()
	_scroll.scroll_vertical = 0


func render(profile: PlayerProfile, shop: OrganShop, editable: bool, development: bool) -> void:
	_profile = profile
	_shop = shop
	_editable = editable
	set_meta("development", development)
	if not editable:
		clear_confirmation()
	if visible:
		_refresh()


func show_quote(order: Dictionary) -> void:
	clear_confirmation()
	if order.has("error"):
		_message.text = order.error
		_message.add_theme_color_override("font_color",TableUI.RED)
		return
	_message.add_theme_color_override("font_color",TableUI.CREAM)
	var definition := _profile.catalog.find(order.type)
	_selected_type=definition.type_id
	_preview.show_definition(definition)
	_scroll.scroll_vertical=0
	_token = int(order.token)
	_message.text = "%s\nSe añadirá una unidad al inventario; podrás equiparla en el taller." % definition.display_name
	_confirm.text = "CONFIRMAR COMPRA · %d CRÉDITOS" % int(order.price)
	_confirm.disabled = not _editable


func show_result(result: Dictionary) -> void:
	clear_confirmation()
	if result.has("error"):
		_message.text = result.error
		_message.add_theme_color_override("font_color",TableUI.RED)
		return
	var unit: OrganInstance = result.unit
	_message.text = "COMPRA GUARDADA · −%d créditos\n%s · #%s almacenado. Elige de nuevo para comprar otra unidad." % [
		result.price, unit.definition.display_name, String(unit.instance_id).trim_prefix("organ_")]
	_message.add_theme_color_override("font_color",Color("abd6aa"))
	feedback_requested.emit("chip")
	_refresh()


func clear_confirmation() -> void:
	_token = 0
	if _confirm != null:
		_confirm.disabled = true
		_confirm.text = "ELIGE UN IMPLANTE"


func _confirm_order() -> void:
	if _token == 0 or not _editable:
		return
	var token := _token
	clear_confirmation()
	confirmation_requested.emit(token)


func _refresh() -> void:
	if _profile == null or _shop == null:
		return
	_credits.text = "CRÉDITOS PERMANENTES · %d" % _profile.credits
	for child: Node in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_preview=WorkbenchPreview.new()
	_body.add_child(_preview)
	_preview.show_definition(_profile.catalog.find(_selected_type))
	if get_meta("development", false):
		_development = VBoxContainer.new()
		_development.name = "ShopDevelopment"
		_body.add_child(_development)
		_development.add_child(_label("DEV · PERFIL AISLADO DE PRUEBA", 24))
		for action: String in ["credits", "discover", "unlock"]:
			var captions := {"credits": "DEV · AÑADIR 300 CRÉDITOS", "discover": "DEV · DESCUBRIR OJO", "unlock": "DEV · DESBLOQUEAR OJO"}
			var button := _button(captions[action], "DevShop_" + action)
			button.disabled = not _editable
			button.pressed.connect(func() -> void: development_requested.emit(StringName(action)))
			_development.add_child(button)
	_body.add_child(_label("IMPLANTES Y REEMPLAZOS\nComprar almacena la pieza. Equipar se realiza desde el taller.", 26))
	for definition: OrganDefinition in _profile.catalog.types():
		_add_entry(definition)


func _add_entry(definition: OrganDefinition) -> void:
	var plate:=PanelContainer.new()
	plate.add_theme_stylebox_override("panel",OperatingTheme.plate("button"))
	_body.add_child(plate)
	var entry := VBoxContainer.new()
	entry.name = "Catalog_" + String(definition.type_id)
	entry.add_theme_constant_override("separation", 10)
	plate.add_child(entry)
	var heading:=HBoxContainer.new()
	heading.add_theme_constant_override("separation",24)
	entry.add_child(heading)
	var emblem:=OrganEmblem.new()
	emblem.body_part=definition.body_part
	heading.add_child(emblem)
	var state := _profile.progress.record(definition.type_id)
	var offer := _shop.offer(definition.type_id)
	var owned: int = 0
	var equipped: int = 0
	for unit: OrganInstance in _profile.inventory.units():
		if unit.definition.type_id == definition.type_id:
			owned += 1
			if _profile.equipment.slot_of(unit.instance_id) != &"":
				equipped += 1
	var rarity: String = ["SIN CATEGORÍA", "COMMON", "RARE", "UNIQUE"][definition.rarity]
	var category: String = "ORGÁNICO BÁSICO" if definition.is_basic else "IMPLANTE · " + rarity
	var caption:=_label("%s\n%s · %s" % [definition.display_name, category,
		OrganEquipment.SLOT_NAMES.get(definition.body_part, definition.body_part)], 28)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(caption)
	entry.add_child(_label(definition.description, 25))
	if not definition.use_conditions.is_empty():
		entry.add_child(_label(definition.use_conditions, 23))
	var knowledge: String = "PENDIENTE DE DESCUBRIMIENTO"
	if state.discovered:
		knowledge = "DESCUBIERTO · DESBLOQUEADO" if state.unlocked else "DESCUBIERTO · BLOQUEADO"
	if definition.is_basic:
		knowledge = "REEMPLAZO GRATUITO · SIN HABILIDAD · NO APOSTABLE"
	elif definition.boss_exclusive or definition.rarity == OrganDefinition.Rarity.UNIQUE:
		knowledge += "\nEXCLUSIVO · SIN VENTA ORDINARIA"
	entry.add_child(_label("%s\nPoseídos: %d · Equipados: %d · Perdidos: %d · Comprados: %d" % [
		knowledge, owned, equipped, int(state.losses), int(state.purchases)], 24))
	if definition.is_basic:
		entry.add_child(_label("Solicítalo en un espacio vacío del taller. Se reutiliza el básico que ya poseas.", 24))
		return
	if _profile.catalog.is_commercial(definition.type_id):
		entry.add_child(_label("Base: %d · Descuento: %d%% · Precio: %d créditos" % [
			definition.base_price, int(offer.discount), int(offer.price)], 25))
	var reason: String = offer.error
	if not _editable:
		reason = "Termina la mano y retira cualquier selección para comprar."
	entry.add_child(_label("DISPONIBLE · STOCK ILIMITADO" if reason.is_empty() else reason, 24))
	var choose := _button("ELEGIR · %d CRÉDITOS" % int(offer.price) if reason.is_empty() else "NO DISPONIBLE",
		"Choose_" + String(definition.type_id))
	choose.disabled = not reason.is_empty()
	choose.pressed.connect(func() -> void: selection_requested.emit(definition.type_id))
	entry.add_child(choose)


func _button(caption: String, node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size.y = 132
	button.add_theme_font_override("font",ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", 34)
	button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(func() -> void:feedback_requested.emit("relay"))
	return button


func _label(caption: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = caption
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", maxi(32,font_size))
	return label

