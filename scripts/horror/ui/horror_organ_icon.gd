class_name HorrorOrganIcon
extends Control

## Procedural organ portrait. Drawn in a 96x96 design space and scaled to the
## control. Tier changes the material: wet flesh, surgical steel with cyan
## circuitry, or abyssal black flesh with sickly glowing veins.

const PALETTES := [
	{"base": Color("9c3b3f"), "hi": Color("d47870"), "dark": Color("4e161b"), "glow": Color("ff5b4a")},
	{"base": Color("7d939a"), "hi": Color("c9dde0"), "dark": Color("26343a"), "glow": Color("3ff2e2")},
	{"base": Color("7a5a30"), "hi": Color("c49a5a"), "dark": Color("2e1f0e"), "glow": Color("ffc23a")},
	{"base": Color("47294f"), "hi": Color("8b5ba3"), "dark": Color("170b1f"), "glow": Color("a6ff5c")},
]

var organ_type: StringName = &"eye"
var tier: int = 0
## Empty slot: draw a stitched hole instead of an organ.
var missing: bool = false
var _clock: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func show_organ(organ: HorrorOrgan, slot: StringName = &"") -> void:
	missing = organ == null
	organ_type = slot if missing else organ.type
	tier = 0 if missing else int(organ.tier)
	set_process(not missing)
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	queue_redraw()


func _draw() -> void:
	var side := minf(size.x, size.y)
	if side < 4.0: return
	draw_set_transform((size - Vector2(side, side)) * 0.5, 0.0, Vector2.ONE * side / 96.0)
	if missing:
		_draw_missing()
		return
	var p: Dictionary = PALETTES[tier]
	match organ_type:
		&"brain": _brain(p)
		&"eye": _eye(p)
		&"lung": _lung(p)
		&"heart": _heart(p)
		&"hand": _hand(p)
	if tier == HorrorOrgan.Tier.CYBERNETIC: _cyber_overlay(p)
	elif tier == HorrorOrgan.Tier.BESTIAL: _beast_overlay(p)
	elif tier == HorrorOrgan.Tier.ABYSSAL: _abyss_overlay(p)


func _draw_missing() -> void:
	var c := Vector2(48, 48)
	draw_circle(c, 30, Color("140708"))
	draw_arc(c, 30, 0, TAU, 28, Color("3d1517"), 3)
	for i: int in range(6):
		var a := -1.2 + i * 0.48
		var from := c + Vector2(cos(a), sin(a)) * 22
		draw_line(from + Vector2(-5, -5), from + Vector2(5, 5), Color("6b2a28"), 2)
		draw_line(from + Vector2(5, -5), from + Vector2(-5, 5), Color("6b2a28"), 2)
	draw_line(Vector2(30, 60), Vector2(66, 36), Color("5a1a1c"), 3)


func _brain(p: Dictionary) -> void:
	var c := Vector2(48, 46)
	var lobes := [Vector2(-20, -6), Vector2(-10, -18), Vector2(6, -20), Vector2(20, -9), Vector2(22, 8), Vector2(8, 16), Vector2(-10, 16), Vector2(-22, 8)]
	for o: Vector2 in lobes: draw_circle(c + o, 15, p["dark"])
	for o: Vector2 in lobes: draw_circle(c + o * 0.95, 13, p["base"])
	for o: Vector2 in lobes: draw_circle(c + o * 0.95 + Vector2(-3, -4), 5, p["hi"])
	draw_line(c + Vector2(0, -30), c + Vector2(2, 28), p["dark"], 3)
	for i: int in range(5):
		var y := -18 + i * 9
		draw_polyline(PackedVector2Array([c + Vector2(-26, y), c + Vector2(-16, y + 5), c + Vector2(-8, y - 2), c + Vector2(-2, y + 3)]), p["dark"], 2)
		draw_polyline(PackedVector2Array([c + Vector2(26, y + 3), c + Vector2(16, y - 2), c + Vector2(8, y + 5), c + Vector2(3, y)]), p["dark"], 2)
	draw_line(c + Vector2(4, 24), c + Vector2(6, 40), p["dark"], 8)


