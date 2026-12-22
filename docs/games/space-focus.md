# Space Focus

**Cognitive skill:** Sustained and selective attention
**Status:** Built (second playable game), with sound, spoken prompts, a first-play demo and the conditional yellow-star rule. Still needs art and testing with children.

## Gameplay

The child has a little rocket at the bottom of a calm night sky. Big stars appear one by one and drift slowly.

Rules (shown as pictures at the top: blue star ✓, red star ✗):
- **Blue star: tap.** The rocket glides under it and catches it with a beam. A note plays, and the notes climb the scale while the child keeps catching.
- **Red star: don't tap.** If tapped, it wobbles and floats away with a soft "boop". There is no punishment.
- Every star floats away on its own after a while. A missed blue star (or a yellow star that was a target) gets a soft halo and pulses twice before it fades, so the child sees which star wanted a tap. There is no sound and no "wrong" message (`show_missed_targets`; off = it just fades).

How a session works:
1. **First play only: "Show me how" demo.** A finger taps a blue star ("Tap the blue stars!"), then points at a red star and shakes "no" ("Not the red ones!"). Nothing in the demo is recorded. The flag `space-focus.demo-seen` is saved.
2. 24 stars per session. Each star is one trial. Never more than two of the same kind come in a row.
3. A row of dots at the top fills as stars are dealt with (one dot per block of stars). It shows how far along the session is, not a timer.
4. The summary says "You caught N stars!", with Play again and Home buttons. There is no score to beat.

**"?" button:** during play, it removes the stars on screen without counting them, replays the demo, and then play continues.

### Yellow star: the conditional rule (levels 11–12)

The spec's "yellow star: tap only when a specific condition is met" is built as **"tap yellow only while the rocket glows"**:
- On yellow levels the rocket switches a gold glow on and off (6 s on, 6 s off by default; a soft note plays when it starts glowing).
- A yellow star that appears while the rocket glows is a **target**. One that appears without the glow is a **distractor**.
- **The glow never changes while a yellow star is on screen**, so every star has exactly one right answer and the child is never "caught out" by a switch.
- The rule picture adds a third item: yellow star + glowing rocket + ✓. The spoken prompt says "Yellow ones only when the rocket glows!"
- **Yellow demo**, the first time a yellow level is reached (at session start or mid-session): with the glow, the finger taps a yellow star ("When the rocket glows, tap the yellow stars!"); without it, the finger points and shakes "no" ("No glow? Leave the yellow stars!"). Stars cleared for the demo aren't counted. Flag: `space-focus.yellow-demo-seen`. The "?" button replays both demos on yellow levels.
- Yellow results count in the same fields: a caught glowing yellow is `correctAnswers`, a tapped non-glowing yellow is `incorrectAnswers`, and so on.

The yellow levels sit at the top of the ladder, so only children who master levels 1–10 reach them. That fits the plan that the conditional rule is for the older group. Once player profiles exist, consider letting 7–8 year olds start higher.

## Difficulty parameters

`SpaceFocusConfig` (`space_focus_config.gd` / `.tres`) holds a **ladder of 12 `SpaceFocusLevel` resources**. Each level changes exactly one parameter from the level below, as the [adaptive difficulty](../04-adaptive-difficulty.md) rules require (a smoke test checks this):

| Level | Spawn every | Star stays | Max on screen | Red share | Distractor color | Changed |
|---|---|---|---|---|---|---|
| 1 | 1.8 s | 3.0 s | 2 | 30% | red | start |
| 2 | 1.5 s | 3.0 s | 2 | 30% | red | spawn interval |
| 3 | 1.5 s | 3.0 s | 2 | 40% | red | distractors |
| 4 | 1.5 s | 3.0 s | 3 | 40% | red | objects on screen |
| 5 | 1.5 s | 2.5 s | 3 | 40% | red | target time |
| 6 | 1.2 s | 2.5 s | 3 | 40% | red | spawn interval |
| 7 | 1.2 s | 2.5 s | 3 | 50% | red | distractors |
| 8 | 1.2 s | 2.5 s | 3 | 50% | **purple** | similarity |
| 9 | 1.2 s | 2.0 s | 3 | 50% | purple | target time |
| 10 | 1.2 s | 2.0 s | 4 | 50% | purple | objects on screen |
| 11 | 1.2 s | 2.0 s | 4 | 50% | purple | **+ 25% yellow stars** (conditional rule) |
| 12 | 1.2 s | 2.0 s | 4 | 50% | purple | 35% yellow stars |

