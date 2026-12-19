# 10 – MVP acceptance criteria

The MVP is complete when every item is checked.

**Status:** 15 / 23 done

## Application
- [x] Runs on Android (debug APK on a Pixel 7 emulator, Android API 37; a real phone is still to test)
- [x] A parent can create a child profile
- [x] A child can select and launch games (Free play, or the Adventure path)
- [x] Sessions can be completed and recorded

## Games
- [x] Four mini-games are playable (Memory Challenge, Space Focus, Stop & Go, Animal Sorting); now 22 in 7 families (the 7th, Adventures, holds Quest and Garden Row), see [games](games/README.md)
- [x] Each game has configurable difficulty (`.tres` config Resource)
- [x] Game results are recorded
- [ ] Instructions are understandable for the target age (all games have spoken prompts, picture cues and a "show me how" demo; still needs testing with children: see the [child-testing checklist](child-testing-checklist.md))

## Camera
- [ ] The front camera can be started
- [ ] Camera permission is handled correctly
- [ ] Face detection works in normal lighting
- [ ] Head orientation is estimated
- [ ] Camera analysis does not interrupt gameplay
- [x] The application keeps working without camera access (true today: no camera dependency exists)
- [x] No raw video is stored

## Adaptation
- [x] Difficulty can increase and decrease
- [x] Adaptation decisions are logged
- [ ] Camera data is ignored when unreliable
- [x] Adaptation can be tested independently of the games (`Staircase`)

## Parent experience
- [x] A parent can review session history (Progress → Session history: every session, newest first)
- [x] A parent can see performance trends
- [ ] A parent can turn off the camera
- [x] A parent can delete player data (one child or everything)
