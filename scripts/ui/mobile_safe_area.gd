class_name MobileSafeArea
extends RefCounted

# Test overrides are in the control's logical coordinates. Device rectangles
# are physical pixels and must be transformed through the viewport stretch.
static func bounds(control: Control, margin: float = 0.0, override_area: Rect2 = Rect2()) -> Rect2:
	var area := Rect2(Vector2.ZERO, control.size)
	if override_area.has_area():
		area = area.intersection(override_area)
	elif OS.has_feature("mobile"):
		var device := Rect2(DisplayServer.get_display_safe_area())
		device.position -= Vector2(DisplayServer.window_get_position())
		if device.has_area():
			var inverse := control.get_screen_transform().affine_inverse()
			area = area.intersection(inverse * device)
	if not area.has_area():
		area = Rect2(Vector2.ZERO, control.size)
	return area.grow(-minf(margin, minf(area.size.x, area.size.y) * 0.25))


static func apply_margins(control: Control, container: MarginContainer, padding: Vector4, override_area: Rect2 = Rect2()) -> void:
	var area := bounds(control, 0, override_area)
	container.add_theme_constant_override("margin_left", int(area.position.x + padding.x))
	container.add_theme_constant_override("margin_top", int(area.position.y + padding.y))
	container.add_theme_constant_override("margin_right", int(control.size.x - area.end.x + padding.z))
	container.add_theme_constant_override("margin_bottom", int(control.size.y - area.end.y + padding.w))
