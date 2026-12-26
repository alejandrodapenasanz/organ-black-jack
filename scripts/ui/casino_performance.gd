class_name CasinoPerformance
extends RefCounted

var text: String = ""
var category: StringName = &""
var _context: String = ""
var _sequence: int = 0
var _counts: Dictionary = {}
var _run_phase: int = -1

func sync(run: RunSession) -> bool:
	if run == null or run.config == null or run.config.content_id == &"" or run.encounter == null:
		text="";category=&"";_context="";return false
	var id := "%d/%s" % [run.serial,run.encounter.encounter_id]
	var dealer := run.config.dealers[run.dealer_index].dealer_id
	if id != _context:
		_context=id;_sequence=run.encounter.event_sequence;_counts.clear();_run_phase=int(run.phase)
		choose(dealer,&"intro")
		return true
	var latest: StringName = &""
	for row: Dictionary in run.encounter.journal:
		if int(row.sequence)<=_sequence: continue
		_sequence=int(row.sequence)
		match int(row.kind):
			EncounterEvent.Kind.HAND_STARTED: latest=&"decisive" if not str(row.facts.get("offer", "")).is_empty() else &"hand"
			EncounterEvent.Kind.HAND_WON: latest=&"win"
			EncounterEvent.Kind.HAND_LOST: latest=&"lose"
			EncounterEvent.Kind.HAND_PUSHED: latest=&"push"
			EncounterEvent.Kind.BLACKJACK_NATURAL: latest=&"blackjack"
			EncounterEvent.Kind.PRESSURE_CHANGED: latest=&"pressure"
			EncounterEvent.Kind.PHASE_CHANGED: latest=&"phase"
			EncounterEvent.Kind.ABILITY_ACTIVATED: latest=&"ability"
			EncounterEvent.Kind.OFFER_CREATED: latest=&"offer"
			EncounterEvent.Kind.OFFER_ACCEPTED: latest=&"decisive" if run.encounter.offer.definition.decisive else &"offer"
			EncounterEvent.Kind.ORGAN_WAGERED: latest=&"organ"
			EncounterEvent.Kind.ENCOUNTER_WON: latest=&"defeated"
			EncounterEvent.Kind.ENCOUNTER_LOST: latest=&"player_defeat"
	if _run_phase != int(run.phase):
		_run_phase=int(run.phase)
		if run.phase==RunSession.Phase.EXTRACTED: latest=&"extraction"
		elif run.phase==RunSession.Phase.COMPLETED: latest=&"final"
	if latest==&"": return false
	choose(dealer,latest)
	return true

func choose(dealer: StringName, event: StringName) -> void:
	category=event
	var index:=int(_counts.get(String(event),0))
	text=CasinoDialogue.line(dealer,event,index)
	_counts[String(event)]=index+1
