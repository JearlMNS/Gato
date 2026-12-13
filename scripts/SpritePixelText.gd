extends Node2D
## Sprite-based pixel font for Godot 4.
## Put this script in your project and keep the assets/pixel_font folder beside it.

@export_multiline var text: String = "PRESS START"
@export var character_spacing: int = 3
@export var line_spacing: int = 8
@export var font_scale: float = 1.0

const FONT_ROOT := "res://assets/fonts/pixel_font/"

const GLYPHS := {
	"A": "letters/A.png", "B": "letters/B.png", "C": "letters/C.png", "D": "letters/D.png",
	"E": "letters/E.png", "F": "letters/F.png", "G": "letters/G.png", "H": "letters/H.png",
	"I": "letters/I.png", "J": "letters/J.png", "K": "letters/K.png", "L": "letters/L.png",
	"M": "letters/M.png", "N": "letters/N.png", "O": "letters/O.png", "P": "letters/P.png",
	"Q": "letters/Q.png", "R": "letters/R.png", "S": "letters/S.png", "T": "letters/T.png",
	"U": "letters/U.png", "V": "letters/V.png", "W": "letters/W.png", "X": "letters/X.png",
	"Y": "letters/Y.png", "Z": "letters/Z.png",
	"0": "numbers/0.png", "1": "numbers/1.png", "2": "numbers/2.png", "3": "numbers/3.png",
	"4": "numbers/4.png", "5": "numbers/5.png", "6": "numbers/6.png", "7": "numbers/7.png",
	"8": "numbers/8.png", "9": "numbers/9.png",
	"!": "symbols/exclamation.png", "?": "symbols/question.png", ".": "symbols/period.png",
	",": "symbols/comma.png", ":": "symbols/colon.png", ";": "symbols/semicolon.png",
	"-": "symbols/dash.png", "+": "symbols/plus.png", "=": "symbols/equals.png",
	"*": "symbols/asterisk.png", "#": "symbols/hash.png", "@": "symbols/at.png",
	"$": "symbols/dollar.png", "%": "symbols/percent.png", "&": "symbols/ampersand.png",
	"(": "symbols/left_paren.png", ")": "symbols/right_paren.png",
	"[": "symbols/left_bracket.png", "]": "symbols/right_bracket.png",
	"{": "symbols/left_brace.png", "}": "symbols/right_brace.png",
	"<": "symbols/arrow_left.png", ">": "symbols/arrow_right.png",
	"^": "symbols/arrow_up.png", "v": "symbols/arrow_down.png"
}

var _textures: Dictionary = {}

func _draw() -> void:
	var cursor := Vector2.ZERO
	var upper_text := text.to_upper()
	for character in upper_text:
		if character == "\n":
			cursor.x = 0
			cursor.y += _line_height() + line_spacing
			continue
		if character == " ":
			cursor.x += 16 * font_scale
			continue
		var relative_path: String = GLYPHS.get(character, "")
		if relative_path.is_empty():
			cursor.x += 12 * font_scale
			continue
		var texture: Texture2D = _get_glyph(relative_path)
		if texture:
			draw_set_transform(cursor, 0.0, Vector2.ONE * font_scale)
			draw_texture(texture, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			cursor.x += (texture.get_width() + character_spacing) * font_scale

func _get_glyph(relative_path: String) -> Texture2D:
	if not _textures.has(relative_path):
		var full_path := FONT_ROOT + relative_path
		if ResourceLoader.exists(full_path):
			_textures[relative_path] = load(full_path)
		else:
			push_warning("Missing pixel font glyph: " + full_path)
			_textures[relative_path] = null
	return _textures[relative_path]

func _line_height() -> float:
	var tallest := 0.0
	for relative_path in GLYPHS.values():
		var texture: Texture2D = _get_glyph(relative_path)
		if texture:
			tallest = maxf(tallest, texture.get_height() * font_scale)
	return tallest

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED or what == NOTIFICATION_ENTER_TREE:
		queue_redraw()

func set_text(new_text: String) -> void:
	text = new_text
	queue_redraw()
