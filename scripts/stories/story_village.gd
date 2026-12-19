class_name StoryVillage
extends RefCounted
## The story "The Treehouse Village": its 11 scenes (0 = intro, 10 = celebration) and its collection.
## Art names are in docs/art/art-prompts-v6-stories.md; missing art shows the tint and the emoji.

const STORY: Dictionary = {
	"id": "village",
	"title": "The Treehouse Village",
	"icon": "SV-I_story",
	"emoji": "1f3e1",
	"scenes": [
		{
			"bg": "SV-00_clearing", "tint": [Color(0.749, 0.902, 0.949), Color(0.624, 0.812, 0.498)], "fx": "leaves",
			"say": "A quiet clearing with one big tree. Let's build a village here!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
			],
		},
		{
			"bg": "SV-01_treehouse", "tint": [Color(0.780, 0.910, 0.961), Color(0.498, 0.722, 0.416)], "fx": "sparkles",
			"say": "We built a treehouse in the big tree!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-treehouse", "emoji": "1f3e1", "spot": Vector2(0.42, 0.34), "span": 0.22, "shadow": false, "enter": "grow", "idle": "bob", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-02_bridge", "tint": [Color(0.749, 0.890, 0.949), Color(0.435, 0.659, 0.784)], "fx": "sparkles",
			"say": "A rope bridge over the stream. Now everyone can cross!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-bridge", "emoji": "1f309", "spot": Vector2(0.52, 0.58), "span": 0.42, "shadow": false, "enter": "grow", "idle": "none", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-03_lanterns", "tint": [Color(0.949, 0.663, 0.498), Color(0.478, 0.353, 0.612)], "fx": "sparkles",
			"say": "We hung lanterns. The village glows!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-lanterns", "emoji": "1f3ee", "spot": Vector2(0.49, 0.405), "span": 0.7, "shadow": false, "enter": "fade", "idle": "none", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-04_swing", "tint": [Color(0.812, 0.918, 0.961), Color(0.561, 0.812, 0.478)], "fx": "sparkles",
			"say": "A swing! Up high, and down again!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-swing", "emoji": "1f6dd", "spot": Vector2(0.62, 0.6), "span": 0.32, "enter": "grow", "idle": "sway", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-05_beaver", "tint": [Color(0.749, 0.890, 0.949), Color(0.561, 0.722, 0.416)], "fx": "sparkles",
			"say": "Knock, knock! A beaver wants to live in our village.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-C-beaver", "emoji": "1f9ab", "at": Vector2(0.68, 0.56), "size": 0.3, "enter": "hop_right", "idle": "wave", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-06_garden", "tint": [Color(0.843, 0.925, 0.949), Color(0.659, 0.529, 0.353)], "fx": "sparkles",
			"say": "We planted a vegetable garden: carrots and cabbages!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-garden", "emoji": "1f955", "spot": Vector2(0.6, 0.6), "span": 0.34, "shadow": false, "enter": "grow", "idle": "none", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-07_duck", "tint": [Color(0.878, 0.941, 0.969), Color(0.561, 0.812, 0.604)], "fx": "sparkles",
			"say": "Quack! A duck moves into the village.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-C-duck", "emoji": "1f986", "at": Vector2(0.68, 0.56), "size": 0.3, "enter": "hop_right", "idle": "wave", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-08_pond", "tint": [Color(0.749, 0.890, 0.949), Color(0.435, 0.722, 0.659)], "fx": "sparkles",
			"say": "We dug a little pond. The water sparkles!",
			"layers": [
				{"avatar": true, "at": Vector2(0.22, 0.72), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-P-pond", "emoji": "1fab7", "spot": Vector2(0.6, 0.62), "span": 0.32, "shadow": false, "enter": "grow", "idle": "none", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-09_frog", "tint": [Color(0.812, 0.910, 0.816), Color(0.373, 0.604, 0.478)], "fx": "sparkles",
			"say": "Ribbit! A frog moves into the pond.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-C-frog", "emoji": "1f438", "at": Vector2(0.68, 0.56), "size": 0.3, "enter": "hop_right", "idle": "wave", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SV-10_festival", "tint": [Color(0.165, 0.184, 0.361), Color(0.949, 0.663, 0.373)], "fx": "confetti",
			"say": "A lantern festival in our village. Everyone celebrates together!",
			"layers": [
				{"avatar": true, "at": Vector2(0.5, 0.66), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SV-C-beaver", "emoji": "1f9ab", "at": Vector2(0.22, 0.7), "size": 0.16, "enter": "hop_left", "idle": "bob", "delay": 0.3, "flip": false},
				{"art": "SV-C-duck", "emoji": "1f986", "at": Vector2(0.78, 0.7), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.45, "flip": false},
				{"art": "SV-C-frog", "emoji": "1f438", "at": Vector2(0.66, 0.8), "size": 0.12, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
	],
	"collection": {
		"bg": "SV-H_village", "tint": [Color(0.780, 0.910, 0.961), Color(0.561, 0.812, 0.478)], "unfound": "faint",
		"items": [
			{"id": "treehouse", "art": "SV-P-treehouse", "emoji": "1f3e1", "spot": Vector2(0.55, 0.32), "size": 0.24, "moment": 1},
			{"id": "bridge", "art": "SV-P-bridge", "emoji": "1f309", "spot": Vector2(0.2, 0.86), "size": 0.2, "moment": 2},
			{"id": "lanterns", "art": "SV-P-lanterns", "emoji": "1f3ee", "spot": Vector2(0.5, 0.12), "size": 0.22, "moment": 3},
			{"id": "swing", "art": "SV-P-swing", "emoji": "1f6dd", "spot": Vector2(0.8, 0.56), "size": 0.18, "moment": 4},
			{"id": "beaver", "art": "SV-C-beaver", "emoji": "1f9ab", "spot": Vector2(0.12, 0.68), "size": 0.15, "moment": 5},
			{"id": "garden", "art": "SV-P-garden", "emoji": "1f955", "spot": Vector2(0.82, 0.8), "size": 0.2, "moment": 6},
			{"id": "duck", "art": "SV-C-duck", "emoji": "1f986", "spot": Vector2(0.62, 0.9), "size": 0.13, "moment": 7},
			{"id": "pond", "art": "SV-P-pond", "emoji": "1fab7", "spot": Vector2(0.46, 0.8), "size": 0.2, "moment": 8},
			{"id": "frog", "art": "SV-C-frog", "emoji": "1f438", "spot": Vector2(0.38, 0.88), "size": 0.12, "moment": 9},
		],
	},
}
