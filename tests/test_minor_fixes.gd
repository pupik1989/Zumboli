extends RefCounted
## The smaller review findings: the colour words are listed once.

var failures: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func test_colour_words_once() -> void:
	var file: FileAccess = FileAccess.open("res://assets/i18n/strings.csv", FileAccess.READ)
	var counts: Dictionary = {}
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() > 0:
			counts[row[0]] = int(counts.get(row[0], 0)) + 1
	for word: String in ["red", "blue", "yellow", "green"]:
		check(int(counts.get(word, 0)) == 1, "%s listed %d times" % [word, int(counts.get(word, 0))])
