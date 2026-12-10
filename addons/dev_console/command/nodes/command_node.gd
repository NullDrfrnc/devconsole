class_name CommandNode extends RefCounted

var children : Array[CommandNode] = []
var action : Callable

func matches(token : String) -> bool:
	return false

func parse(token : String, ctx : CommandContext) -> bool:
	return matches(token)

# Building
func then(child : CommandNode) -> CommandNode:
	children.append(child)
	return self

func executes(callable : Callable) -> CommandNode:
	action = callable
	return self

func _execute(ctx : CommandContext) -> CommandResult:
	return action.call(ctx)
