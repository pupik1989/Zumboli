class_name AnimalSortingConfig
extends RoundGameConfig
## Tunable rules for Animal Sorting. Edit animal_sorting_config.tres instead of changing code.
## Level fields: "category_set" (a CategorySet: what is sorted), "basket_count" (2 to 4: the first
## categories of the set, one spot each), "items_per_round" (cards; used instead of trials_per_round).

## Item card size in pixels (a large drag target for small fingers).
@export var item_size: float = 300.0
