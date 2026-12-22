class_name StickerBook
extends RefCounted
## A child's stickers: every treasure on the Adventure path gives one, always the same one for that
## treasure (nothing is random), and the child puts it anywhere on the book's picture.
## Which stickers a child has is worked out from the path (Adventure.treasures_found), so only the
## child's own doing is saved: {"seen": how many the book has already shown, "placed": [{"n", "x", "y"}]},
## where "n" is the treasure (0 = the first), x and y are 0..1 of the picture, and the order is back to front.
## Nothing here says what is still to be found.

## Stickers on one picture: two for each land, once round all the lands. Then a new picture starts.
const PER_PAGE: int = 18
## The sticker of each treasure, two per land in the order of PathScenery.LANDS; the second time round
## the lands gives new ones, after that they come again.
const ART: Array[String] = [
	"path/D-50_daisy", "path/D-54_butterfly",
	"path/D-58_bear_cub", "path/D-59_owl_stump",
	"path/D-62_crab", "path/D-64_fish_rock_pool",
	"path/D-65_snowman", "path/D-68_penguin",
	"path/D-71_rocket", "path/D-69_ringed_planet",
	"path/D-83_parrot", "sorting/G-C-monkey",
	"sorting/G-C-lion", "sorting/G-C-zebra",
	"path/D-87_dragon", "sorting/G-C-fire-engine",
	"sorting/G-C-lollipop", "sorting/G-C-cupcake",
	"path/D-89_bee", "path/D-53_red_mushroom",
	"sorting/G-C-fox", "path/D-57_brown_mushroom",
	"path/D-61_sea_shell", "sorting/G-C-dolphin",
	"path/D-66_snowflake", "path/D-86_robin",
	"path/D-88_astronaut", "path/D-72_earth",
	"sorting/G-C-tiger", "sorting/G-C-frog",
	"sorting/G-C-giraffe", "path/D-85_tumbleweed",
	"sorting/G-C-bat", "path/D-93_shooting_star",
	"sorting/G-C-doughnut", "sorting/G-C-ice-cream",
]
## The pictures the stickers go on, one after another: the open landscapes painted for the games. Not
## the path's own pages, whose round stops look like places waiting to be filled.
const PICTURES: Array[String] = [
	"backgrounds/R-06_planning_garden", "backgrounds/R-01_attention_room", "backgrounds/R-03_stopping_playground",
	"backgrounds/R-04_sorting_shelves", "backgrounds/R-02_memory_nook", "backgrounds/R-05_patterns_table"]
## How near the picture's edges a sticker's middle may be (clear of the buttons at the top).
const MIN_AT: Vector2 = Vector2(0.1, 0.14)
const MAX_AT: Vector2 = Vector2(0.9, 0.92)


static func empty() -> Dictionary:
	return {"seen": 0, "placed": []}


## A saved book made safe: each sticker once (its last place), inside the picture.
static func clean(raw: Variant) -> Dictionary:
	var book: Dictionary = empty()
	if not raw is Dictionary:
		return book
	var saved: Dictionary = raw
	book["seen"] = maxi(0, int(saved.get("seen", 0)))
	var placed: Variant = saved.get("placed", [])
	if placed is Array:
		for one: Variant in placed as Array:
			if one is Dictionary and int((one as Dictionary).get("n", -1)) >= 0:
				var entry: Dictionary = one
				place(book, int(entry["n"]), Vector2(float(entry.get("x", 0.5)), float(entry.get("y", 0.5))))
	return book


static func art_path(n: int) -> String:
	return "res://assets/art/%s.png" % ART[posmod(n, ART.size())]


static func picture_path(page: int) -> String:
	return "res://assets/art/%s.png" % PICTURES[posmod(page, PICTURES.size())]


static func page_of(n: int) -> int:
	return floori(float(maxi(0, n)) / PER_PAGE)


## Pictures begun, for a child with `found` stickers (always at least one).
static func pages(found: int) -> int:
	return page_of(found - 1) + 1


## The stickers on `page`, back to front: the ones never moved first, then in the order they were put down.
static func on_page(book: Dictionary, found: int, page: int) -> Array[int]:
	var moved: Array[int] = []
	for entry: Dictionary in book["placed"]:
		var n: int = int(entry["n"])
		if n < found and page_of(n) == page:
			moved.append(n)
	var all: Array[int] = []
	for n: int in range(page * PER_PAGE, mini(found, (page + 1) * PER_PAGE)):
		if not moved.has(n):
			all.append(n)
	all.append_array(moved)
	return all


## Where sticker `n` is (0..1 of the picture): where the child put it, or its first place.
static func place_of(book: Dictionary, n: int) -> Vector2:
	for entry: Dictionary in book["placed"]:
		if int(entry["n"]) == n:
			return Vector2(float(entry["x"]), float(entry["y"]))
	return first_place(n)


## A place of its own for a sticker nobody moved yet, scattered over the picture so none covers another.
static func first_place(n: int) -> Vector2:
	var slot: int = posmod(n * 7 + 4, PER_PAGE)
	var column: int = slot % 3
	var row: int = floori(slot / 3.0)
	return Vector2(0.2 + 0.3 * column + 0.025 * sin(n * 2.4), 0.19 + 0.135 * row + 0.012 * cos(n * 1.7))


## The child put sticker `n` at `at`: it lies on top now.
static func place(book: Dictionary, n: int, at: Vector2) -> void:
	var placed: Array = book["placed"]
	for i: int in range(placed.size() - 1, -1, -1):
		if int((placed[i] as Dictionary)["n"]) == n:
			placed.remove_at(i)
	var inside: Vector2 = at.clamp(MIN_AT, MAX_AT) if at.is_finite() else first_place(n)
	placed.append({"n": n, "x": inside.x, "y": inside.y})
