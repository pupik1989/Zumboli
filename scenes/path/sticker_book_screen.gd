extends Control
## "My stickers": the picture where a child puts the stickers their treasures gave (StickerBook), each
## anywhere they like; it stays there. Opened from the Adventure path, and Home goes back to it. Stickers
## the book hasn't shown yet land one after another. No empty places and no count: it never shows what
## is missing. After a full picture a new one starts, and a round arrow turns the page.

const _PATH_SCENE: String = "res://scenes/path/path_map.tscn"
## The picture's shape and a sticker's size as a part of its width.
const _PICTURE_ASPECT: float = 9.0 / 16.0
const _STICKER: float = 0.25
const _LAND_EVERY: float = 0.28
const _HINT_FLAG: String = "stickers.hint-seen"

var _book: Dictionary = {}
var _found: int = 0
var _page: int = 0
var _around: SoftBackdrop
var _board: Control
var _picture: TextureRect
var _tones: ToneBank = ToneBank.new()
var _fx_player: AudioStreamPlayer


func _ready() -> void:
	_fx_player = AudioStreamPlayer.new()
	add_child(_fx_player)
	_book = GameState.sticker_book()
	_found = GameState.stickers_found()
	_build()
	_show_page(StickerBook.pages(_found) - 1)
	resized.connect(_layout)
	GameState.see_stickers()
	if _found > 0 and not GameState.has_flag(_HINT_FLAG):
		GameState.set_flag(_HINT_FLAG)
		Speech.say(Loc.t("You can move the stickers!"))


func page() -> int:
	return _page


func views() -> Array[StickerView]:
	var out: Array[StickerView] = []
	for child: Node in _board.get_children():
		if child is StickerView and not child.is_queued_for_deletion():
			out.append(child as StickerView)
	return out


func _build() -> void:
	_board = Control.new()
	_board.name = "Board"
	_board.layout_direction = Control.LAYOUT_DIRECTION_LTR
	_board.clip_contents = true
	add_child(_board)
	_picture = TextureRect.new()
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(_picture)
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Paler, so the stickers are what the child looks at.
	var veil: ColorRect = ColorRect.new()
	veil.color = Color(AppTheme.CREAM, 0.34)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin: MarginContainer = MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["margin_left", "margin_top", "margin_right"]:
		margin.add_theme_constant_override(side, 24)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(bar)
	var home: Button = BigButton.home()
	BigButton.dress_flat_round(home, "home", AppTheme.INK)
	home.pressed.connect(_go_back)
	bar.add_child(home)
	bar.add_child(_title())
	if StickerBook.pages(_found) > 1:
		var turn: Button = Button.new()
		turn.name = "Turn"
		turn.text = Loc.t("Next picture")
		BigButton.dress_flat_round(turn, "turn", AppTheme.INK)
		turn.pressed.connect(_turn_page)
		bar.add_child(turn)
	else:
		var balance: Control = Control.new()
		balance.custom_minimum_size = Vector2(96, 96)
		balance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(balance)


func _title() -> Label:
	var title: Label = Label.new()
	title.text = Loc.t("My stickers")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", AppTheme.INK)
	title.add_theme_constant_override("outline_size", 0)
	var tag: StyleBoxFlat = StyleBoxFlat.new()
	tag.bg_color = AppTheme.CREAM
	tag.set_corner_radius_all(40)
	tag.content_margin_left = 36
	tag.content_margin_right = 36
	tag.content_margin_top = 8
	tag.content_margin_bottom = 8
	title.add_theme_stylebox_override("normal", tag)
	return title


func _show_page(page_no: int) -> void:
	_page = page_no
	for view: StickerView in views():
		view.queue_free()
	var path: String = StickerBook.picture_path(page_no)
	_picture.texture = Art.texture(path)
	# Beside the picture on a screen of another shape: its own soft, still copy.
	if _around != null:
		_around.queue_free()
	_around = SoftBackdrop.new()
	_around.art_path = path
	_around.soft = true
	add_child(_around)
	move_child(_around, 0)
	_around.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var landed: int = 0
	for n: int in StickerBook.on_page(_book, _found, page_no):
		var view: StickerView = StickerView.new(n, 100.0)
		view.movable = true
		view.picked_up.connect(_on_picked_up)
		view.put_down.connect(_on_put_down)
		_board.add_child(view)
		if n >= int(_book["seen"]):
			view.land(0.35 + _LAND_EVERY * landed)
			landed += 1
	_layout()
	if landed > 0:
		get_tree().create_timer(0.45).timeout.connect(_play.bind(_tones.sparkle()))


## The whole picture as big as fits, in the middle; the stickers keep their places on it.
func _layout() -> void:
	var width: float = minf(size.x, size.y * _PICTURE_ASPECT)
	_board.size = Vector2(width, width / _PICTURE_ASPECT)
	_board.position = (size - _board.size) / 2.0
	for view: StickerView in views():
		view.set_side(width * _STICKER)
		if not view.is_held():
			view.move_middle_to(StickerBook.place_of(_book, view.n) * _board.size)


func _on_picked_up(view: StickerView) -> void:
	_board.move_child(view, -1)
	_play(_tones.pop())


func _on_put_down(view: StickerView) -> void:
	StickerBook.place(_book, view.n, view.middle() / _board.size)
	GameState.place_sticker(view.n, StickerBook.place_of(_book, view.n))
	# Dropped over the edge or under the buttons: it slides back into the picture.
	var target: Vector2 = StickerBook.place_of(_book, view.n) * _board.size - view.size / 2.0
	view.create_tween().tween_property(view, "position", target, 0.15).set_trans(Tween.TRANS_SINE)


func _turn_page() -> void:
	_book["seen"] = _found
	_show_page((_page + 1) % StickerBook.pages(_found))


func _play(stream: AudioStreamWAV) -> void:
	_fx_player.stream = stream
	_fx_player.play()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back.call_deferred()


func _go_back() -> void:
	Juice.change_scene(self, _PATH_SCENE, false)
