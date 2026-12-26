class_name PresentationOptions
extends PanelContainer

signal options_changed
signal pause_requested

var preferences: PresentationPreferences
var safe_area_override: Rect2
var topic: String = "world"
var _topics: PackedStringArray = []
var _margin: MarginContainer
var _settings_body: VBoxContainer
var _guide_body: VBoxContainer
var _message: Label
var _topic_choice: OptionButton
var _guide_text: Label
var _complete: Button
var _guide_open: Button
var _credits_body: VBoxContainer
var _credits_text: Label


func _ready() -> void:
	name = "PresentationOptions"
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = OperatingTheme.create()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	add_child(_margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	_margin.add_child(layout)
	var title := _label("TERMINAL · AJUSTES Y GUÍA", 36)
	layout.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 24)
	scroll.add_child(body)
	_settings_body = VBoxContainer.new()
	_settings_body.add_theme_constant_override("separation", 24)
	body.add_child(_settings_body)
	_toggle("ReducedMotion", "REDUCIR MOVIMIENTO", preferences.reduced_motion, func(value: bool) -> void: preferences.reduced_motion = value)
	_toggle("SoundEnabled", "SONIDO", preferences.sound, func(value: bool) -> void: preferences.sound = value)
	_volume("AmbienceVolume", "MÚSICA / AMBIENTE", preferences.ambience_volume, func(value: float) -> void: preferences.ambience_volume = value)
	_volume("EffectsVolume", "EFECTOS", preferences.effects_volume, func(value: float) -> void: preferences.effects_volume = value)
	var frames := OptionButton.new()
	frames.name = "FrameLimit"
	frames.add_theme_font_override("font", ThemeDB.fallback_font)
	frames.add_theme_font_size_override("font_size", 30)
	frames.custom_minimum_size.y = 132
	frames.add_item("FLUIDEZ · LÍMITE 60 FPS", 60)
	frames.add_item("AHORRO · LÍMITE 30 FPS", 30)
	frames.select(1 if preferences.frame_limit == 30 else 0)
	_settings_body.add_child(frames)
	frames.item_selected.connect(func(index: int) -> void:
		preferences.frame_limit = frames.get_item_id(index)
		_save())
	var pause := _button("PAUSAR / REANUDAR PARTIDA", _settings_body)
	pause.name = "PauseGame"
	pause.pressed.connect(func() -> void: pause_requested.emit())
	_settings_body.add_child(_label("Ajustes y guía no detienen El Collar. Usa PAUSAR antes de leer durante ese duelo.", 28))
	_guide_open = _button("GUÍA CONTEXTUAL", body)
	_guide_open.pressed.connect(func() -> void: show_guide(topic))
	_guide_body = VBoxContainer.new()
	_guide_body.add_theme_constant_override("separation", 24)
	body.add_child(_guide_body)
	_topic_choice = OptionButton.new()
	_topic_choice.name = "GuideTopics"
	_topic_choice.add_theme_font_override("font", ThemeDB.fallback_font)
	_topic_choice.add_theme_font_size_override("font_size", 30)
	_topic_choice.custom_minimum_size.y = 132
	for key: String in PlayerGuide.TOPICS:
		_topic_choice.add_item(PlayerGuide.TOPICS[key][0])
	_guide_body.add_child(_topic_choice)
	_topic_choice.item_selected.connect(func(index: int) -> void: show_guide(PlayerGuide.TOPICS.keys()[index]))
	_guide_text = _label("", 34)
	_guide_text.name = "GuideText"
	_guide_body.add_child(_guide_text)
	_complete = _button("ENTENDIDO · SIGUIENTE CONSEJO", _guide_body)
	_complete.name = "GuideComplete"
	_complete.pressed.connect(_acknowledge)
	var settings_back := _button("VOLVER A AJUSTES", _guide_body)
	settings_back.pressed.connect(show_settings)
	var credits_open := _button("CRÉDITOS Y LICENCIAS", _settings_body)
	credits_open.name = "OpenCredits"
	credits_open.pressed.connect(show_credits)
	_credits_body = VBoxContainer.new()
	_credits_body.add_theme_constant_override("separation", 24)
	body.add_child(_credits_body)
	_credits_text = _label("", 28)
	_credits_text.name = "LicenseText"
	_credits_text.add_theme_font_override("font", ThemeDB.fallback_font)
	_credits_body.add_child(_credits_text)
	_button("VOLVER A AJUSTES", _credits_body).pressed.connect(show_settings)
	_message = _label(preferences.error, 26)
	layout.add_child(_message)
	var retry := _button("REINTENTAR GUARDAR AJUSTES", layout)
	retry.name = "RetryPreferences"
	retry.pressed.connect(_save)
	_message.visibility_changed.connect(func() -> void: retry.visible = _message.visible)
	_message.visible = not preferences.error.is_empty()
	retry.visible = _message.visible
	var close := _button("VOLVER AL JUEGO", layout)
	close.name = "CloseOptions"
	close.pressed.connect(hide)
	resized.connect(fit)
	fit()
	show_settings()
	hide()


