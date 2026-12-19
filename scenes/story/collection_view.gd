class_name CollectionView
extends Control
## A story's collection, drawn over its home picture: each found friend, star picture or village
## piece in its place; the ones still to find as a soft shadow (or faint). The newest one pops in.
## Missing art: the collection's tint and the items' emoji.

const _POP_SECONDS: float = 0.7

var _background: Texture2D
var _tint: Array[Color] = [Color(0.2, 0.25, 0.45), Color(0.35, 0.4, 0.6)]
var _unfound: String = "silhouette"
## Each: {"tex", "spot", "size", "found", "new"}.
var _items: Array[Dictionary] = []
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func setup(story_id: String, reached: int) -> void:
	var collection: Dictionary = StoryCatalog.story(story_id).get("collection", {})
	_background = Art.texture(StoryCatalog.art(story_id, str(collection.get("bg", ""))))
	var tint: Array = collection.get("tint", [])
	if tint.size() == 2:
		_tint = [tint[0], tint[1]]
	_unfound = str(collection.get("unfound", "silhouette"))
	_items.clear()
	for item: Dictionary in collection.get("items", []):
		var tex: Texture2D = Art.texture(StoryCatalog.art(story_id, str(item["art"])))
		if tex == null:
			tex = AvatarView.texture_for(str(item["emoji"]))
		var moment: int = int(item["moment"])
		_items.append({"tex": tex, "spot": item["spot"], "size": float(item["size"]),
			"found": moment <= reached, "new": moment == reached})
	_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not Art.draw_cover(self, _background, size):
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([_tint[0], _tint[0], _tint[1], _tint[1]]))
	var short_side: float = minf(size.x, size.y)
	for i: int in _items.size():
		var item: Dictionary = _items[i]
		var tex: Texture2D = item["tex"]
		if tex == null:
			continue
		var spot: Vector2 = item["spot"]
		var center: Vector2 = Vector2(spot.x * size.x, spot.y * size.y)
		var side: float = float(item["size"]) * short_side
		if not item["found"]:
			var shade: Color = Color(0, 0, 0, 0.28) if _unfound == "silhouette" else Color(1, 1, 1, 0.18)
			Art.draw_fit(self, tex, center, side, shade)
			continue
		var scale: float = 1.0
		if item["new"]:
			scale = StoryStage._back_out(clampf(_time / _POP_SECONDS, 0.0, 1.0))
		var bob: float = absf(sin(_time * 1.8 + i * 1.3)) * side * 0.03
		draw_set_transform(center - Vector2(0, bob), 0.0, Vector2(scale, scale))
		Art.draw_fit(self, tex, Vector2.ZERO, side)
		draw_set_transform(Vector2.ZERO)
