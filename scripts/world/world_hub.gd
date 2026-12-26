class_name WorldHub
extends Node

enum Screen { MAP, TABLE }
enum Navigation { WORLD_MAP, LOCATION_SELECTED, WORKSHOP, RUN_LOADING, IN_RUN, RUN_RESULTS, RETURNING_TO_MAP }

@export var save_path: String = SaveStore.DEFAULT_PATH
@export var persistence_enabled: bool = true
@export var development_encounters: bool = false
@export var catalog: WorldCatalog = preload("res://resources/world/world_map.tres")
@export var casino_config: RunCasinoConfig = preload("res://resources/casino_01/casino_01.tres")

var controller: GameController
var table_ui: TableUI
var map_view: WorldMapView
var screen: Screen = Screen.MAP
var _surface: Control
var _panels: Control
var _legacy_back: Button
var _dialog: PanelContainer
var _shade: ColorRect
var _dialog_title: Label
var _dialog_text: Label
var _confirm: Button
var _cancel: Button
var _selection: StringName
var _ready_complete: bool = false
var _transitioning: bool = false
var _transition_target: Navigation = Navigation.WORLD_MAP
var _curtain: ColorRect
var transition_seconds: float = .14
var _menu_button: Button
var _guide_button: Button
var duel_bridge: DuelBridge
var duel_panel: DuelPanel
var _duel_button: Button
var _learn_button: Button

func _ready() -> void:
	var errors := catalog.validation_errors()
	assert(errors.is_empty(), "Invalid world configuration: " + str(errors))
	# The casino scene, controller, inventory and wallet remain the same objects.
	var table_scene:=catalog.find(&"casino_01").destination_scene
	if table_scene==null:table_scene=load("res://casino_table.tscn")
	var table := table_scene.instantiate()
	controller = table.get_node("GameController")
	controller.save_path = save_path
	controller.persistence_enabled = persistence_enabled
	controller.world_enabled = true
	controller.world_progress_enabled = catalog.content_version >= 11
	controller.run_config = casino_config
	controller.development_encounters = development_encounters
	add_child(table)
	table_ui = table.get_node("Interface/TableUI")
	table_ui.run_panel.return_to_world = true
	table_ui.run_panel.world_requested.connect(return_to_map)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_surface = Control.new()
	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.theme = table_ui.theme
	layer.add_child(_surface)
	map_view = WorldMapView.new()
	map_view.catalog = catalog
	_surface.add_child(map_view)
	map_view.location_selected.connect(select_location)
	map_view.legacy_requested.connect(resume_legacy)
	_panels = Control.new()
	_panels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_surface.add_child(_panels)
	for panel: Control in [table_ui.inventory_panel, table_ui.shop_panel]:
		panel.reparent(_panels, false)
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.visibility_changed.connect(func() -> void: _sync.call_deferred())
	_legacy_back = Button.new()
	_legacy_back.text = "VOLVER AL MAPA"
	_legacy_back.position = Vector2(24, 170)
	_legacy_back.custom_minimum_size = Vector2(310, 132)
	_legacy_back.add_theme_font_size_override("font_size", 28)
	_legacy_back.pressed.connect(return_to_map)
	_surface.add_child(_legacy_back)
	_build_dialog()
	# A single menu shared by map/table/workshop. It stays reachable when the
	# table canvas is hidden and does not duplicate preference ownership.
	var menu_layer := CanvasLayer.new()
	menu_layer.layer = 4
	add_child(menu_layer)
	table_ui._pause_overlay.reparent(menu_layer, false)
	table_ui._settings.reparent(menu_layer, false)
	for panel: Control in [table_ui._pause_overlay, table_ui._settings]: panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var row := HBoxContainer.new()
	map_view._header.get_child(0).add_child(row)
	_menu_button = Button.new()
	_menu_button.text = "AJUSTES"
	_menu_button.custom_minimum_size.y = 132
	_menu_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_menu_button)
	_menu_button.pressed.connect(func() -> void: table_ui.open_options(false, true))
	_guide_button = Button.new()
	_guide_button.text = "GUÍA · PRIMEROS PASOS"
	_guide_button.custom_minimum_size.y = 132
	_guide_button.add_theme_font_override("font", ThemeDB.fallback_font)
	_guide_button.add_theme_font_size_override("font_size", 28)
	_guide_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_guide_button)
	_guide_button.pressed.connect(func() -> void: table_ui.open_options(true, true))
	table_ui._settings.visibility_changed.connect(func() -> void: _sync.call_deferred())
	if OS.has_feature("mobile"): get_tree().quit_on_go_back = false
	_curtain = ColorRect.new()
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_curtain.color = Color("091011")
	_surface.add_child(_curtain)
	_curtain.hide()
	var close: Button = table_ui.inventory_panel.find_child("CloseInventory", true, false)
	if close.pressed.is_connected(table_ui.inventory_panel.hide): close.pressed.disconnect(table_ui.inventory_panel.hide)
	close.pressed.connect(_close_workshop)
	controller.state_changed.connect(_sync)
	duel_bridge = DuelBridge.new(controller)
	var duel_layer := CanvasLayer.new()
	duel_layer.layer = 3
	add_child(duel_layer)
	duel_panel = DuelPanel.new()
	duel_layer.add_child(duel_panel)
	duel_panel.connect_bridge(duel_bridge, table_ui.preferences)
	duel_panel.closed.connect(_sync)
	duel_panel.visibility_changed.connect(_sync)
	_duel_button = Button.new()
	_duel_button.text = "DUELO · CONTRA BOT"
	_duel_button.custom_minimum_size.y = 120
	_duel_button.add_theme_font_size_override("font_size", 34)
	map_view._header.get_child(0).add_child(_duel_button)
	_duel_button.pressed.connect(func() -> void: open_duel())
	table_ui.inventory_panel.cards_requested.connect(func() -> void: open_duel())
	table_ui.inventory_panel._cards_button.show()
	if _active_session(): screen = Screen.TABLE
	_ready_complete = true
	controller._render()
	_sync()
	if duel_bridge.model != null: open_duel()

