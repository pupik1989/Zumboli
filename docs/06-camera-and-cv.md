# 06 – Camera & computer vision

How the front camera and face analysis work alongside gameplay.

**Status:** Planned. Validate with a technical spike first (see [roadmap](09-roadmap.md)).

## How the camera operates

The camera runs in the background during gameplay. The child never needs to interact with it.

1. Request camera permission with a parent involved.
2. Start the front-facing camera.
3. Capture frames.
4. Resize frames before processing.
5. Run face and head analysis.
6. Extract the relevant metrics.
7. Discard the original frame.
8. Send aggregated observations to the analytics engine.

**Recommended Godot approach:** steps 2–7 run inside a native **Android plugin** (Kotlin with CameraX and MediaPipe Face Landmarker). Only step 8, a few numbers, crosses into GDScript. Frames never reach the game engine.

## Metrics

| Metric | Description | Priority |
|---|---|---|
| Face detected | Whether the face is visible | High |
| Face confidence | Confidence of the face detection | High |
| Face position | Approximate position in the frame | High |
| Head orientation | Head rotation and direction | High |
| Face visibility | Whether tracking is reliable | High |
| Gaze estimation | Approximate gaze direction | Deferred, not in the MVP |
| Body movement | General body movement | Later |

Head direction is **not** the same as eye direction. A child can look at the screen by moving only their eyes.

The system must tell these situations apart and treat each one differently:
- Looking away from the device
- Looking at a different part of the screen
- Face detection failure
- Poor lighting
- Camera blocked

## Processing budget

Don't process every frame. Starting configuration, to be tuned through device testing:

- Camera capture: 15–30 FPS, depending on the device
- CV analysis: 5–10 FPS
- Frame resolution: about 320×240 or 640×480
- Processing: asynchronous, on a background thread inside the plugin
- Game rendering: independent of camera processing

## GDScript-side interface (sketch)

The game only depends on this interface. The plugin, or a fake used for desktop testing, implements it.

```gdscript
class_name FaceAnalyzer
extends Node
## Abstract source of face observations. Implementations: AndroidFaceAnalyzer, FakeFaceAnalyzer.

signal result_updated(result: FaceAnalysisResult)

func start() -> void:
	pass

func stop() -> void:
	pass

func get_latest_result() -> FaceAnalysisResult:
	return null
```

```gdscript
class_name FaceAnalysisResult
extends RefCounted

var face_detected: bool = false
var confidence: float = 0.0
var head_yaw: float = 0.0
var head_pitch: float = 0.0
var is_reliable: bool = false
var timestamp_ms: int = 0
```

Gaze fields are left out on purpose. If they are added later, they need their own reliability flag and must not be treated as accurate coordinates until validated.

A `FakeFaceAnalyzer` that replays scripted values lets the game and the adaptation logic be developed and tested on desktop with no camera.
