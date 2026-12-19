class_name StoryStars
extends RefCounted
## The story "The Star Seeds": its 11 scenes (0 = intro, 10 = celebration) and its collection.
## Art names are in docs/art/art-prompts-v6-stories.md; missing art shows the tint and the emoji.

const STORY: Dictionary = {
	"id": "stars",
	"title": "The Star Seeds",
	"icon": "SS-I_story",
	"emoji": "2b50",
	"scenes": [
		{
			"bg": "SS-00_falling_star", "tint": [Color(0.165, 0.184, 0.420), Color(0.420, 0.353, 0.612)], "fx": "stars",
			"say": "A little star fell from the sky, and its light turned into seeds. Let's collect them!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-C-star_tumbling", "emoji": "1f320", "at": Vector2(0.68, 0.36), "size": 0.26, "enter": "drop", "idle": "twinkle", "delay": 0.3, "flip": false},
			],
		},
		{
			"bg": "SS-01_tulip", "tint": [Color(0.231, 0.247, 0.478), Color(0.831, 0.561, 0.690)], "fx": "sparkles",
			"say": "A seed of light in the tulip! In the sky, a flower lights up.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-flower", "emoji": "1f337", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-02_tree_hollow", "tint": [Color(0.122, 0.227, 0.369), Color(0.310, 0.478, 0.353)], "fx": "sparkles",
			"say": "A seed in the old tree! In the sky, a little bird shines.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-songbird", "emoji": "1f426", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-03_seashell", "tint": [Color(0.157, 0.271, 0.431), Color(0.878, 0.773, 0.565)], "fx": "sparkles",
			"say": "A seed in the seashell! In the sky, a fish swims.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-fish", "emoji": "1f41f", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-04_snowdrift", "tint": [Color(0.227, 0.310, 0.478), Color(0.875, 0.914, 0.949)], "fx": "sparkles",
			"say": "A seed under the snow! In the sky, a snowflake sparkles.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-snowflake", "emoji": "2744", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-05_waterfall", "tint": [Color(0.141, 0.259, 0.369), Color(0.290, 0.478, 0.431)], "fx": "sparkles",
			"say": "A seed behind the waterfall! In the sky, a sailboat sails.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-sailboat", "emoji": "26f5", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-06_mushrooms", "tint": [Color(0.114, 0.169, 0.290), Color(0.247, 0.369, 0.227)], "fx": "sparkles",
			"say": "A seed in the mushroom ring! In the sky, a snail crawls.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-snail", "emoji": "1f40c", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-07_windy_hill", "tint": [Color(0.290, 0.247, 0.478), Color(0.898, 0.604, 0.431)], "fx": "sparkles",
			"say": "The wind blew a seed into the tree! In the sky, a kite flies.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-kite", "emoji": "1fa81", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-08_ice_cave", "tint": [Color(0.122, 0.290, 0.431), Color(0.624, 0.839, 0.910)], "fx": "sparkles",
			"say": "A seed in the ice cave! In the sky, a deer stands.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-deer", "emoji": "1f98c", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-09_rainbow_hill", "tint": [Color(0.290, 0.353, 0.612), Color(0.718, 0.859, 0.627)], "fx": "sparkles",
			"say": "The last seed, under the rainbow! In the sky, a giraffe shines.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-P-seed", "emoji": "2728", "at": Vector2(0.64, 0.6), "size": 0.26, "enter": "rise", "idle": "twinkle", "delay": 0.3, "flip": false},
				{"art": "SS-K-giraffe", "emoji": "1f992", "at": Vector2(0.66, 0.24), "size": 0.26, "enter": "fade", "idle": "twinkle", "delay": 1.0, "flip": false},
				{"art": "SS-C-star", "emoji": "2b50", "at": Vector2(0.84, 0.5), "size": 0.15, "enter": "hop_right", "idle": "bob", "delay": 0.6, "flip": false},
			],
		},
		{
			"bg": "SS-10_shining_sky", "tint": [Color(0.059, 0.102, 0.235), Color(0.227, 0.247, 0.478)], "fx": "stars",
			"say": "The whole sky shines, and the little star flies home. Thank you!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.7), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SS-C-star_flying", "emoji": "1f31f", "at": Vector2(0.62, 0.45), "size": 0.26, "enter": "rise", "idle": "bob", "delay": 0.3, "flip": false},
				{"art": "SS-K-flower", "emoji": "1f337", "at": Vector2(0.16, 0.14), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 0.5, "flip": false},
				{"art": "SS-K-songbird", "emoji": "1f426", "at": Vector2(0.42, 0.1), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 0.62, "flip": false},
				{"art": "SS-K-fish", "emoji": "1f41f", "at": Vector2(0.7, 0.12), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 0.74, "flip": false},
				{"art": "SS-K-snowflake", "emoji": "2744", "at": Vector2(0.88, 0.24), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 0.86, "flip": false},
				{"art": "SS-K-sailboat", "emoji": "26f5", "at": Vector2(0.14, 0.34), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 0.98, "flip": false},
				{"art": "SS-K-snail", "emoji": "1f40c", "at": Vector2(0.84, 0.4), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 1.1, "flip": false},
				{"art": "SS-K-kite", "emoji": "1fa81", "at": Vector2(0.24, 0.52), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 1.22, "flip": false},
				{"art": "SS-K-deer", "emoji": "1f98c", "at": Vector2(0.5, 0.24), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 1.34, "flip": false},
				{"art": "SS-K-giraffe", "emoji": "1f992", "at": Vector2(0.76, 0.56), "size": 0.13, "enter": "fade", "idle": "twinkle", "delay": 1.46, "flip": false},
			],
		},
	],
	"collection": {
		"bg": "SS-H_night_sky", "tint": [Color(0.059, 0.102, 0.235), Color(0.227, 0.247, 0.478)], "unfound": "faint",
		"items": [
			{"id": "flower", "art": "SS-K-flower", "emoji": "1f337", "spot": Vector2(0.16, 0.14), "size": 0.2, "moment": 1},
			{"id": "songbird", "art": "SS-K-songbird", "emoji": "1f426", "spot": Vector2(0.42, 0.1), "size": 0.2, "moment": 2},
			{"id": "fish", "art": "SS-K-fish", "emoji": "1f41f", "spot": Vector2(0.7, 0.12), "size": 0.2, "moment": 3},
			{"id": "snowflake", "art": "SS-K-snowflake", "emoji": "2744", "spot": Vector2(0.88, 0.24), "size": 0.2, "moment": 4},
			{"id": "sailboat", "art": "SS-K-sailboat", "emoji": "26f5", "spot": Vector2(0.14, 0.34), "size": 0.2, "moment": 5},
			{"id": "snail", "art": "SS-K-snail", "emoji": "1f40c", "spot": Vector2(0.84, 0.4), "size": 0.2, "moment": 6},
			{"id": "kite", "art": "SS-K-kite", "emoji": "1fa81", "spot": Vector2(0.24, 0.52), "size": 0.2, "moment": 7},
			{"id": "deer", "art": "SS-K-deer", "emoji": "1f98c", "spot": Vector2(0.5, 0.24), "size": 0.2, "moment": 8},
			{"id": "giraffe", "art": "SS-K-giraffe", "emoji": "1f992", "spot": Vector2(0.76, 0.56), "size": 0.2, "moment": 9},
		],
	},
}
