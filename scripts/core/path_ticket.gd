class_name PathTicket
extends RefCounted
## The Adventure path stop a game is played for: made by GameState.start_current_stop(), carried by
## the MiniGame (path_ticket) into GameState.record_session(). A finished run of `game_id` by
## `player_id` while they still stand on `step` moves them on; anything else changes nothing.

var player_id: String = ""
var step: int = -1
var game_id: String = ""
