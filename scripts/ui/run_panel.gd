class_name RunPanel
extends Control

signal start_requested(legacy_confirmed: bool)
signal continue_requested
signal extract_requested
signal risk_requested(accepted: bool)
signal workshop_requested
signal world_requested

var return_to_world: bool = false

var backdrop: ColorRect
var panel: PanelContainer
var title: Label
var detail: Label
var amounts: Label
var primary: Button
var secondary: Button
var workshop: Button
var legacy_start: Button
var _mode: StringName = &""
var _confirm_legacy: bool = false
var _transition: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.015, 0.025, 0.02, 0.50)
	add_child(backdrop)
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", OperatingTheme.plate("panel"))
	add_child(panel)
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + side, 22)
	panel.add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 14)
	scroll.add_child(layout)
	title = _label(42)
	title.add_theme_font_override("font", load("res://assets/fonts/terminal.fnt"))
	layout.add_child(title)
	detail = _label(29)
	layout.add_child(detail)
	amounts = _label(31)
	amounts.add_theme_color_override("font_color", Color("cbae71"))
	layout.add_child(amounts)
	primary = _button("RunPrimary", layout)
	secondary = _button("RunSecondary", layout)
	workshop = _button("RunWorkshop", layout)
	workshop.text = "TALLER · ÓRGANOS Y TIENDA"
	workshop.pressed.connect(func() -> void: workshop_requested.emit())
	primary.pressed.connect(_primary)
	secondary.pressed.connect(_secondary)
	legacy_start = Button.new()
	legacy_start.name = "LegacyStartRun"
	legacy_start.text = "INICIAR RUN…"
	legacy_start.custom_minimum_size = Vector2(300, 132)
	legacy_start.add_theme_font_size_override("font_size", 28)
	add_child(legacy_start)
	legacy_start.pressed.connect(func() -> void:
		_confirm_legacy = true
		show_legacy_confirmation())
	resized.connect(_fit)
	_fit()
	hide()

func _label(font_size: int) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _button(node_name: String, parent: Node) -> Button:
	var button := Button.new()
	button.name = node_name
	button.custom_minimum_size.y = 132
	parent.add_child(button)
	return button

func _fit() -> void:
	if panel == null: return
	var safe := MobileSafeArea.bounds(self, 0, get_meta("safe_area_override", Rect2()))
	var wide := safe.size.x > safe.size.y
	panel.position = safe.position + Vector2(safe.size.x * (0.16 if wide else 0.035), safe.size.y * (0.07 if wide else 0.42))
	panel.size = Vector2(safe.size.x * (0.68 if wide else 0.93), safe.size.y * (0.88 if wide else 0.55))
	legacy_start.position = safe.position + Vector2(safe.size.x - 320, 170)

