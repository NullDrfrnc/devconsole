class_name CommandLiteral extends CommandNode

@export var literal : String

func _init(_literal) -> void:
	literal = _literal

func matches(token : String) -> bool:
	return literal == token
