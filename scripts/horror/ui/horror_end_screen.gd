class_name HorrorEndScreen
extends Control

## End of a match: VICTORIA or DERROTA slams in, then every organ won pops out
## one by one with a burst, the credits tick up and the experience bar fills,
## with a level-up burst when it overflows. A tap skips ahead; the buttons
## appear once everything has been shown. It only presents a settled match.

signal continue_pressed
signal shop_pressed

const GOLD := Color("ffc95a")
const BLOOD := Color("e0202c")
const BONE := Color("f0e2cc")
## Frame colour per family, as on the organ cards.
const FAMILY := [Color("c0444a"), Color("4fe0d8"), Color("ffb43a"), Color("b46cff")]

## Multiplies every delay; tests use a tiny value.
var time_scale: float = 1.0
## True once every reward has been shown and the buttons are live.
var finished: bool = false
var loot_shown: int = 0

var _skip: bool = false
var _bg: ColorRect
var _rays: Control
var _ray_color: Color = GOLD
var _ray_angle: float = 0.0
var _ray_strength: float = 0.0
var _flash: ColorRect
var _margin: MarginContainer
var _content: VBoxContainer
var _title: Label
var _subtitle: Label
var _loot_header: Label
var _loot_grid: GridContainer
var _credits: Label
var _xp_label: Label
var _xp_bar: ProgressBar
var _level_burst: Label
var _buttons: HBoxContainer
var _fx_layer: Control
var _sfx_pop: AudioStreamPlayer
var _sfx_win: AudioStreamPlayer
var _sfx_loss: AudioStreamPlayer
var _shake: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bg = ColorRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_rays = Control.new()
	_rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rays.draw.connect(_draw_rays)
	add_child(_rays)
	var margin := MarginContainer.new()
	_margin = margin
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right"]: margin.add_theme_constant_override("margin_" + side, 40)
	margin.add_theme_constant_override("margin_top", 120)
	margin.add_theme_constant_override("margin_bottom", 60)
	add_child(margin)
	_content = VBoxContainer.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_theme_constant_override("separation", 26)
	margin.add_child(_content)
	_title = _label(150, GOLD, true)
	_title.add_theme_constant_override("outline_size", 24)
	_content.add_child(_title)
	_subtitle = _label(32, BONE)
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_subtitle)
	_loot_header = _label(40, GOLD, true)
	_content.add_child(_loot_header)
	var loot_center := CenterContainer.new()
	loot_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loot_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(loot_center)
	_loot_grid = GridContainer.new()
	_loot_grid.columns = 4
	_loot_grid.add_theme_constant_override("h_separation", 22)
	_loot_grid.add_theme_constant_override("v_separation", 22)
	loot_center.add_child(_loot_grid)
	_credits = _label(64, GOLD, true)
	_content.add_child(_credits)
	_xp_label = _label(34, Color("9fe8ff"), true)
	_content.add_child(_xp_label)
	_xp_bar = ProgressBar.new()
	_xp_bar.show_percentage = false
	_xp_bar.custom_minimum_size.y = 44
	_xp_bar.add_theme_stylebox_override("background", _bar_box(Color("14090b"), Color("3a1c22")))
	_xp_bar.add_theme_stylebox_override("fill", _bar_box(Color("39c6ff"), Color("b8f0ff")))
	_content.add_child(_xp_bar)
	_buttons = HBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 24)
	_buttons.custom_minimum_size.y = 140
	_content.add_child(_buttons)
	var shop := _button("TIENDA", Color("2a1a08"), GOLD)
	shop.pressed.connect(func() -> void: shop_pressed.emit())
	var go := _button("CONTINUAR", Color("6e0d14"), Color("ff5a5a"))
	go.pressed.connect(func() -> void: continue_pressed.emit())
	_fx_layer = Control.new()
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_layer)
	_level_burst = _label(120, Color("aef3ff"), true)
	_level_burst.add_theme_constant_override("outline_size", 22)
	_level_burst.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_level_burst.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_level_burst.grow_vertical = Control.GROW_DIRECTION_BOTH
	_level_burst.hide()
	add_child(_level_burst)
	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	add_child(_flash)
	_sfx_pop = _sound("res://assets/audio/card.wav", -2.0)
	_sfx_win = _sound("res://assets/audio/casino_01/win.wav", -2.0)
	_sfx_loss = _sound("res://assets/audio/casino_01/loss.wav", 0.0)


