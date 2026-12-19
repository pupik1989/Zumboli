# Quest
**Cognitive skill:** Solving step by step
**Family:** Adventures (castle by the bridge)
**Status:** Built (December 2026). Still needs testing with children.

## Gameplay
The three picture stories as puzzle adventures. The child picks a story (`QuestPicker`: each card shows its collection so far and "4 / 10"); each round is the story's next moment: a small puzzle over that scene's painting, and solving it plays the scene and grows the collection. The first time, the story's intro plays first.

- **The Lost Friends — hide** (moments 1-8; the rocket and the moon party, 9-10, are star puzzles, since everyone is found): hiding places (bush, rock, shell, log, basket), each in a colour; a spoken clue says where the friend is ("It is hiding behind something red", "behind the log"; higher up two clues to combine, or "It is not behind a bush"). Exactly one place fits.
- **The Star Seeds — stars:** star dots to tap in order to draw the star picture: numbered, then dots to count, then shown once and hidden.
- **The Treehouse Village — build:** an outline of slots (plank, post, roof, wheel) to fill from a few parts; look-alikes are the right shape at the wrong size; higher up the right parts come turned the wrong way and a second tap turns them.

Hints: a wrong try, or 8 quiet seconds, shows a little more (the clue again and the places it rules out fade; the next star or slot glows; then the answer glows). A round whose answer was shown counts as not right, but the story still moves on. The moment is saved before its scene plays. Every session starts at the picker, so a child can change story. A finished story replays its moments without changing anything; holding "Again" on its card starts it over.

A session is `rounds_per_session` puzzles (at least `min_rounds`), with a demo on first play and on "?". Built on `RoundGame`.

## Difficulty parameters (config Resource fields)
`quest_config.tres`: one level row serves all three kinds (`QuestPuzzles.make`): `hide_places`, `hide_clue` (simple / combine / not / combine_not), `stars`, `stars_labels` (numbers / dots / preview), `build_slots`, `build_alike`, `build_turn`. Level 1 has 2 hiding places; level 8 has 5.

## Adaptation rule
The Staircase moves after each puzzle, as in the other round games. Levels per age group in `GameCatalog` (start 1/2/3, comfortable top 5/7/8).

## Metrics (GameResult fields)
Correct / incorrect puzzles, `hintsShown`, error kinds `wrongTry` (hide), `wrongStar` (stars) and `wrongPart` (build), each with its own tip in the weekly summary, and `extra`: `{stories, moments}`. Story progress itself is in the child's `story` record ([data model](../05-data-model.md)).

## Files
`scenes/games/quest/quest.gd`, `.tscn`, `quest_config.tres`, `quest_puzzles.gd`, `quest_picker.gd`, `puzzle_view.gd`; the scenes from `scripts/stories/` and `scenes/story/story_scene_player.gd`; pictures in `assets/art/quest/` ([prompts](../art/art-prompts-v7-adventures.md)); parent text in `GameGuide`.
