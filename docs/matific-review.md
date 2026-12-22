# Matific review: ideas to adopt

A comparison of the [Matific product research report](../matific_product_research_report.md) with Play & Think, and which of its ideas to bring into the game. This is a living document: each suggestion's **Status** and **What changed** notes are updated while the work is done.

**Reviewed:** 2026-12-10

**Status values:** Proposed · In progress · Done · Skipped · Later

## Summary

Play & Think already covers most of what the report recommends. The report's suggested MVP phases 1–4 (map, measurement, adaptation, parent view) are built, and in places they go further than the report. The remaining gaps are smaller and more specific: feedback that shows the child what went wrong, richer evidence about mistakes, a plain-words parent summary, a parent "focus" option, something to keep from treasures, and a pattern-recognition skill area.

## Already in the game (no action needed)

| Report idea | Where it is in Play & Think |
|---|---|
| World map that groups skill areas (§10.1) | Island home map, one area per game (`scripts/ui/home_map.gd`) |
| Learning journey and progression (§5) | Adventure path: a new land every 10 stops, a treasure at every 5th stop (`scenes/path/`) |
| Rules-based adaptation, one parameter at a time (§4, §10.5) | `Staircase`, `PaceCheck` and `AbilityEngine`, with every decision logged |
| Placement / readiness check (§4) | `AbilityEngine`: in games 2–3 it finds the right level faster |
| Response time read with care (§4) | `PaceCheck` only keeps the level the same and never moves it down |
| No judgement from one session (§10.5) | The comfortable level moves fully after the first game, 60% of the way in games 2–3, then 35% |
| Guided progression plus free choice (§5) | Adventure path plus free play from the map |
| Shared activity framework, content as data (§7, §11) | The `MiniGame` contract, `.tres` configs and `CategorySet` resources |
| Parent dashboard (§6, §10.6) | Progress, session history, Games guide; no diagnostic labels |
| Ethical engagement (§12.7) | No timers, streaks, leaderboards or punishment |

## Suggestions (in priority order)

### 1. Show the result of a mistake in every game
**Report:** §3 "natural or intrinsic feedback", §10.3
**Status:** Done (2026-12-10). Still needs watching with children

Animal Sorting already does this well: the card wobbles back and, after 2 wrong tries, the right basket wiggles. Memory Challenge only says "Nice try!" and moves on to the next round.
- **Memory:** after a wrong tap, replay the correct sequence slowly ("Look again!"), with the tile that should have come next glowing. The replay is not scored.
- **Space Focus / Stop & Go:** when a target is missed, it glows softly before it fades, so the child sees what they should have tapped. Wrong taps already wobble.

**What changed:**
- **Memory Challenge:** after a wrong round, "Look again!" (Hebrew: "מסתכלים שוב!") and the same sequence plays once more at 1.3× slower. It is not scored, doesn't change the level, can't be tapped, and is skipped when "?" asked for the demo. The plan said the missed tile would glow; replaying the whole sequence shows that tile in its place, so no separate glow was added. New `Phase.REPLAY` and `_replay_sequence()` in `scenes/games/memory/memory_challenge.gd`; config `replay_after_miss` and `replay_slowdown` in `memory_config.gd`.
- **Space Focus:** a target star nobody tapped gets a soft halo and pulses twice, then fades. `SpaceStar.show_missed()` (`space_star.gd`) is called from `_on_star_expired`; config `show_missed_targets`.
- **Stop & Go:** a missed green light bounces once, then fades, in 0.65 s, which is under the shortest gap before the next light (0.8 s × 0.9 for the Big group = 0.72 s). `StopGoLight.leave(missed)`; config `show_missed_targets`.
- No sound and no "wrong" message for the misses; the new flags can turn each one off.
- New string "Look again!" in `assets/i18n/strings.csv`.
- Docs: `games/memory-challenge.md`, `games/space-focus.md`, `games/stop-and-go.md`, and three new things to watch in `child-testing-checklist.md`.

