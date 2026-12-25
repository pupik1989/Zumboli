class_name Juice
extends RefCounted
## Small, friendly motion for the child screens: buttons pop in when a screen opens, squash a little
## while pressed and spring back when let go; the next thing to tap breathes gently; the praise line
## bounces ("Nice try!" only sways: never a punishing shake); the "You did it!" panel springs in;
## screens change with a zoom and fade (the old screen grows and fades out going in, shrinks away
## going back; the new one fades in). Scale/rotation only (layout never moves), around the control's
## middle. The parent screens don't use this (apart from the neutral fade): they stay calm.
## Nothing here moves the pieces of a game while a trial is on: that would change the task.

const _POP_SECONDS: float = 0.35
const _POP_STAGGER: float = 0.06
const _PRESSED_SCALE: float = 0.92
const _BREATHE_SCALE: float = 1.04
const _BREATHE_SECONDS: float = 1.6
const _FADE_OUT_SECONDS: float = 0.18
const _FADE_IN_SECONDS: float = 0.3
const _FADE_COLOR: Color = Color(1.0, 0.97, 0.9)
## The old screen's picture grows to this going in, shrinks to _ZOOM_BACK going back, as it fades
## out to cream; then the new screen fades in from the cream.
const _ZOOM_IN: float = 1.5
const _ZOOM_BACK: float = 0.6
const _ZOOM_SECONDS: float = 0.34
## How long after a screen opens its unused pictures are let go (it has drawn by then).
const _RELEASE_AFTER_SECONDS: float = 1.0

## A screen change is under way. Taps can't start another (the fade blocks them), but a screen
## that sends itself on as it opens (a family with one game opens that game) asks during the
## change: that request waits here and runs before the fade lifts.
static var _changing: bool = false
static var _pending: String = ""


## Makes `control` grow in from small and see-through, `index` places later (one after another).
static func pop_in(control: Control, index: int = 0) -> void:
	_keep_pivot_centred(control)
	control.scale = Vector2(0.6, 0.6)
	control.modulate.a = 0.0
	var tween: Tween = control.create_tween().set_parallel(true)
	tween.tween_property(control, "scale", Vector2.ONE, _POP_SECONDS).set_delay(index * _POP_STAGGER) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "modulate:a", 1.0, _POP_SECONDS * 0.6).set_delay(index * _POP_STAGGER)


## Squash while pressed, spring back with a little bounce when let go.
static func press_bounce(button: BaseButton) -> void:
	if button.has_meta("juice_bounce"):
		return
	button.set_meta("juice_bounce", true)
	_keep_pivot_centred(button)
	button.button_down.connect(func() -> void:
		Sounds.tap()
		Juice._scale_to(button, Vector2(_PRESSED_SCALE, _PRESSED_SCALE), 0.08, Tween.TRANS_QUAD))
	button.button_up.connect(func() -> void:
		Juice._scale_to(button, Vector2.ONE, 0.3, Tween.TRANS_BACK))


## How long a bounce() lasts: long enough for it to settle (Bounce settles in about 1.3 s).
const _BOUNCE_SECONDS: float = 1.6


## Ends a bounce at once and forgets where the control stood (it is getting a new place).
static func stop_bounce(control: Control) -> void:
	if not control.has_meta("juice_bounce_base"):
		return
	_kill(control, "juice_bounce_jump")
	control.remove_meta("juice_bounce_base")
	control.scale = Vector2.ONE


## A monster's happy jump with real physics (Bounce): up `peak` pixels, down with a squash, lower
## bounces, then it stands exactly where it was. Feet stay on the ground while it squashes. Only the
## top and bottom edges move: in Hebrew (right to left) writing `position` would mirror it sideways.
static func bounce(control: Control, peak: float) -> void:
	if not _can_animate(control):
		return
	_keep_pivot_centred(control)
	_kill(control, "juice_bounce_jump")
	var base: Vector2 = control.get_meta("juice_bounce_base", Vector2(control.offset_top, control.offset_bottom))
	control.set_meta("juice_bounce_base", base)
	var jump: Bounce = Bounce.new()
	jump.launch()
	var clock: Array[float] = [0.0]
	var tween: Tween = control.create_tween()
	control.set_meta("juice_bounce_jump", tween)
	var move: Callable = func(seconds: float) -> void:
		jump.step(seconds - clock[0])
		clock[0] = seconds
		var shape: Vector2 = jump.scale()
		control.scale = shape
		var up: float = jump.height * peak - control.size.y * (1.0 - shape.y) * 0.5
		control.offset_top = base.x - up
		control.offset_bottom = base.y - up
	tween.tween_method(move, 0.0, _BOUNCE_SECONDS, _BOUNCE_SECONDS)
	tween.tween_callback(func() -> void:
		control.offset_top = base.x
		control.offset_bottom = base.y
		control.scale = Vector2.ONE
		control.remove_meta("juice_bounce_base"))


