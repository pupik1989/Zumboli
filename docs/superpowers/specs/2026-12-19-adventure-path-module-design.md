# Adventure path module: design

**Why:** a child's path is a raw saved Dictionary (`step`, `seed`, `stops`, `focus`, `familiesFrom`, `skip`)
whose meaning is spread over GameState, PathMap, PathView (6-argument `setup`) and ProgressPanel (two
copies of the same unpacking, its own "this week" loop). The "running stop" (`begin_path_stop` /
`end_path_stop` + three private vars read inside `record_session`) is a hidden ordering rule.

**Shape (chosen: pure core + small command set, "B + C"):**

1. `AdventurePath` (static, no state, no scene tree): every rule about a path Dictionary.
   - `empty(path_seed)`, `game_at(path, step, group)`, `view(path, group) -> PathSnapshot`,
     `finish(path, step, game_id, started_at, now) -> bool`, `skip(path, step, group, now) -> bool`,
     `set_focus(path, game_id) -> bool`, `focus(path) -> String`.
   - Changes are made in place on the Dictionary and return whether anything changed (tests and
     GameState keep their references to the saved Dictionary).
2. `PathSnapshot`: read-only picture of one child's path for screens: `path_seed`, `current`,
   `game_at(step)`, `is_skipped(step)`, `stops_since(iso)`.
3. `PathTicket` (`player_id`, `step`, `game_id`): made by `GameState.start_current_stop()`, held by the
   MiniGame, passed to `record_session`. Replaces `begin/end_path_stop` and the `_path_stop*` vars.
4. GameState keeps saving: `adventure_view(player_id = "")`, `start_current_stop()`,
   `skip_current_stop()`, `set_path_focus()`, `path_focus()` call the core, then `save_data()`.

**Rules the core owns (unchanged behaviour):**
- A finished stop keeps the game it was played with (its saved `gameId`, if that game still exists in
  GameCatalog); other stops come from `PathPlanner.game_at`.
- Only a completed run of the current stop's game moves the child on; a run left part-way is tagged
  `pathStep` but keeps them on the stop. A re-save of the same run never moves them twice.
- Focus starts at `step + 1`; an unknown game id or the same focus is a no-op.
- Skip appends `{step, gameId, skipped: true, completedAt}` and moves on; only the current step.

**Out of scope:** PathView drawing/geometry split (candidate #4), settings split, storage adapters.
