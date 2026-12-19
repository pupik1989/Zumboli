# Unity MVP – Cognitive Training Game for Children

**Architecture & Development Plan**

Version: 1.0  
Status: MVP Planning  
Engine: Unity  
Language: C#  
Target age: 4–8  
Visual style: 2D  
Camera: Front-facing camera with background analysis

---

# 1. Product Overview

## 1.1 Vision

Build a mobile cognitive training game for children aged 4–8.

The application combines short, engaging educational games with behavioral analysis using the phone's front-facing camera.

The system measures gameplay performance and selected visual indicators, then dynamically adjusts game difficulty to provide an individualized experience.

The goal is to develop and practice:

- Sustained attention
- Selective attention
- Impulse control
- Working memory
- Categorization and classification
- Visual processing
- Response speed

The application should feel like a fun children's game, not a clinical assessment or educational test.

## 1.2 Core Product Principles

1. Gameplay comes first. Children should enjoy playing.
2. Short sessions appropriate for young children.
3. Adaptive difficulty instead of fixed difficulty levels.
4. Camera analysis is optional and runs in the background.
5. No diagnosis or medical claims.
6. Privacy-first architecture: process camera data locally.
7. Progress is measured over multiple sessions, not individual games.

---

# 2. Target Audience

| Attribute | Decision |
|---|---|
| Age range | 4–8 |
| Primary users | Children |
| Secondary users | Parents |
| Platform | Mobile |
| Initial development target | Android recommended |
| Graphics | 2D |
| Interaction | Touchscreen |
| Camera | Front-facing camera |
| Session duration | Approximately 5–10 minutes |

## Age Groups

The system should support two broad developmental profiles:

**Ages 4–5**
- Simple instructions
- Large interactive elements
- Minimal text
- Audio instructions
- Short tasks
- Gradual difficulty progression

**Ages 6–8**
- More complex instructions
- Multiple rules
- Longer sequences
- More distractors
- Increased working memory requirements

Age should influence initial difficulty, but actual gameplay performance should determine subsequent adjustments.

---

# 3. System Architecture

## 3.1 High-Level Architecture

The application consists of five main modules.

### A. Unity Game Engine

Responsible for:
- Game rendering
- UI and navigation
- Animations
- Game mechanics
- Touch interactions
- Audio
- Session management

### B. Camera Module

Responsible for:
- Front camera initialization
- Camera permission handling
- Frame acquisition
- Frame orientation and resizing
- Camera lifecycle management

The camera must not interrupt gameplay.

### C. Computer Vision Engine

Responsible for extracting visual information from camera frames.

Initial capabilities:

- Face presence detection
- Face position estimation
- Head orientation estimation
- Approximate gaze direction
- Face visibility and tracking confidence

Possible technologies:
- MediaPipe Face Landmarker
- MediaPipe Pose, if body movement is added later

The CV implementation should be isolated behind an interface so that the underlying technology can be replaced.

### D. Cognitive Performance Engine

Responsible for collecting gameplay metrics:

- Correct answers
- Incorrect answers
- Missed targets
- Reaction time
- Response consistency
- Task completion
- Difficulty level

### E. Adaptive Difficulty Engine

Combines gameplay performance with reliable camera observations.

Responsible for:
- Difficulty adjustment
- Task selection
- Progress tracking
- Identifying appropriate challenge levels

Camera signals should be supplementary. They must never independently determine that a child is inattentive.

## 3.2 Architecture Diagram

```mermaid
flowchart TD
    A[Unity Application] --> B[Game Manager]
    B --> C[Game Modules]
    B --> D[Session Manager]

    A --> E[Camera Manager]
    E --> F[Frame Processor]
    F --> G[Computer Vision Engine]

    C --> H[Gameplay Analytics]
    G --> I[Behavior Analytics]

    H --> J[Adaptive Difficulty Engine]
    I --> J

    J --> K[Game Configuration]
    K --> C

    D --> L[Local Data Storage]
    H --> L
    I --> L
```

---

# 4. Recommended Technology Stack

| Component | Technology |
|---|---|
| Game engine | Unity |
| Programming language | C# |
| Rendering | Unity 2D |
| Camera | Unity WebCamTexture or native camera integration |
| Face detection | MediaPipe Face Landmarker |
| Head tracking | Facial landmarks / head pose estimation |
| Gaze estimation | MediaPipe landmarks with experimental gaze estimation |
| Data storage | SQLite |
| Local preferences | Unity PlayerPrefs for non-sensitive settings |
| AI processing | On-device |
| Version control | Git |
| IDE | Rider or Visual Studio |