func _process(delta: float) -> void:
	_ray_angle += delta * 0.35
	_shake = maxf(0.0, _shake - delta * 3.0)
	_margin.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 26.0 * _shake
	if _ray_strength > 0.0: _rays.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var tap: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed
	if tap and not finished:
		_skip = true
		accept_event()


func title_text() -> String:
	return _title.text


## Plays the whole show for a finished match. Returns when the buttons are live.
func present(m: HorrorMatch, profile: HorrorProfile) -> void:
	var victory := m.end_reason == HorrorMatch.EndReason.VICTORY
	finished = false
	_skip = false
	loot_shown = 0
	show()
	for child: Node in _loot_grid.get_children(): child.queue_free()
	_buttons.modulate.a = 0.0
	_buttons.visible = false
	_loot_header.text = ""
	_credits.text = ""
	_xp_label.text = ""
	_xp_bar.modulate.a = 0.0
	_ray_color = GOLD if victory else Color("8a0b14")
	_ray_strength = 0.0
	_bg.color = Color(0.02, 0, 0, 0)
	_tween().tween_property(_bg, "color", Color(0.03, 0.0, 0.01, 0.9) if victory else Color(0.08, 0.0, 0.0, 0.93), 0.35)
	# 1. Title slam.
	_title.text = "VICTORIA" if victory else "DERROTA"
	_title.add_theme_color_override("font_color", GOLD if victory else BLOOD)
	_title.add_theme_color_override("font_outline_color", Color("3a1400") if victory else Color.BLACK)
	_subtitle.text = _cause_text(m)
	_subtitle.modulate.a = 0.0
	await _wait(0.2)
	_title.pivot_offset = _title.size * 0.5
	_title.scale = Vector2.ONE * 3.2
	_title.modulate.a = 0.0
	var slam := _tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slam.tween_property(_title, "scale", Vector2.ONE, 0.32)
	slam.parallel().tween_property(_title, "modulate:a", 1.0, 0.12)
	await _wait(0.24)
	_impact(1.0 if victory else 0.8, Color(1, 0.95, 0.75) if victory else Color(1, 0.1, 0.1))
	_play(_sfx_win if victory else _sfx_loss)
	_burst(_center_of(_title), _ray_color, 90 if victory else 50, 900.0)
	_tween().tween_property(self, "_ray_strength", 1.0, 0.6)
	_tween().tween_property(_subtitle, "modulate:a", 1.0, 0.3)
	await _wait(0.6)
	# 2. Loot, one organ at a time, louder for better families.
	_loot_header.text = "BOTÍN · %d" % m.loot.size() if not m.loot.is_empty() else "SIN BOTÍN"
	_pop_in(_loot_header, 1.4)
	await _wait(0.3)
	for i: int in range(m.loot.size()):
		await _reveal_organ(m.loot[i], i)
	# 3. Credits tick up.
	if m.credits_gained > 0:
		var reward := m.credits_gained - _level_credits(m)
		await _count_credits(reward, m.levels_reached.is_empty())
	# 4. Experience.
	await _fill_xp(m, profile)
	# 5. Buttons.
	_buttons.visible = true
	_tween().tween_property(_buttons, "modulate:a", 1.0, 0.25)
	finished = true


