class_name DuelPanel
extends PanelContainer

signal closed
var bridge: DuelBridge
var preferences: PresentationPreferences
var tutorial: String = ""
var difficulty: int = 1
var room: CasinoEnvironment
var viewport: SubViewport
var _margin: MarginContainer
var _layout: VBoxContainer
var _body: VBoxContainer
var _scroll: ScrollContainer
var _title: Label
var _status: Label
var _portrait: SubViewportContainer
var _back: Button
var _audio: AudioStreamPlayer
var _effect_audio: AudioStreamPlayer
var _elapsed: float = 0
var _confirm_abandon: bool = false
var _selected_bet: int = 10
var _last_round: int = 0
var _last_completed: int = 0
var safe_area_override: Rect2

const LESSONS: Dictionary = {
	"casino_01": "FUNDAMENTOS · Ajusta tu apuesta y confirma. Pedir añade una carta; Plantarse termina tu turno. Ganas contra la banca, no directamente contra el otro jugador. Natural paga3:2; PUSH devuelve la apuesta.",
	"casino_02": "ÓRGANOS · Puedes arriesgar tu ojo real antes de repartir o durante tu turno. Ganar lo conserva con cooldown hasta fin del duelo; perder lo elimina permanentemente; PUSH lo conserva. El taller ofrece básicos gratis sin habilidad y recompra de especiales.",
	"casino_03": "TRAMPAS · Compra y equipa hasta3cartas con30de preparación. Sus ventanas y defensas son distintas. El rival recibe señales genéricas, nunca el nombre de tu trampa. No se puede deshacer una carta ya robada.",
	"casino_04": "COMPETICIÓN · Diez rondas contra banca común. Más créditos gana; empate abre muerte súbita. Administra apuestas, órganos y cartas. Ambos podéis ganar o perder la misma ronda.",
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = OperatingTheme.create()
	add_theme_stylebox_override("panel", OperatingTheme.plate("panel"))
	_margin = MarginContainer.new()
	add_child(_margin)
	_layout = VBoxContainer.new()
	_layout.add_theme_constant_override("separation", 12)
	_margin.add_child(_layout)
	_title = _label("SALA DE DUELO", 44)
	_layout.add_child(_title)
	_status = _label("", 34)
	_layout.add_child(_status)
	_portrait = SubViewportContainer.new()
	_portrait.stretch = true
	_portrait.stretch_shrink = 1
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout.add_child(_portrait)
	viewport = SubViewport.new()
	viewport.own_world_3d = true
	viewport.handle_input_locally = false
	_portrait.add_child(viewport)
	room = CasinoEnvironment.new()
	viewport.add_child(room)
	# Portrait framing is fixed; no free camera or full-screen pixel filter.
	room.camera.base_position = Vector3(0, 2.45, 2.2)
	room.camera.base_target = Vector3(0, 2.1, -1.3)
	room.camera.reset()
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_layout.add_child(_scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 14)
	_scroll.add_child(_body)
	_back = _button("VOLVER AL MAPA", _request_back)
	_layout.add_child(_back)
	_audio = AudioStreamPlayer.new()
	_audio.stream = load("res://assets/audio/room.wav")
	add_child(_audio)
	_effect_audio = AudioStreamPlayer.new()
	add_child(_effect_audio)
	resized.connect(_fit)
	visibility_changed.connect(_visibility)
	_fit()
	hide()

func connect_bridge(value: DuelBridge, options: PresentationPreferences) -> void:
	bridge = value
	preferences = options
	bridge.changed.connect(render)

func open(location: String = "") -> void:
	tutorial = location
	_confirm_abandon = false
	if bridge.model != null:
		tutorial = str(bridge.metadata.tutorial)
		difficulty = int(bridge.metadata.difficulty)
	var config_path := "res://resources/casino_01/casino_01.tres" if tutorial.is_empty() else "res://resources/%s/%s.tres" % [tutorial, tutorial]
	var config: RunCasinoConfig = load(config_path)
	room.apply_environment(config)
	room.dealer.apply_variant(config.dealers[0 if tutorial != "casino_04" else 3])
	if preferences != null: room.camera.set_reduced(preferences.reduced_motion)
	show()
	render()

func _fit() -> void:
	if _margin == null: return
	MobileSafeArea.apply_margins(self, _margin, Vector4(28, 20, 28, 20), safe_area_override)
	_portrait.custom_minimum_size.y = clampf(size.y * 0.22, 180, 390)
	# Content stays readable on wide windows, with safe gutters on either side.
	var gutter := maxi(28, int((size.x - 1150) / 2))
	_margin.add_theme_constant_override("margin_left", gutter)
	_margin.add_theme_constant_override("margin_right", gutter)

func _visibility() -> void:
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	if not visible: _audio.stop()
	elif preferences == null or preferences.sound:
		_audio.volume_db = linear_to_db(maxf(0.001, 0.25 * (preferences.ambience_volume if preferences != null else 1.0)))
		_audio.play()

func _process(delta: float) -> void:
	if not visible or _confirm_abandon or bridge == null or bridge.model == null or not bridge.error.is_empty(): return
	_elapsed += delta
	if _elapsed < 0.4: return
	_elapsed = 0
	if bridge.model.phase in [DuelSession.Phase.RESULT, DuelSession.Phase.FINISHED]: return
	var view := bridge.model.observation("bot")
	var choice := DuelBotPolicy.new(int(bridge.metadata.difficulty) as DuelBotPolicy.Difficulty).choose(view)
	if not choice.is_empty():
		bridge.submit("bot", choice.action, choice.data, int(view.revision))
		return
	# An empty attack window contains no choice; advance it through the authority.
	view = bridge.model.observation("human")
	if int(view.phase) == DuelSession.Phase.BEFORE_TURN and view.active == "human" and view.commands == [DuelBotPolicy.command("pass")]:
		bridge.submit("human", "pass", {}, int(view.revision))

func render() -> void:
	if not is_node_ready() or bridge == null: return
	for child: Node in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_title.text = "DUELO · BANCA COMÚN" if tutorial.is_empty() else "CAMPAÑA · " + tutorial.replace("_", " ").to_upper()
	_back.text = "VOLVER AL MAPA" if bridge.model == null or bridge.model.phase == DuelSession.Phase.FINISHED else "PAUSA / SALIR"
	if not bridge.error.is_empty():
		_body.add_child(_label("No se guardó la acción: " + bridge.error + "\nEl estado anterior sigue intacto. Reintenta la acción.", 32))
		_body.add_child(_button("REINTENTAR", func() -> void: bridge.error = ""; render()))
	if _confirm_abandon:
		_body.add_child(_label("DUELO EN PAUSA\nSalir cancela la mano sin resolver y termina el duelo como derrota. Las pérdidas ya confirmadas se conservan. Cerrar la aplicación permite reanudar.", 36))
		_body.add_child(_button("REANUDAR", func() -> void: _confirm_abandon = false; render()))
		_body.add_child(_button("ABANDONAR DUELO", func() -> void:
			_confirm_abandon = false
			_submit("abandon", {})))
		return
	if tutorial in LESSONS:
		_body.add_child(_label(LESSONS[tutorial], 31))
	if bridge.model == null:
		_status.text = "PREPARA EL RIESGO"
		_body.add_child(_label("100 créditos temporales ·10rondas\n30de preparación ·hasta3cartas\nEl ojo que apuestes puede perderse permanentemente. Los créditos de campaña permanecen separados.", 38))
		var chooser := OptionButton.new()
		for title: String in ["FÁCIL", "NORMAL", "DIFÍCIL"]: chooser.add_item(title)
		chooser.select(difficulty)
		chooser.custom_minimum_size.y = 112
		chooser.add_theme_font_size_override("font_size", 38)
		chooser.item_selected.connect(func(index: int) -> void: difficulty = index)
		_body.add_child(chooser)
		_body.add_child(_button("PREPARAR EQUIPAMIENTO", func() -> void:
			if bridge.start(difficulty, tutorial): render()))
		return
	var view := bridge.model.observation("human")
	_status.text = "TÚ %d  ·  RIVAL %d  |  RONDA %d/%d" % [view.players.human.credits, view.players.bot.credits, view.round, view.rules.rounds]
	if int(view.completed_rounds) >= int(view.rules.rounds): _status.text += " · MUERTE SÚBITA"
	if not view.table.is_empty() and int(view.phase) != DuelSession.Phase.BETTING:
		_hand("RIVAL", view.table.hands.bot.cards, int(view.table.hands.bot.count), int(view.table.hands.bot.total))
		_hand("BANCA", view.table.dealer, maxi(2, view.table.dealer.size()), -1)
		_hand("TU MANO", view.table.hands.human.cards, int(view.table.hands.human.count), int(view.table.hands.human.total))
	if int(view.round) != _last_round:
		_last_round = int(view.round)
		room.dealer.deal()
		_sound("res://assets/audio/card.wav")
	if int(view.completed_rounds) != _last_completed:
		_last_completed = int(view.completed_rounds)
		_sound("res://assets/audio/relay.wav")
	if int(view.phase) in [DuelSession.Phase.RESULT, DuelSession.Phase.FINISHED]:
		var outcome: int = int(view.table.hands.human.outcome) if not view.table.is_empty() else 0
		_body.add_child(_label(["MANO ANULADA", "GANAS A LA BANCA", "PIERDES ANTE LA BANCA", "PUSH · EMPATE", "BLACKJACK NATURAL"][outcome], 42))
		if not str(view.organ_result).is_empty(): _body.add_child(_label("ÓRGANO: " + _organ_text(str(view.organ_result)), 34))
		if int(view.phase) == DuelSession.Phase.FINISHED:
			_body.add_child(_label("DUELO EMPATADO" if str(view.winner).is_empty() else ("HAS GANADO EL DUELO" if view.winner == "human" else "EL RIVAL GANA EL DUELO"), 44))
			_body.add_child(_button("VOLVER AL MAPA", _request_back))
			return
	if int(view.phase) == DuelSession.Phase.PREPARATION:
		_body.add_child(_label("CARTAS · EQUIPAMIENTO\nPreparación disponible: %d · Equipadas: %d/3" % [view.budget, view.cards.size()], 38))
		if not view.cards_enabled: _body.add_child(_label("Las cartas se introducen en Casino03. Este recorrido usa blackjack y sus órganos habilitados.", 32))
		for card: String in view.cards: _body.add_child(_label("EQUIPADA · " + str(SpecialCardCatalog.CARDS[card].name), 32))
	if int(view.phase) == DuelSession.Phase.BETTING:
		var amounts: Array[int] = []
		for request: Dictionary in view.commands:
			if request.action == "bet": amounts.append(int(request.data.amount))
		if not amounts.is_empty():
			var row := HBoxContainer.new()
			_body.add_child(row)
			var spin := SpinBox.new()
			spin.min_value = amounts.min()
			spin.max_value = amounts.max()
			spin.step = 2
			spin.value = clampi(_selected_bet, amounts.min(), amounts.max())
			spin.custom_minimum_size = Vector2(260, 112)
			spin.add_theme_font_size_override("font_size", 42)
			row.add_child(spin)
			row.add_child(_button("CONFIRMAR APUESTA", func() -> void:
				_selected_bet = int(spin.value)
				_submit("bet", {"amount": _selected_bet})))
		else: _body.add_child(_label("Apuesta confirmada. Esperando al rival…", 34))
	if not str(view.committed).is_empty(): _body.add_child(_label("ÓRGANO APOSTADO · OJO REAL EN RIESGO", 34))
	if int(view.peek) >= 0: _body.add_child(_label("CONSULTA PRIVADA · Próxima carta: " + _card_text(int(view.peek)), 38))
	if view.interference: _body.add_child(_label("INTERFERENCIA · Puedes usar defensa sin conocer su origen.", 36))
	if not str(view.signal).is_empty(): _body.add_child(_label("SEÑAL NO FIABLE · " + str(view.signal), 32))
	if not view.intent.is_empty(): _body.add_child(_label("INTENCIÓN: " + ("PEDIR" if view.intent.action == "hit" else "PLANTARSE") + " · Confirma para ejecutarla.", 36))
	for request: Dictionary in view.commands:
		if request.action == "bet": continue
		var title := _command_text(request)
		var revision: int = view.revision
		_body.add_child(_button(title, func() -> void:
			bridge.submit("human", request.action, request.data, revision)))
		if request.action == "buy":
			_body.add_child(_label(str(SpecialCardCatalog.CARDS[request.data.card].description) + " · Consumible, solo Duelo/tutorial compatible.", 30))
	if view.commands.is_empty() and int(view.phase) not in [DuelSession.Phase.FINISHED, DuelSession.Phase.RESULT]: _body.add_child(_label("EL RIVAL ESTÁ DECIDIENDO…", 34))

func _submit(action: String, data: Dictionary) -> void:
	if bridge.model != null: bridge.submit("human", action, data, bridge.model.revision)

func _request_back() -> void:
	if bridge.model == null:
		hide()
		closed.emit()
	elif bridge.model.phase == DuelSession.Phase.FINISHED:
		if bridge.close_finished():
			hide()
			closed.emit()
	else:
		_confirm_abandon = true
		render()

func _hand(title: String, cards: Array, count: int, total: int) -> void:
	var text: String = title + (" · %d" % total if total >= 0 else "") + "\n"
	for value: int in cards: text += "[ " + _card_text(value) + " ]  "
	for _i: int in range(count - cards.size()): text += "[ ? ]  "
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", OperatingTheme.plate("button"))
	plate.add_child(_label(text.strip_edges(), 42))
	_body.add_child(plate)

static func _card_text(value: int) -> String:
	var card := PlayingCard.new(value % 13 + 1, (value / 13) as PlayingCard.Suit)
	return card.rank_text() + card.suit_symbol()

static func _organ_text(state: String) -> String:
	return {"lost": "PERDIDO PERMANENTEMENTE", "cooldown": "CONSERVADO · COOLDOWN HASTA FIN DEL DUELO", "available": "CONSERVADO Y DISPONIBLE", "cancelled": "DEVUELTO SIN PÉRDIDA"}.get(state, state)

static func _command_text(request: Dictionary) -> String:
	match str(request.action):
		"buy": return "COMPRAR · %s · %d" % [SpecialCardCatalog.CARDS[request.data.card].name, SpecialCardCatalog.CARDS[request.data.card].cost]
		"remove": return "RETIRAR · " + str(SpecialCardCatalog.CARDS[request.data.card].name)
		"ready": return "CONFIRMAR PREPARACIÓN"
		"organ": return "APOSTAR OJO · RIESGO PERMANENTE"
		"unselect_organ": return "RETIRAR SELECCIÓN DE OJO"
		"eye": return "CONSULTAR CON EL OJO"
		"next": return "PREPARAR SIGUIENTE RONDA"
		"pass": return "CONTINUAR SIN CARTA"
		"prepare": return "PEDIR" if request.data.action == "hit" else "PLANTARSE"
		"confirm": return "CONFIRMAR ACCIÓN"
		"use": return "USAR · " + str(SpecialCardCatalog.CARDS[request.data.card].name) + (" · CARTA %d" % (int(request.data.index) + 1) if request.data.has("index") else "")
	return str(request.action)

func _sound(path: String) -> void:
	if preferences != null and not preferences.sound: return
	_effect_audio.stream = load(path)
	_effect_audio.volume_db = linear_to_db(maxf(0.001, 0.4 * (preferences.effects_volume if preferences != null else 1.0)))
	_effect_audio.play()

static func _label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size", font_size)
	return label

static func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 112
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", 34)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(action)
	return button
