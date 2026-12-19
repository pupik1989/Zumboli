class_name GameGuide
extends RefCounted
## What parents read about each game (parent area → Games): what it practises, why that matters,
## how it is played, what gets harder, signs of progress and ideas for home. Wording describes
## practice, never ability or any condition (docs/07-parent-dashboard.md).
## "session": where a full session's length is set, so the parent area can show it per age group
## (games shorten it with AgeGroups.scaled_count, never below "min" or the config's "min_field").

const GUIDES: Dictionary[String, Dictionary] = {
	"space-focus": {
		"practises": [
			["Sustained attention", "staying with one task for a few minutes"],
			["Selective attention", "picking out what matters and leaving the rest"],
			["Following a rule", "on the top levels, a rule that depends on something else"],
		],
		"why": "Helps with listening in class, finding things in a busy picture, and staying with a task until it is done.",
		"how": "Stars drift across a night sky. Tap the blue stars and leave the red ones. On the top levels, yellow stars count only while the rocket glows.",
		"harder": "Stars come more often and stay a little less long, more can be on screen at once, more of them are red, the red ones turn purple (closer to blue), and at the top the yellow-star rule is added.",
		"progress": "Fewer taps on red stars, catching blue stars more steadily, and staying calm when the screen gets busy.",
		"home": "\"I spy\", spot-the-difference pictures, and \"Simon says\", where some instructions are meant to be ignored.",
		"session": {"config": "res://scenes/games/space_focus/space_focus_config.tres", "field": "stars_per_session", "unit": "stars", "min_field": "block_size"},
	},
	"stop-and-go": {
		"practises": [
			["Stopping a quick response", "holding back a tap when the light says stop"],
			["Waiting", "on the top levels, waiting for a sleepy light to wake up"],
			["Quick, accurate responses", "tapping green lights in time"],
		],
		"why": "Stopping and waiting help with taking turns, waiting before answering, and thinking before acting.",
		"how": "One friendly light at a time: tap green, don't tap red. On the top levels some lights are sleepy: wait until they wake up, then tap.",
		"harder": "Lights come sooner after each other and can be tapped for a little less time, more of them are red, the red stop-sign shape goes away (colour only), and at the top sleepy lights are added.",
		"progress": "More red lights left alone, fewer taps on sleepy lights before they wake, and steady tapping on green.",
		"home": "\"Red light, green light\", musical statues or freeze dance, and games where everyone waits for a signal before moving.",
		"session": {"config": "res://scenes/games/stop_and_go/stop_and_go_config.tres", "field": "lights_per_session", "unit": "lights", "min_field": "block_size"},
	},
	"freeze-animals": {
		"practises": [
			["Stopping a quick response", "holding back a tap on the sleeping animal"],
			["Looking around", "animals pop up in different places"],
		],
		"why": "Stopping a quick tap helps with waiting your turn and not grabbing straight away.",
		"how": "Animals pop up all over the field: tap each one. One is asleep: leave it to sleep.",
		"harder": "Animals come sooner and can be tapped for less time, more of them are asleep, and on the top levels the sleeping one is the same animal, only dimmed, instead of a sleepy face.",
		"progress": "More sleeping animals left alone, while still tapping the awake ones in time.",
		"home": "Freeze dance, and \"Sleeping lions\": everyone lies still while one person tries to make them move.",
		"session": {"config": "res://scenes/games/stop_and_go/freeze_animals_config.tres", "field": "lights_per_session", "unit": "animals", "min_field": "block_size"},
	},
	"opposite-day": {
		"practises": [
			["Switching a rule", "doing the opposite of a habit: red means tap"],
			["Stopping a quick response", "not tapping the green light"],
		],
		"why": "Going against a habit helps with flexible thinking, for example following new rules at school or in a new game.",
		"how": "It's silly day: a red light means tap and a green light means stop. The picture above the lights shows the rule.",
		"harder": "Lights come sooner and stay for less time, and more of them are green (don't tap).",
		"progress": "Fewer taps on green lights, and tapping red lights without slowing down too much.",
		"home": "\"Opposite Simon says\" (touch your head when I say feet), or saying \"day\" for a picture of night.",
		"session": {"config": "res://scenes/games/stop_and_go/opposite_day_config.tres", "field": "lights_per_session", "unit": "lights", "min_field": "block_size"},
	},
	"sound-stop": {
		"practises": [
			["Listening", "telling a high bell from a low drum"],
			["Stopping a quick response", "not tapping on the drum"],
		],
		"why": "Listening for a signal before acting helps with following spoken instructions and listening in class.",
		"how": "Each light rings as it appears: a bell means tap, a drum means don't tap. On the first levels the light also shows a bell or a drum.",
		"harder": "Lights come sooner, there are more drums, the light stays for less time, and from the middle levels the pictures go away, so only the sound tells.",
		"progress": "Tapping on the bell and leaving the drum even without the pictures.",
		"home": "Musical statues, and clapping games: clap on a high note, stamp on a low one.",
		"session": {"config": "res://scenes/games/stop_and_go/sound_stop_config.tres", "field": "lights_per_session", "unit": "lights", "min_field": "block_size"},
	},
	"animal-sorting": {
		"practises": [
			["Sorting into groups", "seeing what things have in common"],
			["Flexible thinking", "switching to new groups as the game changes them"],
			["Looking past distractions", "sorting shapes when their colours are mixed"],
		],
		"why": "Sorting by what things share supports early maths, naming and describing things, and everyday routines like tidying up.",
		"how": "Drag each picture (or tap a basket) to put it in the right basket. A wrong basket just sends the card back; after two tries the right basket gives a little wiggle.",
		"harder": "More baskets (2 up to 4), more cards per round, and groups that are harder to tell apart: colours, everyday things, food, land / sea / flying animals, and finally shapes in mixed colours.",
		"progress": "More cards in the right basket on the first try, sorting more quickly, and being able to say why something belongs.",
		"home": "Sorting laundry, toys or shopping into groups, and asking \"what else could go in this group?\".",
		"session": {"config": "res://scenes/games/animal_sorting/animal_sorting_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"memory-challenge": {
		"practises": [
			["Working memory", "holding something in mind for a short time and using it"],
			["Remembering order", "repeating a sequence in the same order"],
			["Listening", "each tile plays its own note, which helps to remember"],
		],
		"why": "Working memory helps with following instructions that have several steps, counting in your head, and retelling a story.",
		"how": "Tiles light up one after another, each with its own note. Then the child taps them back in the same order.",
		"harder": "The sequence gets one tile longer, from 2 up to 7. Younger children see each tile for longer.",
		"progress": "Remembering longer sequences, steadier tapping, and using the sounds or saying the colours aloud to help.",
		"home": "Two- and three-step instructions (\"shoes, then coat, then hat\"), clapping a rhythm back, and \"I went to the market and bought…\".",
		"session": {"config": "res://scenes/games/memory/memory_config.tres", "field": "rounds", "unit": "rounds", "min": 4},
	},
	"backwards-memory": {
		"practises": [
			["Working memory", "holding a sequence in mind and turning it around"],
			["Remembering order", "starting from the last one"],
		],
		"why": "Holding something in mind while changing it is the kind of memory used for mental maths and following steps in a new order.",
		"how": "Tiles light up one after another, as in Memory Challenge. Then the child taps them backwards: the last one first.",
		"harder": "The sequence gets one tile longer, from 2 up to 6.",
		"progress": "Remembering longer sequences backwards, and saying them aloud backwards before tapping.",
		"home": "Saying three words or numbers and asking for them backwards, or spelling a short word backwards.",
		"session": {"config": "res://scenes/games/memory/backwards_memory_config.tres", "field": "rounds", "unit": "rounds", "min": 4},
	},
	"pattern-train": {
		"practises": [
			["Spotting patterns", "seeing what repeats in a row of pictures"],
			["Thinking ahead", "using the rule to work out what comes next"],
			["Looking at the whole row", "comparing several pictures, not just the last one"],
		],
		"why": "Spotting patterns is an early maths skill. It helps with counting and number patterns, rhythms and rhymes, and seeing the rules in everyday routines.",
		"how": "A train drives in with pictures in a repeating pattern and one empty wagon. Drag the right picture card into it, or tap the card. When it is right, the wagons jump and play the pattern as notes; after two wrong tries, the wagons with the right picture glow.",
		"harder": "Patterns grow from two pictures (A B) to three and four (A A B, A B B, A B C, A A B B, A B C D), there are more cards to choose from, and at the top the empty wagon moves into the middle of the train.",
		"progress": "More trains finished on the first try, choosing without trying every card, and saying the pattern aloud (\"dog, car, dog, car…\").",
		"home": "Making patterns with beads, blocks or claps (clap, clap, stamp…), and asking \"what comes next?\" about fences, tiles and stripes on a walk.",
		"session": {"config": "res://scenes/games/pattern_train/pattern_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"odd-one-out": {
		"practises": [
			["Looking carefully", "comparing many pictures to find the one that differs"],
			["Visual search", "scanning a group without missing any"],
		],
		"why": "Careful looking helps with spotting letters that look alike, finding things on a busy page, and checking work.",
		"how": "All the cards look the same except one. Tap the one that is different. After two wrong tries it glows.",
		"harder": "More cards, and the difference gets smaller: first a colour, then a shape, then a look-alike picture, and at the top the same picture turned the other way.",
		"progress": "Finding the odd one on the first try, and searching the cards in order instead of jumping around.",
		"home": "\"Which one doesn't belong?\" with toys or cutlery, and spotting the one sock that doesn't match.",
		"session": {"config": "res://scenes/games/odd_one_out/odd_one_out_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"spot-difference": {
		"practises": [
			["Comparing two pictures", "looking back and forth carefully"],
			["Sustained attention", "keeping looking until everything is found"],
		],
		"why": "Comparing carefully helps with copying from the board, checking answers, and noticing small changes.",
		"how": "Two pictures look the same, but a few things are different: something changed or is gone. Tap each difference in either picture. After three wrong taps in a row, one difference glows.",
		"harder": "More things in the pictures and more differences to find.",
		"progress": "Finding all the differences with fewer wrong taps, and comparing the pictures part by part.",
		"home": "Spot-the-difference pictures in books, and \"what changed?\": move one thing in the room while the child closes their eyes.",
		"session": {"config": "res://scenes/games/spot_difference/spot_difference_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"hold-let-go": {
		"practises": [
			["Stopping an action already going", "letting go the moment the signal comes"],
			["Waiting", "holding on calmly, even through a yellow flash"],
		],
		"why": "Stopping something you are already doing helps with stopping play when called, and pausing before acting.",
		"how": "Press and hold the big button: it glows green. When it turns red, let go. On higher levels it may flash yellow first: keep holding.",
		"harder": "The time to let go gets shorter, the waits before red vary more, and yellow flashes are added.",
		"progress": "Letting go quickly on red, and fewer early let-gos.",
		"home": "Freeze games with music, and \"stop when I clap\" while walking, running or drawing.",
		"session": {"config": "res://scenes/games/hold_let_go/hold_let_go_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"switch-sort": {
		"practises": [
			["Flexible thinking", "switching from one sorting rule to another"],
			["Following a rule", "sorting by colour or by shape as the picture shows"],
		],
		"why": "Switching between rules helps with changing activities, seeing things in more than one way, and following new instructions.",
		"how": "Each basket shows a card. A new card comes: in the colour game it goes to the basket with the same colour, in the shape game to the basket with the same shape. The picture above the card shows which game it is.",
		"harder": "First one rule for the whole round, then the rule switches during the round, more and more often, and at the top it can change with every card, with three baskets.",
		"progress": "Sorting right just after the rule changes, without slowing down too much.",
		"home": "Sorting toys by colour, then the same toys by kind; \"now sort by size!\".",
		"session": {"config": "res://scenes/games/switch_sort/switch_sort_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"picture-pairs": {
		"practises": [
			["Remembering places", "where each picture was"],
			["Working memory", "keeping several cards in mind at once"],
		],
		"why": "Remembering where things are helps with finding your things, learning your way around, and memory games with friends.",
		"how": "Cards lie face down. Turn two: if they match, they stay up; if not, they turn back. Find all the pairs. On the first levels the child may peek at all the cards first.",
		"harder": "More cards (from 2 pairs up to 8), and no peeking.",
		"progress": "Finding the pairs with fewer turns, and remembering cards already seen.",
		"home": "Playing a memory card game together, and \"where did I hide the teddy?\".",
		"session": {"config": "res://scenes/games/picture_pairs/picture_pairs_config.tres", "field": "rounds_per_session", "unit": "boards", "min": 2},
	},
	"whats-missing": {
		"practises": [
			["Visual memory", "remembering what was there"],
			["Looking carefully", "noticing what is gone"],
		],
		"why": "Remembering what you saw helps with noticing changes, learning new words with pictures, and tidying up (what's missing from the shelf?).",
		"how": "Look at the pictures. The cards turn over and one picture goes away. Which one? Tap it among the cards below. After one wrong try, the right card glows.",
		"harder": "More pictures, a little less time to look, and more cards to choose from.",
		"progress": "Choosing right on the first try with more pictures.",
		"home": "\"Kim's game\": put a few things on a tray, cover them, take one away, and guess.",
		"session": {"config": "res://scenes/games/whats_missing/whats_missing_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"growing-pattern": {
		"practises": [
			["Number patterns", "towers that grow or shrink by the same amount"],
			["Counting", "comparing how many blocks"],
		],
		"why": "Seeing how things grow is an early maths skill: counting on, counting back, and skip counting.",
		"how": "Towers of blocks grow (or shrink) by the same step: 1, 2, 3… Tap the tower that comes next. After two wrong tries, the right one glows.",
		"harder": "The towers start higher, then shrink, then grow by 2 or by 3, with more towers to choose from.",
		"progress": "Choosing right on the first try, and counting the step aloud (\"one more each time\").",
		"home": "Building stairs with blocks, and counting by twos on the stairs.",
		"session": {"config": "res://scenes/games/growing_pattern/growing_pattern_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"mirror-picture": {
		"practises": [
			["Symmetry", "seeing what a mirror would show"],
			["Seeing space", "left and right, rows and columns"],
		],
		"why": "Seeing shapes in space helps with drawing, building, puzzles and, later, geometry.",
		"how": "A grid has a mirror line down the middle. Colour the squares on the right so the picture is the same as the left, as in a mirror. After two wrong taps, a right square glows.",
		"harder": "Bigger grids and more coloured squares.",
		"progress": "Finishing pictures without wrong taps, and checking row by row.",
		"home": "Folding paint pictures (butterflies), and building a mirror copy with blocks.",
		"session": {"config": "res://scenes/games/mirror_picture/mirror_picture_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"maze-mouse": {
		"practises": [
			["Planning ahead", "finding the way before drawing it"],
			["Checking", "noticing dead ends"],
		],
		"why": "Planning before acting helps with tasks that have several steps, like getting dressed or tidying a room.",
		"how": "Draw the way from the mouse to the cheese with a finger, through the open paths. When the way reaches the cheese, the mouse walks it. Squares off the way are counted, so it pays to look first.",
		"harder": "Bigger mazes with more dead ends.",
		"progress": "Fewer dead ends tried, and looking at the maze before starting to draw.",
		"home": "Paper mazes, and planning the way to a room or a shop together before going.",
		"session": {"config": "res://scenes/games/maze_mouse/maze_mouse_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"tower-stack": {
		"practises": [
			["Planning moves ahead", "thinking of the order of moves"],
			["Working memory", "keeping the goal picture in mind"],
		],
		"why": "Thinking a few steps ahead helps with puzzles, board games, and solving everyday problems.",
		"how": "Make the balls on the poles look like the little picture. Tap a pole to lift its top ball, then tap another pole to put it there. The poles hold 3, 2 and 1 balls. After a few extra moves, the pole to move from glows.",
		"harder": "Puzzles that need more moves (1 up to 5), done in fewer extra moves.",
		"progress": "Solving with fewer extra moves, and stopping to think before the first move.",
		"home": "Stacking cups or blocks in a given order, and board games that need a plan.",
		"session": {"config": "res://scenes/games/tower_stack/tower_stack_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"quest": {
		"practises": [
			["Solving step by step", "working out a puzzle one clue at a time"],
			["Reasoning with clues", "putting two clues together, and using a \"not\" clue"],
		],
		"why": "Solving a problem in steps, and using every clue, helps with riddles, school tasks and finding lost things.",
		"how": "Pick a story. Each scene is a small puzzle: find where a friend is hiding from the clues, tap the stars in order to light up a star picture, or build a piece of the village from its parts. Solving it plays the next part of the story.",
		"harder": "More hiding places and clues to combine, more stars with dots to count instead of numbers, and more parts to choose from, some of which must be turned.",
		"progress": "Listening to the whole clue before tapping, and needing fewer hints.",
		"home": "Hide-and-seek with clues (\"it is under something blue\"), dot-to-dot pictures, and building from a picture.",
		"session": {"config": "res://scenes/games/quest/quest_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
	"garden-row": {
		"practises": [
			["Thinking ahead", "seeing what the other player might do next"],
			["Planning moves", "making a row while blocking the fox's"],
		],
		"why": "Thinking about the other player's next move helps with board games, sharing and taking turns, and planning.",
		"how": "Take turns with a friendly fox planting in a little garden. Whoever makes a row first wins. When the fox is about to make a row, the patch to block it glows.",
		"harder": "A bigger garden, longer rows, and a fox that blocks, sets small traps, and looks two moves ahead. The fox still slips now and then, so it stays beatable.",
		"progress": "Blocking the fox's rows without the glow, and making two rows at once.",
		"home": "Noughts and crosses, Connect Four, and simple board games where you take turns.",
		"session": {"config": "res://scenes/games/garden_row/garden_row_config.tres", "field": "rounds_per_session", "unit": "rounds", "min": 2},
	},
}


static func for_game(game_id: String) -> Dictionary:
	return GUIDES.get(game_id, {})


## A full session's length and the length for an age group: {"full", "group", "unit"}, or {}.
static func session_length(game_id: String, group: String) -> Dictionary:
	var session: Dictionary = for_game(game_id).get("session", {})
	if session.is_empty() or not ResourceLoader.exists(str(session["config"])):
		return {}
	var config: Resource = load(str(session["config"]))
	var full: int = int(config.get(str(session["field"])))
	var minimum: int = int(session.get("min", 1))
	if session.has("min_field"):
		minimum = int(config.get(str(session["min_field"])))
	return {"full": full, "group": AgeGroups.scaled_count(full, group, minimum), "unit": str(session["unit"])}
