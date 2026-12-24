# 09 – Roadmap

Phases, the first sprint and the build order.

**Status:** Phases 1 and 2 are mostly done. Phase 3 is done: all 4 games are built (Memory Challenge, Space Focus, Stop & Go, Animal Sorting), plus a fifth, Pattern Train, from the [Matific review](matific-review.md), and two ways to play are built: an Adventure path of games and Free play.

## Build order

The original plan contradicted itself. Its first sprint put the camera first, while its final recommendation put the camera fourth. The order below resolves that by building the game first, with a **short camera spike early** to reduce the biggest technical risk without blocking games.

1. Godot foundation: done
2. One complete mini-game: done (Memory Challenge)
3. Gameplay analytics: done (`GameResult` and the adaptation log)
4. **Camera spike (1–2 days):** prove front camera + MediaPipe head pose on a real Android phone through a Godot plugin
5. Remaining mini-games
6. Adaptive engine extensions: reaction-time rules, start level by age
7. Full camera integration, observation only
8. Player profiles and parent dashboard (first version built before the camera, at the user's request)
9. Controlled testing

## Phases

### Phase 1 – Godot foundation
- [x] Create the Godot project (4.7, Mobile renderer)
- [x] Configure the Android export (export templates, debug keystore, `export_presets.cfg`; release keystore and the real package id still to do). App name "Play & Think", launcher icons, splash and Back-button handling are done
- [x] Scene switching
- [x] Main navigation (main menu)
- [x] Player profiles (several children, "Who's playing?" picker)
- [x] Shared game interface (`MiniGame`)
- [x] Basic audio and graphics (`ToneBank` sounds and text-to-speech prompts; picture-first menu, calm backdrops in every game, confetti. Drawn game objects plus Twemoji pictures. Recorded voice and a real art pass are still to come)

Deliverable: a working application shell.

### Phase 2 – First game
Originally Space Focus. **Memory Challenge was built first** because it is the simplest way to prove the shared pieces.
- [x] Game objects (tiles) and touch interaction
- [x] Response tracking and reaction time
- [x] Difficulty configuration (`MemoryConfig` resource)
- [x] End-of-session summary

Deliverable: a fully playable first game without the camera.

### Phase 3 – Additional games
- [x] Space Focus (including the conditional yellow-star rule)
- [x] Stop & Go (including the "sleepy light" waiting rule)
- [x] Animal Sorting (5 data-driven category sets, Twemoji pictures)
- [x] Memory Challenge
- [x] Pattern Train (added later: pattern recognition, 10-level ladder, reuses the sorting pictures)
- [x] Session management across games (Adventure path: one game per stop, saved per child; Free play)
- [x] Game families (December 2026): 15 more games, 20 in total, in 6 families. Each home-map spot opens a family picker; the path rotates families, then forms within a family (old saved paths unchanged, see `familiesFrom`). New: Freeze Animals, Opposite Day, Sound Stop, Hold & Let Go (stopping); Backwards Memory, Sound Memory, Picture Pairs, What's Missing? (memory); Odd One Out, Spot the Difference (attention); Switch Sort (sorting); Growing Pattern, Mirror Picture (patterns); Maze Mouse, Tower Stack (new planning family, a balloon in the sky). See [games](games/README.md).
- [x] Adventures (2026-12-15): a 7th family on the home map (the castle) with Quest (the picture stories as puzzle adventures) and Garden Row (a row game against a friendly fox), 22 games in all. The stories left the Adventure path; Adventures is not on the path. Pictures to make: [art-prompts-v7-adventures.md](art/art-prompts-v7-adventures.md).
- [x] Adventures removed (2026-12-23): Quest, Garden Row and the castle are out of the app, at the user's request; 19 games in 6 areas. The picture stories, only playable in Quest, are removed too (code, pictures and saved story progress).
- [x] Freeze Animals and Opposite Day removed (2026-12-23), at the user's request (too many Stop & Go games): 3 are left there (Stop & Go, Sound Stop, Hold & Let Go), 17 games in all.
- [x] Sound Stop removed (2026-12-24), at the user's request: 2 are left in Stop & Go (Stop & Go, Hold & Let Go), 16 games in all. No game needs sound any more.
- [x] Memory Challenge removed (2026-12-24), at the user's request: 3 are left in Memory (Backwards Memory, Picture Pairs, What's Missing?), 15 games in all; the Little group has 2 there. On paths saved before game families, Picture Pairs stands in for it.
- [ ] Test the 15 new games with children (levels, wording, the age groups' `min_group`)

Deliverable: four playable mini-games (now twenty).

### Phase 4 – Camera integration
- [ ] Validate front-camera access (Android plugin)
- [ ] Camera lifecycle
- [ ] Face detection
- [ ] Head orientation
- [ ] Confidence and reliability indicators
- [ ] Measure processing performance
- [ ] Fallback when the camera is off

Gaze estimation is evaluated separately and is not part of the MVP.

Deliverable: camera analysis running alongside gameplay.

### Phase 5 – Adaptive engine
- [x] Gameplay metrics aggregation (per game)
- [x] Adaptation rules (Staircase)
- [x] Dynamic difficulty (all four games)
- [x] Reaction-time and consistency rules (`PaceCheck`: slow-but-accurate or uneven play keeps the level)
- [ ] Record reliable camera observations (no effect on difficulty yet)
- [x] Store session results
- [x] Progress tracking across sessions in the UI (parent area → Progress)
- [x] Age groups (Little / Middle / Big): start level, pace, session length, comfortable level range
- [x] Ability engine across sessions (`AbilityEngine`: comfortable level, placement, warm-up, break, opening levels)
- [x] Parent game guide (parent area → Games)

Deliverable: an adaptive cognitive training system.

### Phase 6 – Testing and polish
- [ ] Test on different Android devices
- [ ] Validate camera performance and lighting conditions
- [ ] Test with both age groups
- [ ] Verify privacy behavior
- [ ] Game balance
- [ ] Performance fixes (in progress). Done:
  - Phone memory: the ~70 full-screen pictures (story scenes, room backgrounds, home island, game backdrops) are GPU-compressed (ETC2 on Android) at full size: about 4 MB of video memory for a 2048² story scene instead of ~22 MB. Sprites drawn small are capped at 512 px (768–1024 for wide strips and big panels) and stored as lossy WebP at quality 0.85: 22 MB in the APK instead of 83 MB, the same memory once loaded, and no visible difference (37–48 dB measured over white). The app icons stay lossless. Mipmaps are off (nothing used them). Keep new art in line with `tools/retune_art_imports.py`, then reimport.
  - Pictures are let go when the screen changes (`Art.begin_screen` / `Art.release_unused`, called by `Juice.change_scene`), so memory no longer grows over a session; warmed pictures and anything still on screen stay.
  - The next screen loads in the background during the screen-change fade.
  - `Art.used_region` scans a ~160 px copy of the picture instead of the full picture.
  - The debug APK is 153 MB (it was 214 MB; Google Play's limit is 200 MB): full-screen art 100 MB, engine 78 MB, sprites 22 MB (uncompressed sizes inside the APK).
  - December 2026: the debug APK had grown to 261 MB with the painted path pages and wide backgrounds; it is 186 MB again. The character drawings and icon sources no longer ship (export filter, 15 MB); story scenes are capped at 1600 px, backgrounds only ever shown blurred (and the wide ones) at 1024 px, and the path's pages use WebP quality 0.75. The rules are in `tools/retune_art_imports.py`: run it after adding art.
  - Still to do: measure a release build (needs the signing key), and profile on a real low-end Android tablet.
- [x] Micro animations on the child screens (`Juice`, `scripts/ui/juice.gd`): soft fade between screens, the praise line bounces ("Nice try!" only sways), the "You did it!" panel springs in, progress dots sparkle when they fill, and the next thing to tap breathes (free play, family picker, player select, the path's Go button, Play again). Nothing moves inside a game's play field during a trial, and the parent area stays calm apart from the fade.

Deliverable: an MVP ready for controlled user testing.

## Camera spike (sprint plan)

The goal is to prove the technical foundation before investing in full camera features. No complete game is needed for this.

1. **Godot side:** a test scene in portrait that shows debug values from the plugin.
2. **Camera:** front camera access, lifecycle (pause and resume), permission handling.
3. **CV:** MediaPipe Face Landmarker → face detected, yaw, pitch, confidence.
4. **Performance:** game FPS with the camera on, CV time per frame, different resolutions, and rendering must stay smooth.

Deliverable: a simple Godot screen that runs smoothly while the front camera runs in the background and head orientation is estimated.

## Estimate

The original estimate was **8–11 weeks** for one developer. Treat it as optimistic. It assumed existing engine experience and no native blockers, and it didn't include **art, animation, voice recording or the compliance review**. Expect more, and revisit the estimate after the camera spike.
