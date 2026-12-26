class_name BankruptcyObjective
extends EncounterObjective

func _init() -> void:
	objective_id = &"bankruptcy"
	display_name = "AGOTA LA RESERVA DEL CRUPIER"

func evaluate(view: Dictionary) -> EncounterEvent.Result:
	# Victory takes precedence for residual wins, exactly as in H6.
	if int(view.reserve) == 0: return EncounterEvent.Result.VICTORY
	if int(view.player_available) < int(view.minimum): return EncounterEvent.Result.DEFEAT
	return EncounterEvent.Result.NONE

func progress(view: Dictionary) -> Dictionary:
	return {"id": String(objective_id), "title": display_name,
		"remaining": int(view.reserve), "initial": initial_reserve,
		"text": "RESERVA RESTANTE · %s" % RunEconomy.format_chips(int(view.reserve))}