### Important implementation decision

MediaPipe is not a built-in Unity component.

We should evaluate two integration options:

1. A compatible Unity MediaPipe package.
2. An Android native implementation connected to Unity through a C# interface.

The initial technical spike should validate camera performance, model compatibility, frame processing latency and Android device support.

Avoid committing to a specific plugin before this validation.

---

# 5. Unity Project Structure

Recommended folder organization:

```text
Assets/
│
├── Art/
│   ├── Characters/
│   ├── Backgrounds/
│   ├── UI/
│   ├── Icons/
│   └── Animations/
│
├── Audio/
│   ├── Music/
│   ├── Effects/
│   └── Voice/
│
├── Scenes/
│   ├── Bootstrap.unity
│   ├── MainMenu.unity
│   ├── GameSelection.unity
│   ├── Gameplay.unity
│   └── ParentDashboard.unity
│
├── Scripts/
│   ├── Core/
│   │   ├── GameManager.cs
│   │   ├── SessionManager.cs
│   │   └── SceneController.cs
│   │
│   ├── Games/
│   │   ├── Attention/
│   │   ├── ImpulseControl/
│   │   ├── Memory/
│   │   └── Classification/
│   │
│   ├── Camera/
│   │   ├── ICameraProvider.cs
│   │   ├── CameraManager.cs
│   │   └── FrameProcessor.cs
│   │
│   ├── ComputerVision/
│   │   ├── IFaceAnalyzer.cs
│   │   ├── FaceAnalyzer.cs
│   │   └── HeadPoseAnalyzer.cs
│   │
│   ├── Analytics/
│   │   ├── GameplayMetrics.cs
│   │   ├── BehaviorMetrics.cs
│   │   └── SessionAnalytics.cs
│   │
│   ├── Adaptation/
│   │   ├── DifficultyManager.cs
│   │   └── AdaptationRules.cs
│   │
│   ├── Data/
│   │   ├── DatabaseManager.cs
│   │   ├── PlayerRepository.cs
│   │   └── SessionRepository.cs
│   │
│   └── UI/
│       ├── MainMenuUI.cs
│       ├── GameHUD.cs
│       └── ParentDashboardUI.cs
│
├── Prefabs/
├── ScriptableObjects/
├── Materials/
└── Plugins/
```

---

# 6. Game Modules

The MVP should contain four independent mini-games.

Each game should implement a common interface so that the session manager can launch different games without knowing their internal implementation.

## 6.1 Game 1 – Space Focus

**Cognitive skill:** Sustained and selective attention.

Gameplay:

The child controls a spaceship and must identify specific objects.

Example:
- Blue star: tap.
- Red star: ignore.
- Yellow star: tap only when a specific condition is met.

Difficulty parameters:
- Number of objects
- Object appearance frequency
- Distractor quantity
- Target duration
- Rule complexity

Metrics:
- Correct responses
- Incorrect responses
- Missed targets
- Reaction time
- Performance consistency

## 6.2 Game 2 – Stop & Go

**Cognitive skill:** Impulse control and response inhibition.

Gameplay:

Objects appear on the screen.

Rules:
- Green: tap.
- Red: do not tap.
- Special symbol: wait before responding.

Difficulty parameters:
- Appearance speed
- Similarity between objects
- Number of rules
- Response window

Metrics:
- Correct inhibition
- Incorrect taps
- Missed responses
- Premature responses

## 6.3 Game 3 – Animal Sorting

**Cognitive skill:** Classification, categorization and selective attention.

Gameplay:

The child sorts objects into categories.

Examples:
- Animals versus vehicles
- Land animals versus sea animals
- Fruits versus vegetables
- Objects by color or shape

Difficulty parameters:
- Number of categories
- Number of objects
- Category complexity
- Similarity between objects

Metrics:
- Classification accuracy
- Completion time
- Incorrect selections
- Category consistency

## 6.4 Game 4 – Memory Challenge

**Cognitive skill:** Working memory.

Gameplay:

The game displays a sequence of objects or animations.

The child must remember and reproduce the sequence.

Difficulty parameters:
- Sequence length
- Presentation speed
- Number of similar objects
- Delay before reproduction