**Tests (headless, temporary smoke scenes, since removed):** Memory: a wrong round goes to the replay with the Hebrew prompt; a right round never replays; counts are 1 correct and 1 incorrect. Star: a missed star reaches 1.25× scale, a normal one stays at 1.0. Light: a missed light reaches 1.18× and is gone after 655 ms, a normal one stays at 1.0. Both game scenes load. The save file's checksum was the same before and after.

### 2. Record more than right or wrong
**Report:** §4 "useful signals", §10.4 "measure the process"
**Status:** Done (2026-12-10). Recorded only; parents see it once suggestion 3 is built

New fields in `GameResult` (`scripts/analytics/game_result.gd`):
- `hintsUsed`: the Sorting basket wiggle and "?" replays.
- `errorTypes`, a small dictionary per game:
  - Sorting: which category was mixed up with which (for example "sea animals ↔ flying animals").
  - Memory: wrong order vs. a tile not in the sequence, and the position where the sequence broke.
  - Stop & Go: early taps (sleepy light) vs. taps on red.

Old saves load these fields as 0 or empty. This data feeds suggestions 3 and 4.

**What changed:**
- `GameResult` has three new saved fields: `helpRequests`, `hintsShown` and `errorTypes`. The plan's single "hintsUsed" became two fields, because a hint the child asked for ("?") and a hint the game gave by itself say different things.
- The counters live in `MiniGame` (`scripts/core/mini_game.gd`), so every game counts the same way. All four games use them (and Pattern Train, added later).
- Error keys as built:
  - Memory: `wrongOrder`, `notInSequence`, `brokeAtStep<n>`.
  - Space Focus: `tapRed`, `tapPurple`, `tapYellowNoGlow`. `SpaceStar.is_similar` was added for this.
  - Stop & Go: `tapRedOctagon` and `tapRedCircle`; the plan's "taps on red" was split by shape cue, which the game already varies by level. `tapSleepy` mirrors `prematureResponses`.
  - Sorting: `"<category>-><basket>"` for every wrong try.
- Docs: the [data model](05-data-model.md) lists the keys; the [game contract](games/README.md) has step 7b.
- Not done: nothing reads the new fields yet. Response time is still read only by PaceCheck, as before.

**Tests (headless, temporary smoke scene, since removed):** New results start with empty counts. Memory: an outside tile at step 1 gives `notInSequence` and `brokeAtStep1`; the replay counts as a hint and "?" as a help request. Sorting: two wrong tries give the mix-up key twice and one hint, and only the first try is scored. Space Focus: `tapRed` and `tapPurple`. Stop & Go: `tapRedOctagon` and `tapRedCircle`. The save file's checksum was the same before and after.

### 3. A "This week" summary for parents
**Report:** §10.6 (the five parent questions)
**Status:** Done (2026-12-10). Wording and thresholds still need checking with parents

A plain-words card at the top of Progress: what was practised, what is improving (from the comfortable-level trend), what could use more practice, how much the child played, and a suggested next game. It follows the [labels to avoid](07-parent-dashboard.md#labels-to-avoid): it describes practice, never ability.

**What changed:**
- New `WeeklySummary` (`scripts/analytics/weekly_summary.gd`): pure, rule-based, no UI and no save access. `build()` turns one child's results into the week's data; `mistake_text()` puts each saved mistake kind into plain words.
- New "This week" card in Progress (`ProgressPanel._add_week_card()` in `scenes/parent/progress_panel.gd`), right under the child's name and above the Adventure path. Sections: how much → practised → going well → worth more practice → try next (with the game's idea for home) → a footnote that it shows practice, not ability.
- Rules: "going well" needs 2+ full sessions in the week with the level up; a mistake line needs 3+ of that kind; at most 2 mistake lines; a help line at 2+ "?" presses; "try next" goes rested game → most practice → least played. These are first guesses, like the other numbers, and are listed in [parent dashboard](07-parent-dashboard.md).
- Deviation from the plan: no separate "Not played this week" line. The "Try next" reason already says it, and the card stays short.
- 28 new strings with Hebrew in `assets/i18n/strings.csv`.
- Docs: [parent dashboard](07-parent-dashboard.md), the [data model](05-data-model.md) note, and the child-testing checklist.

