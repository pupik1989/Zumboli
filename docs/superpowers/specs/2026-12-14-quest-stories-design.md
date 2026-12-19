# Quest stories: design

Status: built 2026-12-14; **the Adventure-path part (intro, presents, followers, the book and Settings › Story) was replaced on 2026-12-15 by [the Adventures design](2026-12-15-adventures-quest-garden-row-design.md)**: the stories are now played in the Quest. The stories, scenes and pictures below still apply. Originally: approved and built (2026-12-14); the pictures are being made from [art-prompts-v6-stories.md](../../art/art-prompts-v6-stories.md)

## Why

The app has 20 training games and an Adventure path, but nothing that makes a child wonder "what happens
next?". The goal is **more fun and story, so children want to come back**. It is not a new training skill:
the games, their levels and the parent reports stay as they are.

This is part one of a two-step plan the owner chose (option C):
1. a quest story over the Adventure path (this document);
2. later, a gentle strategy game that appears as a chapter inside the stories (not designed here).

## What it is

Three stories, all fully made. A parent picks one per child in the parent area's Settings.

| Id | Story | What the child does | What grows (the collection) |
|---|---|---|---|
| `friends` | **The Lost Friends** | The child's avatar is going to a party in space. Friends have wandered off along the way; each story moment finds one. | Found friends walk behind the avatar on the path. |
| `stars` | **The Star Seeds** | A little star fell from the sky and scattered its light as seeds. Each moment finds a seed, and a picture of stars lights up. | A night sky that fills with star pictures. |
| `village` | **The Treehouse Village** | The avatar finds an empty clearing and builds a home for animal friends. Each moment adds a piece or a new neighbour. | A village screen that grows. |

### How a story moves

- **Story moments ride on the path's presents.** A present sits beside every 5th stop (`PathPlanner.is_treasure`).
  When the child finishes that stop and the present opens, the active story plays its next moment instead of
  the plain "You found a treasure!".
- **11 scenes per story:**
  - an **intro** (scene 0), played the first time the path opens with that story, before the Go! button;
  - **10 moments**. The 10th is the celebration ending.
  - One story takes 50 stops (one trip through the five lands).
- **The story is not tied to the lands** (Meadow, Forest, Beach, Snow, Space). Each scene has its own
  background, so switching stories never puts a snow friend in the meadow.
- **Each story keeps its own progress.** Only the active story moves on. If a parent switches from Friends to
  Stars and back, Friends continues where it stopped.
- **After the ending**, that story is marked done and presents go back to the plain treasure. The collection
  stays for the child to visit, and the parent can pick another story.
- **Starting point:**
  - A new child starts with **The Lost Friends** active, so the feature works before a parent opens Settings.
  - Children who already play get Friends too, starting at the intro. Their earlier presents do not count.
  - "No story" is also a choice in Settings, and brings back the plain treasures.
- **Free play does not move the path, so it does not move the story** (unchanged).
- **Progress counts presents opened while that story is active** *(builder's call)*. It is not tied to path
  step numbers. A child who already plays gets the intro the next time the path opens, and moment 1 at the
  very next present, however many stops away it is.
- **A finished story stays finished** *(builder's call)*. Picking it again in Settings keeps it done (plain
  presents), and its row offers **"Start again"**. That restarts the story from the intro with an empty
  collection; it asks the parent to confirm first.
- **The parent area's "Reset" for a child also resets their stories** *(builder's call)*. It is a deliberate
  "start this child over", and it already clears everything else. "Delete" removes them with the child as
  today. Nothing else ever removes story progress.

### What the child sees

**A story scene** is a full-screen picture that plays over the path:
- a painted background with layered, separately painted characters, animated in code;
- the narration, spoken with the device voice (`Speech.say`, as today) and shown as one or two short lines at
  the bottom, for parents reading along;
- at most about 15 seconds. Tap anywhere to continue; a small ✕ skips it.
- Never during a game.

**The child's own avatar is in the scenes** as its round portrait badge, the same as on the path, because the
avatar pictures are heads only.