Metrics:
- Correct sequence length
- Recall accuracy
- Number of attempts
- Completion time

---

# 7. Camera and Computer Vision Design

## 7.1 Camera Operation

The camera should operate in the background during gameplay.

The child should not need to interact with the camera.

Initial workflow:

1. Request camera permission from the parent.
2. Initialize the front-facing camera.
3. Capture frames.
4. Resize frames before processing.
5. Run face and head analysis.
6. Extract relevant metrics.
7. Discard the original frame.
8. Send aggregated observations to the analytics engine.

## 7.2 Camera Metrics

| Metric | Description | Priority |
|---|---|---|
| Face detected | Whether the face is visible | High |
| Face confidence | Confidence of face detection | High |
| Face position | Approximate position in frame | High |
| Head orientation | Head rotation and direction | High |
| Gaze estimation | Approximate gaze direction | Medium |
| Face visibility | Whether tracking is reliable | High |
| Body movement | General body movement | Later |

Important: Head direction is not equivalent to eye direction. A child can look at the screen using only eye movement.

The system must also distinguish between:
- Looking away from the device
- Looking at a different area of the screen
- Face detection failure
- Poor lighting
- Camera obstruction

These conditions should not be treated as equivalent.

## 7.3 Camera Processing Strategy

Do not process every camera frame.

Suggested initial configuration:

- Camera capture: 15–30 FPS, subject to device performance.
- Computer vision analysis: 5–10 FPS.
- Frame resolution: approximately 320x240 or 640x480.
- Processing: asynchronous.
- Gameplay rendering: independent of camera processing.

The final configuration should be established through device testing.

## 7.4 Camera Abstraction

Create an interface:

```csharp
public interface IFaceAnalyzer
{
    void Initialize();

    void ProcessFrame(Texture2D frame);

    FaceAnalysisResult GetLatestResult();

    void Dispose();
}
```

Example result:

```csharp
public class FaceAnalysisResult
{
    public bool FaceDetected;
    public float Confidence;

    public float HeadYaw;
    public float HeadPitch;

    public float GazeHorizontal;
    public float GazeVertical;

    public bool IsReliable;
    public long Timestamp;
}
```

Gaze fields are experimental and must include a reliability indicator. They should not be treated as accurate gaze coordinates until validated.

---

# 8. Adaptive Difficulty Engine

This is one of the most important components of the product.

The application should not simply increase difficulty after every successful round.

It should maintain a performance profile and adapt gradually.

## 8.1 Input Signals

Gameplay:
- Accuracy
- Reaction time
- Missed targets
- Incorrect responses
- Task completion

Camera:
- Face visibility
- Head orientation
- Approximate gaze direction
- Tracking confidence

## 8.2 Adaptation Rules

Example:

| Situation | Adaptation |
|---|---|
| High accuracy and stable performance | Increase difficulty |
| Frequent incorrect answers | Reduce difficulty |
| Slow responses with good accuracy | Maintain difficulty |
| Inconsistent performance | Maintain difficulty and gather more data |
| Face not detected | Ignore camera metrics |
| Camera unavailable | Continue normal gameplay |

Camera signals should initially be observational only. They should not automatically increase or decrease difficulty until their usefulness has been validated.

## 8.3 Difficulty Model

Each game should have its own difficulty parameters.

For example:

```csharp
[Serializable]
public class DifficultyProfile
{
    public int Level;

    public float SpawnInterval;

    public int DistractorCount;

    public int SequenceLength;

    public float ResponseWindow;
}
```

Use ScriptableObjects to define difficulty configurations and avoid hardcoding game rules.

## 8.4 Adaptation Algorithm

Initial MVP approach:

1. Collect results from a predefined number of trials.
2. Calculate accuracy and reaction time.
3. Compare results against game-specific thresholds.
4. Adjust one difficulty parameter at a time.
5. Maintain the new difficulty until sufficient data is collected.
6. Record every adjustment.

Do not use a black-box AI model initially. A transparent rule-based algorithm will be easier to test and improve.

---

# 9. Data Model

All initial data should be stored locally.

## Player

```json
{
  "playerId": "uuid",
  "displayName": "Child",
  "age": 6,
  "createdAt": "timestamp",
  "cameraEnabled": true
}
```

## Game Session

```json
{
  "sessionId": "uuid",
  "playerId": "uuid",
  "startedAt": "timestamp",
  "completedAt": "timestamp",
  "durationSeconds": 420,
  "gamesPlayed": 2
}
```