func open_duel(tutorial_id: String = "") -> void:
	if controller.busy or _transitioning or not controller.save_error.is_empty() or _active_session(): return
	if not tutorial_id.is_empty() and StringName(tutorial_id) not in controller.profile.world_unlocked: return
	table_ui.inventory_panel.hide()
	table_ui.shop_panel.hide()
	close_dialog()
	duel_panel.open(tutorial_id)
	_sync()

func navigation_state() -> Navigation:
	if _transitioning: return _transition_target
	if table_ui.inventory_panel.visible or table_ui.shop_panel.visible: return Navigation.WORKSHOP
	if screen == Screen.MAP: return Navigation.LOCATION_SELECTED if _dialog.visible else Navigation.WORLD_MAP
	if controller.run != null and controller.run.phase == RunSession.Phase.INTRO: return Navigation.RUN_LOADING
	return Navigation.IN_RUN if _active_session() else Navigation.RUN_RESULTS

func _travel(target: Navigation, action: Callable) -> void:
	if _transitioning: return
	_transitioning = true
	_transition_target = target
	_cancel.disabled = true
	_curtain.modulate.a = 0.0
	_curtain.show()
	var fade := create_tween()
	fade.tween_property(_curtain,"modulate:a",1.0,maxf(.001,transition_seconds))
	await fade.finished
	action.call()
	_sync()
	fade = create_tween()
	fade.tween_property(_curtain,"modulate:a",0.0,maxf(.001,transition_seconds))
	await fade.finished
	_curtain.hide()
	_transitioning = false
	_cancel.disabled = false
	_sync()

func _close_workshop() -> void:
	if _transitioning: return
	if screen == Screen.MAP:
		_travel(Navigation.RETURNING_TO_MAP,func() -> void: table_ui.inventory_panel.hide())
	else:
		table_ui.inventory_panel.hide()

