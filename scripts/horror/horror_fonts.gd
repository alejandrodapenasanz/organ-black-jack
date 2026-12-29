class_name HorrorFonts
extends RefCounted

## Home Video by GGBotNet (CC0), see assets/fonts/home_video/LICENSE_CC0.txt.
## One place to load it so custom _draw code and the theme agree.
##
## Only the Regular file is used: "HomeVideo-Bold" is not a heavier weight but
## an inverted VHS on-screen style where every glyph sits inside a solid box.
## Titles use a synthetic embolden of Regular instead.

const REGULAR_PATH := "res://assets/fonts/home_video/HomeVideo-Regular.ttf"

static var _regular: Font
static var _bold: Font


static func regular() -> Font:
	if _regular == null: _regular = load(REGULAR_PATH)
	return _regular


static func bold() -> Font:
	if _bold == null:
		var heavy := FontVariation.new()
		heavy.base_font = regular()
		heavy.variation_embolden = 0.7
		_bold = heavy
	return _bold