## Game Result

```json
{
  "gameId": "space-focus",
  "difficultyLevel": 3,
  "totalTrials": 20,
  "correctAnswers": 16,
  "incorrectAnswers": 2,
  "missedTargets": 2,
  "averageReactionTimeMs": 850
}
```

## Behavior Summary

```json
{
  "faceVisibilityRatio": 0.92,
  "headOrientationStability": 0.81,
  "gazeTrackingCoverage": 0.70,
  "trackingReliability": 0.88
}
```

These values are illustrative, not validated clinical metrics.

Store aggregated observations rather than video recordings or raw facial images.

---

# 10. Parent Dashboard

The parent dashboard should provide understandable progress information.

Initial features:

- Total completed sessions
- Time spent playing
- Games completed
- Accuracy trends
- Difficulty progression
- Performance history
- Camera availability and data quality

Avoid presenting labels such as:
- ADHD score
- Attention disorder probability
- Brain performance score

The application is an educational training tool, not a diagnostic system.

---

# 11. User Experience

## Main Navigation

```text
Application Start
    |
    v
Player Selection
    |
    v
Main Menu
    |
    +---- Play
    |       |
    |       v
    |    Game Selection
    |       |
    |       v
    |    Game Introduction
    |       |
    |       v
    |    Gameplay
    |       |
    |       v
    |    Session Results
    |
    +---- Parent Area
            |
            +---- Progress
            +---- Settings
            +---- Camera Permission
            +---- Privacy Information
```

## UX Requirements

- Large buttons.
- Minimal reading.
- Voice instructions.
- Clear visual feedback.
- Friendly characters.
- No aggressive timers.
- No punishment for mistakes.
- No competitive leaderboards.
- No unnecessary animations during concentration tasks.

The visual language should be playful and consistent across all games.

---

# 12. Privacy and Security

Because the target users are children, privacy is a core architectural requirement.

Requirements:

1. Camera permission must be requested with parental involvement.
2. Camera use must be clearly communicated.
3. No camera recording or video storage.
4. Process frames locally.
5. Discard frames after processing.
6. Store only required aggregated metrics.
7. Allow gameplay without camera permission.
8. Provide a way to delete player data.
9. Do not transmit facial landmarks or camera frames to external services.
10. Avoid third-party advertising and unnecessary analytics SDKs.

The app should undergo an appropriate child-privacy and platform-policy review before public release.

---

# 13. Development Roadmap

## Phase 1 – Unity Foundation

Estimated duration: 1 week.

Tasks:
- Create Unity project.
- Configure Android build.
- Implement scene management.
- Create main navigation.
- Implement player profiles.
- Create common game interfaces.
- Configure basic audio and graphics.

Deliverable: Working application shell.

## Phase 2 – First Game

Estimated duration: 1–2 weeks.

Tasks:
- Implement Space Focus.
- Create target and distractor objects.
- Implement touch interaction.
- Track responses.
- Calculate reaction time.
- Add difficulty configurations.
- Implement end-of-session summary.

Deliverable: Fully playable first game without camera.

## Phase 3 – Additional Games

Estimated duration: 1–2 weeks.

Tasks:
- Implement Stop & Go.
- Implement Animal Sorting.
- Implement Memory Challenge.
- Standardize game interfaces.
- Integrate session management.

Deliverable: Four playable mini-games.

## Phase 4 – Camera Integration

Estimated duration: 1–2 weeks for initial integration, subject to native plugin complexity.

Tasks:
- Validate front-camera access.
- Implement camera lifecycle.
- Integrate face detection.
- Estimate head orientation.
- Evaluate gaze estimation.
- Implement confidence and reliability indicators.
- Measure processing performance.
- Implement camera-disabled fallback.

Deliverable: Camera analysis running alongside gameplay.

## Phase 5 – Adaptive Engine

Estimated duration: 1–2 weeks.

Tasks:
- Implement gameplay metrics aggregation.
- Create adaptation rules.
- Implement dynamic difficulty.
- Integrate reliable camera observations.
- Store session results.
- Add progress tracking.

Deliverable: Adaptive cognitive training system.

## Phase 6 – Testing and Polish

Estimated duration: 1–2 weeks.

Tasks:
- Test on different Android devices.
- Validate camera performance.
- Test different lighting conditions.
- Test with different age groups.
- Verify privacy behavior.
- Improve game balance.
- Fix performance issues.

