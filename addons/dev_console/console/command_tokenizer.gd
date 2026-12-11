class_name CommandTokenizer extends RefCounted

## I know this file has a lot of yapping in it, but if I don't add this I, <null/>, will forget what ANY of this does even though it is quite readable to my standards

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

var console : DevConsoleNode

func _init(_console : DevConsoleNode) -> void:
	console = _console
	escape_char = DevConsolePlugin.get_setting(DevConsolePlugin.STRING_ESCAPE_CHAR)

func tokenize(ctx : ConsoleFeatureContext) -> PackedStringArray:
	tokens = []
	current_string = ""
	current_state = ParserState.NORMAL
	escaped = false
	
	for c in ctx.input:
		# If the last character was an escape character, skip all the parsing and straight add it
		if escaped:
			current_string += c
			escaped = false
			continue
		
		# If this is an escape character, set the next character to escaped
		if c == escape_char:
			escaped = true
			continue
		
		# Go over the current state
		match current_state:
			# If it's a normal token:
			ParserState.NORMAL:
				# Check if there is whitespace, yes? Then add it to the tokens and reset the current string and continue the tokenization
				if c == " ":
					tokens.append(current_string)
					current_string = ""
					continue
				# Single quote, set the state machine to the right mode
				elif c == "'":
					current_state = ParserState.SINGLE_QUOTED
				# Double quote, set the state machine to the other right mode
				elif c == '"':
					current_state = ParserState.DOUBLE_QUOTED
				# If it's none of those, we just add it to the string
				else:
					current_string += c
			
			# If we're in a single quoted token
			ParserState.SINGLE_QUOTED:
				# Set the end of the token if it's another single quote
				if c == "'":
					current_state = ParserState.NORMAL
				# Or just append it if it's anything else
				else:
					current_string += c
			
			# Same goes on here just like above but with double quotes
			ParserState.DOUBLE_QUOTED:
				if c == '"':
					current_state = ParserState.NORMAL
				else:
					current_string += c
	
	# If we end the parsing but are in any token mode other then normal, we terminate and 
	if current_state != ParserState.NORMAL:
		ctx.cancel(TextComponent.error("unterminated quote in '%s'" % ctx.input))
	
	# Append the last token and reset current_string
	tokens.append(current_string)
	current_string = ""
	
	return tokens
