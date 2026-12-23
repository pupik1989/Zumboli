# Loading star between pages

**Why:** when changing pages the user sometimes sees an empty cream screen for a while.

**Goal:** a slow page change shows the app's star, moving smoothly; the wait itself has no long freezes.

**Not included:** the app's opening splash (still a picture), text, a progress bar, sound, monsters
(they belong only in the games).

**Would be a failure:** fast pages becoming slower, the star flashing by, or the star freezing part-way.

## What was measured (Mac, on a copy, longest freeze while a page opens)

| Page | Now | Pictures loaded in the background first |
|---|---|---|
| Adventure path, first visit | 621 ms | 52 ms |
| Parent area | 229 ms | 107 ms |
| Quest | 225 ms | 17 ms |
| Games island, first visit | 190 ms | 17 ms |

The freezes are mostly pictures being loaded on the main thread as the page opens. Not yet measured on a tablet.

## Approaches

1. **OpenArt star + background picture loading: chosen by the user.** Smooth, but touches more code.
2. OpenArt star only: quicker, but the star sticks on the slowest pages.
3. Background loading + the existing still star moved by code: free, but its face can't change.

## Design

- **When:** in `Juice.change_scene`, once the old page has faded to cream. If the new page is not ready
  about 0.3 s later, the star fades in at the centre. Once shown it stays at least about 0.6 s, then
  fades out with the cream. Fast changes look exactly as now. Taps stay blocked, as now.
- **The star:** one loop of about 5 s: a spin, a smile, a yawn, a stretch. It starts with the spin, so a
  short wait shows the best part. Drawn in OpenArt from the app's star (Vivix W1, 25 credits, made and
  approved 2026-12-23); its own spin smeared the face, so the game turns a clean picture instead. The
  sprite sheet is loaded at app start and kept, so it is ready when needed.
- **Background loading:** a list in the project says which pictures each page uses. Before opening a
  page, `change_scene` loads them on a background thread and `Art` then finds them ready. A tool makes
  the list by visiting the pages. Pictures that depend on the child (the Adventure path grows as they
  move on) or on the chosen family of games are worked out as the change starts. A picture missing from the list still loads the old way, so an
  out-of-date list only costs smoothness. Unused pictures are still let go by `Art.release_unused`.
- **If something fails:** no star sheet means plain cream, as now; a picture that fails to load is skipped.

## Cost

One clip, 25 credits: spent. Nothing more is needed.

## Checks

- Tests: a fast change shows no star; a slow one shows it, for at least the minimum time; the cover
  always goes away, also on an error or when a page sends itself on; listed pictures exist; a missing
  one does no harm.
- Measure the freezes again, look at the star on screen, and run the full test suite.
- The user tries it on the tablet.

## Left to the builder

Star size, exact timings, the list's format and the tool's details.
