class_name ConsoleFeatureContext extends RefCounted

#class DATA:
	

## DO NOT CHANGE THIS I WILL SLIME YOU IF YOU DO
var raw_input : String = ""
var input : String = ""
var tokens : PackedStringArray = []
var command_context : CommandContext = null

var cancelled : bool = false
var reason : TextComponent

var data : Dictionary = {}
var result : CommandResult = null

func _init(_raw_input : String) -> void:
	raw_input = _raw_input
	input = _raw_input

func cancel(_reason : TextComponent) -> void:
	cancelled = true
	reason = _reason
