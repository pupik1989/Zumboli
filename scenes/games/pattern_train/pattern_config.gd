class_name PatternConfig
extends RoundGameConfig
## Tunable rules for Pattern Train. Edit pattern_config.tres instead of changing code. A trial is a train.
## Level fields:
## "unit": the repeating unit, one letter per kind of picture: "AB", "AAB", "ABB", "ABC", "AABB", "ABCD".
## "item_set": where the pictures come from (an Animal Sorting CategorySet): each letter gets a picture
##   from a different category, so the kinds are easy to tell apart.
## "choices": picture cards to choose from (2 to 4): the pattern's own first, then others not in it.
## "gap_at_end": true: the empty wagon is the last one ("what comes next?"); false: in the middle.

## Most wagons on one train (fewer for short patterns), so the pictures stay big enough to see.
@export_range(4, 8) var max_wagons: int = 6
## Choice card size in pixels (a large drag target for small fingers).
@export var card_size: float = 170.0