func _reveal_organ(organ: HorrorOrgan, index: int) -> void:
	var family: int = organ.tier
	var color: Color = FAMILY[family]
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("140809").lerp(color, 0.12)
	style.border_color = color
	style.set_border_width_all(5 + family * 2)
	style.set_corner_radius_all(16)
	style.shadow_color = Color(color, 0.65)
	style.shadow_size = 14 + family * 10
	style.content_margin_left = 10; style.content_margin_right = 10
	style.content_margin_top = 8; style.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", style)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var family_tag := _label(18, color.lightened(0.3), true)
	family_tag.text = HorrorCatalog.STYLE_NAMES[family]
	box.add_child(family_tag)
	var icon := HorrorOrganIcon.new()
	icon.custom_minimum_size = Vector2(170, 170)
	box.add_child(icon)
	var name_label := _label(18, BONE)
	name_label.text = organ.display_name()
	name_label.custom_minimum_size.x = 170
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(name_label)
	_loot_grid.add_child(card)
	icon.show_organ(organ)
	card.modulate.a = 0.0
	await get_tree().process_frame
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2.ZERO
	card.rotation = randf_range(-0.5, 0.5)
	var tween := _tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2.ONE, 0.75)
	tween.parallel().tween_property(card, "rotation", 0.0, 0.5)
	tween.parallel().tween_property(card, "modulate:a", 1.0, 0.1)
	_sfx_pop.pitch_scale = 1.0 + index * 0.12 + family * 0.1
	_play(_sfx_pop)
	await _wait(0.08)
	_burst(_center_of(card), color, 30 + family * 30, 500.0 + family * 220.0)
	if family > 0:
		_impact(0.25 + family * 0.2, color.lightened(0.4))
		_burst(_center_of(card), Color.WHITE, 12 * family, 300.0)
	loot_shown += 1
	await _wait(0.32 + family * 0.12)


func _count_credits(amount: int, punch: bool) -> void:
	if amount <= 0: return
	_credits.text = "+0 CRÉDITOS"
	_pop_in(_credits, 1.2)
	var ticks := _tween()
	ticks.tween_method(func(v: float) -> void: _credits.text = "+%d CRÉDITOS" % int(v), 0.0, float(amount), 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	for i: int in range(6):
		_sfx_pop.pitch_scale = 1.4 + i * 0.12
		_play(_sfx_pop)
		await _wait(0.15)
	if punch: _impact(0.3, GOLD)
	_burst(_center_of(_credits), GOLD, 40, 600.0)
	await _wait(0.25)


func _fill_xp(m: HorrorMatch, profile: HorrorProfile) -> void:
	_xp_label.text = "+%d XP" % m.xp_gained
	_pop_in(_xp_label, 1.3)
	_xp_bar.modulate.a = 1.0
	# Rebuild where the bar started from what the profile holds now.
	var level := profile.level - m.levels_reached.size()
	var start := profile.xp - m.xp_gained
	for reached: int in m.levels_reached: start += HorrorRules.xp_to_next(reached - 1)
	_xp_bar.max_value = HorrorRules.xp_to_next(level)
	_xp_bar.value = maxi(0, start)
	await _wait(0.25)
	for reached: int in m.levels_reached:
		await _tween_bar(_xp_bar.max_value, 0.6)
		_level_up(reached)
		await _wait(1.1)
		_xp_bar.max_value = HorrorRules.xp_to_next(reached)
		_xp_bar.value = 0
	await _tween_bar(profile.xp, 0.6)
	_xp_label.text = "+%d XP   ·   NIVEL %d   ·   %d/%d" % [m.xp_gained, profile.level, profile.xp, HorrorRules.xp_to_next(profile.level)]


func _tween_bar(target: float, duration: float) -> void:
	var tween := _tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_xp_bar, "value", target, duration)
	await _wait(duration)


func _level_up(level: int) -> void:
	_level_burst.text = "¡NIVEL %d!\n+%d CRÉDITOS" % [level, HorrorRules.LEVEL_UP_CREDITS * level]
	_level_burst.show()
	_level_burst.pivot_offset = _level_burst.size * 0.5
	_level_burst.scale = Vector2.ONE * 0.2
	_level_burst.modulate.a = 1.0
	var tween := _tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_level_burst, "scale", Vector2.ONE, 0.6)
	tween.tween_interval(0.35)
	tween.tween_property(_level_burst, "modulate:a", 0.0, 0.3)
	tween.tween_callback(_level_burst.hide)
	_impact(0.9, Color("aef3ff"))
	_burst(size * 0.5, Color("6fe0ff"), 120, 1100.0)
	_burst(size * 0.5, GOLD, 60, 800.0)
	_sfx_win.pitch_scale = 1.3
	_play(_sfx_win)


