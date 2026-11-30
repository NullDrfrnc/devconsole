extends Loader

static var DIRS : Array[String] = []
const DEFAULT_COMMANDS_DIR : String = "res://addons/dev_console/resources/commands/"

var loaded_commands : Array[CommandNode]

func _ready() -> void:
	DIRS.append(DEFAULT_COMMANDS_DIR)
	var user_cmd_dir : String = DevConsolePlugin.get_setting(DevConsolePlugin.COMMAND_LOAD_LOCATION)
	if !user_cmd_dir.is_empty():
		DIRS.append(user_cmd_dir)
	reload()

func _load(dir : String, type : Script, on_success : Callable = Callable()) -> Array[Resource]:
	var found : Array[Resource] = []
	for entry in ResourceLoader.list_directory(dir):
		if entry.ends_with('/'):
			if entry != "subcommands/":
				found.append_array(_load(dir.path_join(entry.trim_suffix('/')), type, on_success))
			continue
		
		var resource : Resource = load(dir.path_join(entry))
		if is_instance_of(resource, type):
			
			on_success.call(resource)
			found.append(resource)
	
	return found

func reload() -> void:
	loaded_commands.clear()
	for entry in DIRS:
		if !entry.is_empty():
			_load(entry, CommandLiteral, func(resource : CommandLiteral) -> void: loaded_commands.append(resource))
