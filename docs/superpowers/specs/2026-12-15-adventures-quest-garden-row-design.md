# Adventures: the Quest game and Garden Row: design

Status: draft for the owner's review (2026-12-15)

## Why

The owner asked for a **quest game** and a **strategy game** for ages 4–8. They should be games a child picks on
the home page like the others. Today the quest (the three picture stories) plays only over the Adventure path's
presents, and there is no strategy game. The owner looked for both on the main page and could not find them.

The aim, carried over from the quest stories design ([2026-12-14](2026-12-14-quest-stories-design.md)): **more
fun and story, so children want to come back**. These two also practise a skill each, so they behave like every
other game: adaptive levels, results, parent reports.

This replaces step 2 of that design ("a strategy game as a chapter inside the stories") and changes step 1 (the
stories leave the path).

## Goals

- A new **7th area on the home map, "Adventures"**, holding two games:
  - **Quest** (`quest`): a puzzle adventure through the three picture stories. Each scene is a small puzzle the
    child solves to move the story on.
  - **Garden Row** (`garden-row`): plant flowers in turn against a friendly fox; first to make a row wins.
- Both follow the shared game contract (`MiniGame` / `RoundGame`): session plan, Staircase, demo and "?", progress
  dots, `GameResult`, process counts, parent reports, `in_playlist` honoured.
- **The stories move entirely into the Quest game.** The path's presents go back to plain treasures.

## Non-goals

- No new training skill family on the Adventure path (see "The Adventure path" below).
- No new stories. The Quest uses the 3 stories, 33 scenes and art already made.
- No online play or two-child play. The opponent is always the fox.
- No timers, scores to beat, or "you lose" screens (the [UX rules](../../03-ux.md) apply).

## Anti-goals (a failure even if it works)

- A child who loses at Garden Row several times in a row. The fox must stay beatable; the target is the child
  winning about 6–7 games in 10.
- A Quest puzzle a child cannot get past. Every puzzle has hints that end in showing the answer, and the story
  always moves on.
- A child losing story progress or collections they already have because the stories moved.

## Decisions the owner made

| Question | Decision |
|---|---|
| What the quest is | A puzzle adventure: the child solves each scene to move on. |
| Stories on the path too? | No: they move entirely into the Quest game. |
| What the strategy game is | Planning moves ahead against a friendly opponent. |
| Which strategy game | **Garden Row** (flowers in a row on a small grid). |
| Where both live | **Option 2:** a new 7th home-map area, "Adventures", holding both. |

## Approaches considered (where they live)

1. **Inside Planning** (with Maze Mouse and Tower Stack): no map change, but as hidden as today.
2. **A new 7th area, "Adventures", with both (chosen):** most visible, needs a map change and one new landmark
   picture.
3. **Quest in its own area, Garden Row in Planning:** splits two related games, still needs the map change.

The owner chose 2: the point is that a child sees them and picks them on the main page.

## The home map: the "Adventures" area

- A new family in `GameCatalog.FAMILIES`: `{"id": "adventures", "icon": <stand-in>, "title": "Adventures", "skill":
  "Thinking ahead", "on_path": false}` with its own colour.
