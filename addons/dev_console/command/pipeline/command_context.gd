class_name CommandContext extends Resource

var source : Node
var scene_tree : SceneTree
var arguments : Dictionary[String, Variant] = {}
var input : String

func _init(_source : Node, _scene_tree : SceneTree, _input : String) -> void:
	source = _source
	scene_tree = _scene_tree
	input = _input

func has_arg(arg_name : String) -> bool:
	return arguments.has(arg_name)

func get_arg(arg_name : String, default : Variant = null) -> Variant:
	if !has_arg(arg_name):
		push_error("Argument '%s' was not parsed" % arg_name)
		return default
	return arguments[arg_name]

func get_int(arg_name : String) -> int:
	return get_arg(arg_name, 0)

func get_float(arg_name : String) -> float:
	return get_arg(arg_name, 0.0)

func get_string(arg_name : String) -> String:
	return get_arg(arg_name, "")

func get_bool(arg_name : String) -> bool:
	return get_arg(arg_name, false)
