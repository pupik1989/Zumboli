# 08 – Privacy & compliance

The users are children, so privacy is a core architectural requirement, not an add-on.

**Status:** On-device storage is built, and nothing is sent anywhere. Parent controls (child profiles, delete one child, delete everything) and a plain-language privacy note (Parents → About) are built. Camera permission is planned.

## Requirements

1. Camera permission is requested with a parent involved.
2. Camera use is clearly explained.
3. No camera recording and no video storage.
4. Frames are processed on the device.
5. Frames are discarded after processing.
6. Only the aggregated metrics that are needed are stored.
7. Gameplay works without camera permission.
8. Player data can be deleted: one child or everything, from the parent area.
9. Facial landmarks and camera frames are never sent to external services.
10. No third-party advertising and no unnecessary analytics SDKs.

## Text-to-speech

Spoken prompts use the device's own TTS engine through `DisplayServer.tts_speak`. The game sends only fixed prompt text such as "Your turn!", never any child data. On Android, the system TTS engine (usually Google's) may use network voices if the user enabled them. Check this during the compliance review, and replace TTS with recorded voice lines before release.

## Store and legal review (start early)

A children's app that uses the camera falls under extra rules. Review them **at the start of the camera work**, not only before release, because they shape the permission flow and the parent gate:

- **Google Play Families policy:** rules for apps aimed at children, including ads and SDK restrictions and permission disclosures.
- **COPPA** (US) and **GDPR-K** / the UK Age Appropriate Design Code (EU/UK): parental consent and data minimisation for children.
- A privacy policy that explains camera use in plain language for parents.

The app needs a proper child-privacy and platform-policy review before any public release.