func _eye(p: Dictionary) -> void:
	var c := Vector2(48, 48)
	draw_circle(c, 34, Color("2b0d0f"))
	draw_circle(c, 31, Color("e4d9c6") if tier == 0 else p["hi"].darkened(0.1))
	# Blood vessels creeping toward the iris.
	var vein: Color = Color("b3262b") if tier == 0 else p["glow"].darkened(0.3)
	for i: int in range(9):
		var a := i * TAU / 9.0 + 0.3
		var from := c + Vector2(cos(a), sin(a)) * 30
		var mid := c + Vector2(cos(a + 0.2), sin(a + 0.2)) * 22
		draw_polyline(PackedVector2Array([from, mid, c + Vector2(cos(a - 0.1), sin(a - 0.1)) * 17]), vein, 1.5)
	var look := Vector2(sin(_clock * 0.7) * 3, cos(_clock * 0.5) * 2)
	draw_circle(c + look, 16, p["base"] if tier > 0 else Color("4f6b3a"))
	draw_circle(c + look, 8, Color("080404"))
	draw_circle(c + look + Vector2(-5, -6), 3, Color(1, 1, 1, 0.8))


func _lung(p: Dictionary) -> void:
	draw_line(Vector2(48, 6), Vector2(48, 32), p["dark"], 9)
	draw_line(Vector2(48, 6), Vector2(48, 32), p["hi"], 4)
	for side: float in [-1.0, 1.0]:
		var lobe := PackedVector2Array()
		for pt: Vector2 in [Vector2(6, 30), Vector2(18, 20), Vector2(32, 22), Vector2(40, 40), Vector2(40, 74), Vector2(30, 86), Vector2(12, 86), Vector2(4, 70)]:
			lobe.append(Vector2(48 + side * pt.x, pt.y))
		draw_colored_polygon(lobe, p["dark"])
		var inner := PackedVector2Array()
		for pt: Vector2 in lobe: inner.append(Vector2(48 + (pt.x - 48) * 0.88, 52 + (pt.y - 52) * 0.9))
		draw_colored_polygon(inner, p["base"])
		draw_circle(Vector2(48 + side * 26, 44), 6, p["hi"])
		draw_line(Vector2(48, 32), Vector2(48 + side * 14, 44), p["dark"], 4)
		draw_line(Vector2(48 + side * 14, 44), Vector2(48 + side * 24, 62), p["dark"], 3)
		draw_line(Vector2(48 + side * 14, 44), Vector2(48 + side * 30, 40), p["dark"], 2)


func _heart(p: Dictionary) -> void:
	var beat := 1.0 + 0.04 * maxf(0.0, sin(_clock * 6.0))
	var c := Vector2(48, 54)
	var body := PackedVector2Array()
	for pt: Vector2 in [Vector2(0, 34), Vector2(-24, 14), Vector2(-30, -6), Vector2(-22, -22), Vector2(-6, -22), Vector2(4, -14), Vector2(18, -24), Vector2(30, -12), Vector2(28, 8), Vector2(12, 26)]:
		body.append(c + pt * beat)
	draw_colored_polygon(body, p["dark"])
	var inner := PackedVector2Array()
	for pt: Vector2 in body: inner.append(c + (pt - c) * 0.86)
	draw_colored_polygon(inner, p["base"])
	draw_circle(c + Vector2(-12, -8), 7, p["hi"])
	# Aorta and vessels.
	draw_line(c + Vector2(-6, -22), c + Vector2(-8, -44), p["dark"], 9)
	draw_line(c + Vector2(4, -20), c + Vector2(12, -42), p["dark"], 7)
	draw_line(c + Vector2(-8, -38), c + Vector2(-20, -44), p["dark"], 5)
	draw_line(c + Vector2(-6, -22), c + Vector2(-8, -42), p["base"], 4)
	draw_polyline(PackedVector2Array([c + Vector2(-18, 0), c + Vector2(-6, 6), c + Vector2(2, 20)]), p["dark"], 2)


