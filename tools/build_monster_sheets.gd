extends SceneTree
## Packs a monster's cut-out animation frames into its sprite sheets (assets/art/guide/anim/, played by
## MonsterClips). All its clips share one square window, so it keeps its size and place between them.
## The frames come from an OpenArt clip: tools/build_monster_frame.gd makes the start picture, ffmpeg takes
## 12 frames a second, tools/cut_out_subject.swift cuts the monster out.
## Run: godot --headless --script tools/build_monster_sheets.gd
##   env IN: folder with <monster>_<clip>/001.png...; OUT: folder for the sheets; MONSTER: its name;
##   PICK: JSON, the frames of each clip as [from, to] runs (backwards when from > to), e.g.
##   {"waiting": [[2, 60]], "happy": [[39, 55]], "puzzled": [[57, 40], [41, 57]]}
##   CELL: a frame's side in the sheet (default 256)

const _COLUMNS: int = 7
const _MARGIN: float = 0.02
const _QUALITY: float = 0.92

var _cell: int = int(OS.get_environment("CELL")) if OS.has_environment("CELL") else 256


func _init() -> void:
	var folder: String = OS.get_environment("IN")
	var monster: String = OS.get_environment("MONSTER")
	var picks: Dictionary = JSON.parse_string(OS.get_environment("PICK"))
	var clips: Dictionary[String, Array] = {}
	var loaded: Dictionary[String, Image] = {}
	var used: Rect2i = Rect2i()
	for clip: String in picks:
		var names: Array[String] = []
		for run: Array in picks[clip]:
			var from: int = int(run[0])
			var to: int = int(run[1])
			var step: int = 1 if to >= from else -1
			for i: int in range(from, to + step, step):
				names.append("%s/%s_%s/%03d.png" % [folder, monster, clip, i])
		clips[clip] = names
		for path: String in names:
			if loaded.has(path):
				continue
			var image: Image = Image.load_from_file(path)
			if image == null:
				push_error("no " + path)
				quit(1)
				return
			image.convert(Image.FORMAT_RGBA8)
			loaded[path] = image
			var box: Rect2i = image.get_used_rect()
			used = box if used.size == Vector2i.ZERO else used.merge(box)
	# A square around everything it does, its feet at the bottom.
	var side: int = int(maxi(used.size.x, used.size.y) * (1.0 + 2.0 * _MARGIN))
	var corner: Vector2i = Vector2i(used.get_center().x - side / 2, used.end.y + int(side * _MARGIN) - side)
	var counts: Dictionary[String, int] = {}
	for clip: String in clips:
		var names: Array = clips[clip]
		counts[clip] = names.size()
		var sheet: Image = Image.create(_COLUMNS * _cell, ceili(float(names.size()) / _COLUMNS) * _cell, false, Image.FORMAT_RGBA8)
		for i: int in names.size():
			var cell: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
			cell.blit_rect(loaded[names[i]], Rect2i(corner, Vector2i(side, side)).intersection(Rect2i(Vector2i.ZERO, loaded[names[i]].get_size())),
				(-corner).max(Vector2i.ZERO))
			cell.resize(_cell, _cell, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(cell, Rect2i(0, 0, _cell, _cell), Vector2i(i % _COLUMNS, i / _COLUMNS) * _cell)
		sheet.save_webp("%s/%s_%s.webp" % [OS.get_environment("OUT"), monster, clip], true, _QUALITY)
	print("FRAMES \"%s\": %s,  window %d" % [monster, JSON.stringify(counts), side])
	quit()
