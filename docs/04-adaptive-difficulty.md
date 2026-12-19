# 04 – Adaptive difficulty

How difficulty adjusts to each child. One of the most important parts of the product.

**Status:** The gameplay-based Staircase is built. Memory Challenge uses it per round; Space Focus and Stop & Go per block of 6 trials over a one-parameter-per-step ladder (12 levels each; the top two add a rule); Animal Sorting per round of cards (10 levels); Pattern Train per round of 4 trains (10 levels). Age groups (Little, Middle, Big) set pace, session length and a comfortable level range, and the `AbilityEngine` fits each child across sessions (start level, faster placement, warm-up, easing back after a break, opening levels after strong play). Slow-but-accurate or uneven play keeps the level (`PaceCheck`). Camera inputs are planned, as observation only.

The game must not simply get harder after every success. It keeps a performance profile and adapts gradually.

## Input signals

**Gameplay:** accuracy, reaction time, missed targets, incorrect responses, task completion.

**Camera (later, observation only):** face visibility, head orientation, tracking confidence. Approximate gaze is deferred.

## Adaptation rules

| Situation | Adaptation |
|---|---|
| High accuracy and stable performance | Increase difficulty |
| Frequent incorrect answers | Reduce difficulty |
| Slow responses with good accuracy | Keep difficulty the same |
| Inconsistent performance | Keep difficulty the same and gather more data |
| Face not detected | Ignore camera metrics |
| Camera unavailable | Continue normal gameplay |

At first, camera signals are **recorded only**. They must not change difficulty until their usefulness has been validated.

## Algorithm (MVP)

1. Collect results from a set number of trials.
2. Calculate accuracy and reaction time.
3. Compare them against thresholds for that game.
4. Change **one** difficulty parameter at a time.
5. Keep the new difficulty until enough data has been collected.
6. Record every change.

No black-box AI model at first. A transparent rule-based algorithm is easier to test and improve.

### Implementation: `Staircase`

`scripts/adaptation/staircase.gd`

- It goes up one level after `up_after_correct` correct trials in a row, and down one level after `down_after_wrong` wrong trials in a row.
- It always stays within `[min_level, max_level]`.
- Every change is appended to `decisions` as `{trial, from, to, reason}`. `GameState` saves these to the adaptation log.
- It doesn't depend on any game, so it can be tested on its own. This is an acceptance criterion.
- The level carries over between sessions through `GameState.get_level()`.

### Reaction-time rules (rules 3 and 4): `PaceCheck`

`scripts/adaptation/pace_check.gd`. When a block or round went well (it would move the level up), `PaceCheck.hold_reason()` looks at that block's reaction times:
- **Slow but accurate:** if the median is above the game's threshold, the level stays.
- **Uneven:** if the coefficient of variation (sd ÷ mean) is above `max_rt_variation`, the level stays and the game gathers more data.
- Otherwise the level goes up as usual.

`Staircase.record(true, hold_reason)` keeps the level and logs `{from: n, to: n, reason: "stayed: slow but accurate"}` (or "stayed: uneven response times"). Steps **down** are never held back. With fewer than 4 reaction times (3 in Stop & Go) the check doesn't apply.

| Game | Reaction times used | Slow threshold | Unevenness |
|---|---|---|---|
| Space Focus | Taps on blue stars in the block | `slow_rt_share` 0.75 × the level's star `lifetime` | `max_rt_variation` 0.5 |
| Stop & Go | Taps on green (and awake sleepy) lights in the block | `slow_rt_share` 0.75 × the level's `response_window` | 0.5 |
| Memory Challenge | Gaps between taps, over the correct rounds in a row | `slow_tap_ms` 2500 | 0.6 |
| Animal Sorting | Card appears → first drop, in the round | `slow_rt_ms` 8000 | off (drag times vary naturally) |
| Pattern Train | Cards appear → first choice, in the round | `slow_rt_ms` 10000 | off (drag times vary naturally) |

These numbers are first guesses. Tune them with the [child-testing checklist](child-testing-checklist.md). Setting a value to 0 turns that check off.

## Difficulty configs

Each game has its own parameters, defined as a **Resource** (`.tres`) rather than hard-coded. Designers can tune values in the Godot inspector.

```gdscript
# Pattern used by scenes/games/memory/memory_config.gd
class_name MemoryConfig
extends Resource

@export var min_length: int = 2
@export var max_length: int = 7
@export var rounds: int = 8
@export var show_time: float = 0.7
@export var up_after_correct: int = 2
@export var down_after_wrong: int = 1
```

