class_name AgeGroups
extends RefCounted
## Age groups: Little (4–5), Middle (6–7) and Big (8). The group comes from the child's age, unless
## a parent picked one (e.g. an older child who wants it gentler). Without an age it is Middle,
## the group the games' configs were tuned for.
##
## A group sets how a game is played: the pace (younger children get more time to look and answer),
## the session length (younger children get shorter games) and, per game in GameCatalog, the start
## level and the comfortable level range. AbilityEngine fits each child within that range.

const LITTLE: String = "little"
const MIDDLE: String = "middle"
const BIG: String = "big"
const ORDER: Array[String] = [LITTLE, MIDDLE, BIG]

## "pace": time multiplier for showing and answering (above 1 = more time).
## "length": share of a full session's trials or rounds.
const GROUPS: Dictionary[String, Dictionary] = {
	LITTLE: {"name": "Little", "ages": "4–5", "pace": 1.3, "length": 0.75},
	MIDDLE: {"name": "Middle", "ages": "6–7", "pace": 1.0, "length": 1.0},
	BIG: {"name": "Big", "ages": "8", "pace": 0.9, "length": 1.0},
}


## The group for an age (4–8; 0 = not set, which means Middle).
static func for_age(age: int) -> String:
	if age <= 0:
		return MIDDLE
	if age <= 5:
		return LITTLE
	if age <= 7:
		return MIDDLE
	return BIG


## The group a child plays in: the parent's choice, or else the one for their age.
static func for_player(player: Dictionary) -> String:
	var chosen: String = str(player.get("ageGroup", ""))
	if GROUPS.has(chosen):
		return chosen
	return for_age(int(player.get("age", 0)))


static func index_of(group: String) -> int:
	return maxi(0, ORDER.find(group))


static func pace(group: String) -> float:
	return float(GROUPS.get(group, GROUPS[MIDDLE])["pace"])


static func length(group: String) -> float:
	return float(GROUPS.get(group, GROUPS[MIDDLE])["length"])


## "Little (4–5)".
static func label(group: String) -> String:
	var info: Dictionary = GROUPS.get(group, GROUPS[MIDDLE])
	return "%s (%s)" % [Loc.t(str(info["name"])), info["ages"]]


## A session's number of trials or rounds for the group: at least `minimum`.
static func scaled_count(full: int, group: String, minimum: int = 1) -> int:
	return maxi(minimum, roundi(full * length(group)))
