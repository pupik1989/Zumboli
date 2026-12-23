# 05 – Data model

What is stored, and where. All data stays on the device.

**Status:** Child profiles, and per child the game results, difficulty levels, adaptation log, flags Adventure path progress, picture stories and sticker book, are built (save version 2). Old Play! session records are kept for history.

## Storage

The MVP stores everything as JSON in `user://save.json`, managed by the `GameState` autoload (`scripts/autoload/game_state.gd`). On Android, `user://` is the app's private storage.

Each child's entry under `playerData` is owned by `PlayerProgress` (`scripts/core/player_progress.gd`): it cleans what is loaded and keeps the shape below.

Current file shape (version 2):

```json
{
  "version": 2,
  "activePlayerId": "9f2c4a1b7e3d5c60",
  "players": [ { "...": "Player, see below" } ],
  "playerData": {
    "9f2c4a1b7e3d5c60": {
      "levels": { "memory-challenge": 3 },
      "results": [ { "...": "GameResult, see below" } ],
      "adaptationLog": [
        { "gameId": "memory-challenge", "sessionStartedAt": "2026-12-06T20:47:03",
          "trial": 2, "from": 2, "to": 3, "reason": "2 correct in a row" }
      ],
      "flags": { "memory-challenge.demo-seen": true },
      "sessions": [ { "...": "Old Play! session, see below" } ],
      "path": { "...": "Adventure path, see below" },
      "ability": { "space-focus": { "...": "Ability record, see below" } },
      "story": { "...": "Picture stories, see below" },
      "stickers": { "...": "Sticker book, see below" }
    }
  }
}
```

Everything a game stores belongs to the **active child**, so each child has their own levels, results and demos. Games don't know about profiles: `get_level`, `record_session`, `get_results`, `has_flag`, `set_flag` and `child_age` always act on the active child. If no child exists yet (fresh install, or after "delete all"), a default child ("Child 1", no age) is created on first use. **A child must have a name and an age (4–8) before anything is played:** while any child has no age, the home screen opens the first-setup screen (`scenes/first_setup.tscn`), where a parent names the child and picks the age. It edits that existing child, so an older save keeps its progress, and it can't be skipped (no Back or Cancel). In the parent area's child form, the name and age are also required: there is no "not set" age, and Save stays off until both are there.

**Migration:** a version 1 save (one anonymous player, everything at the top level) is moved into a first profile, "Child 1", on load and rewritten as version 2. Its results get that child's `playerId`.

**Deleting:** `delete_player(id)` removes one child and all of their data; `delete_all_data()` removes the save file. Both are in the parent area, with a confirmation step.

## Records

### Player (built)
```json
{
  "playerId": "9f2c4a1b7e3d5c60",
  "displayName": "Mia",
  "age": 6,
  "ageGroup": "",
  "avatar": "1f431",
  "createdAt": "2026-12-07T15:02:11",
  "cameraEnabled": false
}
```
`playerId` is 16 random hex characters. `age` is 4–8, or 0 when not set. `ageGroup` is "" (the group comes from the age) or `little` / `middle` / `big` when a parent picked one; saves from before this field load as "". `avatar` is one of the Twemoji animal faces in `GameState.AVATARS`. `cameraEnabled` is stored but unused until the camera exists. Names are whatever the parent types; the editor suggests a first name or nickname.

### Adventure path (built)

The path is read and changed only through `Adventure` (`scripts/core/adventure.gd`), which also tells each stop's state.
```json
{
  "step": 12,
  "seed": 2840173365,
  "stops": [
    { "step": 0, "gameId": "stop-and-go", "startedAt": "2026-12-07T18:02:11", "completedAt": "2026-12-07T18:04:40" }
  ]
}
```
Stored per child under `path`. Saves from before this field existed load with a new path (step 0).
- `step` is the number of stops finished, which is also the current stop (0 = the first stop).
- `seed` fixes this child's order of games along the path (`PathPlanner.games()`): each block of 5 stops has every game once, and no game comes twice in a row. (The blocks were 4 stops before Pattern Train was added: for a child already on the path, stops from the current one on now follow the 5-game order. Finished stops keep their saved `gameId`.)
- `focus` (added with suggestion 4 of the [Matific review](matific-review.md)): the parent's "more of one game" changes, oldest first, `[{"from": step, "game": gameId}]`, `""` = off. Each change starts new blocks at `from` (always the stop after the current one when it was set); with a focus game a block is 6 stops with that game twice. Stops before a change keep their games. Missing in older saves = no focus, and with no changes the order is exactly the original one. The path picture draws finished stops from `stops[].gameId`, so a past stop never changes its picture.
- `stops` has one record per finished stop; `startedAt` matches the game result's `startedAt`.
- Only a **finished** game moves the child on (`step` + 1). A game left part-way keeps them on the stop.
- Each result played on the path carries `pathStep` (the stop it was played at). Results without it were played in free play (or, if they carry a `sessionId`, in an old Play! session).
- Lands (every 10 stops) and treasures (every 5th stop) are worked out from `step`, not stored.

