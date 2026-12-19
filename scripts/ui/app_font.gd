class_name AppFont
extends RefCounted
## The app's one font, Fredoka (a Google Font with Hebrew, SIL Open Font License, see
## assets/fonts/OFL.txt), and its weight (Parents › Settings › Design, debug builds).
## Every screen uses the project font (assets/fonts/app_font.tres, set in project.godot). That
## resource is changed in place, so all screens follow at once, without reloading anything.
## To offer another font again, add its file and licence and an OPTIONS entry.
##
## Text size: every font size set on a control (font_size and the rich text sizes) is multiplied by
## `text_scale`, on screens already open and on every control added later (see watch()). Text drawn
## by hand (map tags, the parent gate) reads `text_scale` itself.

const PROJECT_FONT: String = "res://assets/fonts/app_font.tres"
const DEFAULT: String = "Fredoka"
const DEFAULT_WEIGHT: int = 500

## The text sizes a parent can pick (1.0 = as designed).
const TEXT_SCALES: Array[float] = [0.85, 1.0, 1.15, 1.3]
const _SIZE_PROPERTIES: Array[StringName] = [&"font_size", &"normal_font_size", &"bold_font_size",
	&"italics_font_size", &"bold_italics_font_size", &"mono_font_size"]

static var text_scale: float = 1.0
static var _base_default_size: int = -1

## name -> file, and the weights a parent can pick ([] = one fixed weight).
const OPTIONS: Dictionary[String, Dictionary] = {
	"Fredoka": {"file": "res://assets/fonts/Fredoka.ttf", "weights": [400, 500, 600, 700]},
}


## The font file of an option (null when it is missing).
static func file_for(font_name: String) -> FontFile:
	var path: String = str(OPTIONS.get(font_name, OPTIONS[DEFAULT])["file"])
	return load(path) as FontFile if ResourceLoader.exists(path) else null


static func weights_for(font_name: String) -> Array:
	return OPTIONS.get(font_name, OPTIONS[DEFAULT])["weights"]


## A font for showing one option in its own look (the admin buttons).
static func preview(font_name: String, weight: int = DEFAULT_WEIGHT) -> Font:
	var variation: FontVariation = FontVariation.new()
	variation.base_font = file_for(font_name)
	_set_weight(variation, font_name, weight)
	return variation


## Switches every screen to `font_name` at `weight` (ignored for one-weight fonts).
static func apply(font_name: String, weight: int) -> void:
	if not OPTIONS.has(font_name):
		font_name = DEFAULT
	var file: FontFile = file_for(font_name)
	var project_font: FontVariation = load(PROJECT_FONT) as FontVariation
	if file == null or project_font == null:
		return
	project_font.base_font = file
	_set_weight(project_font, font_name, weight)


static func _set_weight(variation: FontVariation, font_name: String, weight: int) -> void:
	var weights: Array = weights_for(font_name)
	if weights.is_empty():
		variation.variation_opentype = {}
		return
	var tag: int = TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {tag: weight if weights.has(weight) else DEFAULT_WEIGHT}


## Scales the text of every control the tree gets from now on (call once, at start).
static func watch(tree: SceneTree) -> void:
	tree.node_added.connect(func(node: Node) -> void:
		if node is Control:
			AppFont._scale_later.call_deferred(node))


## After the frame the control was added in (its code has set its sizes by then); it may be gone
## (a freed control cannot be passed as a typed Object, hence Variant).
static func _scale_later(node: Variant) -> void:
	if is_instance_valid(node) and node is Control:
		_scale_control(node as Control)


## Changes the text size of everything on screen now and of what comes later.
static func set_text_scale(tree: SceneTree, value: float) -> void:
	text_scale = value
	var theme: Theme = ThemeDB.get_default_theme()
	if _base_default_size < 0:
		_base_default_size = theme.default_font_size if theme.has_default_font_size() else ThemeDB.fallback_font_size
	theme.default_font_size = roundi(_base_default_size * value)
	if tree != null and tree.root != null:
		_scale_all(tree.root)


static func _scale_all(node: Node) -> void:
	if node is Control:
		_scale_control(node as Control)
	for child: Node in node.get_children():
		_scale_all(child)


## Sets each font size override to its designed size × text_scale (the designed size is kept in
## the control's meta, so changing the scale again starts from it).
static func _scale_control(control: Control) -> void:
	if not is_instance_valid(control):
		return
	for property: StringName in _SIZE_PROPERTIES:
		if not control.has_theme_font_size_override(property):
			continue
		var key: StringName = StringName("base_" + property)
		var base: int = int(control.get_meta(key, control.get_theme_font_size(property)))
		control.set_meta(key, base)
		var scaled: int = roundi(base * text_scale)
		if control.get_theme_font_size(property) != scaled:
			control.add_theme_font_size_override(property, scaled)
	if control is HoldButton or control is HomeMap:
		control.queue_redraw()
