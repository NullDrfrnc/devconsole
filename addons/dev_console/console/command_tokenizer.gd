class_name CommandTokenizer extends RefCounted

enum ParserState {
	NORMAL,
	SINGLE_QUOTED,
	DOUBLE_QUOTED
}

var escape_char : String = ""

var tokens : PackedStringArray = []
var escaped : bool = false

var current_state : ParserState = ParserState.NORMAL

var current_string : String = ""

func _init() -> void:
	escape_char = DevConsolePlugin.get_setting(DevConsolePlugin.STRING_ESCAPE_CHAR)

func tokenize(text : String) -> PackedStringArray:
	tokens = []
	
	escaped = false
	
	for c in text:
		# If the last character was an escape character, skip all the parsing and straight add it
		if escaped:
			current_string += c
			continue
		
		# If this is an escape character, set the next character to escaped
		if c == escape_char:
			escaped = true
			continue
		
		
	
	return tokens

func _is_escape_char(char : String) -> bool:
	return char == escape_char