**Tests (headless, temporary smoke scene, since removed):** 15 checks on made-up results: an empty week; one session (no "going well" claim); results older than 7 days ignored; level up → going well; level down → eased (full sessions only); the mix-up and Memory lines with the step detail, largest first; 2 mistakes → no line; help counted; each "try next" rule, including ties in menu order; old results without the new fields. Mistake text checked in Hebrew and English. The real Progress panel was built from the save in both languages and its card text read back (see the summary in chat). The save's checksum was the same before and after.


### 4. Parent "focus" option
**Report:** §6 "direct practice toward particular topics"
**Status:** Done (2026-12-10). Still needs checking with parents

A per-child setting in the parent area that puts a chosen game on the Adventure path more often (for example 2 of every 5 stops), through `PathPlanner`. Off by default.

**What changed:**
- **Parents → Progress → Adventure path card:** a new "More of one game" part with six buttons ("Off: every game equally" and one per game, with its picture), a line saying what is on, and the small path picture updating straight away. The page is not rebuilt, so the scroll position stays.
- **`PathPlanner`** (`scripts/core/path_planner.gd`): `games()` / `game_at()` take an optional list of focus changes. While a game is chosen, each block is 6 stops: every game once plus the chosen one again, never twice in a row (also across blocks). So it comes 2 of every 6 stops, not the "2 of 5" first proposed, which would have had to drop another game from a block. With no changes the order is exactly the old one.
- **Nothing played changes:** a change starts after the stop the child is at now (the stop on screen keeps its game), and is stored as a list `path.focus = [{from, game}]` so earlier stops can always be worked out again. `GameState.set_path_focus()` / `path_focus()`; old saves load with no focus.
- **Fix found on the way:** the path picture worked out finished stops' games from the seed, so a change in the order (like the 4 → 5 games one) could change the picture of a stop already played. It now draws finished stops from their saved `gameId`.
- 4 Hebrew strings.

**Tests (headless, in a renamed copy of the project with its own empty save, since deleted; your real save was never written):** 17 checks. With no focus, the order is the same as the old planner's for 50 seeds × 300 stops. With a focus (5 games × 40 seeds × 4 start stops): stops before the change are unchanged, every block of 6 has every game and the chosen one twice, and no game comes twice in a row. Turning it off again goes back to blocks of 5; switching games keeps no repeats; a later change at the same stop wins; an unknown game means no focus. `GameState`: the change starts at the next stop, choosing the same game again adds nothing, the current and finished stops keep their games, it survives saving and loading, and an old save without `focus` loads. The path picture shows a finished stop's saved game. The Progress card in Hebrew: 6 buttons with Off pressed, choosing saves and updates in place, the "Now" line, and Off turns it off.

### 5. Something to keep from treasures
**Report:** §5 collectibles, avatar personalisation
**Status:** Stickers done (2026-12-22). Still needs testing with children. Accessories: not started

Treasures opened with confetti and left nothing behind. Each one could give a sticker that matches its land, kept in a sticker book the child opens from the map. Accessories for the child's animal picture are another option. Keep it calm: no shop, no currency, no "missing items" pressure. This needs art.

**What changed:** each treasure gives a set sticker, and the child places it freely in a sticker book opened from the path (see [03-ux](03-ux.md), "Stickers"). It uses pictures the game already had, so no new art was needed. Nothing is random and nothing shows what is missing. Tests: `tests/test_sticker_book.gd`.

### 6. New skill area: patterns ("What comes next?")
**Report:** §10.1 (pattern recognition is one of the listed areas)
**Status:** Done (2026-12-10). Still needs testing with children

A fifth mini-game built on the `MiniGame` contract that reuses the Sorting pictures and shapes. It starts with AB, AAB and ABC patterns, then moves to growing patterns. Word retrieval is a weaker choice for now, because it needs recorded Hebrew voice or speech input.