Deliverable: MVP ready for controlled user testing.

**Estimated development effort: 8–11 weeks**, assuming one developer, existing Unity experience, and no major native integration blockers. This is a planning estimate rather than a delivery commitment.

---

# 14. MVP Acceptance Criteria

The MVP is considered complete when:

### Application
- [ ] Application runs on Android.
- [ ] Parent can create a child profile.
- [ ] Child can select and launch games.
- [ ] Sessions can be completed and recorded.

### Games
- [ ] Four mini-games are playable.
- [ ] Each game has configurable difficulty.
- [ ] Game results are recorded.
- [ ] Instructions are understandable for the target age.

### Camera
- [ ] Front camera can be initialized.
- [ ] Camera permission is handled correctly.
- [ ] Face detection works under normal lighting.
- [ ] Head orientation is estimated.
- [ ] Camera analysis does not interrupt gameplay.
- [ ] Application continues working without camera access.
- [ ] No raw video is stored.

### Adaptation
- [ ] Difficulty can increase and decrease.
- [ ] Adaptation decisions are logged.
- [ ] Camera data is ignored when unreliable.
- [ ] Adaptation can be tested independently of the games.

### Parent Experience
- [ ] Parent can review session history.
- [ ] Parent can see performance trends.
- [ ] Parent can disable camera functionality.
- [ ] Parent can delete player data.

---

# 15. Out of Scope for MVP

To keep development manageable, the following are excluded initially:

- EEG integration.
- Medical diagnosis.
- ADHD prediction.
- Cloud-based AI analysis.
- Multiplayer.
- Social features.
- Parental subscription system.
- Therapist dashboard.
- Generative AI gameplay.
- Advanced emotion recognition.
- Full-body movement tracking.
- Precise professional-grade eye tracking.

These features can be considered after validating the core product.

---

# 16. Critical Technical Risks

| Risk | Mitigation |
|---|---|
| Poor gaze estimation | Start with head orientation and validate gaze separately |
| Different phone camera quality | Use confidence thresholds and fallback behavior |
| Camera processing affects FPS | Process frames asynchronously at a lower rate |
| Children move frequently | Do not treat movement as lack of attention |
| Difficulty becomes frustrating | Use gradual adjustments and minimum/maximum limits |
| Camera permission denied | Maintain full game functionality without camera |
| Insufficient training transfer | Evaluate real-world outcomes separately from game scores |

---

# 17. Recommended First Development Sprint

Before implementing all four games, the first sprint should prove the technical foundations.

### Sprint 1 – Technical Prototype

**Task 1: Unity Project**
- Create Android Unity project.
- Create main scene.
- Configure portrait orientation.
- Implement basic navigation.

**Task 2: Camera**
- Access front camera.
- Display camera preview in a test scene.
- Verify camera lifecycle.
- Verify permission handling.

**Task 3: Computer Vision**
- Integrate face detection.
- Extract facial landmarks.
- Estimate head orientation.
- Display debug indicators.

**Task 4: Performance**
- Measure FPS with camera enabled.
- Measure CV processing time.
- Test different resolutions.
- Verify that rendering remains smooth.

**Sprint deliverable:**

A simple 2D Unity application displaying a basic game screen while the front camera runs in the background and a face-tracking module estimates the child's head orientation.

No complete game is necessary at this stage.

---

# 18. Product Success Criteria

The MVP should validate three separate hypotheses:

**Hypothesis 1 – Engagement**

Children aged 4–8 enjoy the games and voluntarily complete short sessions.

**Hypothesis 2 – Adaptation**

Dynamic difficulty provides a more appropriate challenge than static difficulty.

**Hypothesis 3 – Camera Value**

Camera-derived observations provide useful additional information beyond gameplay metrics, without compromising usability or privacy.

The third hypothesis is particularly important. If camera analysis does not provide measurable additional value, the product should still work as a standalone cognitive training game.

---

# Final Recommendation

Build the product in this order:

1. Unity foundation.
2. One complete mini-game.
3. Gameplay analytics.
4. Camera and head tracking prototype.
5. Adaptive difficulty engine.
6. Remaining mini-games.
7. Parent dashboard.
8. Controlled testing.

The most important architectural decision is to keep Computer Vision independent from the game logic.

This allows the product to evolve from a simple cognitive training game into a more advanced adaptive training platform without rewriting the entire application.