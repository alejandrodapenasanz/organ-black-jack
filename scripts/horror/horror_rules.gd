class_name HorrorRules
extends RefCounted

## Balance of the horror mode (PROVISIONAL). Every number the player can feel
## is here, so tuning never touches match logic or UI.
##
## Arcade hand: you wager one organ before the deal and THAT organ's power is
## active for the hand. Win: your organ comes back and the rival's goes to your
## inventory. Lose: it is torn out. Each organ torn out costs life.

const MAX_HP := 100
## Life lost for every organ torn out in a hand.
const LOSS_HP_PER_ORGAN := 25
## A lost hand never costs less than this, whatever the armor.
const MIN_LOSS_HP := 5
## A natural blackjack win closes some wounds.
const NATURAL_HEAL_HP := 10

const POWER_NAMES := {&"brain": "LECTURA", &"eye": "MIRADA", &"lung": "SEGUNDO ALIENTO", &"heart": "TODO O NADA", &"hand": "TRUCO"}

## Experience at the end of a match, and the credits each new level pays.
const XP_PER_HAND_WON := 10
const XP_PER_NATURAL := 5
const XP_DEFEAT := 10
const XP_VICTORY_PER_ARENA := 50
const LEVEL_UP_CREDITS := 25

## Internal tension (never shown). Rises when the player wins; from
## RAGE_TENSION the rival takes more risks. It also drives the horror FX.
const TENSION_WIN := 15
const TENSION_NATURAL := 20
const TENSION_LOSS := -10
const RAGE_TENSION := 70
const MAX_TENSION := 100

const RESHUFFLE_BELOW := 15


## What an organ's power does at a given level, in one line.
static func power_text(slot: StringName, level: int) -> String:
	match slot:
		&"eye":
			return "ves la próxima carta" if level == 1 else "ves las %d próximas cartas" % level
		&"brain":
			return "ves su carta secreta" if level == 1 else "ves su carta secreta y anulas su poder"
		&"hand":
			return "cambias 1 carta" if level == 1 else "cambias hasta %d cartas" % level
		&"lung":
			return "te salva 1 vez de pasarte" if level == 1 else "te salva %d veces de pasarte" % level
		&"heart":
			match level:
				1: return "ganas 2 órganos; si pierdes, pierdes 2"
				2: return "ganas 2 órganos; si pierdes, solo el corazón"
			return "ganas 3 órganos; si pierdes, solo el corazón"
	return ""


## Organs the winner takes. The heart raises the stakes for whoever bet it.
static func organs_taken(winner_wager: HorrorOrgan, loser_wager: HorrorOrgan) -> int:
	if winner_wager != null and winner_wager.type == &"heart":
		return 3 if winner_wager.power_level() >= 3 else 2
	if loser_wager != null and loser_wager.type == &"heart":
		return 2 if loser_wager.power_level() == 1 else 1
	return 1


static func sell_price(organ: HorrorOrgan) -> int:
	return HorrorCatalog.sell_price(organ.id)


static func buy_price(organ_id: String) -> int:
	return HorrorCatalog.buy_price(organ_id)


## Experience needed to go from `level` to the next one.
static func xp_to_next(level: int) -> int:
	return 100 * level


## Sum of one passive over a set of organs (nulls are empty slots).
static func passive_total(organs: Array, key: String) -> int:
	var total := 0
	for organ: Variant in organs:
		if organ != null: total += (organ as HorrorOrgan).passive(key)
	return total
