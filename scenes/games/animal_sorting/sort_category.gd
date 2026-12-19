class_name SortCategory
extends Resource
## One basket's category: a spoken name, a sign picture for the basket and the items that belong.

## Spoken when the basket is introduced, e.g. "animals".
@export var name: String = ""
## Picture on the basket. It is an example, never dealt as an item.
@export var sign: SortItem
@export var items: Array[SortItem] = []
