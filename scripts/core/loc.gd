class_name Loc
extends RefCounted
## The app's languages: Hebrew (the default) and English. Text in code is written in English and
## passed through `Loc.t()`; the Hebrew lives in assets/i18n/strings.csv (keys = the English text).
## Hebrew addresses the child in neutral forms (infinitive / plural), so no gender is needed.

const HEBREW: String = "he"
const ENGLISH: String = "en"
const DEFAULT: String = HEBREW
const LANGUAGES: Array[String] = [HEBREW, ENGLISH]
## Each language's name, written in that language (for the parent area's picker).
const NAMES: Dictionary[String, String] = {HEBREW: "עברית", ENGLISH: "English"}


## `text` in the current language (unchanged if it has no translation).
static func t(text: String) -> String:
	return String(TranslationServer.translate(text))


## `count` with the singular or plural form, e.g. Loc.plural(1, "1 star", "%d stars").
static func plural(count: int, one: String, many: String) -> String:
	return t(one) if count == 1 else t(many) % count


static func current() -> String:
	return TranslationServer.get_locale().substr(0, 2)


static func is_rtl() -> bool:
	return current() == HEBREW


static func apply(language: String) -> void:
	TranslationServer.set_locale(language if LANGUAGES.has(language) else DEFAULT)
