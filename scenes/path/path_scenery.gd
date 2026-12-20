class_name PathScenery
extends RefCounted
## The Adventure path's scenery: a new land starts every LAND_LENGTH stops, each with its painted art
## ids and colours, and the trail winds across the page.

const LAND_LENGTH: int = 10
## Scenery, as painted art ids (assets/art/path/, see Art.path_art): the tiling "ground", the
## "trail" strip, the "transition" strip that blends this land into the next one, the land's
## "icon" (on its sign) and the "decor" scattered beside the trail. The "low"/"high" ground and
## "trail_color" colours are used only if a picture is missing.
const LANDS: Array[Dictionary] = [
	{"name": "Meadow", "icon": "D-50_daisy", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06a_meadow_to_forest",
		"low": Color(0.36, 0.66, 0.33), "high": Color(0.47, 0.75, 0.4), "trail_color": Color(0.78, 0.6, 0.38),
		"decor": ["D-50_daisy", "D-51_blossom_bush", "D-52_leafy_tree", "D-53_red_mushroom", "D-54_butterfly"]},
	{"name": "Forest", "icon": "D-55_pine_tree", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"low": Color(0.18, 0.45, 0.26), "high": Color(0.25, 0.54, 0.3), "trail_color": Color(0.62, 0.45, 0.28),
		"decor": ["D-55_pine_tree", "D-52_leafy_tree", "D-57_brown_mushroom", "D-58_bear_cub", "D-59_owl_stump"]},
	{"name": "Beach", "icon": "D-60_palm_tree", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.93, 0.82, 0.55), "high": Color(0.55, 0.8, 0.9), "trail_color": Color(0.85, 0.68, 0.45),
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-62_crab", "D-63_wave_splash", "D-64_fish_rock_pool"]},
	{"name": "Snow", "icon": "D-65_snowman", "ground": "D-04_snow", "trail": "D-12_trail_snow",
		"transition": "D-06d_snow_to_space",
		"low": Color(0.82, 0.89, 0.96), "high": Color(0.9, 0.94, 1.0), "trail_color": Color(0.62, 0.72, 0.86),
		"decor": ["D-65_snowman", "D-66_snowflake", "D-67_snowy_pine", "D-68_penguin", "D-66_snowflake"]},
	{"name": "Space", "icon": "D-69_ringed_planet", "ground": "D-05_space", "trail": "D-13_trail_stardust",
		"transition": "D-06e_space_to_meadow",
		"low": Color(0.13, 0.12, 0.3), "high": Color(0.08, 0.07, 0.2), "trail_color": Color(0.5, 0.45, 0.8),
		"decor": ["D-69_ringed_planet", "D-70_star", "D-71_rocket", "D-72_earth", "D-70_star"]},
	# Lands added with the painted pages (D-100…). They have no tiles of their own: the small path
	# in the parent area borrows a near land's ground, trail and decor; "icon_code" is the Twemoji
	# picture on their sign (no painted sign picture yet).
	{"name": "Jungle", "icon": "", "icon_code": "1f99c", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"low": Color(0.16, 0.5, 0.3), "high": Color(0.22, 0.6, 0.32), "trail_color": Color(0.62, 0.45, 0.28),
		"decor": ["D-52_leafy_tree", "D-60_palm_tree", "D-54_butterfly", "D-53_red_mushroom", "D-52_leafy_tree"]},
	{"name": "Desert", "icon": "", "icon_code": "1f335", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.93, 0.78, 0.5), "high": Color(0.96, 0.84, 0.58), "trail_color": Color(0.85, 0.66, 0.42),
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-60_palm_tree", "D-61_sea_shell", "D-62_crab"]},
	{"name": "Volcano", "icon": "", "icon_code": "1f30b", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"low": Color(0.45, 0.3, 0.25), "high": Color(0.55, 0.35, 0.28), "trail_color": Color(0.75, 0.55, 0.4),
		"decor": ["D-53_red_mushroom", "D-57_brown_mushroom", "D-53_red_mushroom", "D-70_star", "D-57_brown_mushroom"]},
	{"name": "Candy", "icon": "", "icon_code": "1f36d", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06e_space_to_meadow",
		"low": Color(0.95, 0.7, 0.8), "high": Color(0.98, 0.8, 0.88), "trail_color": Color(0.85, 0.6, 0.45),
		"decor": ["D-51_blossom_bush", "D-50_daisy", "D-53_red_mushroom", "D-54_butterfly", "D-51_blossom_bush"]},
]


static func land_index(step: int) -> int:
	return floori(float(step) / LAND_LENGTH) % LANDS.size()


static func land_at(step: int) -> Dictionary:
	return LANDS[land_index(step)]


## How far across a stop sits (the trail winds left and right around the middle).
static func trail_x(step: int, width: float) -> float:
	return width * 0.5 + sin(step * 0.9) * width * 0.28
