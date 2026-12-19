# 11 – Risks

Known risks and how each is mitigated.

**Status:** Living document. Update it after the camera spike and the first tests with children.

## Technical and product risks

| Risk | Mitigation |
|---|---|
| Poor gaze estimation | Start with head orientation. Gaze is out of the MVP and validated separately. |
| Camera quality differs between phones | Confidence thresholds and fallback behavior |
| Camera processing lowers FPS | Process frames asynchronously at a lower rate, inside the native plugin |
| Children move a lot | Don't treat movement as a lack of attention |
| Difficulty becomes frustrating | Gradual one-step changes with min and max limits (`Staircase`) |
| Camera permission denied | Keep the full game working without the camera |
| Training doesn't transfer to real life | Evaluate real-world outcomes separately from game scores |

## Added during review (Godot version)

| Risk | Mitigation |
|---|---|
| No ready-made MediaPipe integration for Godot | A custom Android plugin; validate it with a 1–2 day spike before planning further |
| Schedule is optimistic (8–11 weeks excludes art, voice and compliance) | Re-estimate after the spike, and budget art and audio separately |
| Children's privacy rules (Play Families, COPPA, GDPR-K) | Start the review alongside the camera work; see [privacy](08-privacy-and-compliance.md) |
| Young children can't read the instructions | Voice prompts plus visual demos. Test early with 4–5 year olds |
| Data loss when the save format changes | The save file has a `version` field. Add migration code when the format changes |