**What changed:**
- New game **Pattern Train** (`scenes/games/pattern_train/`, id `pattern-train`, doc: [games/pattern-train.md](games/pattern-train.md)). A train drives in with pictures in a repeating pattern and one empty "?" wagon; the child drags (or taps) the right card. When it is right, the wagons jump and play the pattern as notes, so it can be heard too. A wrong card wobbles back; after 2 wrong tries the wagons with the right picture glow. Only the first try is scored.
- A 10-level ladder, one field per step: A B with colours → A B with things → 3 cards → A A B → A B B → A B C → 4 cards → A A B B → A B C D → gap in the middle. Rounds of 4 trains are the adaptation block, as in Sorting. It is part of the shared Staircase / AbilityEngine / PaceCheck system and saves `helpRequests`, `hintsShown` and `errorTypes` (`repeatedLast`, `wrongFromPattern`, `notInPattern`), which the "This week" card now puts into words.
- Reused: Sorting's `SortItemView` cards, category sets, pictures and meadow; `MiniGame` saving part-way; `DemoPointer`; `ToneBank`.
- Deviation from the plan: no "growing patterns" (A AB ABB). They would need a different kind of train, so they can be a later ladder step. The plan's pattern pictures came from Sorting, so no new art is needed.
- **Home map:** the island picture has no room for a fifth area, so the game sits in the band of sky above it, a little train on a cloud drawn in code. Any tap in that band opens it. On screens with little sky (3:4 tablets) the island moves down to keep at least 96 px, cutting off only sea. Painted art for this landmark would be a good addition to the art list.
- **Adventure path:** blocks are now 5 stops (every game once). For children already on the path, the upcoming stops are re-dealt in the new 5-game order; finished stops and treasures are unchanged.
- Catalog, parent guide (Games tab: what it practises, why, how, what gets harder, progress, home ideas) and 20 Hebrew strings.

**Tests (headless, in a renamed copy of the project with its own empty save, since deleted; your real save was never opened for writing):** 27 checks. The ladder changes exactly one field per level. 3,000 random trains are all valid: size, gap place, right answer among distinct cards, a true repeating pattern, and different answers across trains. Mistake kinds. Path blocks of 5 with every game and no game twice in a row. The sky band at 720×1280, 768×1024 and 720×1600: taps open the train, the island landmarks are unchanged, and the whole island is on screen. The guide's session length. A full game: demo on first play, two wrong taps (1 scored, 2 mistakes, 1 hint), a card dropped in the open (ignored), a right drag onto the wagon, "?" (demo, then the same train), then all 12 trains, with the result saved and the level going up. Screenshots of the home map and three levels were checked by eye.


### 7. Review of skills not played for a while
**Report:** §4 "spaced repetition"
**Status:** Later

The path already includes every game once in each block of 5 stops, so review happens on its own. Revisit this with 6 or more games, or if suggestion 4 skews the rotation.

## Not recommended

- **Teacher, class and school tools, subscriptions, 50+ languages, an AI assistant:** out of scope (see [Product](01-product.md#out-of-scope-for-the-mvp)).
- **Daily goals, streaks, points:** they conflict with the UX rules and the report's own §12.7.
- **Outcome claims** such as Matific's "34% improvement": the app makes no outcome claims.

## Work log

| Date | Change |
|---|---|
| 2026-12-10 | Review written. All suggestions proposed; work starts with 1 and 2 |
| 2026-12-10 | Suggestion 1 done: Memory "Look again!" replay; missed stars and green lights show themselves before fading |
| 2026-12-10 | Suggestion 2 done: help requests, hints shown and mistake kinds saved with every result. Next: ask before starting 3–6 |
| 2026-12-10 | Suggestion 3 done: "This week" card in Progress answers the five parent questions |
| 2026-12-10 | Suggestion 6 done: Pattern Train, a fifth game for pattern recognition, on the map's sky and on the path |
| 2026-12-10 | Suggestion 4 done: "More of one game" on the Adventure path, set per child in Progress; finished stops now always show their saved game |
