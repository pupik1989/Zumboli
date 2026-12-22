# Stop & Go

**Cognitive skill:** Impulse control and response inhibition
**Status:** Built (third playable game), with sound, spoken prompts, a first-play demo and the "sleepy light" waiting rule. Still needs art and testing with children.

## Gameplay

One big, friendly light with a face appears in the middle of a sunny meadow park, one at a time. Between lights the field stays empty for a moment.

Rules (shown as pictures at the top: green light ✓, red light ✗):
- **Green: tap.** The light does a happy bounce and floats up. A note plays, and the notes climb the scale while the child keeps getting them.
- **Red: don't tap.** On early levels the red light is an **octagon** (stop-sign shape), so shape helps as well as colour. If tapped, it wobbles and fades with a soft "boop". There is no punishment.
- Every light leaves on its own after a while. A missed green light gives one little bounce before it fades, so the child sees it wanted a tap. There is no sound and no "wrong" message. It takes 0.65 s, which fits the shortest gap before the next light (`show_missed_targets`; off = it just fades).
- Taps on the empty field do nothing and aren't recorded.

How a session works:
1. **First play only: "Show me how" demo.** A finger taps a green light ("Green means tap!"), then points at a red one and shakes "no" ("Red means stop! Don't tap!"). Nothing in the demo is recorded. The flag `stop-and-go.demo-seen` is saved.
2. 24 lights per session. Each light is one trial. Never more than 2 red or 4 green lights come in a row.
3. A row of dots at the top fills as lights are dealt with (one dot per block of lights). It shows how far along the session is, not a timer.
4. The summary says "You stopped N times!", with Play again and Home buttons. If no red light was left alone, it says "You tapped N green lights!" instead, or "Let's play again!" if neither happened. There is no score to beat.

**"?" button:** during play, it removes the light on screen without counting it, replays the demo(s), and then play continues.

### Sleepy light: the waiting rule (levels 11–12)

The spec's "special symbol: wait before responding" is built as **the sleepy light**:
- A sleepy light appears **dim green with closed eyes and floating "z"s**, breathing slowly.
- After a **random** 1.0–2.5 s it wakes up: it turns bright green, opens its eyes and a chime plays. From then on it is a normal green light, and its response window starts at the wake.
- Because the delay is random and nothing fills up or counts down, there is no timer to watch. The child has to wait for the change.
- **Premature response:** a tap while the light is still asleep. The light yawns and drifts off with a soft, low "shh" sound, and the trial ends. It counts as `prematureResponses` and as a "not good" trial for adaptation.
- A sleepy light that wakes and then isn't tapped counts as a missed target, like any green light.
- The rule picture adds a third item: sleepy light → awake light ✓. The spoken prompt adds "Sleepy ones: wait until they wake up!"
- **Sleepy demo**, the first time a sleepy level is reached (at session start or mid-session): the finger waits beside a sleepy light ("This one is sleepy. Wait until it wakes up!"), the light wakes, and the finger taps it ("It's awake! Now tap!"). Lights cleared for the demo aren't counted. Flag: `stop-and-go.sleepy-demo-seen`. The "?" button replays both demos on sleepy levels.

The sleepy levels sit at the top of the ladder, so only children who master levels 1–10 reach them. That fits the plan that the waiting rule is for the older group.

## Difficulty parameters

`StopAndGoConfig` (`stop_and_go_config.gd` / `.tres`) holds a **ladder of 12 `StopAndGoLevel` resources**. Each level changes exactly one parameter from the level below (a smoke test checks this). The parameters cover the spec's list: speed (gap), response window, similarity (shape cue) and number of rules (sleepy lights).

| Level | Gap | Response window | Red share | Red shape | Sleepy share | Changed |
|---|---|---|---|---|---|---|
| 1 | 1.4 s | 2.5 s | 25% | octagon | 0 | start |
| 2 | 1.2 s | 2.5 s | 25% | octagon | 0 | speed |
| 3 | 1.2 s | 2.5 s | 35% | octagon | 0 | red share |
| 4 | 1.2 s | 2.0 s | 35% | octagon | 0 | response window |
| 5 | 1.0 s | 2.0 s | 35% | octagon | 0 | speed |
| 6 | 1.0 s | 2.0 s | 40% | octagon | 0 | red share |
| 7 | 1.0 s | 2.0 s | 40% | **circle** | 0 | similarity |
| 8 | 1.0 s | 1.6 s | 40% | circle | 0 | response window |
| 9 | 0.8 s | 1.6 s | 40% | circle | 0 | speed |
| 10 | 0.8 s | 1.3 s | 40% | circle | 0 | response window |
| 11 | 0.8 s | 1.3 s | 40% | circle | **25%** | + waiting rule |
| 12 | 0.8 s | 1.3 s | 40% | circle | 35% | sleepy share |

