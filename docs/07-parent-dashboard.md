# 07 – Parent dashboard

Progress information for parents that is easy to understand.

**Status:** Built (first version), in `scenes/parent/`. Opened from the main menu by holding "Parents" for 3 seconds. Camera controls wait for the camera.

## What's built

**Picture first (December 2026).** Parents found the pages too wordy, so the main facts are shown as graphics and the long text is folded away:
- Progress opens with the child's picture and three big numbers (games played, minutes, stops finished).
- The progress numbers on the Progress page (totals, games, levels, this week, history and the focus choices) come from one `ChildReport` (`scripts/analytics/child_report.gd`), built once per page; the path card's "stops this week" and the focus picker's "one more stop in every N stops" are still worked out in the panel.
- *This week* has three numbers (games, days played out of 7, minutes), a bar per day for the last 7 days (`DayChart`, today in gold), and a bar per area/family (`MeterBar`, minutes this week). The going-well and practice lines come with the game's picture, and there are at most 4 practice lines.
- *Games* has one row per game played (picture, name, the last 10 games as small bars, the level now, with ▲ when it went up). Tapping a row opens a `LevelTrack` (a dot per level, the age range as a band, a ring where the child started, and the level now in gold) and "About this game". Games not played yet are dimmed pictures.
- *Adventure path* has three numbers (stop now, stops this week, treasures) and the trail picture. "More of one game" and *Session history* open on tap.
- On the Games tab, "How the games fit" is folded. Each game card shows its skills (✓), the child's `LevelTrack` and two short lines; the long texts sit under "Read more".
- The charts read right to left in Hebrew. Wording rules are unchanged: practice, never ability.

The details below are what each part contains.

**Progress** (per child; pick the child by picture at the top):
- Name and age, total practice sessions, time played, last played date.
- **This week** (the last 7 days, in plain words; `scripts/analytics/weekly_summary.gd`, from the [Matific review](matific-review.md), suggestion 3). It answers five questions:
  - *How much:* "8 sessions · on 3 days · 24 min" (sessions stopped early count too), or "No games in the last 7 days."
  - *What was practised:* each game's skill.
  - *Going well:* a game whose level went up over **2 or more full sessions** this week ("Space Focus: level 3 → 5 with practice"). One session is never enough to say so. With nothing to report: "Keep playing: progress shows over several sessions."
  - *Worth more practice:* the most common kind of mistake in a game when it happened **3 or more times** this week, at most 2 lines, from the saved `errorTypes` (for example "Animal Sorting: Sometimes put sea animals with flying animals", "Memory Challenge: Keeping the order of the tiles (usually after 2 tiles)"). Also a level the game eased this week, "?" pressed 2 or more times in a game ("Watching the demo together can help"), and the game that gave the most hints by itself when it gave **5 or more** this week, from the saved `hintsShown` ("Needed 6 hints. Playing it together can help.").
  - *Try next:* a game not played this week (never played first, then the one played longest ago); if all were played, the game with the top practice line; otherwise the one played least. Ties go to the menu order. It comes with the game's idea for home.
  - A footnote: "Based on play in this app only. It shows practice, not ability."
- **Adventure path:** which stop the child is at and in which land ("At stop 13, in the Forest · 12 stops finished"), stops in the last 7 days, treasures found, the date of the last finished stop, how many games were played on the path vs. in free play, and a small picture of the trail around the current stop with the child's picture on it.
  - **More of one game** (from the [Matific review](matific-review.md), suggestion 4): six buttons, "Off: every game equally" and one per game. A chosen game comes twice in every 6 stops (the others once, never the same game twice in a row), starting after the stop the child is at now; the stop on screen and the finished stops keep their games. A line under the buttons says what is on ("Now: more Memory Challenge on the path."). Off by default; the choice is saved per child and only changes the path, not Free play.
- Per game: what it practises, sessions and time, the current level and how it changed ("Level 8 now · moved up from 3 with practice", or "the game made it easier … to keep it fun"), and a bar chart of the last 10 sessions showing the share of good responses (right taps plus correctly held-back taps, out of all trials), newest in gold.
- Games not played yet say so.
- **Session history** at the bottom: every session across all games, newest first, 10 at a time ("Show 10 more"). Games the child left part-way are listed too, marked "stopped early". They count in sessions and time played, but the bar chart and "Latest full session" use only finished sessions, so a short visit doesn't look like a bad result. A game only ever left early says "No full session yet". Each row shows the game, date and time, how long it took, the level (and its change, "Level 3 → 4"), how many trials went well ("18 of 24 went well (75%)"), and where it was played ("Adventure path, stop 12", "free play", or "in a Play! session" for older records).

**Games:** opens with how the games fit the selected child: their age group (from the age, or chosen by a parent) and what it changes (pace, game length, comfortable range), and in plain words how the app learns a comfortable level per game. Then one card per game: what it practises (each skill with a one-line explanation), why it helps in everyday life, how it is played, what gets harder, signs of progress, ideas for home, and "For <child>": the group's level range (and levels opened by strong play), the comfortable level, where the next game starts and why, and how long a game is. Each game card in Progress has an **About this game** button that opens this tab at that game, and Progress also shows the comfortable level and next start. Texts live in `scripts/core/game_guide.gd`.

**Children:** add a child (name or nickname, age 4–8 or not set, age group: from the age or Little / Middle / Big, animal picture; pictures used by another child are dimmed), edit, delete one child, and delete all data. Every delete asks for confirmation in place first.

**Stories:** there is no Story card any more. The picture stories are played in the Quest (Adventures), where each story's progress shows on its card; a finished story starts again by holding "Again" on its card. The Games tab lists Quest and Garden Row with their guides like every other game.

**About:** the app's **language** (עברית / English, each named in itself; Hebrew is the default), what the app is (a practice tool, not a medical or diagnostic tool), privacy in plain words (what is stored, nothing leaves the device), and credits: Twemoji (CC-BY 4.0, with links), the Rubik font (SIL OFL 1.1) and the Godot Engine licence text.

## Initial feature list (from the plan)

## Initial features

- Total completed sessions
- Time spent playing
- Games completed
- Accuracy trends
- Difficulty progression (from the adaptation log)
- Performance history
- Camera availability and data quality
- Controls: turn the camera on or off, delete player data

The dashboard sits behind a parent gate; see [UX](03-ux.md).

## Labels to avoid

Never show labels such as:
- ADHD score
- Attention disorder probability
- Brain performance score

The application is an educational training tool, not a diagnostic system. Wording should describe practice and progress ("remembered longer sequences this week"), never ability or condition.