## A quick happy hop (e.g. when something is chosen).
static func hop(control: Control) -> void:
	_keep_pivot_centred(control)
	var tween: Tween = control.create_tween()
	tween.tween_property(control, "scale", Vector2(1.12, 0.9), 0.08)
	tween.tween_property(control, "scale", Vector2(0.95, 1.08), 0.1)
	tween.tween_property(control, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## "Yes!": a bigger happy bounce with a tiny tilt (for the praise line).
static func praise(control: Control) -> void:
	if not _can_animate(control):
		return
	_keep_pivot_centred(control)
	_kill(control, "juice_feedback")
	var tween: Tween = control.create_tween()
	control.set_meta("juice_feedback", tween)
	tween.tween_property(control, "scale", Vector2(1.18, 1.18), 0.1).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(control, "rotation", 0.05, 0.1)
	tween.tween_property(control, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(control, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)


## A right answer: a big star pops up in the middle of `parent`, wiggles, then floats up and fades
## (a picture instead of "Great job!", for children who can't read yet). Frees itself.
static func star_pop(parent: Control) -> void:
	if not _can_animate(parent):
		return
	var tex: Texture2D = AvatarView.texture_for("2b50")
	if tex == null:
		return
	var star: TextureRect = TextureRect.new()
	star.texture = tex
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side: float = clampf(minf(parent.size.x, parent.size.y) * 0.3, 120.0, 260.0)
	star.set_anchors_preset(Control.PRESET_CENTER)
	star.offset_left = -side / 2.0
	star.offset_right = side / 2.0
	star.offset_top = -side / 2.0
	star.offset_bottom = side / 2.0
	star.pivot_offset = Vector2(side, side) / 2.0
	star.scale = Vector2(0.2, 0.2)
	star.rotation = -0.4
	parent.add_child(star)
	var tween: Tween = star.create_tween()
	tween.tween_property(star, "scale", Vector2(1.15, 1.15), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(star, "rotation", 0.12, 0.22)
	tween.tween_property(star, "scale", Vector2.ONE, 0.12)
	tween.parallel().tween_property(star, "rotation", 0.0, 0.12)
	tween.tween_interval(0.25)
	tween.tween_property(star, "offset_top", -side, 0.4).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(star, "offset_bottom", 0.0, 0.4).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(star, "modulate:a", 0.0, 0.4)
	tween.tween_callback(star.queue_free)


## "Nice try!": a slow, soft sway from side to side (not a shake: no punishment).
static func sway(control: Control) -> void:
	if not _can_animate(control):
		return
	_keep_pivot_centred(control)
	_kill(control, "juice_feedback")
	control.scale = Vector2.ONE
	var tween: Tween = control.create_tween()
	control.set_meta("juice_feedback", tween)
	for angle: float in [0.06, -0.05, 0.03, 0.0]:
		tween.tween_property(control, "rotation", angle, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## The "You did it!" panel: the shade fades in, the panel springs up, then its buttons pop in one
## after another. Call right after showing it.
static func panel_in(panel: Control, shade: CanvasItem, buttons: Array[Control]) -> void:
	if not _can_animate(panel):
		return
	if shade != null:
		shade.modulate.a = 0.0
		shade.create_tween().tween_property(shade, "modulate:a", 1.0, 0.25)
	_keep_pivot_centred(panel)
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 0.0
	var tween: Tween = panel.create_tween().set_parallel(true)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.4).set_delay(0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.2).set_delay(0.08)
	for i: int in buttons.size():
		if buttons[i] != null:
			pop_in(buttons[i], 4 + i)


## The games' "You did it!" screen (Summary > Shade, Center > Panel > VBox > label + buttons), just
## shown: everything springs in, then Play again breathes.
static func summary_in(summary: Control, label: Control, play_again: Button, home: Button) -> void:
	if not _can_animate(summary) or play_again == null:
		return
	var shade: CanvasItem = summary.get_child(0) as CanvasItem if summary.get_child_count() > 0 else null
	var panel: Control = play_again.get_parent().get_parent() as Control
	var googi: Control = play_again.get_parent().get_node_or_null("Googi") as Control
	panel_in(panel, shade, [googi, label, play_again, home] as Array[Control])
	breathe(play_again, 1.0)
	if googi != null:
		# Googi cheers: a bouncy jump once it has popped in, then again once it has settled.
		var tween: Tween = googi.create_tween()
		for i: int in 2:
			tween.tween_interval(0.5 if i == 0 else _BOUNCE_SECONDS)
			tween.tween_callback(func() -> void: Juice.bounce(googi, googi.size.y * 0.35))


## The thing to tap next "breathes": a slow, very small grow and shrink, over and over. Starts after
## `delay` seconds (e.g. once its pop-in is over); stops when pressed, hidden or gone.
static func breathe(control: Control, delay: float = 0.0) -> void:
	if not _can_animate(control) or control.has_meta("juice_breathe"):
		return
	control.set_meta("juice_breathe", true)
	if not control.has_meta("juice_breathe_hooks"):
		control.set_meta("juice_breathe_hooks", true)
		control.visibility_changed.connect(func() -> void:
			if not control.is_visible_in_tree():
				Juice.stop_breathe(control))
		if control is BaseButton:
			(control as BaseButton).button_down.connect(Juice.stop_breathe.bind(control))
	if delay <= 0.0:
		_start_breathe(control)
		return
	var wait: Tween = control.create_tween()
	control.set_meta("juice_breathe_tween", wait)
	wait.tween_interval(delay)
	wait.tween_callback(Juice._start_breathe.bind(control))


## Stops a breathe() and puts the control back to its normal size.
static func stop_breathe(control: Control) -> void:
	if not is_instance_valid(control) or not control.has_meta("juice_breathe"):
		return
	control.remove_meta("juice_breathe")
	_kill(control, "juice_breathe_tween")
	control.scale = Vector2.ONE


static func _start_breathe(control: Control) -> void:
	if not _can_animate(control) or not control.has_meta("juice_breathe"):
		return
	_keep_pivot_centred(control)
	var half: float = _BREATHE_SECONDS / 2.0
	var tween: Tween = control.create_tween().set_loops()
	control.set_meta("juice_breathe_tween", tween)
	tween.tween_property(control, "scale", Vector2(_BREATHE_SCALE, _BREATHE_SCALE), half) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Goes to another screen with a zoom and a fade (instead of a hard cut): a picture of the old
## screen is laid over everything, then grows (`zoom_in`, going deeper) or shrinks (going back)
## while it fades out to cream; the new screen opens under the cream and fades in. Only the picture
## moves: the new screen's own layout is never scaled. Where the picture can't be taken it just
## fades through cream. The cover lives on the root, so it outlasts the old screen; it blocks taps
## while it is on. The new screen and its pictures (PagePictures) load in the background meanwhile;
## when that takes a while, the app's star shows on the cream (LoadingStar). A moment after the screen
## opens, pictures nothing uses any more are let go (Art.release_unused).
static func change_scene(from: Node, path: String, zoom_in: bool = true) -> void:
	if from == null or not from.is_inside_tree():
		return
	var tree: SceneTree = from.get_tree()
	if _changing:
		_pending = path
		return
	_changing = true
	_pending = ""
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	var snapshot: Texture2D = _snapshot(tree)
	# The cream the old screen fades out to and the new one fades in from.
	var veil: ColorRect = ColorRect.new()
	veil.color = _FADE_COLOR
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(veil)
	var star: LoadingStar = LoadingStar.create()
	if star != null:
		veil.add_child(star)
	var picture: TextureRect = null
	if snapshot != null:
		# Covers the cream exactly at first, so nothing jumps.
		picture = TextureRect.new()
		picture.texture = snapshot
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_SCALE
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.add_child(picture)
	else:
		veil.modulate.a = 0.0
	tree.root.add_child(layer)
	var loading: bool = _load_behind(path)
	Sounds.whoosh()
	var fade_out: Tween = layer.create_tween()
	if picture != null:
		picture.pivot_offset = tree.root.get_visible_rect().size / 2.0
		var target: float = _ZOOM_IN if zoom_in else _ZOOM_BACK
		fade_out.set_parallel(true)
		fade_out.tween_property(picture, "scale", Vector2(target, target), _ZOOM_SECONDS) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		fade_out.tween_property(picture, "modulate:a", 0.0, _ZOOM_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		fade_out.tween_property(veil, "modulate:a", 1.0, _FADE_OUT_SECONDS).set_trans(Tween.TRANS_SINE)
	await fade_out.finished
	if picture != null:
		picture.queue_free()
	var error: Error = await _swap_scene(tree, path, loading, star)
	# The new screen sent itself on (e.g. straight into a family's only game): go there too, still
	# under the cover.
	var hops: int = 0
	while error == OK and not _pending.is_empty() and hops < 4:
		var next: String = _pending
		_pending = ""
		hops += 1
		error = await _swap_scene(tree, next, _load_behind(next), star)
	_pending = ""
	_changing = false
	if error != OK:
		layer.queue_free()
		return
	var fade_in: Tween = layer.create_tween()
	fade_in.tween_property(veil, "modulate:a", 0.0, _FADE_IN_SECONDS).set_trans(Tween.TRANS_SINE)
	fade_in.tween_callback(layer.queue_free)
	tree.create_timer(_RELEASE_AFTER_SECONDS).timeout.connect(_tidy_pictures)


## Lets go of the pictures nothing uses any more. Not while another change is on its way: it would
## drop the pictures being loaded for it, and that change tidies up itself.
static func _tidy_pictures() -> void:
	if not _changing:
		Art.release_unused()


## A still picture of what is on screen now, or null where none can be read (e.g. headless).
static func _snapshot(tree: SceneTree) -> Texture2D:
	if DisplayServer.get_name() == "headless":
		return null
	var image: Image = tree.root.get_texture().get_image()
	if image == null or image.is_empty():
		return null
	return ImageTexture.create_from_image(image)


## True from the start of a screen change until the new screen fades in.
static func is_changing() -> bool:
	return _changing


## Starts loading a screen and its pictures in the background. False when the screen can't be loaded so
## (in browsers, without threads: _swap_scene then loads it, and its pictures a few in each frame).
static func _load_behind(path: String) -> bool:
	var loading: bool = Art.threads and ResourceLoader.load_threaded_request(path) == OK
	Art.load_ahead(PagePictures.for_page(path))
	return loading


## Waits for `path` (loaded in the background if `loading`) and its pictures, with the star showing if
## that takes a while (and seen long enough before the screen opens, so no game starts behind it), and
## shows it; then gives the new screen two frames to settle (its _ready may ask
## for another change: see _pending).
static func _swap_scene(tree: SceneTree, path: String, loading: bool, star: LoadingStar) -> Error:
	if star != null:
		star.waiting = true
	while not Art.load_ahead_ready() or (loading
			and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS):
		await tree.process_frame
	if star != null:
		star.waiting = false
		await star.settle()
	var scene: PackedScene = null
	if loading:
		scene = ResourceLoader.load_threaded_get(path) as PackedScene
	elif ResourceLoader.exists(path):
		# In a frame of its own, so loading and opening don't add up to one long stop.
		scene = load(path) as PackedScene
		await tree.process_frame
	Art.begin_screen()
	var error: Error = tree.change_scene_to_packed(scene) if scene != null else tree.change_scene_to_file(path)
	await tree.process_frame
	await tree.process_frame
	return error


static func _can_animate(control: Control) -> bool:
	return is_instance_valid(control) and control.is_inside_tree()


static func _kill(control: Control, key: String) -> void:
	if not control.has_meta(key):
		return
	var old: Variant = control.get_meta(key)
	if old is Tween and (old as Tween).is_valid():
		(old as Tween).kill()


static func _scale_to(control: Control, target: Vector2, seconds: float, trans: Tween.TransitionType) -> void:
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	var tween: Tween = control.create_tween()
	tween.tween_property(control, "scale", target, seconds).set_trans(trans).set_ease(Tween.EASE_OUT)


## Scaling happens around the middle, also after the container resizes the control.
static func _keep_pivot_centred(control: Control) -> void:
	control.pivot_offset = control.size / 2.0
	if not control.has_meta("juice_pivot"):
		control.set_meta("juice_pivot", true)
		control.resized.connect(func() -> void: control.pivot_offset = control.size / 2.0)
