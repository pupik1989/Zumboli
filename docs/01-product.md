# 01 – Product

What we are building, for whom, and how we will know it works.

**Status:** Agreed direction

## Vision

Build a mobile cognitive training game for children aged 4–8.

The application combines short, engaging educational games with behavioral analysis using the phone's front-facing camera. The system measures gameplay performance and selected visual indicators, then adjusts game difficulty to give each child an individualized experience.

Skills to develop and practice:

- Sustained attention
- Selective attention
- Impulse control
- Working memory
- Categorization and classification
- Visual processing
- Response speed

The application should feel like a fun children's game, not a clinical assessment or an educational test.

## Core principles

1. Gameplay comes first. Children should enjoy playing.
2. Short sessions suited to young children.
3. Adaptive difficulty instead of fixed difficulty levels.
4. Camera analysis is optional and runs in the background.
5. No diagnosis or medical claims.
6. Privacy-first architecture: camera data is processed on the device.
7. Progress is measured over multiple sessions, not single games.

## Target audience

| Attribute | Decision |
|---|---|
| Age range | 4–8 |
| Primary users | Children |
| Secondary users | Parents |
| Platform | Mobile |
| Initial development target | Android |
| Graphics | 2D |
| Interaction | Touchscreen |
| Camera | Front-facing camera |
| Session duration | About 5–10 minutes |

### Age groups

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
- Higher working memory demands

Age sets the starting difficulty. After that, actual gameplay performance drives adjustments (see [adaptive difficulty](04-adaptive-difficulty.md)).

## Success hypotheses

The MVP should test three separate hypotheses.

1. **Engagement:** children aged 4–8 enjoy the games and voluntarily complete short sessions.
2. **Adaptation:** dynamic difficulty gives a more appropriate challenge than static difficulty.
3. **Camera value:** camera-derived observations add useful information beyond gameplay metrics, without hurting usability or privacy.

The third hypothesis matters most. If camera analysis adds no measurable value, the product must still work as a standalone cognitive training game.

## Out of scope for the MVP

- EEG integration
- Medical diagnosis
- ADHD prediction
- Cloud-based AI analysis
- Multiplayer
- Social features
- Parental subscription system
- Therapist dashboard
- Generative AI gameplay
- Advanced emotion recognition
- Full-body movement tracking
- Precise, professional-grade eye tracking. For the MVP this includes gaze estimation in general; see [camera & CV](06-camera-and-cv.md).

These can be reconsidered once the core product is validated.
