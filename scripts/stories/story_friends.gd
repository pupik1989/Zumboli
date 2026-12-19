class_name StoryFriends
extends RefCounted
## The story "The Lost Friends": its 11 scenes (0 = intro, 10 = celebration) and its collection.
## Art names are in docs/art/art-prompts-v6-stories.md; missing art shows the tint and the emoji.

const STORY: Dictionary = {
	"id": "friends",
	"title": "The Lost Friends",
	"icon": "SF-I_story",
	"emoji": "1f388",
	"scenes": [
		{
			"bg": "SF-00_invitation", "tint": [Color(0.624, 0.827, 0.941), Color(0.788, 0.910, 0.651)], "fx": "sparkles",
			"say": "A balloon brings a letter: a party on the moon! But the friends are lost, so let's find them.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-P-balloon", "emoji": "1f388", "at": Vector2(0.68, 0.42), "size": 0.3, "enter": "drop", "idle": "sway", "delay": 0.4, "flip": false},
			],
		},
		{
			"bg": "SF-01_flowers", "tint": [Color(0.749, 0.890, 0.961), Color(0.953, 0.776, 0.847)], "fx": "sparkles",
			"say": "Look, in the tall flowers: the lamb! The lamb comes with us.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-lamb", "emoji": "1f411", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-02_leaves", "tint": [Color(0.949, 0.788, 0.553), Color(0.725, 0.529, 0.310)], "fx": "leaves",
			"say": "Who is hiding in the leaves? The fox cub, and it comes with us!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-fox", "emoji": "1f98a", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-03_bushes", "tint": [Color(0.749, 0.878, 0.690), Color(0.373, 0.604, 0.353)], "fx": "leaves",
			"say": "A little nose by the berry bushes: the hedgehog is coming too!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-hedgehog", "emoji": "1f994", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-04_beach", "tint": [Color(0.624, 0.863, 0.949), Color(0.945, 0.863, 0.651)], "fx": "bubbles",
			"say": "On the beach, a little shell walks slowly: the turtle! It comes with us.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-turtle", "emoji": "1f422", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-05_shells", "tint": [Color(0.663, 0.878, 0.910), Color(0.910, 0.827, 0.659)], "fx": "bubbles",
			"say": "Clack, clack, by the seashells: the crab wants to come to the party!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-crab", "emoji": "1f980", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-06_ice", "tint": [Color(0.863, 0.925, 0.969), Color(0.663, 0.776, 0.867)], "fx": "snow",
			"say": "Someone slides across the ice: the penguin! Hooray, it comes along.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-penguin", "emoji": "1f427", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-07_snowy_sea", "tint": [Color(0.949, 0.765, 0.784), Color(0.561, 0.706, 0.812)], "fx": "snow",
			"say": "Splash! The seal jumps out of the sea and joins us.",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-seal", "emoji": "1f9ad", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-08_launchpad", "tint": [Color(0.482, 0.518, 0.769), Color(0.914, 0.710, 0.561)], "fx": "stars",
			"say": "The squirrel was waiting by the rocket. Now we are all here!",
			"layers": [
				{"avatar": true, "at": Vector2(0.3, 0.6), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-squirrel", "emoji": "1f43f", "at": Vector2(0.7, 0.6), "size": 0.28, "enter": "hop_right", "idle": "wave", "delay": 0.5, "flip": false},
			],
		},
		{
			"bg": "SF-09_rocket_ride", "tint": [Color(0.133, 0.188, 0.369), Color(0.294, 0.290, 0.541)], "fx": "stars",
			"say": "Everyone into the rocket! Three, two, one, up to the moon!",
			"layers": [
				{"art": "SF-P-rocket", "emoji": "1f680", "at": Vector2(0.5, 0.48), "size": 0.5, "enter": "rise", "idle": "bob", "delay": 0.2, "flip": false},
				{"avatar": true, "at": Vector2(0.5, 0.42), "size": 0.14, "enter": "fade", "idle": "bob", "delay": 0.6},
			],
		},
		{
			"bg": "SF-10_moon_party", "tint": [Color(0.169, 0.184, 0.361), Color(0.725, 0.710, 0.788)], "fx": "confetti",
			"say": "A party on the moon with all the friends. Hooray, we found everyone!",
			"layers": [
				{"avatar": true, "at": Vector2(0.5, 0.62), "size": 0.26, "enter": "hop_left", "idle": "bob", "delay": 0.0},
				{"art": "SF-C-lamb", "emoji": "1f411", "at": Vector2(0.14, 0.5), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.0, "flip": false},
				{"art": "SF-C-fox", "emoji": "1f98a", "at": Vector2(0.86, 0.5), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.15, "flip": false},
				{"art": "SF-C-hedgehog", "emoji": "1f994", "at": Vector2(0.24, 0.7), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.3, "flip": false},
				{"art": "SF-C-turtle", "emoji": "1f422", "at": Vector2(0.76, 0.7), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.45, "flip": false},
				{"art": "SF-C-crab", "emoji": "1f980", "at": Vector2(0.1, 0.78), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.6, "flip": false},
				{"art": "SF-C-penguin", "emoji": "1f427", "at": Vector2(0.9, 0.78), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.75, "flip": false},
				{"art": "SF-C-seal", "emoji": "1f9ad", "at": Vector2(0.33, 0.46), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 0.9, "flip": false},
				{"art": "SF-C-squirrel", "emoji": "1f43f", "at": Vector2(0.67, 0.46), "size": 0.17, "enter": "grow", "idle": "bob", "delay": 1.05, "flip": false},
			],
		},
	],
	"collection": {
		"bg": "SF-H_meeting_place", "tint": [Color(0.965, 0.843, 0.604), Color(0.612, 0.812, 0.525)], "unfound": "silhouette",
		"items": [
			{"id": "lamb", "art": "SF-C-lamb", "emoji": "1f411", "spot": Vector2(0.2, 0.5), "size": 0.2, "moment": 1},
			{"id": "fox", "art": "SF-C-fox", "emoji": "1f98a", "spot": Vector2(0.4, 0.5), "size": 0.2, "moment": 2},
			{"id": "hedgehog", "art": "SF-C-hedgehog", "emoji": "1f994", "spot": Vector2(0.6, 0.5), "size": 0.2, "moment": 3},
			{"id": "turtle", "art": "SF-C-turtle", "emoji": "1f422", "spot": Vector2(0.8, 0.5), "size": 0.2, "moment": 4},
			{"id": "crab", "art": "SF-C-crab", "emoji": "1f980", "spot": Vector2(0.2, 0.72), "size": 0.2, "moment": 5},
			{"id": "penguin", "art": "SF-C-penguin", "emoji": "1f427", "spot": Vector2(0.4, 0.72), "size": 0.2, "moment": 6},
			{"id": "seal", "art": "SF-C-seal", "emoji": "1f9ad", "spot": Vector2(0.6, 0.72), "size": 0.2, "moment": 7},
			{"id": "squirrel", "art": "SF-C-squirrel", "emoji": "1f43f", "spot": Vector2(0.8, 0.72), "size": 0.2, "moment": 8},
		],
	},
}
