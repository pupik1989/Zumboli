class_name PicturePool
extends RefCounted
## Pictures for the round games, by Twemoji code (assets/twemoji/; painted cards where there are some, see texture()), by kind. All are simple, familiar
## things a young child can name.

const ANIMALS: Array[String] = ["1f436", "1f431", "1f430", "1f43b", "1f981", "1f437", "1f42e", "1f42f", "1f438",
	"1f435", "1f43c", "1f428", "1f98a", "1f42d", "1f439", "1f418", "1f419", "1f41d", "1f41f", "1f426", "1f427",
	"1f42c", "1f434", "1f980", "1f989", "1f98b", "1f99c", "1f992"]
const FOOD: Array[String] = ["1f347", "1f349", "1f34a", "1f34c", "1f34d", "1f34e", "1f350", "1f352", "1f353",
	"1f955", "1f966", "1f95a", "1f9c0", "1f369", "1f36a", "1f370", "1f382", "1f366", "1f36d", "1f355"]
const THINGS: Array[String] = ["1f680", "1f682", "1f68c", "1f691", "1f692", "1f697", "1f69c", "1f6b2", "2708",
	"1f452", "1f455", "1f457", "1f45f", "1f9e2", "1f9e3", "1f9e6", "1f381", "2b50", "1f514", "1f941", "26c4", "1fa90"]
## Pictures that look clearly different when flipped left to right (side views).
const ASYMMETRIC: Array[String] = ["1f41f", "1f42c", "1f433", "1f434", "1f697", "1f682", "1f69c", "1f6b2", "1f68c",
	"1f691", "1f692", "1f988", "1f426", "1f99c", "1f985", "2708", "1f40c"]

## The painted card picture (assets/art/sorting/G-C-<name>.png, shared with Animal Sorting) for a
## code, so the round games match the storybook art; codes without one keep their Twemoji picture.
const _PAINTED: Dictionary[String, String] = {
	# Cards still to be made (docs/art/art-prompts-v4-gaps.md § 2): Twemoji until the file is there.
	"1f438": "frog", "1f435": "monkey", "1f428": "koala", "1f98a": "fox", "1f439": "hamster", "1f427": "penguin",
	"1f381": "gift", "2b50": "star", "1f514": "bell", "1f941": "drum", "26c4": "snowman", "1fa90": "ringed-planet",
	"1f436": "dog", "1f431": "cat", "1f430": "rabbit", "1f43b": "bear", "1f981": "lion",
	"1f437": "pig", "1f42e": "cow", "1f42f": "tiger", "1f43c": "panda", "1f42d": "mouse",
	"1f418": "elephant", "1f419": "octopus", "1f41d": "bee", "1f41f": "fish", "1f426": "bird",
	"1f42c": "dolphin", "1f434": "horse", "1f980": "crab", "1f989": "owl", "1f98b": "butterfly",
	"1f99c": "parrot", "1f992": "giraffe", "1f433": "whale", "1f988": "shark", "1f985": "eagle",
	"1f347": "grapes", "1f349": "watermelon", "1f34a": "orange", "1f34c": "banana", "1f34d": "pineapple",
	"1f34e": "apple", "1f350": "pear", "1f352": "cherries", "1f353": "strawberry", "1f955": "carrot",
	"1f966": "broccoli", "1f95a": "egg", "1f9c0": "cheese", "1f369": "doughnut", "1f36a": "cookie",
	"1f370": "cake", "1f382": "birthday-cake", "1f366": "ice-cream", "1f36d": "lollipop", "1f355": "pizza",
	"1f680": "rocket", "1f682": "train", "1f68c": "bus", "1f691": "ambulance", "1f692": "fire-engine",
	"1f697": "car", "1f69c": "tractor", "1f6b2": "bike", "2708": "plane", "1f452": "hat",
	"1f455": "t-shirt", "1f457": "dress", "1f45f": "shoe", "1f9e2": "cap", "1f9e3": "scarf",
	"1f9e6": "socks",
}


## The picture for a code: the painted card where there is one, else the Twemoji picture.
static func texture(code: String) -> Texture2D:
	if _PAINTED.has(code):
		var art: Texture2D = Art.sorting_art("G-C-" + _PAINTED[code])
		if art != null:
			return art
	return AvatarView.texture_for(code)


## The "?" card (the gap in Growing Pattern and What's Missing): the painted L-13 question badge,
## or the Twemoji question mark without it.
static func question_texture() -> Texture2D:
	var art: Texture2D = Art.ui_art("L-13_question")
	return art if art != null else AvatarView.texture_for("2753")


static func all() -> Array[String]:
	var out: Array[String] = []
	out.append_array(ANIMALS)
	out.append_array(FOOD)
	out.append_array(THINGS)
	return out


## `count` different codes from `from` (all pictures when empty), in random order.
static func pick(rng: RandomNumberGenerator, count: int, from: Array[String] = []) -> Array[String]:
	var pool: Array[String] = from.duplicate() if not from.is_empty() else all()
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var keep: String = pool[i]
		pool[i] = pool[j]
		pool[j] = keep
	pool.resize(mini(count, pool.size()))
	return pool


## Shuffles an array in place with `rng`.
static func shuffle(rng: RandomNumberGenerator, values: Array) -> void:
	for i: int in range(values.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var keep: Variant = values[i]
		values[i] = values[j]
		values[j] = keep