func _label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _button(value: String, parent: Node) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 132
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", 30)
	parent.add_child(button)
	return button


func _toggle(node_name: String, caption: String, value: bool, change: Callable) -> void:
	var button := CheckButton.new()
	button.name = node_name
	button.text = caption
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", 34)
	button.custom_minimum_size.y = 132
	button.button_pressed = value
	_settings_body.add_child(button)
	button.toggled.connect(func(enabled: bool) -> void: change.call(enabled); _save())


func _volume(node_name: String, caption: String, value: float, change: Callable) -> void:
	var label := _label("%s · %d %%" % [caption, roundi(value * 100)], 30)
	_settings_body.add_child(label)
	var slider := HSlider.new()
	slider.name = node_name
	slider.custom_minimum_size.y = 132
	slider.max_value = 100
	slider.step = 1
	slider.value = roundi(value * 100)
	_settings_body.add_child(slider)
	slider.value_changed.connect(func(amount: float) -> void:
		change.call(amount / 100.0)
		label.text = "%s · %d %%" % [caption, int(amount)]
		_save())


func _save() -> void:
	preferences.save()
	_message.text = preferences.error
	_message.visible = not preferences.error.is_empty()
	options_changed.emit()


func present(context: PackedStringArray, guide: bool = false) -> void:
	_topics = context
	var suggested := PlayerGuide.next_topic(preferences, context)
	topic = suggested if not suggested.is_empty() else context[0]
	_guide_open.text = "GUÍA · " + str(PlayerGuide.TOPICS[topic][0])
	if guide: show_guide(topic)
	else: show_settings()
	show()
	fit()


func show_settings() -> void:
	_settings_body.show()
	_guide_body.hide()
	_guide_open.show()
	_credits_body.hide()


func show_guide(key: String) -> void:
	if not PlayerGuide.TOPICS.has(key): return
	topic = key
	_settings_body.hide()
	_guide_open.hide()
	_guide_body.show()
	_credits_body.hide()
	_topic_choice.select(PlayerGuide.TOPICS.keys().find(topic))
	_guide_text.text = PlayerGuide.TOPICS[topic][1]
	_complete.text = "LEÍDO · SIGUIENTE CONSEJO" if preferences.completed_topics.has(topic) else "ENTENDIDO · SIGUIENTE CONSEJO"


func show_credits() -> void:
	_settings_body.hide()
	_guide_body.hide()
	_guide_open.hide()
	_credits_body.show()
	if not _credits_text.text.is_empty(): return
	var notes := "ORGAN BLACKJACK\n\nGeometría, cartas, tipografía y síntesis de audio creadas para este proyecto. Atlas e ilustración anatómica generados para el juego con imagegen.\n\nMOTOR Y COMPONENTES\n\n" + Engine.get_license_text()
	for component: Dictionary in Engine.get_copyright_info():
		notes += "\n\n" + str(component.get("name", ""))
		for part: Dictionary in component.get("parts", []):
			notes += "\n" + "\n".join(part.get("copyright", []))
			notes += "\n" + str(part.get("license", ""))
	var licenses := Engine.get_license_info()
	for license_name: String in licenses:
		notes += "\n\n" + license_name + "\n" + str(licenses[license_name])
	_credits_text.text = notes


func _acknowledge() -> void:
	preferences.complete(topic)
	_message.text = preferences.error
	_message.visible = not preferences.error.is_empty()
	options_changed.emit()
	var next := PlayerGuide.next_topic(preferences, _topics)
	if next.is_empty(): hide()
	else: show_guide(next)


func fit() -> void:
	if _margin == null: return
	# Center within the usable area, not the parent width: otherwise a narrow
	# inset on a wide window can enlarge this PanelContainer's minimum size,
	# emit resized again and recursively increase the margins without bound.
	var usable := MobileSafeArea.bounds(self, 0, safe_area_override)
	var side := maxf(32, (usable.size.x - 1000) * 0.5)
	MobileSafeArea.apply_margins(self, _margin, Vector4(side, 32, side, 32), safe_area_override)