- The island picture (C-07b tall, C-07w wide) is painted without it. The area gets a **landmark picture drawn on
  top**, like the map's moving parts (rocket, balloon, train). Proposal: a little **castle with a flag**
  (`C-72_adventures_castle.png`); its idle move is the flag waving, its chosen move a burst of sparkles.
  *(builder's call: the castle; any landmark reading as "adventure" works.)*
- Its spot on each layout (`_LAYOUTS` "tall" and "wide"): the free ground between Sorting and Memory, below the
  trail start. The builder measures the free spot on both pictures with a grid, as was done for the village
  pieces, and checks it does not crowd the trail start's tap area (its `pull` is 0.6).
- Until the landmark is painted: the family's Twemoji icon on a soft round plate, so the area works now.
- Tapping the area opens the family picker (`FamilyPicker`) with the two games, as every other area does.

## The Adventure path

- **The Adventures family is not on the path** *(builder's call)*. `PathPlanner` builds its blocks from
  `GameCatalog.families_for(group)`; families with `"on_path": false` are left out. Reason: the path is the
  training rotation, the Quest keeps its own story progress, and a story scene inside a path stop would bring
  the stories back to the path.
- **Presents go back to plain treasures:** the path no longer plays story moments, intros, or shows found friends
  walking behind the avatar (`path_followers.gd`).
- Free play lists both games under an "Adventures" header, like every family.

## What leaves the path, home and Settings

| Today | After |
|---|---|
| Story moments on the path's presents, intro before Go! | Removed (plain treasures) |
| Found friends walking behind the avatar on the path | Removed from the path; the friends walk with the child inside the Quest |
| "My story" book button on the home page | Removed (the Quest is on the map) |
| Parent Settings' story card (pick a story, "No story", "Start again") | Removed; the child picks the story inside the Quest; "Start again" moves into the Quest's story picker |
| The story collection screen (`StoryHome`) | Reused inside the Quest |
| Each child's story progress (`save.json` "story") | **Kept as it is**: what a child has found stays found |

The parent area's "Reset" for a child still resets their stories (unchanged).

## Quest

### How a session goes

1. **The story picker** (first screen): the three stories as storybook covers (`SF-I_story`, `SS-I_story`,
   `SV-I_story`), each with its progress (for example 4 of 10 moments, or a crown when finished). The child taps
   one. A finished story offers **"Again"**, which restarts it from the intro with an empty collection. Before
   that, a grown-up confirms with the existing hold-to-confirm button *(builder's call)*.
2. **The first time a story is opened**, its intro scene (scene 0) plays as today, then the first puzzle.
3. **Each round is one story moment:**
   - the moment's scene background appears, with a short spoken task ("Where is the squirrel hiding?");
   - the child solves the puzzle;
   - the scene plays as today (characters come in, narration);
   - the collection grows (the found friend joins, a star picture lights, a village piece appears).
4. **A session is 3 moments** (`AgeGroups.scaled_count` applies). Progress is saved after each moment, so a
   session left part-way keeps the moments already solved.
5. After moment 10 (the celebration), the story is done: the picker shows it finished, and the child picks
   another.

### The puzzles (one kind per story)

Every puzzle uses the scene's own background and art. Every one adapts through its level (the Staircase moves
per puzzle), and has hints: after a wrong try or a quiet moment, a gentle clue; after a second, a stronger clue;
after a third, the answer glows. A puzzle solved with no hint counts as correct; one solved after the answer was
shown counts as a miss for the Staircase, but the story still moves on.

| Story | Puzzle | What makes it harder (levels) |
|---|---|---|
| **The Lost Friends** | **Who's hiding where?** Several hiding places in the scene (bushes, rocks, shells: drawn props). A spoken clue says where the friend is: "behind something red", "next to the big rock", "not in a bush". The child taps the right place. | 2 → 5 hiding places; one clue → two clues to combine → a "not" clue. |
| **The Star Seeds** | **Join the stars.** The star picture is drawn as dots in the sky; the child taps them in order to draw the picture, and the seed appears. | 3 → 8 stars; numbers on the stars → dots to count on each star → the picture shown first, then hidden, and the child remembers the order. |
| **The Treehouse Village** | **Build it.** The piece (bridge, swing...) is shown as a soft outline; the child picks the parts that fill it from a few choices, and drags them into place. | 2 → 4 parts; more look-alike choices; parts that must be turned (a tap turns a part). |

*(builder's call: these three puzzle kinds; the owner chose "solve their way through, like a puzzle adventure",
not the exact puzzles.)*

### Skill, results and levels

- Catalog entry: family `adventures`, skill **"Solving step by step"**, all age groups.
- One Staircase per puzzle kind *(builder's call)*: a child's level in joining stars says nothing about their
  level in clues. The saved level is per kind.
- `GameResult` counts moments solved, hints used (`_count_hint_shown`), wrong tries (`_count_error("wrong_spot")`
  and similar), and the story played.

## Garden Row

### The game

- A small grid of soil patches. The child plants **flowers**, the fox plants **mushrooms** *(builder's call)*,
  taking turns. Whoever makes a row first wins: across, down, or slanting.
- The **fox** is a friendly character: it thinks for a moment before its move (a short "hmm" animation, about 0.8
  s), cheers a good move by the child, and congratulates the child on a win. On its own win it says something
  kind ("Good game! Again?").
- **Who goes first** takes turns from game to game, starting with the child.
- A **full board with no row** is a draw: both cheer, and it counts as neither win nor loss.
- **A session is a few games** (about 4, scaled by age group), each a round of the shared base.

### How it adapts

Two things grow together through the levels:

| Level | Board | Row to make | How the fox plays |
|---|---|---|---|
| 1 | 3×3 | 3 | mostly random; never blocks |
| 2 | 3×3 | 3 | takes a win it sees; does not block |
| 3 | 3×3 | 3 | wins when it can, blocks a row about to be made |
| 4 | 4×4 | 3 | as 3 |
| 5 | 4×4 | 3 | as 3, and makes two threats at once when it can |
| 6 | 5×5 | 4 | as 5 |
| 7 | 5×5 | 4 | looks two moves ahead |

*(builder's call: the exact table; the rule is "bigger board and a smarter fox, one step at a time".)*

- **Even at its best, the fox makes a mistake now and then** (it misses its best move about 1 time in 5), so the
  child can always win. The Staircase moves on wins (up after a good block, down after losses), aiming for the
  child winning about 6–7 in 10.
- **Hints:** when the fox has a row about to be made and the child is to move, a soft glow shows on the patch to
  block. It comes at once at levels 1–3, after a few quiet seconds at 4+. It counts as a hint shown.

### Skill, results and levels

- Catalog entry: family `adventures`, skill **"Thinking ahead"**, all age groups.
- `GameResult` counts games won, drawn and lost, blocks made (the child stopped a fox row), and hints shown.

## Art

- **Stand-ins in code first,** so both games work before any picture is made. Then a new prompt file,
  `docs/art/art-prompts-v7-adventures.md`, in the same format as v6 (what to attach, Save as):
  - `C-72_adventures_castle.png`, the map landmark;
  - Garden Row: the board, the soil patch, the flower piece, the mushroom piece, and the fox in a few poses
    (thinking, cheering, waving). The fox can reuse the SF fox's look;
  - Quest: the hiding places (bush, rock, shell, log, basket), the Village parts (the outline and its parts for
    each of the 6 built pieces), and a star dot.
- Stand-ins: Twemoji (🌻 flower, 🍄 mushroom, 🦊 fox, 🏰 landmark), and drawn shapes for patches, outlines and star
  dots.

## Text and languages

All new text goes through `Loc.t` and `assets/i18n/strings.csv`, Hebrew first, with neutral Hebrew forms toward
the child. This covers every spoken clue, the fox's lines and the area name.

## Docs to update

- `docs/games/README.md`: a 7th family, two new rows;
- new `docs/games/quest.md` and `docs/games/garden-row.md`;
- `docs/03-ux.md`: the map, and the path's presents;
- `docs/05-data-model.md`: the story data now belongs to the Quest, and the new result fields;
- `docs/07-parent-dashboard.md`: the Settings story card is removed, and the two new games;
- the quest stories spec: a note that this design replaces its path part.

## What is left to the builder

Marked *(builder's call)* above:
- the landmark and its exact spot;
- the three puzzle kinds' details;
- the fox's level table;
- flowers against mushrooms;
- the Staircase per puzzle kind;
- the grown-up confirm on "Again";
- keeping the area off the path.

Also left to the builder: how the Quest's code reuses `StoryStage`, `StoryScenePlayer` and `StoryHome` (reuse
over rewriting), and test coverage in the existing `tests/` runner.
