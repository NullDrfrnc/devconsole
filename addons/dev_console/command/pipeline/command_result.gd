class_name CommandResult extends Object

var message : TextComponent
var code : int

func _init(_message : TextComponent, _code : int) -> void:
	message = _message
	code = _code

static func error(_message : TextComponent, _code : int = -1) -> CommandResult:
	return CommandResult.new(_message, _code)

static func success(_message : TextComponent, _code : int = 0) -> CommandResult:
	return CommandResult.new(_message, _code)
