class_name CommandArgument extends CommandNode

enum Type { STRING, INT, FLOAT, BOOL }

var arg_name : String
var type : Type = Type.STRING

func _init(_arg_name : String = "", _type : Type = Type.STRING) -> void:
	arg_name = _arg_name
	type = _type

func parse(token : String, ctx : CommandContext) -> bool:
	match type:
		Type.STRING:
			ctx.arguments[arg_name] = token
		Type.INT:
			if !token.is_valid_int():
				return false
			ctx.arguments[arg_name] = token.to_int()
		Type.FLOAT:
			if !token.is_valid_float():
				return false
			ctx.arguments[arg_name] = token.to_float()
		Type.BOOL:
			if token != "true" && token != "false":
				return false
			ctx.arguments[arg_name] = token == "true"
	
	return true