Other fields:

| Field | Value |
|---|---|
| Start level, comfortable range | Per age group, in `GameCatalog` (see [adaptive difficulty](../04-adaptive-difficulty.md#age-groups)) |
| `session_count` | 8 (shortened December 2026) |
| `block_size` | 4 |
| `good_block_accuracy` / `hard_block_accuracy` | 0.75 / 0.5 |
| `up_after_good_blocks` / `down_after_hard_blocks` | 1 / 1 |
| `glow_on_time` / `glow_off_time` | 6 s / 6 s (yellow levels only) |
| `slow_rt_share` / `max_rt_variation` | 0.75 / 0.5 (pace check) |
| `star_size` | 150 px |
| `sound_enabled`, `speak_prompts` | true |

At the purple levels the rule picture and the spoken prompt change to "Not the purple ones!".

## Adaptation rule

Difficulty is judged per **block of 6 stars**, not per star, so one slip doesn't change the game.
- A star counts as "good" if it was a blue star that was caught, or a red star that was left alone.
- **≥ 80% good:** one level up. **< 50% good:** one level down. In between, the level stays.
- **Pace check (rules 3 and 4):** a good block moves up only if the tap times were not slow (median under `slow_rt_share` × the level's `lifetime`) and not very uneven (`max_rt_variation`). Otherwise the level stays, logged as "stayed: …". See [adaptive difficulty](../04-adaptive-difficulty.md).
- At most 4 changes per session, kept within levels 1–12, driven by `Staircase`.
- The ending level is saved, and the next session starts there.
- In the adaptation log, `trial` is the **block number** for this game.

## Metrics (`GameResult`)

| Original metric | Field |
|---|---|
| Correct responses | `correctAnswers` (blue stars caught) |
| Incorrect responses | `incorrectAnswers` (red stars tapped) |
| Missed targets | `missedTargets` (blue stars that floated away) |
| (inhibition) | `correctInhibitions` (red stars left alone) |
| Reaction time | `averageReactionTimeMs` (star appears → tap, caught stars only) |
| Performance consistency | `reactionTimeSdMs` (standard deviation of reaction times) |

`totalTrials` is the number of stars shown, so `correctAnswers + incorrectAnswers + missedTargets + correctInhibitions = totalTrials`.

## Files

- `scenes/games/space_focus/space_focus.tscn` / `.gd`: the game (extends `TrialStreamGame`)
- `space_star.gd`: a star (drift, lifetime, tap, catch and wobble animations)
- `space_ship.gd`: the rocket, its beam and its glow
- `rule_hint.gd`: the picture-only rules (✓ / ✗, and yellow + glow ✓)
- `space_backdrop.gd`: twinkling background dots
- `space_focus_level.gd`, `space_focus_config.gd` / `.tres`: the difficulty ladder and rules
- Shared: `scripts/ui/demo_pointer.gd`, `scripts/audio/tone_bank.gd`, `scripts/audio/speech.gd`

## Next improvements

- Check with 7–8 year olds that the glow rule is clear, and tune `glow_on_time` / `glow_off_time`
- Consider a separate result field for yellow-star accuracy (conditional-rule performance)
- Art pass (star and rocket sprites, a gentle space background)
- Test with children: are 1.8 s / 3.0 s right for 4-year-olds? Is red vs blue clear for colour-blind children? (A shape cue could help.)
