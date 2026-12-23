# Animated monsters in the games

**Why:** the monster under the progress bars is one still picture. The user wants the monsters in the
game pages to move, with sprites made in OpenArt.

**What:** three animations for each of the six monsters (Googi, Trilli, Zori, Kisi, Nuki, Boni):
- waiting: a calm loop (breathing, blinking, small sways), so it does not distract a thinking child;
- happy: a jump with arms up after a right answer;
- puzzled: a head tilt after a wrong try, never sad.

Garden Row's Googi uses the same animations. Later the same day the user asked for
Kisi in Animal Sorting to be small like the others, so big Kisi was taken out. Not in scope: menus, maps, the break screen (no monsters there).

**Approaches**
- Chosen: short OpenArt clips from the existing pictures on a flat key colour, keyed and cut into sprite
  sheets. Smooth, and the monster stays the same.
- Each frame as its own image: 9-13 credits a frame, and the look drifts between frames.
- Moving the still picture in code: free, but not the drawn animation that was asked for.

**Limits**
- Vivix W1, 25 credits a clip (5 s, 720p, 1:1), 18 clips = 450. Trilli first (75, approved); ask before
  the other five or any redo. At most two videos run at once on this plan.
- About 5-10 MB added to the app; only the monster of the open game is loaded.
- Without its sheets a monster falls back to the still picture. Taps still go through it.

**Left to the builder:** frame count, frame size, playback speed, how the animations hand over.
