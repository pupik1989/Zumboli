extends RefCounted
## Trial: what counts as right, when a hint is due, and that nothing changes once settled.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


## Which of `tries` wrong tries in a row ask for a hint.
func _hints(trial: Trial, tries: int) -> Array[bool]:
	var due: Array[bool] = []
	for i: int in tries:
		due.append(trial.wrong_try())
	return due


func test_right_only_without_wrong_tries() -> void:
	var trial: Trial = Trial.new()
	check(trial.is_right(), "right before any wrong try")
	trial.wrong_try()
	check(not trial.is_right() and trial.wrong_tries() == 1, "one wrong try makes it wrong")


func test_allowed_misses() -> void:
	var trial: Trial = Trial.new(1)
	trial.wrong_try()
	check(trial.is_right(), "one wrong try allowed")
	trial.wrong_try()
	check(not trial.is_right(), "two are too many")


func test_nothing_counts_once_settled() -> void:
	var trial: Trial = Trial.new(0, 1)
	trial.begin(1000)
	check(trial.response_ms(1300) == 300.0, "the time runs until settled")
	trial.settle(1500)
	check(not trial.wrong_try(), "no hint after it is settled")
	trial.settle(2000)
	check(trial.is_settled() and trial.is_right() and trial.wrong_tries() == 0, "a later wrong try is not counted")
	check(trial.response_ms(9000) == 500.0, "the time stopped at the first settle")


func test_hint_once() -> void:
	check(_hints(Trial.new(0, 2), 4) == [false, true, false, false], "only at the second wrong try")
	check(_hints(Trial.new(0, 0), 3) == [false, false, false], "0: never")


func test_hint_repeats() -> void:
	check(_hints(Trial.new(0, 2, true), 4) == [false, true, true, true], "from the second wrong try on")


func test_right_step_starts_the_hint_count_over() -> void:
	var trial: Trial = Trial.new(1, 3)
	check(_hints(trial, 2) == [false, false], "not yet")
	trial.right_step()
	check(_hints(trial, 3) == [false, false, true], "three in a row after the right step")
	check(trial.wrong_tries() == 5 and not trial.is_right(), "every wrong try still counts")


func test_hints_count_as_one() -> void:
	var trial: Trial = Trial.new(0, 1, true)
	check(trial.count_hint() and not trial.count_hint(), "one hint per trial")


func test_shown_again_keeps_the_wrong_tries() -> void:
	var trial: Trial = Trial.new()
	trial.begin(0)
	trial.wrong_try()
	trial.begin(5000)
	check(trial.wrong_tries() == 1 and trial.response_ms(5200) == 200.0, "same tries, new time")
