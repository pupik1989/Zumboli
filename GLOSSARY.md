# Cognitive training game

A Hebrew-first game app for young children: short mini-games that practise thinking skills, adapt their difficulty to the child, and report progress to a parent.

## Playing a game

**Session**:
One play-through of one game by one child, from the opening demo to the saved result.
_Avoid_: run, play, game (when you mean one play-through)

**Opening demo**:
The short guided example shown before counted play, the first time a child meets a game. It is never scored or timed.
_Avoid_: tutorial, intro

**Counted play**:
The part of a session that is scored, timed and used for difficulty; it starts once any opening demo is over.

**Trial**:
One thing the child answers or reacts to (one tap, one sort, one sequence repeated back). Only trials in counted play count.

**Wrong try**:
An answer that doesn't fit, after which the child may try again within the same trial.
_Avoid_: miss, mistake (a mistake is what the parent area reports)

**Settled**:
A trial whose result is fixed, from the finishing tap onward; nothing the child does after it changes the result.

**Hint**:
Help the game gives by itself during a trial, such as making the answer glow. Pressing "?" is asking for help, not a hint.

**Round**:
A small group of trials the game judges together, with a short break or progress step after it.

**Block**:
In a trial-stream game, the fixed number of trials judged together for difficulty; the stream's equivalent of a round.

**Session length**:
How many rounds or trials make a full session. It is shortened for younger age groups but never below the game's minimum.

**Stopped early**:
A session the child left part-way (Home, closing the app) after at least one counted trial; it is saved but not marked finished.
_Avoid_: abandoned, incomplete

## Kinds of game

**Round game**:
A game whose counted play is a fixed number of rounds, judged one round at a time.

**Trial-stream game**:
A game whose counted play is a continuous stream of timed targets (lights, stars), judged in blocks.

## Difficulty

**Level**:
A game's current difficulty step for a child; it moves up or down between rounds or blocks and is remembered for next time.

**Age group**:
The child's age band, which sets the pace and shortens the session length.

## Children

**Profile**:
Who a child is: name, age, age group and picture. A parent sets it; play never changes it.
_Avoid_: player data, account

**Progress**:
Everything the game remembers about one child's play: levels, session results, ability estimates, the Adventure path, picture stories and which demos they have seen. Starting a child over clears their progress and keeps their profile.
_Avoid_: player data, save (the save file holds every child's profile and progress)

## Adventure

**Adventure path**:
A child's own endless trail of stops, one game per stop, walked one stop at a time. Each child's order of games is their own.
_Avoid_: map (the map is the screen that shows the path), journey

**Stop**:
One place on the Adventure path, with the game played there. The child always stands on exactly one stop: the current stop.

**Stop state**:
How a stop stands for the child right now, one of five:
- **Played**: finished by playing its game.
- **Skipped**: passed without playing (the child pressed Skip).
- **Current**: the stop the child stands on.
- **Coming up**: one of the next two stops; its game already shows, faintly.
- **Locked**: any stop further ahead.

**Land**:
A stretch of ten stops with its own scenery (Meadow, Forest, Beach, Snow…); the lands follow one another in a fixed order and then start again.

**Page**:
One painted picture of the Adventure path, covering a few stops, with small living things moving over it (smoke, birds, snow).

**Small path**:
The small picture of a child's Adventure path that a parent sees in the Progress panel: a few stops around the current one, only to look at.
_Avoid_: compact path, mini map

**Treasure**:
A chest on every fifth stop; it opens once the child has passed that stop, and gives a sticker.

**Sticker book**:
The picture where a child puts the stickers from their treasures, anywhere they like. It never shows stickers still to be found.
_Avoid_: collection (that was the picture stories')

**Focus**:
A parent's request for more of one game on a child's Adventure path. It applies from the stop after the current one; stops already shown keep their games.

## Parent area

**Went well**:
The share of a session's trials the child got right, counting both correct answers and taps correctly held back. It describes practice, never ability.
_Avoid_: score, accuracy

**Level now**:
A game's current level as a parent sees it: the level the child last reached in that game (the saved level), never below 1.

**Child report**:
Everything the Progress panel tells a parent about one child: totals, each game's level now and recent sessions, this week, the session history and the Adventure path.
_Avoid_: stats, dashboard data
