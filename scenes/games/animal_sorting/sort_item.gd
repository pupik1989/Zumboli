class_name SortItem
extends Resource
## One picture card to sort: either a texture (Twemoji) or a shape drawn in code in a colour.

enum Shape { NONE, CIRCLE, SQUARE, TRIANGLE, STAR }

## Spoken/debug name, e.g. "cat".
@export var name: String = ""
## Picture to show. Leave empty to draw `shape` in `color` instead.
@export var texture: Texture2D
@export var shape: Shape = Shape.NONE
@export var color: Color = Color.WHITE