### Picture stories (built)
```json
{
  "active": "friends",
  "stories": {
    "friends": { "reached": 4, "introSeen": true },
    "stars": { "reached": 10, "introSeen": true }
  }
}
```
Stored per child under `story` (`scripts/core/story_progress.gd`). Each story keeps its own `reached` (moments solved, 0–10; 10 = finished) and `introSeen`. Solving a Quest puzzle adds one to that story's `reached` (`GameState.advance_story`), saved before its scene plays, so leaving mid-scene keeps it. A finished story replays without changing anything until the child holds "Again" on its card (back to `{reached: 0, introSeen: false}`). `active` is kept so older saves load unchanged, but nothing uses it since the stories left the Adventure path. Saves from before this field get an empty story record.

### Sticker book (built)
```json
{ "seen": 3, "placed": [ { "n": 0, "x": 0.4, "y": 0.62 } ] }
```
Stored per child under `stickers` (`scripts/core/sticker_book.gd`). Which stickers a child has is not stored: it follows from the treasures passed on the path. `seen` is how many the book has already shown (the rest land one by one when it opens). `placed` has the stickers the child moved, back to front: `n` is the treasure (0 = the first), `x` and `y` its middle as a part (0–1) of the picture. A sticker not moved yet has a set first place. Saves from before this field get an empty book. The order of `StickerBook.ART` must not change, or children's stickers would turn into others.

**Game result extras:** a result may carry `extra` (saved only when set). Garden Row stores `{wins, draws, losses, blocks}`; Quest stores `{stories, moments}` (every story picked in the session, in order).