```
+----------------------------+
|                         ✕  |
|   (painted background,     |
|    slow drift and zoom)    |
|                            |
|      (friend hops in,      |
|  (●)  bobs and waves)      |  ← (●) the child's avatar badge
|                            |
|   ✨ sparkles drifting ✨    |
| "Look! A little fox is     |
|  lost in the forest!"      |
|        tap to go on        |
+----------------------------+
```

**"My story" button** on the home map (a book picture, next to the existing top-bar buttons). It is shown
once the child has started any story, and stays even with "No story" picked. It opens the **story home** for
the active child *(builder's call)*:
- the active story first, with a small switcher (each story's picture) for the other stories the child has
  started or finished, so a finished collection can always be visited;
- the collection, made differently for each story:
  - Friends: the found friends standing together, unfound places shown as soft outlines;
  - Stars: the night sky with its star pictures, unfound ones faint;
  - Village: the village with its added pieces;
- a row of scene pictures that can be **watched again**: the intro, then every moment reached so far.

**On the path (Friends only, and only while Friends is the active story)** *(builder's call)*: found friends follow the avatar along the trail, each a few steps behind,
hopping when it hops. At most the last 4 friends are shown, so the trail stays clear.

### Parents

- **Settings tab** gets a "Story" section with one row per child: the child's name, then a choice of
  Friends / Stars / Village / No story, each with its picture. A row shows how far each story is (for example
  "Friends 4/10").
- The story is not in the progress reports: it is not training data.

## Goals

- Children look forward to the next present ("what's next?") and come back to see their collection.
- All three stories are equally finished: art, animation, text in Hebrew and English, device voice.
- Each picture appears as soon as the owner saves it; the game shows a stand-in before that (as with all art
  so far).

## Non-goals

- No change to the games, their levels, the adaptive difficulty or the reports.
- No recorded narration yet. The owner will add audio later; narration goes through one function, so it can
  be swapped for recorded clips without touching the scenes.
- No strategy game yet.
- No frame-by-frame animation and no video.

## Anti-goals (a failure even if it works)

- The story never blocks playing: no locks, nothing to unlock, no "you missed a day", no streaks.
- Nothing is scary, sad for long, or lost for good. A friend is "lost" only until it is found in the same scene.
- No reading needed: pictures and voice carry the story. The text line is extra.
- Hebrew speaks to the child in neutral forms (present plural or infinitive), as everywhere in the app.
- Scenes never appear during a game or interrupt a choice.

## Constraints

- Godot 4.7, static-typed GDScript, no `:=`. All text goes through `Loc.t()` with rows in
  `assets/i18n/strings.csv` (Hebrew first). Portrait 720×1280; must also look right at PC size (1600×900).
- Art comes from ChatGPT, made by the owner from a prompt file in the same format as `docs/art/art-prompts-v4-gaps.md`
  (what to attach, the grey block to paste, *Save as*).
  - Pictures with transparency must be real transparency (the checkerboard problem happened before).
  - ChatGPT keeps one character consistent across separate pictures only if the prompt attaches an earlier
    picture of it, so each character is made once and reused.
- **Saved data:**
  - Story progress lives in each child's saved data (`GameState._player_data[id]`, `user://save.json`).
  - Older saves must load without it and lose nothing.
  - Tests never touch the real save: they use the `ctg_art_test` custom user dir.

## Approaches considered

**How it is built:**
- **A. One shared story engine, with the three stories described as data.** *Chosen.* One scene player, one
  save format and one Settings picker. Each story is a data file listing its scenes; each story adds only a
  small collection view of its own. A 4th story later is mostly new data.
- B. Three separately coded stories. Simpler each, but the player, saving and switching would be written three
  times.

**How the pictures move:**
- **A. Layered pictures, animated in code.** *Chosen.* Each scene is a background plus separate transparent
  characters and props, animated in code: hop in, bob, wave, slow camera drift and zoom, falling sparkles,
  leaves or snow. ChatGPT is good at single pictures, so quality stays high and characters stay consistent.
- B. Frame-by-frame sprite sheets: ChatGPT can't keep a character consistent across frames.
- C. Video: ChatGPT can't make it, and it would make the app much bigger.

## Decided by the owner

- Option C: the stories first, the strategy game later as a chapter.
- All three stories are built; a parent chooses per child in Settings.
- Each story keeps its own progress.
- The proposals in "How a story moves" (above) were accepted.
- The device voice for now; recorded audio later, by the owner.
- Unique, high-quality pictures for every scene, animated as layers. The owner makes them with ChatGPT from
  a prompt file the builder writes.

## Story content (first draft; the builder may polish the wording)

Each line is one scene. The narration is one or two short spoken sentences.

**No story character is one of the 12 avatar animals** (dog, cat, rabbit, bear, lion, elephant, pig, cow,
whale, owl, butterfly, octopus), so the child's avatar is never confused with a character. The lists below
are the builder's proposal for the owner to check before the prompt file is written: each character is
drawn once and reused, so changing one later costs art time.

**The Lost Friends** (characters: 8 friends)
0. Intro: a balloon brings an invitation: a party on the moon! But the friends who were coming have wandered off.
1. A lamb is hiding in the tall flowers.
2. A fox cub is stuck behind fallen leaves.
3. A hedgehog rolled into a ball under a bush.
4. A turtle is waiting on the beach.
5. A crab is playing with seashells.
6. A penguin is sliding on the ice.
7. A seal is napping by the snowy sea.
8. A squirrel climbs aboard the rocket.
9. Everyone rides the rocket together.
10. Celebration: the party on the moon, with all 8 friends.

**The Star Seeds** (characters: the little star; 9 star pictures)
0. Intro: a little star tumbles down and its light scatters as glowing seeds.
1-9. Each finds one seed in a new place, and the seed rises and lights one star picture:

| # | Where the seed is | Star picture it lights |
|---|---|---|
| 1 | inside a tulip in the meadow | a flower |
| 2 | in a tree hollow | a songbird |
| 3 | in a seashell | a fish |
| 4 | in a snowdrift | a snowflake |
| 5 | behind a waterfall | a sailboat |
| 6 | in a ring of mushrooms | a snail |
| 7 | caught on a kite on a windy hill | a kite |
| 8 | in an ice cave | a deer |
| 9 | on top of a hill, under a rainbow | a giraffe |

10. Celebration: the whole sky shines, and the little star flies home.

**The Treehouse Village** (characters: 3 neighbours, a beaver, a duck and a frog, plus pieces)
0. Intro: an empty clearing with a big old tree: let's build a home!
1. The treehouse. 2. A rope bridge. 3. Lanterns. 4. A swing. 5. A beaver moves in.
6. A vegetable garden. 7. A duck moves in. 8. A little pond. 9. A frog moves in (to the pond).
10. Celebration: a lantern festival with everyone.

## Art (counts for the prompt file)

- **Scene backgrounds:** 11 per story, 33 in all. Each is one square picture, 2048×2048, shown "cover" on any
  screen, with everything important in the middle, so one picture serves phones and PCs. Calm enough for
  the text line at the bottom.
- **Characters and props:** separate transparent pictures, each made once and attached to later prompts so
  it stays the same:
  - Friends: 8 friends, each with a scene pose and a walking pose for the path; plus the balloon, the rocket
    and the moon party props.
  - Stars: the little star (3 poses), the seed, and 9 star pictures (glowing outline drawings).
  - Village: the 9 village pieces and 3 neighbours.
- **Story homes:** the Friends meeting place, the Stars night sky and the Village clearing.
- **Small pictures:** the "My story" book button and a picture for each story in Settings.
- The prompt file is split by story, so the owner can make one story at a time. Until a picture exists, the
  scene shows a stand-in: a soft gradient, and the Twemoji for each character. The story works end to end
  from the first day.

## Left to the builder

- Code structure and names: the story data format (for example a Resource per story), the scene player, the
  per-story collection views, and where the save fields live within the child's data.
- The animation presets and their exact timings: hop in, bob, wave, drift and zoom, particles.
- Exact layouts of the scene player, the story home and the Settings rows, within the sketches and rules above.
- The stand-ins used before the art exists.
- How the "My story" button fits the home map's top bar.
- The tests, and the docs to update: `docs/03-ux.md` (Adventure), `docs/05-data-model.md` and `docs/07-parent-dashboard.md`.
