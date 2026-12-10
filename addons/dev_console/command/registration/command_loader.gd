extends Loader

const DEFAULT_COMMANDS_DIR : String = "res://addons/dev_console/resources/commands/"
static var DIRS : Array[String] = [DEFAULT_COMMANDS_DIR]

var loaded_commands : Array[CommandNode] = []
var _command_scripts : Array[CommandScript] = []

func _ready() -> void:
	var user_cmd_dir : String = DevConsolePlugin.get_setting(DevConsolePlugin.COMMAND_LOAD_LOCATION)
	if !user_cmd_dir.is_empty():
		DIRS.append(user_cmd_dir)
	reload()

func reload() -> void:
	loaded_commands.clear()
	_command_scripts.clear()
	
	for dir in DIRS:
		_load(dir, Script, _add_command)

func _add_command(script : Script) -> void:
	if !script.can_instantiate():
		return
	var instance : Variant = script.new()
	if instance is CommandScript:
		var root : CommandLiteral = instance._build()
		if root == null:
			_error("%s returned no command" % script.resource_name)
			return
	
		_command_scripts.append(instance)
		loaded_commands.append(root)
	
	elif not instance is RefCounted:
			instance.free()
