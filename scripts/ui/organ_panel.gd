class_name OrganPanel
extends PanelContainer

signal selection_requested(selected: bool)
signal ability_requested
signal choice_requested(instance_id: StringName)

@onready var _icon: Control = %EyeIcon
@onready var _name: Label = %OrganName
@onready var _state: Label = %OrganState
@onready var _detail: Label = %OrganDetail
@onready var _action: Button = %OrganAction

var _selecting: bool = true
var _selected: bool = false
var _color: Color = TableUI.GREEN
var _choice: OptionButton


func _ready() -> void:
	_action.pressed.connect(_request_action)
	_icon.draw.connect(_draw_eye)
	_choice = OptionButton.new()
	_choice.name = "OrganChoice"
	_choice.custom_minimum_size.y = 132
	_choice.add_theme_font_size_override("font_size", 24)
	_choice.item_selected.connect(func(index: int) -> void: choice_requested.emit(_choice.get_item_metadata(index)))
	$Layout.add_child(_choice)


func render(engine: BlackjackEngine, wager: OrganWagerSystem, ability: OrganAbilitySystem,
		unit: OrganInstance, busy: bool) -> void:
	_selecting = engine.state == BlackjackEngine.State.BETTING
	_selected = unit != null and wager.selected_id == unit.instance_id
	_color = TableUI.GREEN
	_action.disabled = true
	_name.text = unit.definition.display_name if unit != null else "SIN ÓRGANO"
	_icon.visible = unit == null or unit.definition.body_part == &"eye"
	_state.text = "DISPONIBLE · APUESTA OPCIONAL"
	_detail.text = "Victoria: cooldown hasta otro crupier · Derrota: pérdida\nPUSH: %d%% conservar y reutilizar · %d%% perder" % [
		roundi(wager.push_keep_probability * 100), roundi((1.0 - wager.push_keep_probability) * 100)]
	var part: String = OrganEquipment.SLOT_NAMES.get(unit.definition.body_part, "ÓRGANO") if unit != null else "ÓRGANO"
	_action.text = "APOSTAR " + part
	if unit == null or unit.state == OrganInstance.State.LOST:
		_color = TableUI.RED
		_state.text = "PERDIDO EN ESTA PARTIDA"
		_action.text = "PERDIDO"
		_detail.text = "Puedes seguir apostando fichas.\nSolicita un básico gratuito desde Inventario."
		if unit == null:
			_state.text = "SIN ESPECIAL EQUIPADO"
			_action.text = "SIN ÓRGANO"
	elif unit.state == OrganInstance.State.COOLDOWN:
		_color = TableUI.GOLD
		_state.text = "COOLDOWN · CRUPIER %02d" % unit.cooldown_encounter_id
		_action.text = "COOLDOWN"
		_detail.text = "Órgano conservado. Disponible con el siguiente crupier.\nPuedes elegir otro especial equipado disponible."
	elif _selecting:
		_action.disabled = busy or (wager.equipment != null and not wager.equipment.is_eligible(unit.instance_id))
		if _selected:
			_color = TableUI.GOLD
			_state.text = "SELECCIONADO · REPARTIR LO COMPROMETE"
			_action.text = "RETIRAR " + part
	elif wager.can_commit_during_turn(engine, unit.instance_id, busy):
		_selecting = true
		_action.disabled = false
		_state.text = "DISPONIBLE · APOSTAR LO COMPROMETE"
	elif unit.state == OrganInstance.State.COMMITTED:
		_selecting = false
		_state.text = "APOSTADO EN ESTA MANO"
		_action.text = "CONSULTAR"
		_action.disabled = not ability.can_activate(engine, wager, busy)
		if unit.definition.ability_id != &"peek_next_card":
			_action.text = "APOSTADO"
		_detail.text = "Una consulta de la siguiente carta real, sin extraerla.\nEl órgano está en riesgo aunque no uses su habilidad."
		if unit.definition.ability_id != &"peek_next_card":
			_detail.text = unit.definition.description + "\nEl órgano está en riesgo en esta mano."
		if ability.used_hand_id == wager.hand_id:
			_state.text = "APOSTADO · HABILIDAD UTILIZADA"
			_action.text = "UTILIZADO"
			if ability.revealed_card != null:
				_detail.text = "SIGUIENTE CARTA: %s %s\nPEDIR recibirá esta carta." % [
					ability.revealed_card.rank_text(), ability.revealed_card.suit_symbol()]
			else:
				_detail.text = "Consulta utilizada en esta mano.\nLa carta consultada ya no se muestra como siguiente."
		elif not _action.disabled:
			_state.text = "APOSTADO · HABILIDAD LISTA"
	if _selecting and unit!=null and unit.instance_id==wager.decisive_id:
		_action.disabled=busy or not wager._available_for_wager(unit)
		_action.text=("RETIRAR " if _selected else "ARRIESGAR ")+part
		_state.text="CRÍTICO · REPARTIR LO COMPROMETE" if _selected else "DECISIVA · ÓRGANO CRÍTICO"
		_detail.text="WIN: conserva · LOSE: pérdida · PUSH: conserva sin sorteo.\nEl cooldown previo bloquea la habilidad."
	if not wager.decisive_policy.is_empty() and wager.hand_open and int(wager.decisive_policy.cooldown)>=0:
		_action.text="HABILIDAD EN COOLDOWN";_action.disabled=true
	if not wager.hand_open and not _selected and unit == wager.last_organ:
		match wager.last_result:
			OrganWagerSystem.Result.WIN_COOLDOWN:
				if unit != null and unit.state == OrganInstance.State.COOLDOWN:
					_state.text = "VICTORIA · ÓRGANO CONSERVADO EN COOLDOWN"
			OrganWagerSystem.Result.LOST:
				_state.text = "DERROTA · ÓRGANO PERDIDO"
			OrganWagerSystem.Result.PUSH_AVAILABLE:
				_state.text = "PUSH · CONSERVADO EN COOLDOWN" if unit.state==OrganInstance.State.COOLDOWN else ("PUSH DECISIVO · ÓRGANO CONSERVADO" if not wager.decisive_policy.is_empty() else "PUSH FAVORABLE · ÓRGANO DISPONIBLE")
			OrganWagerSystem.Result.PUSH_LOST:
				_state.text = "PUSH DESFAVORABLE · ÓRGANO PERDIDO"
	_choice.clear()
	if wager.equipment != null:
		for slot: StringName in wager.equipment.slots():
			var candidate := wager.equipment.unit_at(slot)
			if candidate == null or candidate.definition.is_basic:
				continue
			_choice.add_item(candidate.definition.display_name)
			var index := _choice.item_count - 1
			_choice.set_item_metadata(index, candidate.instance_id)
			if candidate == unit:
				_choice.select(index)
	_choice.visible = _choice.item_count > 1
	_choice.disabled = busy or wager.committed != null or wager.selected_id != &"" \
		or engine.state not in [BlackjackEngine.State.BETTING, BlackjackEngine.State.PLAYER_TURN]
	_state.add_theme_color_override("font_color", _color)
	_icon.queue_redraw()


func _request_action() -> void:
	if _selecting:
		selection_requested.emit(not _selected)
	else:
		ability_requested.emit()


func _draw_eye() -> void:
	var center := _icon.size * 0.5
	var outline := PackedVector2Array([
		center + Vector2(-29, 0), center + Vector2(-14, -18), center + Vector2(14, -18),
		center + Vector2(29, 0), center + Vector2(14, 18), center + Vector2(-14, 18), center + Vector2(-29, 0)])
	_icon.draw_polyline(outline, _color, 3.0, true)
	_icon.draw_circle(center, 9.0, _color)
	_icon.draw_circle(center, 3.0, TableUI.CREAM)
