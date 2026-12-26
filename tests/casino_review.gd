extends Node

@export var resume_saved: bool = false
@export_range(1,4) var casino_number:int=1
@export var review_directory: String = "res://.godot/h10-review"
var fast_tests: bool = false
var hub: WorldHub
var controller: GameController
var ui: TableUI
var tools_panel: PanelContainer

func _ready() -> void:
	if not OS.is_debug_build() or not review_directory.begins_with("res://.godot/"): return
	var path:=review_directory.path_join("profile.json")
	if not resume_saved:
		var run:=RunFixtures.lobby()
		if casino_number>1:
			# Explicit review preset, isolated under .godot. Never production rewards.
			run.profile.world_enabled=true;run.profile.world_progress_enabled=true
			run.profile.world_unlocked.append(StringName("casino_%02d"%casino_number))
		var error:=SaveStore.new(path).write(SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run))
		if not error.is_empty():push_error(error);return
	hub=(load("res://world_hub.tscn") as PackedScene).instantiate()
	hub.save_path=path
	if fast_tests: hub.transition_seconds=.001
	add_child(hub)
	controller=hub.controller;ui=hub.table_ui
	if casino_number>1 and not resume_saved:
		hub.select_location(StringName("casino_%02d"%casino_number))
	if fast_tests:
		controller.deal_delay=.001;controller.dealer_delay=.001;controller.intro_seconds=.02
		ui.result_hold_seconds=.02;ui.collection_seconds=.02;ui.collection_fade_seconds=.01;ui.encounter_notice.hold_seconds=.01
	_build_tools()
	get_window().title="Organ Blackjack · Casino %02d · PERFIL AISLADO"%casino_number

func _build_tools() -> void:
	var layer:=CanvasLayer.new();layer.layer=3;add_child(layer)
	var surface:=Control.new();surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);surface.mouse_filter=Control.MOUSE_FILTER_IGNORE;surface.theme=ui.theme;layer.add_child(surface)
	var toggle:=Button.new();toggle.text="DEV";toggle.position=Vector2(925,420);toggle.custom_minimum_size=Vector2(125,80);surface.add_child(toggle)
	tools_panel=PanelContainer.new();tools_panel.position=Vector2(24,520);tools_panel.custom_minimum_size.x=950;surface.add_child(tools_panel)
	var layout:=VBoxContainer.new();tools_panel.add_child(layout)
	var label:=Label.new();label.text="CONTENIDO REAL · CARTAS DEV · PERFIL AISLADO";label.add_theme_font_size_override("font_size",28);layout.add_child(label)
	for i:int in range(4):
		var button:=Button.new();button.custom_minimum_size.y=100;button.text=["PREPARAR WIN (NATURAL)","PREPARAR LOSE","PREPARAR PUSH","CERRAR DEV"][i];layout.add_child(button)
		if i<3:button.pressed.connect(prepare_hand.bind(i))
		else:button.pressed.connect(tools_panel.hide)
	tools_panel.hide();toggle.pressed.connect(func() -> void:tools_panel.visible=not tools_panel.visible)

func prepare_hand(result:int) -> void:
	if controller.busy or not controller.run.can_play() or controller.engine.state!=BlackjackEngine.State.BETTING:return
	var ranks:Array[int]=[];ranks.assign([[1,9,13,7],[10,1,7,13],[12,12,8,8]][result])
	RunFixtures.prime(controller.run,ranks);controller._checkpoint();tools_panel.hide()