func _active_session() -> bool:
	if controller.run == null: return false
	if controller.run.phase in [RunSession.Phase.INTRO, RunSession.Phase.PLAYING, RunSession.Phase.DECISION]: return true
	return controller.run.phase == RunSession.Phase.LEGACY and controller.engine.state not in [BlackjackEngine.State.BETTING, BlackjackEngine.State.GAME_OVER]

func _sync() -> void:
	if not _ready_complete: return
	if duel_panel != null and duel_panel.visible:
		_surface.hide()
		table_ui.hide()
		table_ui.set_world_visible(false)
		return
	_surface.show()
	var recovery := not controller.save_error.is_empty()
	if _active_session(): screen = Screen.TABLE
	var panels_open := table_ui.inventory_panel.visible or table_ui.shop_panel.visible
	_panels.visible = panels_open and not recovery
	table_ui.visible = screen == Screen.TABLE or recovery
	map_view.visible = screen == Screen.MAP and not panels_open and not recovery
	_legacy_back.visible = screen == Screen.TABLE and not _active_session() and not panels_open \
		and controller.run != null and controller.run.phase == RunSession.Phase.LEGACY and not recovery
	_legacy_back.disabled = controller.busy
	_menu_button.disabled = controller.busy or _transitioning or recovery
	if _duel_button != null: _duel_button.disabled = _menu_button.disabled or _active_session()
	_guide_button.disabled = _menu_button.disabled
	var topic := PlayerGuide.next_topic(table_ui.preferences, PackedStringArray(["world", "workshop", "blackjack"]))
	_guide_button.text = "GUÍA · PRIMEROS PASOS" if not topic.is_empty() else "CONSULTAR REGLAS"
	map_view.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if table_ui._settings.visible or not map_view.visible else SubViewport.UPDATE_ONCE
	var close: Button = table_ui.inventory_panel.find_child("CloseInventory", true, false)
	close.text = "VOLVER AL MAPA" if screen == Screen.MAP else "VOLVER"
	close.add_theme_font_size_override("font_size", 26 if screen == Screen.MAP else 34)
	if controller.profile != null:
		map_view.render(controller.profile.credits, controller.profile.world_unlocked, controller.busy or _transitioning,
			controller.run != null and controller.run.phase == RunSession.Phase.LEGACY,controller.profile)
	# A hidden casino is neither rendered nor allowed to play its ambient audio.
	table_ui.set_world_visible(screen == Screen.TABLE and not recovery and not panels_open)

