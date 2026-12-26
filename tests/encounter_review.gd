extends Node

@export_enum("Mapa y bancarrota", "Laboratorio DEV de encuentros", "H8 completo - presión y ofertas") var scenario: int = 0
@export var resume_saved: bool = false
var review_directory: String = "res://.godot/h8-review"
var fast_tests: bool = false
var hub: WorldHub
var controller: GameController
var tools_panel: PanelContainer
var status: Label

static func development_config() -> RunCasinoConfig:
	var config := RunFixtures.fast_config()
	for dealer: RunDealerDefinition in config.dealers:
		dealer.encounter_definition.definition_id = &"development"
		dealer.encounter_definition.development_only = true
		dealer.encounter_definition.pressure.enabled = true
		dealer.encounter_definition.pressure.thresholds.assign([30,70])
		var first := EncounterPhase.new()
		first.phase_id=&"observation"
		first.display_name="Observación DEV"
		first.next_id=&"stress"
		var second := EncounterPhase.new()
		second.phase_id=&"stress"
		second.display_name="Diagnóstico DEV"
		second.required_pressure=30
		dealer.encounter_definition.phases.assign([first,second])
		dealer.encounter_definition.ability=EncounterAbilityDefinition.new()
		dealer.encounter_definition.offer=EncounterOfferDefinition.new()
	return config

static func create_snapshot(index: int) -> Dictionary:
	var run := RunFixtures.lobby()
	if index in [1,2]:
		run.start(expanded_config() if index==2 else development_config())
		run.enter_table()
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)

static func expanded_config() -> RunCasinoConfig:
	var config:=development_config()
	config.starting_chips=100;config.minimum_bet=10;config.maximum_bet=100;config.bet_step=10;config.risk_probability=0
	for i:int in range(config.dealers.size()):
		config.dealers[i].starting_chips=100+i*100
		var definition:=config.dealers[i].encounter_definition
		definition.pressure.thresholds=[]
		var first:=PressureThreshold.new();first.effect_id=&"attention";first.value=10
		first.effects[0].message="EL CRUPIER TE OBSERVA · Primer umbral descubierto"
		var repeat:=PressureThreshold.new();repeat.effect_id=&"warning";repeat.value=30;repeat.repeatable=true
		repeat.effects[0].message="TENSIÓN EN LA MESA · Puede reaccionar de nuevo tras bajar de 30"
		definition.pressure.rules=[first,repeat]
		var enter:=EncounterTransition.new();enter.transition_id=&"enter_stress";enter.from_phase=&"observation";enter.to_phase=&"stress"
		enter.condition=EncounterCondition.compare(&"pressure","ge",30)
		var back:=EncounterTransition.new();back.transition_id=&"return_observation";back.from_phase=&"stress";back.to_phase=&"observation"
		back.condition=EncounterCondition.compare(&"pressure","le",10)
		definition.transitions=[enter,back]
		definition.ability=null
		var pulse:=EncounterAbilityDefinition.new();pulse.ability_id=&"pulse";pulse.display_name="PULSO DE DIAGNÓSTICO"
		pulse.pressure_cost=0;pulse.automatic=true;pulse.repeatable=false
		var watch:=EncounterAbilityDefinition.new();watch.ability_id=&"watch";watch.display_name="VIGILANCIA"
		watch.pressure_cost=0;watch.automatic=true;watch.permanent=true;watch.repeatable=false
		definition.abilities=[pulse,watch]
		definition.offer=null
		var high:=EncounterOfferDefinition.new();high.offer_id=&"priority_trial";high.display_name="ENSAYO PRIORITARIO";high.automatic=true;high.priority=10
		var low:=EncounterOfferDefinition.new();low.offer_id=&"second_trial";low.display_name="SEGUNDO ENSAYO";low.automatic=true
		definition.offers=[high,low]
	return config