### Ability record (built)
```json
{ "comfort": 4.35, "sessions": 6, "unlocked": 0, "strongAtTop": 1, "lastPlayed": "2026-12-07T18:09:40" }
```
Stored per child and game under `ability`, written by `AbilityEngine.update()` after each finished game (see [adaptive difficulty](04-adaptive-difficulty.md#ability-engine-fitting-each-child-across-sessions)). `comfort` is the comfortable level (fractional), `unlocked` the levels opened above the age group's range, `strongAtTop` the strong games in a row at the top of the range. A game with no record yet (including saves from before this field) gets one from its saved level and finished results.

`levels` still stores the level each game last ended at (shown to parents); the next start comes from the ability record.

### Old Play! session (no longer created)
The Play! button (3 games in a row) was replaced by the Adventure path. Records already saved stay in `sessions` and are shown in the parent area's history as "in a Play! session":
```json
{
  "sessionId": "5c1e9a07b2d84f36",
  "playerId": "9f2c4a1b7e3d5c60",
  "startedAt": "2026-12-07T18:02:11",
  "completedAt": "2026-12-07T18:09:40",
  "durationSeconds": 449.0,
  "games": ["stop-and-go", "memory-challenge", "space-focus"],
  "gamesPlayed": ["stop-and-go", "memory-challenge", "space-focus"],
  "completed": true
}
```
These records are stored per child, under `sessions`. Saves from before this field existed load with an empty list.
- `games` is the plan. `gamesPlayed` grows as each game finishes.
- `completed` becomes true, and `completedAt` is set, when the last planned game finishes.
- `durationSeconds` is wall-clock time from the start, including the cards between games.
- A session left early keeps `completed: false`.
- Each result recorded during the session carries its `sessionId`.

### Game result (built: `scripts/analytics/game_result.gd`)
```json
{
  "gameId": "memory-challenge",
  "startedAt": "2026-12-06T20:47:03",
  "durationSeconds": 6.8,
  "startLevel": 2,
  "difficultyLevel": 2,
  "maxLevelReached": 3,
  "totalTrials": 3,
  "correctAnswers": 2,
  "incorrectAnswers": 1,
  "missedTargets": 0,
  "correctInhibitions": 0,
  "prematureResponses": 0,
  "averageReactionTimeMs": 850,
  "reactionTimeSdMs": 120,
  "helpRequests": 1,
  "hintsShown": 1,
  "errorTypes": { "notInSequence": 1, "brokeAtStep1": 1 }
}
```

**How the child got there** (added from the [Matific review](matific-review.md), suggestion 2; shown to parents in Progress → This week, see [parent dashboard](07-parent-dashboard.md)):
- `helpRequests`: "?" presses during play (the child asked to be shown how again). The first-play demo doesn't count.
- `hintsShown`: hints the game gave by itself. In the games where the child tries again (`Trial`: Animal Sorting, Pattern Train, Odd One Out, Growing Pattern, What's Missing, Mirror Picture, Spot the Difference) a trial counts at most one, however often the hint shows again. The number of wrong tries is `hint_after_wrong` in each game's config:
  - Animal Sorting: the right basket wiggles (after 2 wrong tries on a card).
  - Memory Challenge (and its variants): the "Look again!" replay (after a wrong round).
  - Pattern Train: the wagons with the right picture glow (after 2 wrong tries).
  - Odd One Out, Growing Pattern: the right card glows (after 2 wrong tries). What's Missing: after 1.
  - Mirror Picture: one square still to fill glows (after 2 misses).
  - Spot the Difference: the magnifier hovers over a difference (after 3 wrong taps in a row).
  - Maze Mouse: the next right square glows (after going off the way 2 squares past the allowance).
  - Tower Stack: the pole to move from glows (3 moves past the allowed extra moves); it keeps guiding each move but counts once per puzzle.
  - Garden Row: the patch that blocks the fox's row glows.
  - Quest: up to 3 stronger hints per puzzle, after a wrong try or a quiet moment (the third shows the answer).
  - With each of these hints that marks one place, the game's own monster (`HintGuide`, via `MiniGame._guide_point()`) hops in and shows it (Googi points; its friends land on top of it), then leaves after a few seconds or as soon as the child acts. Not in Memory (the replay has no one place) or Spot the Difference (its magnifier already hovers there). In Pattern Train the monster shows the right card, not the train, so the pattern stays in view; in Tower Stack Boni lands on top of the pole, so the balls stay in view.
  - Space Focus and Stop & Go show the rules as pictures all the time; that isn't counted. Picture Pairs, Hold & Let Go and Switch Sort give no hints.
- `errorTypes`: kinds of mistakes, counted. Keys per game:

| Game | Keys |
|---|---|
| Memory Challenge | `wrongOrder` (a tile from the sequence, in the wrong place), `notInSequence` (a tile that wasn't in it), `brokeAtStep<n>` (the step where the round went wrong, from 1) |
| Space Focus | `tapRed`, `tapPurple` (the "similar" distractor), `tapYellowNoGlow` (a yellow star while the rocket wasn't glowing) |
| Stop & Go | `tapRedOctagon` (red with the stop-sign shape), `tapRedCircle` (red without the shape cue), `tapSleepy` (same as `prematureResponses`) |
| Pattern Train | `repeatedLast` (the picture just before the empty wagon again), `wrongFromPattern` (another picture of the pattern), `notInPattern` (a picture not in the pattern); every wrong try counts |
| Freeze Animals, Opposite Day, Sound Stop | `tapStop` (a tap on the "stop" item: the sleeping animal, the green light, the drum) |
| Backwards Memory, Sound Memory | as Memory Challenge |
| Hold & Let Go | `letGoEarly` (before red), `letGoOnYellow` (on the yellow flash), `heldTooLong` (still held after the red window) |
| Switch Sort | `sortedByColor` (a colour match in the shape game), `sortedByShape` (a shape match in the colour game) |
| Picture Pairs | `noMatch` (two cards turned that weren't a pair) |
| What's Missing? | `wrongPicture` (first wrong pick), `wrongAgain` (later wrong picks) |
| Odd One Out | `sameAsOthers` |
| Spot the Difference | `notDifferent` (a tap on something that is the same) |
| Growing Pattern | `sameAsLast` (the last tower again), `wrongStep` (another tower) |
| Mirror Picture | `notMirrored` |
| Maze Mouse | `deadEnd` (squares drawn off the solution) |
| Tower Stack | `poleFull` (a drop on a full pole), `extraMove` (moves beyond the shortest) |
| Animal Sorting | `<card's category>-><basket chosen>`, for example `"sea animals->flying animals"`, the categories' English names. Every wrong try counts, not only the first (which is what `incorrectAnswers` scores) |

Results saved before these fields existed don't have them: read them with defaults (0 and `{}`). The counters live in `MiniGame` (`_count_help_request()`, `_count_hint_shown()`, `_count_error()`), each game resets them at the start of a session with `_reset_process_counts()` and copies them into its result with `_add_process_counts()`.

**Games left part-way are saved too.** If at least one real trial was played (demo trials never count), leaving a game saves its result with `"completed": false`. Leaving covers Home, a scene change, and the app going to the background or closing. Results saved before this field existed count as completed.
- Saving the same game run again replaces the earlier entry and its adaptation-log lines, so a run is never counted twice. "The same run" means the same `gameId` and `startedAt`; it happens, for example, when the app is paused (saved as stopped early) and the child then finishes.
- The level reached is kept.
`correctInhibitions` (distractors correctly left alone) and `reactionTimeSdMs` (consistency) were added for Space Focus; Stop & Go uses them too. `prematureResponses` (taps before the allowed moment: a sleepy light tapped before it wakes) was added for Stop & Go. Games that don't use a field save 0.
Timestamps are in UTC. Each stored result also carries the child's `playerId`, a `pathStep` when it was played on the Adventure path, and a `sessionId` when it was played in an old Play! session. The parent area shows times in the device's local time zone.

### Behavior summary (planned, camera)
```json
{
  "faceVisibilityRatio": 0.92,
  "headOrientationStability": 0.81,
  "trackingReliability": 0.88
}
```
These values are illustrative, not validated clinical metrics. Gaze coverage is left out until gaze estimation is validated.

**Store only aggregated observations. Never store video, frames or facial images.**