func select_location(id: StringName) -> void:
	if screen != Screen.MAP or controller.busy or _transitioning or _dialog.visible \
			or table_ui.inventory_panel.visible or table_ui.shop_panel.visible or table_ui._settings.visible: return
	var location := catalog.find(id)
	if location == null: return
	_selection = id
	map_view.focus_location(id,table_ui.presentation.room.camera.reduced_motion)
	if not location.has_destination():
		show_message(location.display_name, location.description + "\n\nBLOQUEADO · CONTENIDO NO DISPONIBLE\nNo se cobran créditos.")
		return
	if not WorldUnlocks.owned(controller.profile, location):
		show_message(location.display_name, location.description + ("\n\nBLOQUEADO · %d créditos (PROVISIONAL).\nCréditos disponibles: %d.\nPago único, permanente entre runs y sesiones." % [location.unlock_cost,controller.profile.credits] if location.unlock_cost >= 0 else "\nPrecio no configurado. No se cobran créditos."))
		_confirm.visible = location.unlock_cost >= 0
		_confirm.disabled = controller.profile.credits < location.unlock_cost
		if location.requirement!=null:
			var meets:=location.requirement.matches(controller.profile)
			_dialog_text.text+="\nREQUISITO: "+location.requirement.describe(catalog)+(" · CUMPLIDO" if meets else " · PENDIENTE")
			_confirm.disabled = _confirm.disabled or not meets
		_confirm.text = "DESBLOQUEAR · %d CRÉDITOS" % location.unlock_cost
		if controller.profile.credits < location.unlock_cost: _dialog_text.text += "\nNo tienes créditos suficientes."
		return
	if not controller.can_manage_equipment():
		show_message(location.display_name, "Reanuda la mesa guardada y retira la selección pendiente antes de preparar otra run.")
		return
	show_message(location.display_name,location.description + "\n\nDISPONIBLE · Créditos: %d" % controller.profile.credits)
	var selected_config:=location.casino_config
	if selected_config==null and location.destination==&"casino_01":selected_config=casino_config
	if selected_config!=null:
		_dialog_text.text += "\nSUPERADO · Bonus inicial recibido." if controller.profile.casino_progress.has(String(selected_config.casino_id)) else "\nPrimera victoria del jefe: +%d créditos."%selected_config.first_clear_credits
		if controller.profile.casino_progress.has(String(selected_config.casino_id)) and not location.narrative.is_empty():_dialog_text.text+="\n"+location.narrative
		_dialog_text.text+="\nCapital %d fichas · apuestas %d–%d. Cuatro encuentros; extracción tras los tres primeros."%[selected_config.starting_chips,selected_config.minimum_bet,selected_config.maximum_bet]
		_dialog_text.text+="\nRIESGO: fichas de la run y órganos apostados. Balance provisional."
		for dealer:RunDealerDefinition in selected_config.dealers:
			if dealer.critical_slot==&"eye":
				_dialog_text.text+="\nEncuentro %d: requiere ojo especial equipado."%dealer.position
				break
	_confirm.text = "ENTRAR AL TALLER" if location.kind == WorldLocation.Kind.WORKSHOP else "INICIAR RUN"
	_confirm.disabled = false
	_confirm.show()
	if location.kind == WorldLocation.Kind.CASINO:
		_learn_button.text = "APRENDER DUELO" + (" · COMPLETADO" if String(location.location_id) in controller.profile.competitive.tutorials else "")
		_learn_button.show()
		_dialog_text.text += "\nENCUENTROS CLÁSICOS: conserva sus reglas y premios. APRENDER DUELO: tutorial jugable v2 con progreso separado."

func activate_selected() -> void:
	if _transitioning or not _dialog.visible or not _confirm.visible or _confirm.disabled or controller.busy: return
	var location := catalog.find(_selection)
	if location == null or not location.has_destination(): return
	if not WorldUnlocks.owned(controller.profile,location):
		confirm_unlock()
		return
	if not controller.can_manage_equipment(): return
	_confirm.disabled = true
	var workshop := location.kind == WorldLocation.Kind.WORKSHOP
	_travel(Navigation.WORKSHOP if workshop else Navigation.RUN_LOADING,func() -> void:
		close_dialog()
		if workshop:
			table_ui.inventory_panel.present()
		else:
			screen = Screen.TABLE
			# Each location selects data for the existing table/controller. Preserve
			# explicit Casino01 fixture overrides when already on that route.
			if location.casino_config!=null and (location.destination!=&"casino_01" or controller.run_config.casino_id!=&"casino_01"):
				controller.run_config=location.casino_config
			if controller.run.phase == RunSession.Phase.LEGACY: table_ui.run_panel.legacy_start.pressed.emit()
			else: controller.request_run_start())

func confirm_unlock() -> void:
	if _transitioning or not _dialog.visible or not _confirm.visible or _confirm.disabled or screen != Screen.MAP: return
	var location := catalog.find(_selection)
	_confirm.disabled = true
	var error := controller.request_world_unlock(location)
	if not error.is_empty():
		if controller.save_error.is_empty(): show_message("DESBLOQUEO", error)
		else: close_dialog()
	else:
		show_message("ACCESO DESBLOQUEADO", "Pago único guardado.\nCréditos disponibles: %d.\nVuelve al mapa y selecciona la ubicación para entrar." % controller.profile.credits)
	_sync()

