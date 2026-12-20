# Memory Challenge

**Cognitive skill:** Working memory
**Status:** Built (first playable game), with sound, spoken prompts and a first-play demo. Still needs recorded voice, art and testing with children.

## Gameplay

The game shows a sequence, and the child remembers and repeats it.

How it works today:
1. Six large tiles are shown, each with its own color, drawn shape (circle, square, triangle, diamond, star, hexagon) and **musical note**. The notes are a pentatonic scale, so any order sounds pleasant.
2. **First play only: "Show me how" demo.** A length-2 sequence lights up, then a drawn finger taps the same tiles and "Great job! Now you try!" plays. The demo is never recorded and never changes difficulty. Afterwards the flag `memory-challenge.demo-seen` is saved.
3. **"Watch!":** tiles light up one after another, each playing its note. The same tile never lights twice in a row, because that is hard for young children to see.
4. **"Your turn!":** the child taps the tiles in the same order. Each tap plays the tile's note. Taps during "Watch!" are ignored.
5. Feedback is "Great job!" with a rising chime, or "Nice try!" with a soft two-note "boop-boop" and no buzzer. A progress dot fills in for each round, gold for correct and soft blue for tried.
6. **After a wrong round: "Look again!"** The same sequence plays once more, a little slower (`replay_slowdown` 1.3×), so the child sees what it was. The replay is not scored, doesn't change the level and can't be tapped. It is skipped when "?" was pressed (the demo comes instead). Set `replay_after_miss` to false to turn it off.
7. After all rounds, the summary says "You remembered N in a row!", with Play again and Home buttons. There is no timer and no best score.

**Prompts are spoken** with the device's built-in text-to-speech (`DisplayServer.tts_speak`). It runs on-device and sends no data. If no English voice is installed, the game stays silent and works the same. This is a stand-in until recorded voice exists.

**"?" button (top right):** replays the demo.
- During "Your turn!", the current round is dropped without being counted, the demo plays, and then a new round starts.
- During feedback, the demo plays before the next round.
- It is disabled while a sequence or the demo is showing.

Sounds are generated in code (`scripts/audio/tone_bank.gd`), so there are no audio files.

## Difficulty parameters

`MemoryConfig` (`scenes/games/memory/memory_config.gd`), with values set in `memory_config.tres`:

| Field | Value | Meaning |
|---|---|---|
| `min_length` / `max_length` | 2 / 7 | Sequence length limits |
| Start length, comfortable range | per age group | In `GameCatalog` (see [adaptive difficulty](../04-adaptive-difficulty.md#age-groups)); younger groups also see each tile longer |
| `session_count` / `session_min` | 3 / 3 | Rounds per session (by age group; at least 3) |
| `tile_count` / `columns` | 6 / 3 | Board size and layout |
| `show_time` | 0.7 s | How long each tile stays lit |
| `gap_time` | 0.35 s | Pause between lit tiles |
| `up_after_correct` | 2 | Correct rounds in a row before the sequence gets longer |
| `slow_tap_ms` / `max_rt_variation` | 2500 ms / 0.6 | Pace check: longer only if the taps were not slow or very uneven |
| `down_after_wrong` | 1 | Wrong rounds in a row before the sequence gets shorter |
| `sound_enabled` | true | Tile notes and feedback chimes |
| `speak_prompts` | true | Read prompts aloud with on-device text-to-speech |
| `demo_length` | 2 | Sequence length in the "show me how" demo |

Original parameter ideas not used yet: presentation speed (`show_time` exists but isn't adapted), number of similar objects, and a delay before the child repeats the sequence.

## Adaptation rule

Sequence length is the difficulty level, driven by `Staircase`: +1 after 2 correct in a row, −1 after a wrong round, kept between 2 and 7. The ending level is saved and the next session starts there. Every change is written to the adaptation log.

**Pace check (rules 3 and 4):** the step up after 2 correct rounds waits if the gaps between taps over those rounds were slow (median over `slow_tap_ms`) or very uneven (`max_rt_variation`). The log then says "stayed: slow but accurate" or "stayed: uneven response times". See [adaptive difficulty](../04-adaptive-difficulty.md).

## Metrics (`GameResult`)

| Original metric | Field |
|---|---|
| Correct sequence length | `maxLevelReached`, `difficultyLevel` (plus the "remembered N in a row" figure on screen) |
| Recall accuracy | `correctAnswers`, `incorrectAnswers`, `totalTrials` |
| Number of attempts | `totalTrials` |
| Completion time | `durationSeconds` |
| Reaction time | `averageReactionTimeMs` (time between taps; the first tap is measured from "Your turn!") |

## Files

- `scenes/games/memory/memory_challenge.tscn` / `.gd`: the game (extends `MiniGame`)
- `scenes/games/memory/memory_tile.gd`: a tile, drawn in code with no art assets
- `scripts/ui/demo_pointer.gd`: the drawn finger used in the demo (shared with Space Focus)
- `scenes/games/memory/memory_config.gd` / `.tres`: tunable rules
- `scripts/audio/tone_bank.gd`: notes and chimes generated in code (reusable by other games)

## Next improvements

- Recorded, friendly voice in place of text-to-speech (and in the child's language)
- Art pass on tiles, background and pointer
- Test with children: is the demo enough for 4–5 year olds? Is 0.7 s per tile right?
- Tune the age-group start lengths and ranges (start 2 / 2 / 3, top 4 / 6 / 7) after testing with children