The response window is internal only. It is never shown as a countdown (see [UX](../03-ux.md)). "Sleepy share" is the share of all lights, taken from the green ones.

Other fields:

| Field | Value |
|---|---|
| Start level, comfortable range | Per age group, in `GameCatalog` (see [adaptive difficulty](../04-adaptive-difficulty.md#age-groups)) |
| `session_count` | 8 (shortened December 2026; Freeze, Opposite Day and Sound Stop too) |
| `block_size` | 4 |
| `good_block_accuracy` / `hard_block_accuracy` | 0.75 / 0.5 |
| `up_after_good_blocks` / `down_after_hard_blocks` | 1 / 1 |
| `wake_delay_min` / `wake_delay_max` | 1.0 s / 2.5 s |
| `slow_rt_share` / `max_rt_variation` | 0.75 / 0.5 (pace check; needs at least 3 go taps in the block) |
| `light_size` | 300 px |
| `sound_enabled`, `speak_prompts` | true |

## Adaptation rule

Difficulty is judged per **block of 6 lights**, not per light, so one slip doesn't change the game.
- A light counts as "good" if it was a green (or awake sleepy) light that was tapped, or a red light that was left alone.
- A red tap, a missed green light and a premature tap are "not good".
- **≥ 80% good:** one level up. **< 50% good:** one level down. In between, the level stays.
- **Pace check (rules 3 and 4):** a good block moves up only if the tap times were not slow (median under `slow_rt_share` × the level's `response_window`) and not very uneven (`max_rt_variation`). Otherwise the level stays, logged as "stayed: …". See [adaptive difficulty](../04-adaptive-difficulty.md).
- At most 4 changes per session, kept within levels 1–12, driven by `Staircase`.
- The ending level is saved, and the next session starts there.
- In the adaptation log, `trial` is the **block number** for this game.

## Metrics (`GameResult`)

| Original metric | Field |
|---|---|
| Correct inhibition (did not tap on red) | `correctInhibitions` |
| Incorrect taps (tapped red) | `incorrectAnswers` |
| Missed responses (green or awake sleepy light not tapped) | `missedTargets` |
| Premature responses (tapped a sleepy light before it woke) | `prematureResponses` (new field) |
| Correct go responses | `correctAnswers` |
| Reaction time on "go" trials | `averageReactionTimeMs` (light appears → tap; for sleepy lights, wake → tap) |
| Consistency | `reactionTimeSdMs` |

`totalTrials` is the number of lights shown, so `correctAnswers + incorrectAnswers + missedTargets + correctInhibitions + prematureResponses = totalTrials`.

## Files

- `scenes/games/stop_and_go/stop_and_go.tscn` / `.gd`: the game (extends `TrialStreamGame`)
- `stop_go_light.gd`: the light (kinds GO / STOP / SLEEPY, face drawing, wake, and the cheer, wobble, yawn and fade animations)
- `stop_go_rule_hint.gd`: the picture-only rules (✓ / ✗, and sleepy → awake ✓)
- `stop_go_backdrop.gd`: still hills in the background
- `stop_and_go_level.gd`, `stop_and_go_config.gd` / `.tres`: the difficulty ladder and rules
- Shared: `scripts/ui/demo_pointer.gd`, `scripts/audio/tone_bank.gd` (`shush()` was added for early taps), `scripts/audio/speech.gd`

## Next improvements

- Check with 7–8 year olds that the sleepy light is clear, and tune `wake_delay_min` / `wake_delay_max`
- Test with children: are a 1.4 s gap and a 2.5 s window right for 4-year-olds? Does dropping the octagon at level 7 feel fair for colour-blind children? (Consider keeping a shape cue for them.)
- Consider counting very fast taps (under ~150 ms) on green lights as anticipations
- Art pass (light characters, a gentle park background)