func _level_credits(m: HorrorMatch) -> int:
	var total := 0
	for level: int in m.levels_reached: total += HorrorRules.LEVEL_UP_CREDITS * level
	return total


func _cause_text(m: HorrorMatch) -> String:
	var rival: String = m.rival["name"]
	if m.end_reason == HorrorMatch.EndReason.VICTORY:
		return "%s se desangra sobre la mesa." % rival if m.rival_hp <= 0 else "%s ya no tiene nada que apostar." % rival
	match m.defeat_cause:
		"dead": return "Te desangras sobre el tapete. Lo ganado es tuyo igualmente."
		"no_organs": return "No te queda nada que apostar. Te arrastras fuera con lo ganado."
	return "Te levantas de la mesa. Lo ganado se viene contigo."


# --- Effects --------------------------------------------------------------

## A white (or tinted) flash plus a screen shake.
func _impact(strength: float, color: Color) -> void:
	_shake = maxf(_shake, strength)
	_flash.color = Color(color, 0.5 * strength)
	_tween().tween_property(_flash, "color:a", 0.0, 0.35)


func _burst(at: Vector2, color: Color, amount: int, speed: float) -> void:
	var particles := CPUParticles2D.new()
	particles.position = at
	particles.amount = maxi(1, amount)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.lifetime = 1.1
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.initial_velocity_min = speed * 0.35
	particles.initial_velocity_max = speed
	particles.gravity = Vector2(0, 1200)
	particles.damping_min = 60.0
	particles.damping_max = 160.0
	particles.angular_velocity_min = -400.0
	particles.angular_velocity_max = 400.0
	particles.scale_amount_min = 6.0
	particles.scale_amount_max = 16.0
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([color.lightened(0.5), color, Color(color, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	particles.color_ramp = ramp
	_fx_layer.add_child(particles)
	particles.emitting = true
	get_tree().create_timer(1.4).timeout.connect(particles.queue_free)


func _pop_in(node: Control, from: float) -> void:
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2.ONE * from
	node.modulate.a = 0.0
	var tween := _tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector2.ONE, 0.3)
	tween.parallel().tween_property(node, "modulate:a", 1.0, 0.15)


func _draw_rays() -> void:
	if _ray_strength <= 0.0 or _title == null: return
	var center := _center_of(_title)
	var reach := size.length()
	for i: int in range(14):
		var a := _ray_angle + i * TAU / 14.0
		var points := PackedVector2Array([center, center + Vector2.from_angle(a - 0.09) * reach, center + Vector2.from_angle(a + 0.09) * reach])
		_rays.draw_colored_polygon(points, Color(_ray_color, 0.13 * _ray_strength))
	_rays.draw_circle(center, 260, Color(_ray_color, 0.12 * _ray_strength))


func _center_of(node: Control) -> Vector2:
	return node.global_position - global_position + node.size * 0.5


# --- Helpers --------------------------------------------------------------

## Every tween runs faster after a tap, and at the test time scale.
func _tween() -> Tween:
	var tween := create_tween()
	tween.set_speed_scale((6.0 if _skip else 1.0) / maxf(0.001, time_scale))
	return tween


func _wait(seconds: float) -> void:
	var scaled := seconds * time_scale / (6.0 if _skip else 1.0)
	await get_tree().create_timer(maxf(0.001, scaled)).timeout


func _label(font_size: int, color: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bold: label.add_theme_font_override("font", HorrorFonts.bold())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 12)
	return label


func _button(text: String, bg: Color, border: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 46)
	for state: String in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = bg.lightened(0.15 if state == "hover" else 0.0).darkened(0.25 if state == "pressed" else 0.0)
		style.border_color = border
		style.set_border_width_all(4)
		style.set_corner_radius_all(12)
		style.shadow_color = Color(border, 0.4)
		style.shadow_size = 10
		button.add_theme_stylebox_override(state, style)
	_buttons.add_child(button)
	return button


func _bar_box(bg: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	return style


func _sound(path: String, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load(path)
	player.volume_db = volume
	add_child(player)
	return player


func _play(player: AudioStreamPlayer) -> void:
	if DisplayServer.get_name() != "headless": player.play()
