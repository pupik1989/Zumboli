# Cognitive Training Game for Children: Docs

A mobile cognitive training game for children aged 4–8. It combines short, playful mini-games with adaptive difficulty and optional on-device camera observations. It is an educational training tool, not a diagnostic system.

**Engine:** Godot 4.7 · **Language:** GDScript · **Target:** Android first, portrait, 2D

The plan was originally written for Unity. The unchanged original is in [archive/original-unity-plan.md](archive/original-unity-plan.md). These docs are the current, Godot-based version.

## Current status

| Area | Status |
|---|---|
| Project shell (menu, scene switching, portrait layout) | Built. The menu is picture-first (a Twemoji picture on every button) |
| Two ways to play | Built: **Adventure**, a visual winding path of games (one game per stop, lands every 10 stops, treasures every 5th, the child's picture walks on after each game), and **Free play** (pick any game). Path progress is saved per child and shown to parents. Replaces the earlier Play! button |
| Memory Challenge | Built (first playable game), with sound, spoken prompts and a first-play demo |
| Space Focus | Built (second playable game), with a 12-level difficulty ladder including the conditional yellow-star rule, sound and demos |
| Stop & Go | Built (third playable game), with a 12-level ladder including the "sleepy light" waiting rule, sound and demos |
| Animal Sorting | Built (fourth playable game), with a 10-level ladder over 5 data-driven category sets, drag-or-tap sorting, sound and a demo. Uses Twemoji pictures (the first art assets) |
| Pattern Train | Built (fifth game, from the [Matific review](matific-review.md)): "what comes next?" trains with a 10-level ladder (A B up to A B C D, then the gap in the middle), drag-or-tap answers, notes that play the pattern, and a demo. A little train on a cloud in the sky of the home map |
| Adaptive difficulty (Staircase) | Built, used by Memory Challenge (per round), Space Focus (per block of stars), Stop & Go (per block of lights), Animal Sorting (per round of cards) and Pattern Train (per round of trains). Reaction-time rules: slow but accurate, or uneven, play keeps the level instead of moving up |
| Age groups and ability engine | Built: Little (4–5), Middle (6–7), Big (8), from the age or picked by a parent, set pace, game length and a comfortable level range per game. `AbilityEngine` learns a comfortable level per child and game across sessions: start level, fast placement, warm-up, easing back after a break, and opening harder levels after strong play. Every decision is logged |
| Parent game guide | Built: parent area → Games: what each game practises, why it helps, what gets harder, signs of progress, ideas for home, and where the child is |
| Local storage of results and adaptation log | Built (`user://save.json`) |
| Camera and computer vision | Planned. A technical spike is recommended early |
| Player profiles, parent area | Built: several children per device with a "Who's playing?" picker, a hold-for-3-seconds parent gate, and a parent area with Progress (including a plain-words "This week" card), Children (add / edit / delete, delete everything) and About (privacy, credits). Start level by age |
| Audio and voice instructions | Partly built: notes and chimes generated in code, on-device text-to-speech prompts. Recorded voice is planned |
| Android build | Debug APK export configured (`export_presets.cfg`). The app is called **Play & Think** on the phone, with a star launcher icon (adaptive and themed) and its own splash. The Android Back button goes back one screen and closes the app only from the menu |

## Documents

| Doc | What it covers |
|---|---|
| [01 – Product](01-product.md) | Vision, principles, audience, age groups, success hypotheses, out of scope |
| [02 – Architecture](02-architecture.md) | Modules, diagram, tech stack, project structure |
| [03 – UX](03-ux.md) | Navigation flow and UX rules for young children |
| [04 – Adaptive difficulty](04-adaptive-difficulty.md) | Inputs, rules, difficulty configs, algorithm |
| [05 – Data model](05-data-model.md) | Player, session, game result and behavior summary records |
| [06 – Camera & CV](06-camera-and-cv.md) | Camera operation, metrics, processing budget, interface |
| [07 – Parent dashboard](07-parent-dashboard.md) | What parents see, and labels to avoid |
| [08 – Privacy & compliance](08-privacy-and-compliance.md) | Privacy requirements and store and legal review |
| [09 – Roadmap](09-roadmap.md) | Phases, first sprint, build order |
| [10 – Acceptance criteria](10-acceptance-criteria.md) | MVP checklist |
| [11 – Risks](11-risks.md) | Technical and product risks with mitigations |
| [Games](games/README.md) | Shared mini-game contract plus one doc per game |
| [Child-testing checklist](child-testing-checklist.md) | What to watch when a child plays, and which settings to change |
| [Matific review](matific-review.md) | Which ideas from the Matific product research to adopt, with the status of each |
| [Art asset list](art/art-asset-list.md) | Every image to generate (ChatGPT Images) to replace the drawn shapes and Twemoji, grouped, with prompts, sizes and exact colours |

## Build for Android

One-time setup on this Mac (already done):
- Godot 4.7.2 Android export templates are installed in `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`.
- The JDK is the one bundled with Android Studio (`jbr`), set in Godot's editor settings.
- The debug keystore is at `~/Library/Application Support/Godot/keystores/debug.keystore`.

```sh
mkdir -p build
Godot --headless --export-debug "Android" build/cognitive-training-debug.apk
~/Library/Android/sdk/platform-tools/adb install -r build/cognitive-training-debug.apk
```

On a phone, turn on Developer options → USB debugging and connect it with a cable. Without a phone, start the `Pixel_7` emulator from Android Studio. Release to-dos:
- **Package id:** `com.example.cognitivetraininggame` (generated by Godot from the project name) is a placeholder. Choose the real one (from a domain you own) before any store release, together with a release keystore that is kept out of the repository. Changing it makes Android treat the app as new, so test data on phones is not carried over.
- **Project name:** `config/name` in `project.godot` deliberately stays "Cognitive Training Game". It decides where the desktop save lives (`app_userdata/Cognitive Training Game/`). The name on the phone comes from the export preset's `package/name` ("Play & Think").

The launcher icons and splash picture in `assets/app/` are rendered from the Twemoji star (CC-BY 4.0; see `assets/twemoji/ATTRIBUTION.md`).

## Credits

Animal Sorting's pictures are [Twemoji](https://github.com/jdecked/twemoji) graphics by Twitter, Inc and other contributors, licensed under [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/). See `assets/twemoji/ATTRIBUTION.md`. The credit is shown in the app under Parents → About, together with the Godot Engine licence.

## Most important architectural decision

Keep computer vision independent from the game logic. The product can then grow from a simple cognitive training game into an adaptive training platform without rewriting the application.
