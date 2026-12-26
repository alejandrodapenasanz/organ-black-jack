extends "res://tests/shop_review.gd"

func _init() -> void:
	review_directory="res://.godot/h5-review"

func _ready() -> void:
	super._ready()
	get_window().title="Organ Blackjack · H5 · Caso %d · PERFIL DE PRUEBA" % scenario
