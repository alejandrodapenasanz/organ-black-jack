extends SceneTree

# Rasterizes original SVG with Godot; keeps the source editable and reproducible.
func _initialize() -> void:
	var source := FileAccess.get_file_as_string("res://assets/branding/organ_blackjack.svg")
	var main := Image.new()
	assert(main.load_svg_from_string(source) == OK)
	assert(main.save_png("res://assets/branding/app_icon_1024.png") == OK)
	var foreground := source.substr(source.find("  <g transform="))
	# Fit the whole mark inside the adaptive launcher's central safe circle.
	foreground = '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><g transform="translate(102.4 102.4) scale(.8)">' + foreground.replace("</svg>", "</g></svg>")
	var icon := Image.new()
	assert(icon.load_svg_from_string(foreground, 432.0/1024.0) == OK)
	assert(icon.save_png("res://assets/branding/adaptive_foreground.png") == OK)
	var background := Image.create(432,432,false,Image.FORMAT_RGB8)
	background.fill(Color("142523"))
	assert(background.save_png("res://assets/branding/adaptive_background.png") == OK)
	# Alpha-only themed icons need explicit negative space; converting the full
	# card to white would erase the eye and produce only a card silhouette.
	var monochrome := '<svg xmlns="http://www.w3.org/2000/svg" width="432" height="432"><rect x="142" y="110" width="148" height="212" rx="16" fill="none" stroke="white" stroke-width="12"/><path d="M160 216Q216 154 272 216Q216 278 160 216Z" fill="none" stroke="white" stroke-width="9"/><circle cx="216" cy="216" r="19" fill="none" stroke="white" stroke-width="10"/></svg>'
	assert(icon.load_svg_from_string(monochrome) == OK)
	assert(icon.save_png("res://assets/branding/adaptive_monochrome.png") == OK)
	print("Release icons rasterized from original SVG; artistic approval pending.")
	quit()
