class_name PatternLevel
extends Resource
## One step on the Pattern Train difficulty ladder. Neighbouring levels differ in one field only.

## The repeating unit, one letter per kind of picture: "AB", "AAB", "ABB", "ABC", "AABB", "ABCD".
@export var unit: String = "AB"
## Where the pictures come from (an Animal Sorting category set): each letter gets a picture from a
## different category, so the kinds are easy to tell apart.
@export var item_set: CategorySet
## Picture cards to choose from (2–4): the pattern's own pictures first, then others not in it.
@export_range(2, 4) var choices: int = 2
## True: the empty wagon is the last one ("what comes next?"). False: it is in the middle.
@export var gap_at_end: bool = true
