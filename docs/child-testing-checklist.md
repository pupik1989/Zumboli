# Child-testing checklist

A one-page guide for watching a child play the debug APK. It feeds the acceptance item "Instructions are understandable for the target age" and gives first real numbers for the guessed settings (start levels by age, speeds, the reaction-time rules).

Print one copy per child per session.

## Before
- [ ] Install `build/cognitive-training-debug.apk` on the phone or tablet the child will really use. Turn the sound on and set it to a comfortable volume.
- [ ] Parents → Children: add the child with their **age** set, so the games start at the right level.
- [ ] A parent or carer is present and agrees. Keep it short: **3 stops on the Adventure path** (3 games, about 5–10 minutes). Stop at any sign the child wants to stop.
- [ ] Don't explain the games. Hand over the device and say only "Let's play!". Watch first, and help only if the child is stuck for about 10 seconds or asks.

## While they play: what to watch

**Everywhere**
- Can the child start without help? Do they choose "Adventure" or "Free play"?
- Tapping an island spot opens a picker with that family's games: do they understand it, and pick a game themselves? Do they find the balloon (Planning) in the sky?
- On the path, do they tap **Go!** (or the glowing stop) by themselves? Do they watch their picture walk on, and notice the treasures and lands?
- After a treasure, do they notice the sticker flying into the book, and open the book? Do they find out by themselves that stickers can be moved?
- Does the first-play demo ("show me how") make sense? Do they copy it?
- Do they find the **?** button when stuck? Do they use it?
- Signs of frustration (sighing, tapping hard, wanting to stop) or boredom (looking away, random tapping).

**Space Focus** (tap the blue stars, not the red ones)
- Do they wait for the blue stars, or tap everything?
- Are the stars gone before the child can reach them? That is too fast.
- When a blue star is missed and pulses before it fades, does the child look at it? Does it distract them from the other stars?
- On high levels, is the yellow-star rule (only tap while the rocket glows) clear after its demo?

**Stop & Go** (tap green, don't tap red)
- Do they hold back on red? Or tap anyway, then look surprised?
- Do green lights leave before the child taps them? That means the response window is too short.
- When a missed green light bounces before it fades, does the child notice it? Does it feel like a hint or like being told off?
- At levels 11–12: do they wait for the sleepy light to wake up?

**Animal Sorting** (put each card in its basket)
- Do they drag, or tap a basket? Is either one hard?
- Do they understand the basket pictures (for example, "this basket is for vehicles")?
- Which categories get mixed up?

**Pattern Train** (put the right picture in the empty wagon)
- Do they drag the card, or tap it? Do they understand that the "?" wagon needs a picture?
- Do they look along the whole train, or only at the last wagon (choosing the picture just before the "?" again)?
- Do they notice the wagons jumping and the notes? Does the glow hint after two wrong tries help?
- Is the train in the sky on the home map found and tapped without help?

**Memory** (watch the tiles light up, then tap them in the same order)
- Do they wait until the sequence finishes before tapping?
- Is the speed (how long each tile stays lit) comfortable?
- After a wrong round, do they watch the "Look again!" replay? Does it help the next round, or does it feel too long with long sequences?

**The newer games** (one or two per session; the path mixes them in)
- **Freeze Animals / Opposite Day / Sound Stop:** is the rule clear after the demo? On Opposite Day, do they hold back on green, or does the habit win? On Sound Stop, can they tell bell from drum once the pictures go away?
- **Hold & Let Go:** can small hands press and hold the button steadily? Do they let go on yellow?
- **Switch Sort:** do they notice the rule picture changing above the card, or keep the old rule?
- **Backwards / Sound Memory:** is "backwards" understood? Are three sounds easy to tell apart?
- **Picture Pairs / What's Missing?:** are the cards big enough? Is the looking time long enough?
- **Odd One Out / Spot the Difference:** on the mirror level, can they see the flipped picture at all? Do they compare both pictures?
- **Growing Pattern / Mirror Picture:** do they count the blocks? Do they colour the mirror side, or copy the same side?
- **Maze Mouse:** do they drag a path, or tap square by square? Do they look before drawing?
- **Tower Stack:** do they understand lift-then-drop and the goal picture? Is it too hard at the start level?

## Afterwards
- Parents → Progress: write down each game's level now, and its "moved up from …" or "made it easier" line. Note the "went well" percentages in Session history.
- Ask the child: "Which game did you like best? Was anything too hard?"
- Parents → Progress → **This week**: does it match what you saw? Are the "Worth more practice" lines fair, and would a parent understand them? Is the "Try next" game a sensible choice?

## What you see → what to change

| What you see | Setting to change (in the game's `*_config.tres`) |
|---|---|
| A 4–5 year old finds the first level too hard, or an older child finds it too easy | That game's `"levels"` start (per age group) in `scripts/core/game_catalog.gd` |
| Everything feels rushed (or slow) for an age group | `pace` / `length` of that group in `scripts/core/age_groups.gd` |
| A child keeps hitting the top of their range easily | Comfortable top in `game_catalog.gd`, or `UNLOCK_SHARE` / `UNLOCK_SESSIONS` in `scripts/adaptation/ability_engine.gd` |
| Stars vanish before the child can tap them | Space Focus level `lifetime` (and `spawn_interval`) |
| Green lights leave before a tap | Stop & Go level `response_window` |
| The child taps red almost every time, even on level 1 | Stop & Go level `stop_ratio`; keep `shape_cue` on longer |
| Taps a sleepy light every time, even after the demo | Stop & Go `wake_delay_min` / `wake_delay_max` (shorter waits) |
| Clearly doing well but never moves up | Lower the pace check: raise `slow_rt_share` (Space Focus, Stop & Go), `slow_tap_ms` (Memory) or `slow_rt_ms` (Sorting), or raise `max_rt_variation` |
| Moves up too fast and then struggles | Lower `slow_rt_share` or `max_rt_variation`; or raise `good_block_accuracy` |
| Dragging is hard | Tapping a basket already works; show it in the demo (a small code change) |
| Memory tiles flash too fast | Memory `show_time` / `gap_time` |
| A session feels too long | `session_count` |

The adaptation log (in `save.json`) records every level change. It also records each time the level stayed because of the pace check, as "stayed: slow but accurate" or "stayed: uneven response times".

## Record sheet

| Child (first name or nickname) | Age | Date | Game | Level at the end | Notes (understood? needed help? liked it?) |
|---|---|---|---|---|---|
| | | | | | |
| | | | | | |
| | | | | | |
