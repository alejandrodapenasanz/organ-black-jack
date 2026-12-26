extends Node

# F6-only review. DEV funding and destinations never affect the normal profile.
@export_enum("Mapa y run completa", "Desbloqueo DEV 175 créditos", "Fondos insuficientes 50", "Derrota y taller", "Mesa heredada con ojo", "Run activa con ojo", "Extracción ya finalizada", "Victoria final guardada", "Derrota guardada") var scenario: int = 0
@export var resume_saved: bool = false

var review_directory: String = "res://.godot/h7-review"
var fast_tests: bool = false
var hub: WorldHub
var controller: GameController
var _tools: PanelContainer
var _toggle: Button
var _status: Label

func _ready() -> void:
	if not OS.is_debug_build(): return
	if not review_directory.begins_with("res://.godot/"):
		push_error("La revisión exige una carpeta aislada .godot.")
		return
	var path := review_directory.path_join("case-%d.json" % scenario)
	if not resume_saved:
		var error := SaveStore.new(path).write(create_snapshot(scenario))
		if not error.is_empty():
			push_error(error)
			return
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.save_path = path
	if scenario in [1,2]: hub.catalog = load("res://tests/run_world_tests.gd").development_catalog()
	add_child(hub)
	controller = hub.controller
	controller.development_shop_controls = true
	controller.run_config = (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	if scenario == 3: controller.run_config.starting_chips = 10
	if fast_tests:
		hub.transition_seconds = .001
		controller.deal_delay = .001
		controller.dealer_delay = .001
		controller.intro_seconds = .01
		hub.table_ui.result_hold_seconds = .05
		hub.table_ui.collection_seconds = .05
		hub.table_ui.collection_fade_seconds = .01
	_build_tools()
	controller._render()
	get_window().title = "Organ Blackjack · H7 · PERFIL DE PRUEBA · caso %d" % scenario

static func create_snapshot(index: int) -> Dictionary:
	if index == 4: return load("res://tests/run_review.gd").create_snapshot(7)
	var run := RunFixtures.lobby()
	var ability := OrganAbilitySystem.new()
	match index:
		1: run.profile.credits = 175
		2: run.profile.credits = 50
		3: run.profile.credits = 81
		5:
			run.start(RunFixtures.fast_config())
			run.enter_table()
			RunFixtures.prime(run, [10,10,3,8,4,2])
			run.begin_hand()
			for i: int in range(4): run.engine.deal_next_card()
			run.organs.commit_during_turn(run.engine, run.profile.equipment.unit_at(&"eye").instance_id, false)
			ability.activate(run.engine, run.organs, false)
		6:
			run.start(RunFixtures.fast_config())
			run.enter_table()
			RunFixtures.prime(run, [1,10,13,7])
			run.engine.select_bet(run.engine.maximum_bet())
			run.begin_hand()
			for i: int in range(4): run.engine.deal_next_card()
			RunFixtures.settle(run)
			run.after_collection()
			run.extract()
		7,8:
			run.start(RunFixtures.fast_config())
			run.enter_table()
			if index == 8: run.organs.select([run.profile.equipment.unit_at(&"eye").instance_id])
			for attempt: int in range(20):
				var ranks: Array[int] = []
				ranks.assign([1,10,13,7] if index == 7 else [10,1,7,13])
				RunFixtures.prime(run,ranks)
				run.engine.select_bet(run.engine.maximum_bet())
				run.begin_hand()
				for i: int in range(4): run.engine.deal_next_card()
				RunFixtures.settle(run)
				run.after_collection()
				if run.phase == RunSession.Phase.DECISION:
					run.continue_run()
					run.enter_table()
				if run.phase in [RunSession.Phase.COMPLETED,RunSession.Phase.LOST]: break
	return SaveCodec.encode(run.profile,run.engine,run.organs,ability,run)

func _build_tools() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var surface := Control.new()
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.theme = hub.table_ui.theme
	layer.add_child(surface)
	_toggle = Button.new()
	_toggle.text = "DEV"
	_toggle.position = Vector2(24,195)
	_toggle.custom_minimum_size = Vector2(130,85)
	_toggle.add_theme_font_size_override("font_size",28)
	surface.add_child(_toggle)
	_tools = PanelContainer.new()
	_tools.position = Vector2(24,290)
	_tools.custom_minimum_size.x = 900
	surface.add_child(_tools)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",16)
	_tools.add_child(layout)
	_status = Label.new()
	_status.text = "H7 · PERFIL AISLADO · CASO %d" % scenario
	_status.add_theme_font_size_override("font_size",30)
	layout.add_child(_status)
	for label: String in ["DEV +300 CRÉDITOS", "DEV · PREPARAR VICTORIA", "DEV · PREPARAR DERROTA", "DEV · RESTABLECER ACCESOS", "CERRAR DEV"]:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size.y = 110
		button.add_theme_font_size_override("font_size",30)
		layout.add_child(button)
		match label:
			"DEV +300 CRÉDITOS": button.pressed.connect(grant_credits)
			"DEV · PREPARAR VICTORIA": button.pressed.connect(func() -> void: prepare_hand(true))
			"DEV · PREPARAR DERROTA": button.pressed.connect(func() -> void: prepare_hand(false))
			"DEV · RESTABLECER ACCESOS": button.pressed.connect(reset_unlocks)
			_: button.pressed.connect(_tools.hide)
	_tools.hide()
	_toggle.pressed.connect(func() -> void: _tools.visible = not _tools.visible)
	for panel: Control in [hub.table_ui.inventory_panel,hub.table_ui.shop_panel]:
		panel.visibility_changed.connect(func() -> void:
			_toggle.visible = not hub.table_ui.inventory_panel.visible and not hub.table_ui.shop_panel.visible
			if not _toggle.visible: _tools.hide())

func grant_credits() -> void:
	controller.request_development_shop(&"credits")
	_status.text = "PERFIL DE PRUEBA · CRÉDITOS %d" % controller.profile.credits

func reset_unlocks() -> void:
	if not OS.is_debug_build() or not controller.save_path.begins_with("res://.godot/") \
			or hub.screen != WorldHub.Screen.MAP or not controller.can_manage_equipment() or hub._transitioning: return
	controller.profile.world_unlocked.assign(WorldUnlocks.INITIAL)
	controller._checkpoint()
	hub.close_dialog()
	_status.text = "ACCESOS DEV RESTABLECIDOS · SIN REEMBOLSO"

func prepare_hand(win: bool) -> void:
	if controller.busy or controller.run.phase != RunSession.Phase.PLAYING or controller.engine.state != BlackjackEngine.State.BETTING:
		_status.text = "Disponible entre manos de una run."
		return
	var ranks: Array[int] = []
	ranks.assign([1,10,13,7] if win else [10,1,7,13])
	RunFixtures.prime(controller.run,ranks)
	controller.request_bet(controller.engine.maximum_bet())
	controller._checkpoint()
	_tools.hide()
