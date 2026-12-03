@tool
class_name DevConsolePlugin extends EditorPlugin

static var COMMAND_LOADER_AUTOLOAD : String = "CommandLoader"
static var CONSOLE_FEATURE_LOADER_AUTOLOAD : String = "ConsoleFeatureLoader"
static var CONSOLE_AUTOLOAD : String = "DevConsole"

static var TOGGLE_CONSOLE : String = "toggle_console"
static var HISTORY_BACK : String = "console_history_back"
static var HISTORY_FORWARD : String = "console_history_forward"

## Console Settings
## - General

static var CONSOLE_VERTICAL_SIZE : Setting = Setting.new(
	["console", "general", "console_vertical_size"],
	25,
	TYPE_FLOAT
)
static var PAUSE_WHEN_VISIBLE : Setting = Setting.new(
	["console", "general", "pause_when_visible"],
	false
)

## - Console Features

static var CONSOLE_FEATURE_LOAD_LOCATION : Setting = Setting.new(
		["console", "console_feature", "console_feature_load_location"],
		"res://resources/console_features/"
)

## Command Settings

static var COMMAND_PREFIX : Setting = Setting.new(
		["command", "general", "command_prefix"],
		""
)

static var COMMAND_LOAD_LOCATION : Setting = Setting.new(
		["command", "general", "command_load_location"],
		"res://resources/commands/"
)

func _enable_plugin() -> void:
	_create_input_action(TOGGLE_CONSOLE, [KEY_QUOTELEFT])
	_create_input_action(HISTORY_BACK, [KEY_UP, KEY_PAGEDOWN])
	_create_input_action(HISTORY_FORWARD, [KEY_DOWN, KEY_PAGEDOWN])
	
	add_autoload_singleton(CONSOLE_FEATURE_LOADER_AUTOLOAD, "res://addons/dev_console/console/console_feature/console_feature_loader.gd")
	add_autoload_singleton(COMMAND_LOADER_AUTOLOAD, "res://addons/dev_console/command/command_loader.gd")
	add_autoload_singleton(CONSOLE_AUTOLOAD, "res://addons/dev_console/console/dev_console.gd")

func _disable_plugin() -> void:
	remove_autoload_singleton(CONSOLE_AUTOLOAD)
	remove_autoload_singleton(COMMAND_LOADER_AUTOLOAD)
	remove_autoload_singleton(CONSOLE_FEATURE_LOADER_AUTOLOAD)

func _enter_tree() -> void:
	_create_project_setting(CONSOLE_VERTICAL_SIZE)
	_create_project_setting(PAUSE_WHEN_VISIBLE)
	
	_create_project_setting(CONSOLE_FEATURE_LOAD_LOCATION)
	_create_project_setting(COMMAND_LOAD_LOCATION)
	_create_project_setting(COMMAND_PREFIX)
	
	_create_console_feature_settings()

func _create_project_setting(
		setting : Setting, 
		hint : PropertyHint = PROPERTY_HINT_NONE,
		hint_string : String = "",
		basic : bool = true
	) -> void:
	
	var path : String = _get_setting_path(setting)
	
	if !ProjectSettings.has_setting(path):
		ProjectSettings.set_setting(path, setting.default)
	
	ProjectSettings.set_initial_value(path, setting.default)
	ProjectSettings.add_property_info({
		"name" : path,
		"type" : setting.type if setting.type != TYPE_NIL else typeof(setting.default),
		"hint" : hint,
		"hint_string" : hint_string
	})
	ProjectSettings.set_as_basic(path, basic)
	ProjectSettings.save()

func _create_console_feature_settings() -> void:
	var dirs : Array[String] = ["res://addons/dev_console/resources/console_features/", _get_setting_path(CONSOLE_FEATURE_LOAD_LOCATION)]
	var found : Array[ConsoleFeature] = []
	
	for dir in dirs:
		found.append_array(_load_console_feature(dir))
	
	for console_feature in found:
		console_feature._apply_settings()
		for setting in console_feature.settings:
			_create_project_setting(setting)

func _load_console_feature(dir : String) -> Array[ConsoleFeature]:
	var found : Array[ConsoleFeature] = []
	for entry in ResourceLoader.list_directory(dir):
		if entry.ends_with('/'):
			found.append_array(_load_console_feature(dir.path_join(entry.trim_suffix('/'))))
			continue
		
		var resource : Resource = load(dir.path_join(entry))
		if is_instance_of(resource, ConsoleFeature):
			found.append(resource);
	
	return found

static func _get_setting_path(setting : Setting) -> String:
	var path : String = "dev_console"
	
	for string in setting.path:
		path += "/%s" % string
	
	return path

func _create_input_action(action : String, keys : Array[Key]) -> void:
	var events : Array[InputEventKey]
	for key in keys:
		var event : InputEventKey = InputEventKey.new()
		event.physical_keycode = key
		events.append(event)
	
	var setting : String = "input/%s" % action
	if not ProjectSettings.has_setting(setting):
		ProjectSettings.set_setting(setting, {"deadzone": 0.5, "events": events})
		ProjectSettings.save()
	InputMap.load_from_project_settings()

## Godot is too stupid of an engine to save the default value of a setting into the .godot file when it's unchanged.
## Said behaviour would be fine if ProjectSettings.get_setting() still returned the default value.
## Guess what it DOESN'T FUCKING DO.
static func get_setting(setting : Setting) -> Variant:
	return ProjectSettings.get_setting(_get_setting_path(setting), setting.default)
