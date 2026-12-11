class_name TextComponent extends Object

const NONE = Formatting.NONE
const BOLD = Formatting.BOLD
const ITALLIC = Formatting.ITALLIC

enum Formatting {
	NONE,
	ITALLIC,
	BOLD
}

var text : String = ""
var color : Color = Color.WHITE
var formatting : Formatting = Formatting.NONE

func _init(_text : String, _color : Color = Color.WHITE, _formatting : Formatting = Formatting.NONE) -> void:
	text = _text
	color = _color
	formatting = _formatting

func get_value(decorated : bool = true) -> String:
	if decorated:
		return _bbcode_formatted()
	return text

func _bbcode_formatted() -> String:
	var result = text
	if formatting & Formatting.BOLD:
		result = "[b]%s[/b]" % result
	
	if formatting & Formatting.ITALLIC:
		result = "[i]%s[/i]" % result
	
	return "[color=%s]%s[/color]" % [color.to_html(false), result]

static func error(_text, _color : Color = Color.RED, _formatting : Formatting = TextComponent.BOLD) -> TextComponent:
	return TextComponent.new(
		_text,
		_color,
		_formatting
	)