Typical parameters for the other games: spawn interval, distractor count, response window, number of rules or categories. See each game's doc in [games/](games/README.md).

## Age groups

Built: `scripts/core/age_groups.gd`. Children play in one of three groups. The group comes from the age a parent sets, or the parent can pick one (Children → Edit → Age group), for example a gentler group for an older child. Without an age, a child plays as Middle, the group the configs were tuned for.

| Group | Ages | Pace (time to look and answer) | Session length |
|---|---|---|---|
| Little | 4–5 | 1.3× (30% more time) | 75% of a full game |
| Middle | 6–7 | 1.0× | full |
| Big | 8 | 0.9× | full |

What the pace scales, per game: Memory's `show_time` and `gap_time`; Space Focus's star `spawn_interval` and `lifetime`; Stop & Go's `gap` and `response_window`. The pace checks' "slow" thresholds scale with it (including Memory's `slow_tap_ms` and Animal Sorting's `slow_rt_ms`), so a slower group isn't held back for being slower. Animal Sorting has no time pressure, so only that threshold changes.

Session length (`AgeGroups.scaled_count`): Little plays 18 stars or lights (not 24), 6 Memory rounds (not 8) and 2 Animal Sorting rounds (not 3). It never goes below one adaptation block.

Each group also has, per game, a **start level** for a first game and a **comfortable range** of levels (in `GameCatalog`, `"levels"`):

| Game | Levels | Start (Little / Middle / Big) | Comfortable top (Little / Middle / Big) |
|---|---|---|---|
| Space Focus | 1–12 | 1 / 2 / 4 | 8 / 10 / 12 |
| Stop & Go | 1–12 | 1 / 2 / 4 | 8 / 10 / 12 |
| Animal Sorting | 1–10 | 1 / 2 / 4 | 6 / 8 / 10 |
| Pattern Train | 1–10 | 1 / 2 / 4 | 6 / 8 / 10 |
| Memory Challenge (length) | 2–7 | 2 / 2 / 3 | 4 / 6 / 7 |

So the rule levels (yellow star, sleepy light) are above the Little and Middle ranges: younger children reach them only through levels opened by strong, steady play (below).

## Ability engine: fitting each child across sessions

Built: `scripts/adaptation/ability_engine.gd` (pure, rule-based, tested on its own). The `Staircase` adapts within a session; `AbilityEngine` adapts across sessions. Per child and game it keeps a record in the save file (`ability`, see [data model](05-data-model.md)): the **comfortable level**, finished sessions, levels opened above the range, and when the child last played.

**Before a session**, `GameState.session_plan(game_id)` → `AbilityEngine.plan()` gives the start level, level range, pace and length:

| Situation | Start level |
|---|---|
| First game | The group's start level |
| Games 2–3 ("finding the right level") | The comfortable level, and the level goes up after **every** good block or round (`up_after` 1) |
| After that | One below the comfortable level: a short warm-up |
| Back after 14 days or more | One more level down |
| Always | Within the range: the game's lowest level up to the group's comfortable top plus any opened levels |

**After a finished session**, `AbilityEngine.update()` moves the comfortable level towards what the session showed:
- 80% or more good responses: the highest level reached; 60–80%: the level it ended at; below 60%: one below the level it ended at.
- It moves fully on the first game, 60% of the way in games 2–3, and 35% after that, so one unusual day doesn't swing it.
- **Opening levels:** after 2 finished games in a row that reached the top of the range with 85% or more good responses, the next level opens. A weaker game at the top starts the count again. Never above the game's highest level.
- Games left part-way don't change the record.

Every decision is logged in the adaptation log with `trial: 0`: the start ("start: warm-up: one below the comfortable level", "…kept within the Little (4–5) range (up to 8)") and opened levels ("opened level 11: 2 strong sessions in a row at the top of the range"). Parents see the comfortable level and the next start in plain words (Progress, and the Games tab).

Children who played before the engine existed get a record from their saved level (as the comfortable level) and their finished sessions, so nothing starts over.

Games use it like this:

```gdscript
var plan: Dictionary = GameState.session_plan(game_id)
_staircase = AbilityEngine.staircase_for(plan, 1, config.levels.size(), config.up_after_good_blocks, config.down_after_hard_blocks)
_pace = float(plan["pace"])
_session_stars = AgeGroups.scaled_count(config.stars_per_session, str(plan["group"]), config.block_size)
```

The numbers (pace, lengths, ranges, 80/60/85%, 14 days) are first guesses. Tune them with the [child-testing checklist](child-testing-checklist.md).