func render(run: RunSession, defaults: RunCasinoConfig, busy: bool, can_workshop: bool) -> void:
	visible = run != null
	if run == null: return
	primary.disabled = busy
	secondary.disabled = busy
	workshop.disabled = busy or not can_workshop
	legacy_start.disabled = busy
	legacy_start.visible = run.phase == RunSession.Phase.LEGACY and can_workshop and not _confirm_legacy
	backdrop.visible = run.phase not in [RunSession.Phase.PLAYING, RunSession.Phase.LEGACY] \
		or run.risk.status == RunRiskOffer.Status.PENDING or _confirm_legacy
	panel.visible = backdrop.visible
	if not panel.visible: return
	primary.show()
	secondary.hide()
	workshop.visible = can_workshop
	amounts.show()
	if run.phase != RunSession.Phase.LEGACY: _confirm_legacy = false
	if _confirm_legacy:
		show_legacy_confirmation()
		return
	if run.risk.status == RunRiskOffer.Status.PENDING:
		_mode = &"risk"
		title.text = "OFERTA DE RIESGO ×2"
		detail.text = "TU MANO: %d%s\nRoba una carta obligatoria ahora. Si ganas, duplicas el beneficio, limitado por la reserva del rival." % [run.engine.player_hand.total(), " · BLANDO" if run.engine.player_hand.is_soft() else ""]
		amounts.text = "Perder cuesta la apuesta normal. PUSH: cambio 0.\nLa carta será la siguiente del mazo."
		primary.text = "ACEPTAR · ROBAR UNA CARTA"
		secondary.text = "RECHAZAR · SIN COSTE"
		secondary.show()
		return
	match run.phase:
		RunSession.Phase.LOBBY:
			_mode = &"start"
			title.text = defaults.display_name
			detail.text = "CUATRO CRUPIERES\nCumple el objetivo visible de cada encuentro. Extrae tu beneficio o continúa arriesgando tus fichas."
			amounts.text = "Capital inicial: %d fichas\nCréditos permanentes: %d\nBalance provisional" % [defaults.starting_chips, run.profile.credits]
			primary.text = "INICIAR RUN"
		RunSession.Phase.INTRO:
			_mode = &"intro"
			var dealer := run.config.dealers[run.dealer_index]
			title.text = dealer.display_name
			detail.text = "CRUPIER %d / 4%s\nSe planta con 17, también blando. Natural 3:2; pago limitado por reserva." % [dealer.position, " · JEFE FINAL" if dealer.position == 4 else ""]
			if run.config.content_id != &"":
				detail.text = "CRUPIER %d / 4 · %s\n%s\n%s" % [dealer.position, dealer.encounter_definition.objective.display_name, CasinoDialogue.line(dealer.dealer_id,&"intro"), run.encounter.objective.progress(run.encounter.public_state()).get("text", "Agota la reserva del rival.")]
			amounts.text = "RESERVA  %s fichas\nTUS FICHAS  %s" % [RunEconomy.format_chips(run.engine.economy.reserve), run.engine.format_chips(run.engine.balance)]
			primary.hide()
		RunSession.Phase.DECISION:
			_mode = &"decision"
			title.text = "CRUPIER DERROTADO"
			var next_dealer:=run.config.dealers[run.dealer_index+1]
			var next_reserve:=run.engine.balance if next_dealer.encounter_definition.objective is CollarObjective else next_dealer.starting_chips*2
			detail.text = "Siguiente: %s · reserva %s\nContinuar arriesga tus fichas de run. Los créditos permanentes se conservan." % [next_dealer.display_name,RunEconomy.format_chips(next_reserve)]
			amounts.text = _economic_text(run) + "\nEXTRACCIÓN  +%d créditos" % run.estimated_credits()
			primary.text = "EXTRAER · +%d CRÉDITOS" % run.estimated_credits()
			secondary.text = "CONTINUAR AL SIGUIENTE CRUPIER"
			var entry_error:=run.entry_error(run.config,run.dealer_index+1,run.engine.balance)
			if not entry_error.is_empty():
				secondary.disabled=true
				detail.text+="\n"+entry_error+"\nPuedes extraer."
			secondary.show()
			if next_dealer.critical_slot != &"" and entry_error.is_empty():
				var critical := run.profile.equipment.unit_at(next_dealer.critical_slot)
				detail.text += "\nÓRGANO CRÍTICO: %s. Perderlo termina la run. Debes conservarlo y ganar la decisiva." % critical.definition.display_name
		RunSession.Phase.LOST, RunSession.Phase.EXTRACTED, RunSession.Phase.COMPLETED:
			_mode = &"start"
			title.text = "RUN PERDIDA" if run.phase == RunSession.Phase.LOST else ("CASINO SUPERADO" if run.phase == RunSession.Phase.COMPLETED else "EXTRACCIÓN COMPLETADA")
			detail.text = "%d / 4 rivales derrotados. %s\nÓrganos perdidos: %s" % [run.defeated,
				"Las fichas temporales se pierden." if run.phase == RunSession.Phase.LOST else "Beneficio convertido una sola vez.", _loss_names(run)]
			amounts.text = _economic_text(run) + "\nCRÉDITOS OBTENIDOS  +%d\nCRÉDITOS PERMANENTES  %d" % [int(run.summary.credits), run.profile.credits]
			if run.config.content_id != &"":
				amounts.text += "\nPRIMERA VICTORIA  +%d créditos" % int(run.summary.get("first_clear_bonus",0))
				detail.text += "\n" + CasinoDialogue.line(run.config.dealers[run.dealer_index].dealer_id, &"extraction" if run.phase == RunSession.Phase.EXTRACTED else (&"defeated" if run.phase == RunSession.Phase.COMPLETED else &"player_defeat"))
			primary.text = "INICIAR NUEVA RUN"
			if return_to_world:
				_mode = &"world"
				primary.text = "VOLVER AL MAPA"
				workshop.hide()

func _economic_text(run: RunSession) -> String:
	return "INICIALES  %s    /    FINALES  %s\nBENEFICIO NETO  %s fichas" % [RunEconomy.format_chips(run.initial_units),
		run.engine.format_chips(run.engine.balance), RunEconomy.format_chips(run.engine.balance - run.initial_units)]

func _loss_names(run: RunSession) -> String:
	var names := PackedStringArray()
	for row: Dictionary in run.lost_organs: names.append(row.name)
	return "ninguno" if names.is_empty() else ", ".join(names)

func show_legacy_confirmation() -> void:
	_mode = &"legacy"
	backdrop.show()
	panel.show()
	legacy_start.hide()
	title.text = "ABANDONAR MESA HEREDADA"
	detail.text = "La nueva run sustituye las fichas de esta mesa por el capital inicial del casino. Estas fichas no se convierten en créditos."
	amounts.text = "Conservas créditos, inventario, compras y pérdidas. Se mantiene la copia de la partida anterior."
	primary.text = "CONFIRMAR · INICIAR RUN"
	secondary.text = "CANCELAR · VOLVER A LA MESA"
	primary.show()
	secondary.show()
	workshop.hide()

func _primary() -> void:
	match _mode:
		&"world": world_requested.emit()
		&"start": start_requested.emit(false)
		&"legacy": start_requested.emit(true)
		&"decision": extract_requested.emit()
		&"risk": risk_requested.emit(true)

func _secondary() -> void:
	match _mode:
		&"legacy":
			_confirm_legacy = false
			panel.hide()
			backdrop.hide()
			legacy_start.show()
		&"decision": continue_requested.emit()
		&"risk": risk_requested.emit(false)

func intro_motion() -> void:
	if _transition != null and _transition.is_valid(): _transition.kill()
	panel.modulate.a = 0.0
	_transition = create_tween()
	_transition.tween_property(panel, "modulate:a", 1.0, 0.18)
