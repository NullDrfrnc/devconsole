class_name ConsoleFeatureContext extends Object

var raw_input : String = ""
var tokens : PackedStringArray = []

var cancelled : bool = false
var reason : TextComponent

var data : Dictionary = {}
var result : CommandResult = null

func cancel(_reason : TextComponent) -> void:
	cancelled = true
	reason = _reason
