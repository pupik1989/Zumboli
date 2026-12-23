extends RefCounted
## The star on slow page changes (LoadingStar): a short wait never shows it, a longer one does and then
## for long enough to be seen; it never blocks taps, and its pictures are always ready.

var failures: Array[String] = []
var _host: Node
var _show_after: float = LoadingStar.show_after


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func setup(host: Node) -> void:
	_host = host


func _seconds(seconds: float) -> void:
	await _host.get_tree().create_timer(seconds).timeout


func _star() -> LoadingStar:
	var star: LoadingStar = LoadingStar.create()
	_host.add_child(star)
	return star


func test_fast_wait_shows_nothing() -> void:
	var star: LoadingStar = _star()
	star.waiting = true
	await _seconds(0.1)
	star.waiting = false
	await _seconds(0.5)
	check(not star.is_shown(), "a short wait shows no star")
	var from: int = Time.get_ticks_msec()
	await star.settle()
	check(Time.get_ticks_msec() - from < 100, "and it holds nothing up")
	star.queue_free()


func test_slow_wait_shows_for_minimum() -> void:
	LoadingStar.show_after = 0.05
	var star: LoadingStar = _star()
	star.waiting = true
	var from: int = Time.get_ticks_msec()
	while not star.is_shown() and Time.get_ticks_msec() - from < 1000:
		await _host.get_tree().process_frame
	check(star.is_shown(), "a longer wait shows the star")
	from = Time.get_ticks_msec()
	star.waiting = false
	await star.settle()
	var shown: int = Time.get_ticks_msec() - from
	check(shown >= int(LoadingStar.MIN_SHOWN * 1000.0) - 40, "it stays long enough to be seen: %d ms" % shown)
	check(shown < 1200, "and not much longer: %d ms" % shown)
	LoadingStar.show_after = _show_after
	star.queue_free()


func test_not_waiting_never_appears() -> void:
	LoadingStar.show_after = 0.0
	var star: LoadingStar = _star()
	await _seconds(0.3)
	check(not star.is_shown(), "no star while nothing is being waited for")
	LoadingStar.show_after = _show_after
	star.queue_free()


func test_star_never_blocks_taps() -> void:
	var star: LoadingStar = _star()
	check(star.mouse_filter == Control.MOUSE_FILTER_IGNORE, "taps go through the star")
	star.queue_free()


func test_sheet_is_kept() -> void:
	Art.warm()
	Art.begin_screen()
	Art.release_unused()
	check(Art._cache.get(LoadingStar.SHEET) != null, "the star's pictures are always ready")