func _ready() -> void:
	if not OS.is_debug_build() or not review_directory.begins_with("res://.godot/"): return
	var path := review_directory.path_join("case-%d.json" % scenario)
	if not resume_saved:
		var error := SaveStore.new(path).write(create_snapshot(scenario))
		if not error.is_empty():
			push_error(error)
			return
	hub = (load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.save_path = path
	hub.development_encounters = true
	add_child(hub)
	controller = hub.controller
	controller.run_config = expanded_config() if scenario==2 else (development_config() if scenario == 1 else (load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration())
	if fast_tests:
		hub.transition_seconds = .001
		controller.deal_delay = .001
		controller.dealer_delay = .001
		controller.intro_seconds = .001
		hub.table_ui.result_hold_seconds = .02
		hub.table_ui.collection_seconds = .02
		hub.table_ui.collection_fade_seconds = .01
		hub.table_ui.encounter_notice.hold_seconds=.01
	_build_tools()
	controller._render()
	get_window().title = "Organ Blackjack · H8 · PERFIL AISLADO"

func _build_tools() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var surface := Control.new()
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.theme = hub.table_ui.theme
	layer.add_child(surface)
	var toggle := Button.new()
	toggle.text = "DEV"
	toggle.position = Vector2(925,305)
	toggle.custom_minimum_size = Vector2(125,80)
	surface.add_child(toggle)
	tools_panel = PanelContainer.new()
	tools_panel.position = Vector2(24,300)
	tools_panel.custom_minimum_size.x = 950
	surface.add_child(tools_panel)
	var layout := VBoxContainer.new()
	tools_panel.add_child(layout)
	status = Label.new()
	status.text = "H8 · VALORES PROVISIONALES · PERFIL AISLADO"
	status.add_theme_font_size_override("font_size",28)
	layout.add_child(status)
	for label: String in ["PRESIÓN +20", "PRESIÓN −20", "CONSUMIR 10", "FASE 2 · REQUIERE 30", "DIAGNÓSTICO · COSTE 10 · 2 MANOS", "DESACTIVAR · COOLDOWN 1 MANO", "OFERTA DEV", "CANCELAR OFERTA ANTES DE REPARTIR", "ESTADO Y EVENTOS", "PREPARAR WIN", "PREPARAR LOSE", "PREPARAR PUSH", "CERRAR DEV"]:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size.y = 80
		button.add_theme_font_size_override("font_size",30)
		layout.add_child(button)
		match label:
			"PRESIÓN +20": button.pressed.connect(func() -> void: pressure(20))
			"PRESIÓN −20": button.pressed.connect(func() -> void: pressure(-20))
			"CONSUMIR 10": button.pressed.connect(func() -> void: pressure(10,true))
			"FASE 2 · REQUIERE 30": button.pressed.connect(func() -> void: controller.request_encounter_phase())
			"DIAGNÓSTICO · COSTE 10 · 2 MANOS": button.pressed.connect(func() -> void: controller.request_encounter_ability())
			"DESACTIVAR · COOLDOWN 1 MANO": button.pressed.connect(func() -> void: controller.request_encounter_ability(false))
			"OFERTA DEV": button.pressed.connect(func() -> void:
				controller.request_encounter_offer()
				tools_panel.hide())
			"CANCELAR OFERTA ANTES DE REPARTIR": button.pressed.connect(func() -> void: controller.request_encounter_cancel())
			"ESTADO Y EVENTOS": button.pressed.connect(inspect_encounter)
			"PREPARAR WIN": button.pressed.connect(func() -> void: prepare_hand(0))
			"PREPARAR LOSE": button.pressed.connect(func() -> void: prepare_hand(1))
			"PREPARAR PUSH": button.pressed.connect(func() -> void: prepare_hand(2))
			_: button.pressed.connect(tools_panel.hide)
	tools_panel.hide()
	toggle.pressed.connect(func() -> void: tools_panel.visible = not tools_panel.visible)

func pressure(delta: int, consume: bool = false) -> void:
	var ok := controller.request_encounter_pressure(delta,consume)
	status.text = "PRESIÓN ACTUALIZADA" if ok else "ACCIÓN NO DISPONIBLE / RECURSO INSUFICIENTE"

func prepare_hand(outcome: int) -> void:
	if controller.busy or controller.run.phase != RunSession.Phase.PLAYING or controller.engine.state != BlackjackEngine.State.BETTING: return
	var ranks: Array[int] = []
	ranks.assign([[1,10,13,7],[10,1,7,13],[10,10,8,8]][outcome])
	RunFixtures.prime(controller.run,ranks)
	if scenario==0: controller.request_bet(controller.engine.maximum_bet())
	controller._checkpoint()
	tools_panel.hide()

func inspect_encounter() -> void:
	var e:=controller.run.encounter
	if e==null:
		status.text="SIN ENCUENTRO ACTIVO"
		return
	status.text="%s · EVENTOS %d · UMBRALES DESCUBIERTOS %s\nDETALLE EN SALIDA DE GODOT" % [EncounterController.State.keys()[e.state],e.event_sequence,str(e.queue.discovered)]
	print("H8 DEV · "+JSON.stringify(EncounterSaveCodec.encode(e)))
