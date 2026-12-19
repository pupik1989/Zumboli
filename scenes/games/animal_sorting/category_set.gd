class_name CategorySet
extends Resource
## A group of categories that are sorted together (e.g. animals / vehicles / food / clothes).
## A level uses the first N categories, so order them from most to least familiar.

@export var name: String = ""
@export var categories: Array[SortCategory] = []
