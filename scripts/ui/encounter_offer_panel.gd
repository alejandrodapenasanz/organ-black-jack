class_name EncounterOfferPanel
extends Control

signal decided(accepted: bool)
signal cancelled
var terms: Label
var accept: Button
var reject: Button
var cancel: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index=20
	var shade:=ColorRect.new()
	shade.color=Color(0,0,0,.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,40)
	add_child(margin)
	var fit := func() -> void: MobileSafeArea.apply_margins(self, margin, Vector4(40,40,40,40), get_meta("safe_area_override", Rect2()))
	resized.connect(fit)
	fit.call_deferred()
	var panel:=PanelContainer.new()
	margin.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var layout:=VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation",22)
	scroll.add_child(layout)
	terms=Label.new()
	terms.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	terms.add_theme_font_size_override("font_size",34)
	layout.add_child(terms)
	accept=_button(layout,"ACEPTAR Y RESERVAR")
	reject=_button(layout,"RECHAZAR · SIN COSTE")
	cancel=_button(layout,"CANCELAR · DEVOLVER RESERVA")
	accept.pressed.connect(func() -> void: decided.emit(true))
	reject.pressed.connect(func() -> void: decided.emit(false))
	cancel.pressed.connect(func() -> void: cancelled.emit())
	hide()

func _button(parent: Node, label: String) -> Button:
	var button:=Button.new()
	button.text=label
	button.custom_minimum_size.y=132
	button.add_theme_font_size_override("font_size",32)
	parent.add_child(button)
	return button

func render(e: EncounterController, busy: bool) -> void:
	visible=e!=null and e.state==EncounterController.State.SPECIAL_OFFER and not e.presentation_pending() and not busy
	if not visible: return
	terms.text=e.offer.definition.terms()
	var no_deposit:=e.offer.definition.currency==EncounterOfferDefinition.Currency.NONE
	if not no_deposit:terms.text+="\nDISPONIBLES: %d · RESERVADOS: %d" % [e.offer.available,e.offer.reserved]
	accept.text="ACEPTAR OFERTA" if no_deposit else "ACEPTAR Y RESERVAR"
	accept.disabled=busy or not e.offer.eligible(e.phases.active().phase_id,e.pressure.value,e.condition_view(),e.point_facts)
	reject.disabled=busy or not e.offer.definition.optional
	reject.text="RECHAZAR · SIN COSTE" if e.offer.definition.reject_effects.is_empty() else "RECHAZAR · VER CONSECUENCIAS"
	cancel.hide()