func _hand(p: Dictionary) -> void:
	var palm := PackedVector2Array([Vector2(28, 50), Vector2(66, 50), Vector2(68, 78), Vector2(58, 90), Vector2(36, 90), Vector2(28, 78)])
	draw_colored_polygon(palm, p["base"])
	draw_polyline(palm + PackedVector2Array([palm[0]]), p["dark"], 3)
	var fingers := [[Vector2(32, 52), Vector2(28, 18)], [Vector2(42, 50), Vector2(41, 8)], [Vector2(52, 50), Vector2(54, 10)], [Vector2(62, 52), Vector2(66, 22)]]
	for f: Array in fingers:
		draw_line(f[0], f[1], p["dark"], 11)
		draw_line(f[0], f[1], p["base"], 8)
		draw_circle(f[1], 4, p["hi"])
		var knuckle: Vector2 = f[0].lerp(f[1], 0.5)
		draw_line(knuckle + Vector2(-3, 0), knuckle + Vector2(3, 0), p["dark"], 1.5)
	draw_line(Vector2(66, 72), Vector2(84, 52), p["dark"], 11)
	draw_line(Vector2(66, 72), Vector2(84, 52), p["base"], 8)
	# Severed wrist.
	draw_rect(Rect2(36, 88, 24, 6), Color("5b0f13"))
	draw_circle(Vector2(42, 96), 2, Color("b3262b"))
	draw_circle(Vector2(54, 97), 2.5, Color("b3262b"))


func _cyber_overlay(p: Dictionary) -> void:
	var glow: Color = p["glow"]
	glow.a = 0.55 + 0.35 * sin(_clock * 3.0)
	draw_rect(Rect2(24, 44, 48, 9), Color(0.1, 0.13, 0.15, 0.45))
	draw_rect(Rect2(24, 44, 48, 9), p["hi"], false, 1.0)
	for i: int in range(4):
		draw_circle(Vector2(30 + i * 12, 48.5), 2.5, glow)
	draw_polyline(PackedVector2Array([Vector2(14, 22), Vector2(26, 22), Vector2(32, 30), Vector2(48, 30)]), glow, 1.5)
	draw_polyline(PackedVector2Array([Vector2(82, 70), Vector2(70, 70), Vector2(64, 62), Vector2(50, 62)]), glow, 1.5)
	for s: Vector2 in [Vector2(20, 66), Vector2(76, 26)]:
		draw_circle(s, 3, p["dark"])
		draw_line(s - Vector2(2, 0), s + Vector2(2, 0), p["hi"], 1)


func _beast_overlay(p: Dictionary) -> void:
	# Coarse fur tufts and three claw scars stitched shut.
	for i: int in range(9):
		var a := i * TAU / 9.0 + 0.4
		var root := Vector2(48, 50) + Vector2(cos(a), sin(a)) * 30
		draw_line(root, root + Vector2(cos(a + 0.5), sin(a + 0.5)) * 8, p["hi"], 2)
	for i: int in range(3):
		var x := 36 + i * 10
		draw_line(Vector2(x, 30), Vector2(x + 8, 62), p["dark"], 3)
		draw_line(Vector2(x + 1, 40), Vector2(x + 7, 40), Color("e8d8b0"), 1)
		draw_line(Vector2(x + 3, 50), Vector2(x + 9, 50), Color("e8d8b0"), 1)
	var glow: Color = p["glow"]
	glow.a = 0.6 + 0.3 * sin(_clock * 4.0)
	draw_circle(Vector2(30, 28), 4, glow)
	draw_line(Vector2(30, 25), Vector2(30, 31), Color.BLACK, 2)


func _abyss_overlay(p: Dictionary) -> void:
	var glow: Color = p["glow"]
	glow.a = 0.5 + 0.4 * sin(_clock * 2.2)
	for i: int in range(5):
		var a := i * TAU / 5.0 + _clock * 0.2
		var from := Vector2(48, 48) + Vector2(cos(a), sin(a)) * 12
		var to := Vector2(48, 48) + Vector2(cos(a + 0.5), sin(a + 0.5)) * 40
		draw_polyline(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(4, -4), to]), glow, 1.5)
	# A second eye that should not be there.
	var c := Vector2(66, 30)
	draw_circle(c, 7, Color("0b0610"))
	draw_circle(c, 4, glow)
	draw_line(c + Vector2(0, -3), c + Vector2(0, 3), Color.BLACK, 2)