func resume_legacy() -> void:
	if _transitioning or controller.busy or controller.run == null or controller.run.phase != RunSession.Phase.LEGACY: return
	screen = Screen.TABLE
	_sync()

func return_to_map() -> void:
	if _transitioning or controller.busy or _active_session(): return
	_travel(Navigation.RETURNING_TO_MAP,func() -> void:
		table_ui.inventory_panel.hide()
		table_ui.shop_panel.hide()
		screen = Screen.MAP
		close_dialog())

func show_message(title: String, detail: String) -> void:
	if _learn_button != null: _learn_button.hide()
	_dialog_title.text = title
	_dialog_text.text = detail
	_confirm.hide()
	_cancel.text = "VOLVER AL MAPA"
	_shade.show()
	_dialog.show()
	_fit_dialog()

func close_dialog() -> void:
	if _learn_button != null: _learn_button.hide()
	_dialog.hide()
	_shade.hide()
	_selection = &""
	if map_view != null: map_view.focus_location(&"",true)

func _build_dialog() -> void:
	_shade = ColorRect.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.01, .02, .02, .35)
	_surface.add_child(_shade)
	_dialog = PanelContainer.new()
	_surface.add_child(_dialog)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 24)
	_dialog.add_child(layout)
	_dialog_title = Label.new()
	_dialog_title.add_theme_font_size_override("font_size", 40)
	layout.add_child(_dialog_title)
	_dialog_text = Label.new()
	_dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialog_text.add_theme_font_size_override("font_size", 34)
	layout.add_child(_dialog_text)
	_learn_button = Button.new()
	_learn_button.custom_minimum_size.y = 132
	_learn_button.add_theme_font_size_override("font_size", 34)
	_learn_button.pressed.connect(func() -> void: open_duel(String(_selection)))
	layout.add_child(_learn_button)
	_learn_button.hide()
	_confirm = Button.new()
	_confirm.custom_minimum_size.y = 132
	_confirm.add_theme_font_size_override("font_size", 36)
	layout.add_child(_confirm)
	_confirm.pressed.connect(activate_selected)
	_cancel = Button.new()
	_cancel.custom_minimum_size.y = 132
	_cancel.add_theme_font_size_override("font_size", 36)
	layout.add_child(_cancel)
	_cancel.pressed.connect(close_dialog)
	_surface.resized.connect(_fit_dialog)
	# Wrapped labels compute their height after the new width has propagated.
	# Refit then, otherwise the first opening can retain a full-screen minimum.
	_dialog.minimum_size_changed.connect(func() -> void: _fit_dialog.call_deferred())
	close_dialog()

func _fit_dialog() -> void:
	if _dialog == null: return
	var safe := map_view.safe_bounds(32)
	var width := minf(safe.size.x, 920)
	_dialog.size = Vector2(width, 0)
	# Bottom placement leaves the selected building and its physical highlight
	# visible above the information panel on the primary portrait layout.
	var y := safe.size.y-_dialog.size.y if _surface.size.y > _surface.size.x else (safe.size.y-_dialog.size.y)/2.0
	_dialog.position = safe.position + Vector2((safe.size.x-width)/2.0,maxf(0,y))

func handle_back() -> void:
	if not _ready_complete or _transitioning: return
	if duel_panel != null and duel_panel.visible:
		duel_panel._request_back()
		return
	if table_ui._settings.visible:
		table_ui._settings.hide()
	elif table_ui.shop_panel.visible:
		controller.request_shop_back()
	elif table_ui.inventory_panel.visible:
		table_ui.inventory_panel.cancel_drag()
		_close_workshop()
	elif _dialog.visible:
		close_dialog()
	elif _active_session():
		controller.request_pause()
	else:
		table_ui.open_options(false, screen == Screen.MAP)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: handle_back()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		handle_back()
		get_viewport().set_input_as_handled()
