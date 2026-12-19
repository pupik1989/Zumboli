class_name AnimalSortingLevel
extends Resource
## One step on the Animal Sorting difficulty ladder. Neighbouring levels differ in one field only.

## Which categories are sorted (category complexity and item similarity).
@export var category_set: CategorySet
## Number of baskets: the first N categories of the set.
@export_range(2, 4) var basket_count: int = 2
## Items in one round; a round is also one adaptation block.
@export_range(3, 16) var items_per_round: int = 6
