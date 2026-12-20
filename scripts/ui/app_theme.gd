class_name AppTheme
extends RefCounted
## The colour palettes of the parent screens and the calm "Home" pill (Parents › Settings › Design,
## debug builds). Ocean is the default. They were made with Google's Material colour
## tool (Design MCP, generate_color_scheme, dark, "vibrant"), from one key colour each:
## background = background, card = surface_container_high, button = primary_container,
## off = surface_variant, heading = primary; "on" is the key colour toned down for white text.
## The child screens keep their painted art and each game's own colour.

const DEFAULT: String = "Ocean"

const PALETTES: Dictionary[String, Dictionary] = {
	"Ocean": {"background": Color("#10131c"), "card": Color("#262a34"), "button": Color("#2457b0"),
		"off": Color("#424654"), "on": Color("#1f6be0"), "danger": Color("#de3730"), "heading": Color("#b0c6ff"),
		"home": Color("#4a7ad0")},
	"Forest": {"background": Color("#0c160e"), "card": Color("#222c24"), "button": Color("#1f6b40"),
		"off": Color("#3d4a3f"), "on": Color("#1f9e58"), "danger": Color("#de3730"), "heading": Color("#7fe8a8"),
		"home": Color("#3a8a5c")},
	"Sunset": {"background": Color("#1d100a"), "card": Color("#362620"), "button": Color("#9a4a1c"),
		"off": Color("#584239"), "on": Color("#e8661a"), "danger": Color("#c62f28"), "heading": Color("#ffb596"),
		"home": Color("#b8653a")},
	"Grape": {"background": Color("#15121c"), "card": Color("#2d2833"), "button": Color("#6a32c4"),
		"off": Color("#4a4453"), "on": Color("#8a4ef0"), "danger": Color("#de3730"), "heading": Color("#d5bbff"),
		"home": Color("#8458d0")},
}

## Accents shared by every palette: the app's gold (today, the latest, the level now, rewards) and
## the dark navy ink used on gold and for the outlines of white words.
const GOLD: Color = Color(1.0, 0.82, 0.25)
const INK: Color = Color(0.1, 0.17, 0.35)

## The rest of the child screens' palette (the skill-area colours live in GameCatalog).
const CREAM: Color = Color("#fff8eb") ## page and card background
const SKY: Color = Color("#73b8ed") ## the home island's sky
const SEA: Color = Color("#4099d9") ## the home island's sea
const WOOD: Color = Color("#8c5c2e") ## signs, rope, frames
const GLOW: Color = Color("#fff2b3") ## highlight halo, the chosen stop

## Feedback. A wrong tap is NOT_YET, never red: mistakes are not punished.
const CORRECT: Color = Color("#4dcc66")
const HINT: Color = Color("#ffe666") ## the glow on what Googi points at
const NOT_YET: Color = Color("#ffb57a")
const LOCKED: Color = Color("#c9c3b6")

static var current: String = DEFAULT


## A colour of the current palette: background, card, button, off, on, danger, heading or home
## (the Home pill on the games' "You did it!" panel).
static func color(role: String) -> Color:
	return PALETTES.get(current, PALETTES[DEFAULT])[role]


## The main colour of a game family (GameCatalog.FAMILIES), for parent-screen stats and marks.
static func family(family_id: String) -> Color:
	return GameCatalog.find_family(family_id).get("color", color("heading"))


static func apply(palette: String) -> void:
	current = palette if PALETTES.has(palette) else DEFAULT
	ParentUi.CARD = color("card")
	ParentUi.NEUTRAL = color("button")
	ParentUi.MUTED = color("off")
	ParentUi.SELECTED = color("on")
	ParentUi.DANGER = color("danger")
	ParentUi.HEADING = color("heading")


## White words over the bright painted menus (home doors, "Who's playing?", a family's title): a soft
## dark-blue outline and shadow keep them readable on sky, trees and water alike.
static func sky_label(label: Label) -> void:
	var font_size: int = label.get_theme_font_size("font_size")
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.17, 0.35, 0.9))
	label.add_theme_constant_override("outline_size", maxi(8, font_size / 4))
	label.add_theme_color_override("font_shadow_color", Color(0.05, 0.1, 0.25, 0.45))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", maxi(2, font_size / 16))


## The parent screens' background: the painted home view (B-01, the Adventure path's world) under a
## wash of the palette's background colour, so the screens belong to the same storybook world while
## their text stays as easy to read as on a plain dark screen. `wash` is the screen's own background
## ColorRect; the painting goes in just under it. Call again after the palette changes.
static func dress_parent_backdrop(wash: ColorRect) -> void:
	wash.color = parent_wash()
	var holder: Node = wash.get_parent()
	if holder.get_node_or_null("Painting") != null:
		return
	var painting: SoftBackdrop = SoftBackdrop.new()
	painting.name = "Painting"
	painting.art_path = "res://assets/art/backgrounds/B-01_dusk_hills.png"
	painting.living = true
	painting.living_water_from_y = 0.28
	painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(painting)
	holder.move_child(painting, wash.get_index())


## The palette's background colour, see-through enough to let the painting show.
static func parent_wash() -> Color:
	var wash: Color = color("background")
	wash.a = 0.58
	return wash
