class_name LastOrganObjective
extends EncounterObjective

@export var critical_id:StringName
@export var decisive_offer:StringName
var decisive_hand:int=0
var won_hand:int=0
var lost_hand:int=0

func _init() -> void:
	objective_id=&"last_organ";display_name="ÚLTIMO ÓRGANO"

func configuration() -> Dictionary:
	var data:=super.configuration();data.critical_id=String(critical_id);data.decisive_offer=String(decisive_offer)
	return data

func configuration_errors() -> PackedStringArray:
	var errors:=super.configuration_errors()
	if critical_id==&"" or decisive_offer==&"": errors.append("Falta unidad crítica o decisiva explícita.")
	return errors

func definition_errors(definition:EncounterDefinition) -> PackedStringArray:
	for offer:EncounterOfferDefinition in definition.offer_definitions():
		if offer.offer_id==decisive_offer and offer.decisive and offer.repeatable and not offer.push_resolves_objective and offer.wager_units>0:
			return PackedStringArray()
	return PackedStringArray(["Last Organ exige decisiva repetible con apuesta explícita y PUSH sin resolver."])

func context_errors(profile:PlayerProfile) -> PackedStringArray:
	return PackedStringArray() if profile.equipment.is_eligible(critical_id) else PackedStringArray(["El órgano crítico debe existir, estar equipado y disponible al entrar."])

func entry_errors(definition:EncounterDefinition,profile:PlayerProfile,settings:RunCasinoConfig,available:int,reserve:int,advancing:bool=false) -> PackedStringArray:
	var unit:=profile.inventory.find(critical_id)
	# Preflight anticipates the existing cooldown release on next rival. It does
	# not release it now, nor allow an initially unavailable critical organ.
	if advancing and unit!=null and not unit.definition.is_basic and unit.state==OrganInstance.State.COOLDOWN and profile.equipment.slot_of(critical_id)!=&"":
		return economic_errors(settings,available,reserve)
	return super.entry_errors(definition,profile,settings,available,reserve,advancing)

func initialize(reserve:int) -> void:
	super.initialize(reserve);decisive_hand=0;won_hand=0;lost_hand=0

func decisive_organ(offer_id:StringName) -> StringName:
	return critical_id if offer_id==decisive_offer else &""

func wager_constraint(view:Dictionary) -> Dictionary:
	if view.get("offer_id")!=String(decisive_offer) or int(view.get("offer_status",0))!=EncounterOffer.Status.ACCEPTED: return {}
	return {"amount":int(view.offer_wager),"allow_raise":false,"organ":String(critical_id)}

func receive(event:EncounterEvent) -> void:
	if _finished: return
	super.receive(event)
	var facts:=event.facts()
	if event.kind==EncounterEvent.Kind.HAND_STARTED and facts.get("offer")==String(decisive_offer): decisive_hand=event.hand_id
	if event.kind==EncounterEvent.Kind.ORGAN_LOST and facts.get("id")==String(critical_id): lost_hand=event.hand_id
	if event.kind==EncounterEvent.Kind.OFFER_RESOLVED and facts.get("offer")==String(decisive_offer) \
		and int(facts.outcome) in [BlackjackEngine.Outcome.PLAYER_WIN,BlackjackEngine.Outcome.BLACKJACK]: won_hand=event.hand_id

func evaluate(view:Dictionary) -> EncounterEvent.Result:
	if lost_hand>0 or String(critical_id) not in view.get("owned_organs",[]): return EncounterEvent.Result.DEFEAT
	return EncounterEvent.Result.VICTORY if won_hand>0 else EncounterEvent.Result.NONE

func progress(view:Dictionary) -> Dictionary:
	var status:String="PERDIDO" if String(critical_id) not in view.get("owned_organs",[]) else "CONSERVADO"
	var name:String=str(view.get("organ_names",{}).get(String(critical_id),String(critical_id)))
	return {"id":String(objective_id),"title":display_name,"text":"CRÍTICO %s · %s · GANA LA DECISIVA; LOSE PIERDE EL ÓRGANO; PUSH CONSERVA" % [name,status]}

func snapshot() -> Dictionary:
	var data:=super.snapshot();data.decisive_hand=decisive_hand;data.won_hand=won_hand;data.lost_hand=lost_hand
	return data

func restore_progress(data:Dictionary,round_id:int) -> bool:
	if not super.restore_progress(data,round_id): return false
	for key:String in ["decisive_hand","won_hand","lost_hand"]:
		if not SaveCodec._integer(data.get(key),0,round_id): return false
		set(key,int(data[key]))
	return (won_hand==0 or won_hand==decisive_hand) and not (won_hand>0 and lost_hand>0) and maxi(won_hand,lost_hand)<=_last_hand

func validate_runtime(offers:EncounterOfferSet,profile:PlayerProfile) -> String:
	var item:=offers.find(decisive_offer)
	if item==null or (item.wins>0)!=(won_hand>0) or item.wins>1: return "Victoria Last Organ sin decisiva única."
	if lost_hand>0 and profile.inventory.find(critical_id)!=null: return "Órgano crítico perdido aún poseído."
	if item.status in [EncounterOffer.Status.IN_HAND,EncounterOffer.Status.RESOLVED] and item.hand_id!=decisive_hand: return "Token decisivo de órgano incompatible."
	return ""
