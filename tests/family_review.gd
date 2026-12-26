extends Node

@export_enum("Bankruptcy", "Forced Wager", "Price of Freedom", "Hand Countdown", "Dismantlement", "Last Organ", "El Collar") var scenario:int=0
@export var resume_saved:bool=false
var review_directory:String="res://.godot/h9-review"
var fast_tests:bool=false
var table:Node
var controller:GameController
var ui:TableUI
var tools_panel:PanelContainer

func _ready() -> void:
	if not OS.is_debug_build() or not review_directory.begins_with("res://.godot/"): return
	var path:=review_directory.path_join("case-%d.json"%scenario)
	if not resume_saved:
		var error:=SaveStore.new(path).write(FamilyFixtures.snapshot(scenario))
		if not error.is_empty(): push_error(error);return
	table=(load("res://casino_table.tscn") as PackedScene).instantiate()
	controller=table.get_node("GameController");ui=table.get_node("Interface/TableUI")
	controller.save_path=path;controller.development_encounters=true
	controller.run_config=FamilyFixtures.configuration(scenario)
	if fast_tests:
		controller.deal_delay=.001;controller.dealer_delay=.001;controller.intro_seconds=.001
		ui.result_hold_seconds=.02;ui.collection_seconds=.02;ui.collection_fade_seconds=.01
	add_child(table)
	if fast_tests: ui.encounter_notice.hold_seconds=.01
	_build_tools()
	get_window().title="Organ Blackjack · H9 · PERFIL AISLADO"

func _build_tools() -> void:
	var layer:=CanvasLayer.new();layer.layer=3;add_child(layer)
	var surface:=Control.new();surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);surface.mouse_filter=Control.MOUSE_FILTER_IGNORE;surface.theme=ui.theme;layer.add_child(surface)
	var toggle:=Button.new();toggle.text="DEV";toggle.position=Vector2(925,320);toggle.custom_minimum_size=Vector2(125,80);surface.add_child(toggle)
	tools_panel=PanelContainer.new();tools_panel.position=Vector2(24,420);tools_panel.custom_minimum_size.x=950;surface.add_child(tools_panel)
	var layout:=VBoxContainer.new();tools_panel.add_child(layout)
	var label:=Label.new();label.text="H9 · CONFIGURACIÓN DE ENSAYO · NO BALANCE H10";label.add_theme_font_size_override("font_size",28);layout.add_child(label)
	for i:int in range(5):
		var button:=Button.new();button.custom_minimum_size.y=100;button.text=["PREPARAR WIN (NATURAL)","PREPARAR LOSE","PREPARAR PUSH","AVANZAR RELOJ 60s · DEV","CERRAR DEV"][i];layout.add_child(button)
		if i<3: button.pressed.connect(prepare_hand.bind(i))
		elif i==3: button.pressed.connect(func() -> void:
			controller._advance_clock_elapsed(60000);tools_panel.hide())
		else: button.pressed.connect(tools_panel.hide)
	tools_panel.hide();toggle.pressed.connect(func() -> void: tools_panel.visible=not tools_panel.visible)

func prepare_hand(result:int) -> void:
	if controller.busy or not controller.run.can_play() or controller.engine.state!=BlackjackEngine.State.BETTING: return
	var ranks:Array[int]=[];ranks.assign([[1,9,13,7],[10,1,7,13],[12,12,8,8]][result])
	RunFixtures.prime(controller.run,ranks);controller._checkpoint();tools_panel.hide()
