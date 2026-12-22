class_name PathScenery
extends RefCounted
## The Adventure path's scenery: a new land starts every LAND_LENGTH stops, each with its painted art ids.

const LAND_LENGTH: int = 10
## The usual height between two stops on the child's path; what stands beside the trail goes by it.
const STOP_SPACING: float = 230.0
## Scenery, as painted art ids (assets/art/path/, see Art.path_art): the tiling "ground", the
## "trail" strip, the "transition" strip that blends this land into the next one, the land's
## "icon" (on its sign) and the "decor" scattered beside the trail. The ground, trail, transition and
## decor are for the parent's small path (SmallPath): the child's path has painted pages instead.
const LANDS: Array[Dictionary] = [
	{"name": "Meadow", "icon": "D-50_daisy", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06a_meadow_to_forest",
		"decor": ["D-50_daisy", "D-51_blossom_bush", "D-52_leafy_tree", "D-53_red_mushroom", "D-54_butterfly"]},
	{"name": "Forest", "icon": "D-55_pine_tree", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"decor": ["D-55_pine_tree", "D-52_leafy_tree", "D-57_brown_mushroom", "D-58_bear_cub", "D-59_owl_stump"]},
	{"name": "Beach", "icon": "D-60_palm_tree", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-62_crab", "D-63_wave_splash", "D-64_fish_rock_pool"]},
	{"name": "Snow", "icon": "D-65_snowman", "ground": "D-04_snow", "trail": "D-12_trail_snow",
		"transition": "D-06d_snow_to_space",
		"decor": ["D-65_snowman", "D-66_snowflake", "D-67_snowy_pine", "D-68_penguin", "D-66_snowflake"]},
	{"name": "Space", "icon": "D-69_ringed_planet", "ground": "D-05_space", "trail": "D-13_trail_stardust",
		"transition": "D-06e_space_to_meadow",
		"decor": ["D-69_ringed_planet", "D-70_star", "D-71_rocket", "D-72_earth", "D-70_star"]},
	# Lands added with the painted pages (D-100…). They have no tiles of their own: the small path
	# in the parent area borrows a near land's ground, trail and decor; "icon_code" is the Twemoji
	# picture on their sign (no painted sign picture yet).
	{"name": "Jungle", "icon": "", "icon_code": "1f99c", "ground": "D-02_forest", "trail": "D-10_trail_dirt",
		"transition": "D-06b_forest_to_beach",
		"decor": ["D-52_leafy_tree", "D-60_palm_tree", "D-54_butterfly", "D-53_red_mushroom", "D-52_leafy_tree"]},
	{"name": "Desert", "icon": "", "icon_code": "1f335", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"decor": ["D-60_palm_tree", "D-61_sea_shell", "D-60_palm_tree", "D-61_sea_shell", "D-62_crab"]},
	{"name": "Volcano", "icon": "", "icon_code": "1f30b", "ground": "D-03_beach", "trail": "D-11_trail_sand",
		"transition": "D-06c_beach_to_snow",
		"decor": ["D-53_red_mushroom", "D-57_brown_mushroom", "D-53_red_mushroom", "D-70_star", "D-57_brown_mushroom"]},
	{"name": "Candy", "icon": "", "icon_code": "1f36d", "ground": "D-01_meadow", "trail": "D-10_trail_dirt",
		"transition": "D-06e_space_to_meadow",
		"decor": ["D-51_blossom_bush", "D-50_daisy", "D-53_red_mushroom", "D-54_butterfly", "D-51_blossom_bush"]},
]


static func land_index(step: int) -> int:
	return floori(float(step) / LAND_LENGTH) % LANDS.size()


static func land_at(step: int) -> Dictionary:
	return LANDS[land_index(step)]
