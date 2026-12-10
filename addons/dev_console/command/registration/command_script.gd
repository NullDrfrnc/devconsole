class_name CommandScript

const STRING : CommandArgument.Type = CommandArgument.Type.STRING
const INT : CommandArgument.Type = CommandArgument.Type.INT
const FLOAT : CommandArgument.Type = CommandArgument.Type.FLOAT
const BOOL : CommandArgument.Type = CommandArgument.Type.BOOL

## Build your command and then return the root node
func _build() -> CommandLiteral:
	return null

static func literal(name : String) -> CommandLiteral:
	return CommandLiteral.new(name)

static func argument(name : String, type : CommandArgument.Type) -> CommandArgument:
	return CommandArgument.new(name, type)
