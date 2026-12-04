extends Loader

static var DIRS : Array[String] = []
const DEFAULT_COMMANDS_DIR : String = "res://addons/dev_console/resources/console_features/"

var loaded_console_features : Array[ConsoleFeature] = []

func _ready() -> void:
	DIRS.append(DEFAULT_COMMANDS_DIR)
	var user_console_feature_dir : String = DevConsolePlugin.get_setting(DevConsolePlugin.CONSOLE_FEATURE_LOAD_LOCATION)
	
	if !user_console_feature_dir.is_empty():
		DIRS.append(user_console_feature_dir)
	reload()

func reload() -> void:
	loaded_console_features.clear()
	for entry in DIRS:
		if !entry.is_empty():
			_load(entry, ConsoleFeature, func(resource : ConsoleFeature) -> void: loaded_console_features.append(resource))
