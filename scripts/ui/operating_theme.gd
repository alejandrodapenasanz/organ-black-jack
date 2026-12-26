class_name OperatingTheme
extends RefCounted

static func plate(asset: String, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var style:=StyleBoxTexture.new()
	style.texture=load("res://assets/ui/"+asset+".png")
	style.texture_margin_left=12
	style.texture_margin_right=12
	style.texture_margin_top=12
	style.texture_margin_bottom=12
	style.content_margin_left=24
	style.content_margin_right=24
	style.content_margin_top=12
	style.content_margin_bottom=12
	style.modulate_color=tint
	return style

static func create() -> Theme:
	var palette:=Theme.new()
	palette.default_font_size=28
	palette.set_color("font_color","Label",Color("d6c9aa"))
	palette.set_color("font_color","Button",Color("ddd0ad"))
	palette.set_color("font_hover_color","Button",Color("fff1c8"))
	palette.set_color("font_pressed_color","Button",Color("fff1c8"))
	palette.set_color("font_disabled_color","Button",Color("7c8276"))
	palette.set_font("font","Button",load("res://assets/fonts/terminal.fnt"))
	palette.set_font_size("font_size","Button",36)
	palette.set_stylebox("normal","Button",plate("button"))
	palette.set_stylebox("hover","Button",plate("active"))
	palette.set_stylebox("pressed","Button",plate("active",Color("a2b8a4")))
	palette.set_stylebox("disabled","Button",plate("panel",Color("a3aaa2")))
	var focus:=StyleBoxFlat.new()
	focus.bg_color=Color.TRANSPARENT
	focus.border_color=Color("c7ae71")
	focus.set_border_width_all(3)
	palette.set_stylebox("focus","Button",focus)
	palette.set_stylebox("panel","PanelContainer",plate("panel"))
	palette.set_stylebox("normal","OptionButton",plate("button"))
	palette.set_stylebox("hover","OptionButton",plate("active"))
	palette.set_stylebox("panel","PopupMenu",plate("panel"))
	palette.set_color("font_color","PopupMenu",Color("ddd0ad"))
	return palette

