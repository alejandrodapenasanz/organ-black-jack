class_name FamilyFixtures
extends RefCounted

# Explicit DEV examples, not final H10 characters or production balance.
enum Family { BANKRUPTCY, FORCED_WAGER, PRICE_OF_FREEDOM, HAND_COUNTDOWN, DISMANTLEMENT, LAST_ORGAN, COLLAR }

static func configuration(index:int) -> RunCasinoConfig:
	var settings:RunCasinoConfig=(load("res://resources/runs/casino_01.tres") as RunCasinoConfig).copy_configuration()
	settings.risk_probability=0
	for dealer:RunDealerDefinition in settings.dealers:
		var definition:=EncounterDefinition.new();definition.definition_id=&"development";definition.development_only=true
		dealer.encounter_definition=definition
		match index:
			Family.FORCED_WAGER:
				# Enough rival funds for all three declared steps, even after naturals.
				dealer.starting_chips=100*dealer.position
				var forced:=ForcedWagerObjective.new();forced.target_units=240
				for amount:int in [20,40,80]:
					var step:=ForcedWagerStep.new();step.step_id=StringName("step_%d"%amount);step.wager_units=amount
					forced.steps.append(step)
				definition.objective=forced
			Family.PRICE_OF_FREEDOM:
				var freedom:=PriceOfFreedomObjective.new();freedom.price=240;freedom.currency=PriceOfFreedomObjective.Currency.RUN_CHIPS
				definition.objective=freedom
			Family.HAND_COUNTDOWN:
				var countdown:=HandCountdownObjective.new();countdown.target_units=260;countdown.initial_hands=3
				definition.objective=countdown
			Family.DISMANTLEMENT:
				var dismantle:=DismantlementObjective.new()
				for i:int in range(2):
					var part:=DismantlementComponent.new();part.component_id=StringName("module_%d"%i);part.display_name="MÓDULO %d"%(i+1)
					part.component_type=&"implant";part.offer_id=StringName("extract_%d"%i)
					if i==1: part.dependencies=[&"module_0"]
					var effect:=EncounterEffect.new();effect.message="MÓDULO DESCONECTADO · SIN RECOMPENSA DE INVENTARIO"
					part.consequences=[effect];dismantle.components.append(part)
					var proposal:=decisive(part.offer_id,definition.phases[0].phase_id)
					proposal.description="WIN extrae %s. LOSE permite reintentar; PUSH conserva la oportunidad. No entrega objetos."%part.display_name
					definition.offers.append(proposal)
				definition.objective=dismantle
			Family.LAST_ORGAN:
				var last:=LastOrganObjective.new();last.critical_id=&"organ_000001";last.decisive_offer=&"last_organ"
				definition.objective=last
				var proposal:=decisive(last.decisive_offer,definition.phases[0].phase_id)
				proposal.condition=EncounterCondition.compare(&"hands","ge",1)
				proposal.description="ARRIESGA EL OJO CRÍTICO. WIN conserva y gana; LOSE pierde órgano y encuentro; PUSH conserva sin sorteo. En cooldown no hay habilidad."
				definition.offer=proposal
			Family.COLLAR:
				var collar:=CollarObjective.new();collar.duration_ms=60000;collar.decision_limit_ms=5000;collar.between_hands_ms=2000
				collar.sudden_wager_units=40;collar.automatic_bet_policy=&"previous_or_minimum";collar.initial_balance_policy=&"match_player_run_balance"
				definition.objective=collar
	return settings

static func decisive(id:StringName,phase:StringName) -> EncounterOfferDefinition:
	var offer:=EncounterOfferDefinition.new();offer.offer_id=id;offer.phase_id=phase;offer.required_pressure=0
	offer.display_name="MANO DECISIVA"
	offer.currency=EncounterOfferDefinition.Currency.NONE;offer.initial_tokens=0;offer.stake=0;offer.win_bonus=0
	offer.repeatable=true;offer.automatic=true;offer.wager_units=20
	return offer

static func snapshot(index:int) -> Dictionary:
	var run:=RunFixtures.lobby()
	var started:=run.start(configuration(index))
	assert(started)
	var entered:=run.enter_table()
	assert(entered)
	return SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
