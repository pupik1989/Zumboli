class_name MonsterClips
extends RefCounted
## A monster's drawn animations (assets/art/guide/anim/, made by tools/build_monster_sheets.gd): waiting
## (a calm loop), happy (a hop) and puzzled (a smiling "hmm"). `picture` always shows the current frame, so
## it goes wherever a still picture does; whoever shows it calls step() each frame. Every clip starts and
## ends in the same standing pose, so they follow each other smoothly.

const WAITING: String = "waiting"
const HAPPY: String = "happy"
const PUZZLED: String = "puzzled"

const _DIR: String = "res://assets/art/guide/anim/"
const _FPS: float = 12.0
## The sheets: square cells, this many in a row.
const _CELL: int = 256
const _COLUMNS: int = 7
## How many frames each clip has (printed by the tool that builds the sheets).
const FRAMES: Dictionary[String, Dictionary] = {
	"googi": {"waiting": 59, "happy": 19, "puzzled": 30},
	"zori": {"waiting": 59, "happy": 16, "puzzled": 34},
	"kisi": {"waiting": 59, "happy": 19, "puzzled": 30},
	"nuki": {"waiting": 59, "happy": 15, "puzzled": 31},
	"boni": {"waiting": 59, "happy": 22, "puzzled": 28},
	"trilli": {"waiting": 59, "happy": 17, "puzzled": 31},
}

var picture: AtlasTexture = AtlasTexture.new()
var playing: String = ""

var _sheets: Dictionary[String, Texture2D] = {}
var _counts: Dictionary = {}
var _time: float = 0.0
var _frame: int = -1


## The monster's animations ("googi", "kisi"...), waiting; null when it has none (then use its still picture).
static func of(monster: String) -> MonsterClips:
	if not FRAMES.has(monster):
		return null
	var clips: MonsterClips = MonsterClips.new()
	clips._counts = FRAMES[monster]
	for clip: String in clips._counts:
		var sheet: Texture2D = Art.texture(sheet_path(monster, clip))
		if sheet == null:
			return null
		clips._sheets[clip] = sheet
	clips.play(WAITING)
	return clips


static func sheet_path(monster: String, clip: String) -> String:
	return "%s%s_%s.webp" % [_DIR, monster, clip]


## Starts a clip from its first frame. Happy and puzzled play once, then it waits again. One already
## playing goes on (quick wrong tries don't make it twitch); a new happy one starts over.
func play(clip: String) -> void:
	if clip == playing and clip != HAPPY:
		return
	playing = clip
	_time = 0.0
	_frame = -1
	_show(0)


func step(delta: float) -> void:
	_time += delta
	var count: int = int(_counts[playing])
	var at: int = int(_time * _FPS)
	if at >= count and playing != WAITING:
		play(WAITING)
		return
	_show(at % count)


## How long a clip lasts, in seconds.
func length(clip: String) -> float:
	return float(int(_counts[clip])) / _FPS


func _show(frame: int) -> void:
	if frame == _frame:
		return
	_frame = frame
	picture.atlas = _sheets[playing]
	picture.region = Rect2(Vector2(frame % _COLUMNS, frame / _COLUMNS) * _CELL, Vector2(_CELL, _CELL))
