# 02 – Architecture

The main modules, how they connect, the tech stack and the project layout.

**Status:** Core shell and the analytics and adaptation pieces are built. Camera and CV are planned.

## Modules

### A. Game engine (Godot)
Rendering, UI and navigation, animations, game mechanics, touch input, audio, session management.

### B. Camera module
Front camera start-up, permission handling, frame capture, orientation and resizing, camera lifecycle. **The camera must never interrupt gameplay.** On Android this lives in a native plugin; see [camera & CV](06-camera-and-cv.md).

### C. Computer vision engine
Extracts visual information from frames: face presence, face position, head orientation, face visibility and tracking confidence. Approximate gaze is deferred. The likely technology is MediaPipe Face Landmarker. Keep it behind an interface so it can be replaced.

### D. Cognitive performance engine
Collects gameplay metrics: correct and incorrect answers, missed targets, reaction time, response consistency, task completion and difficulty level.
→ Built as `GameResult`, in `scripts/analytics/game_result.gd`.

### E. Adaptive difficulty engine
Combines gameplay performance with reliable camera observations to drive difficulty, task selection and progress tracking. **Camera signals are supplementary. They must never on their own decide that a child is inattentive.**
→ Built as `Staircase`, in `scripts/adaptation/staircase.gd`.

`MiniGame` owns every game's session lifecycle (start, opening demo, counted play, finish, save, "You did it!"); `RoundGame` (games in rounds), `TrialStreamGame` (Stop & Go and its forms, Space Focus: a stream of timed targets judged in blocks) and Memory only fill in hooks. It also owns the screen: `GameScreen` (`scripts/ui/game_screen.gd`) builds the backdrop, top bar, play field and "You did it!" panel in code, so a game's scene is one node with its script, id and config.

## Diagram

```mermaid
flowchart TD
    A[Godot App] --> B[Main Menu / Scene switching]
    B --> C[Mini-games: MiniGame scenes]
    B --> D[Session Manager]

    A --> E[Android Camera Plugin]
    E --> G[CV Engine: MediaPipe, native]
    G -->|numbers only| I[Behavior Analytics]

    C --> H[Gameplay Analytics: GameResult]
    H --> J[Adaptive Difficulty: Staircase]
    I --> J

    J --> K[Game Config: .tres Resources]
    K --> C

    D --> L[Local storage: GameState → user://save.json]
    H --> L
    I --> L
```

## Tech stack

| Component | Technology |
|---|---|
| Game engine | Godot 4.7, Mobile renderer |
| Language | GDScript, statically typed |
| Rendering | Godot 2D and Control nodes |
| Camera | Native Android plugin (Kotlin, CameraX) exposed to GDScript |
| Face detection and head pose | MediaPipe Face Landmarker, running inside the Android plugin |
| Gaze estimation | Deferred, not part of the MVP |
| Data storage | JSON in `user://` (MVP). The godot-sqlite addon if querying becomes necessary |
| Settings | `ConfigFile` for non-sensitive preferences |
| AI processing | On-device only |
| Version control | Git |
| Editor and tools | Godot editor, Claude Code with the Godot skill and MCP servers |

### Implementation decision: MediaPipe

MediaPipe is not built into Godot. The recommended route is a **Godot Android plugin**: Kotlin code runs the camera and MediaPipe natively and sends only small results (face detected, yaw, pitch, confidence) to GDScript. Camera frames never enter the game engine, which also makes privacy simpler. Validate it in a short technical spike before committing; see the [roadmap](09-roadmap.md).

## Project structure

```text
res://
├── project.godot                 # main scene, GameState autoload, portrait 720×1280
├── scenes/
│   ├── main_menu.tscn            # home: the Adventure and Games doors, child picture, parent gate
│   ├── games_island.tscn         # the Games island (HomeMap): one area per game family
│   ├── player_select.tscn        # "Who's playing?"
│   ├── path/                     # Adventure: PathMap (flow: Go!, game, walk on), PathView (draws the child's painted path), PathLayout (where its pages, stops and trail go), SmallPath (the small read-only path in the parent area, on tiled ground), PathPieces (what both draw beside the trail: visitors, signs, treasures, flag, mist), PathScenery (the lands and their art) PageLife (the small living things over the painted pages) and the sticker book (rules in `scripts/core/sticker_book.gd`)
│   ├── parent/                   # parent area: Progress, Games, Children, About (+ child editor, trend chart)
│   └── games/
│       ├── memory/               # one folder per mini-game: scenes, scripts, config .tres
│       ├── space_focus/
│       ├── stop_and_go/
│       └── animal_sorting/       # plus sets/*.tres (data-driven category sets)
├── assets/twemoji/               # CC-BY 4.0 pictures: cards, avatars, buttons, path scenery (+ ATTRIBUTION.md)
├── scripts/
│   ├── autoload/game_state.gd    # local storage: child profiles, and per child levels, results, adaptation log, flags
│   ├── core/mini_game.gd         # shared base class for all games; owns the session lifecycle (start, demo, finish, save)
│   ├── core/player_progress.gd   # one child's saved progress (levels, results, path, ability, story); GameState keeps one per child
│   ├── core/game_catalog.gd      # the list of games (menu + parent area)
│   ├── core/path_planner.gd      # the Adventure path: order of games (pure)
│   ├── core/adventure.gd         # one child's Adventure: the saved path, stop states (played, skipped, current, coming up, locked) and tickets
│   ├── core/age_groups.gd        # Little / Middle / Big: pace and session length
│   ├── core/game_guide.gd        # parent-facing text about each game (Games tab)
│   ├── adaptation/ability_engine.gd  # fits each child across sessions (pure)
│   ├── analytics/game_result.gd  # gameplay metrics record
│   ├── adaptation/staircase.gd   # rule-based difficulty
│   ├── adaptation/pace_check.gd  # reaction-time rules (slow / uneven: stay)
│   ├── audio/                    # ToneBank (generated sounds), Speech (on-device TTS)
│   ├── ui/demo_pointer.gd        # drawn finger for "show me how" demos
│   ├── ui/avatar_view.gd         # a child's picture (and Twemoji loading)
│   ├── ui/soft_backdrop.gd       # calm gradient background
│   ├── ui/confetti.gd            # summary confetti
│   ├── ui/win_window.gd          # the winning window after a game on the Adventure path
│   ├── ui/loading_star.gd        # the app's star on slow page changes (Juice.change_scene)
│   ├── ui/page_pictures.gd       # what to load before a page opens: its list below, plus the child's own path or the chosen family
│   ├── ui/screen_pictures.gd     # the pictures each page opens with, loaded in the background; made by tools/list_screen_pictures.sh
│   └── ui/hold_button.gd         # the hold-to-open parent gate
├── docs/                         # these documents
└── (planned)
    ├── scripts/camera/           # GDScript wrapper around the Android plugin
    ├── assets/art, assets/audio  # characters, backgrounds, voice lines (beyond the Twemoji cards)
    └── android/plugins/          # native camera + CV plugin
```

### Unity → Godot mapping

| Unity concept | Godot equivalent |
|---|---|
| ScriptableObject | Resource (`.tres`), e.g. `MemoryConfig` |
| Prefab | Scene (`.tscn`) |
| C# interface | Base class with signals (`MiniGame`) |
| PlayerPrefs | `ConfigFile` |
| `Assets/` | `res://` |
| MonoBehaviour singleton | Autoload (`GameState`) |
