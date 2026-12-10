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
			_load(entry, Script, _add_feature)

func _add_feature(script : Script) -> void:
	if !script.can_instantiate():
		return
	var instance : Variant = script.new()
	if instance is ConsoleFeature:
		loaded_console_features.append(instance)
	else:
		instance.free()
