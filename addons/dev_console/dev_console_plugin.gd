@tool
class_name DevConsolePlugin extends EditorPlugin

class Setting:
	var name : String
	var default : Variant
	
	func _init(_setting_name : String, _default_value : Variant) -> void:
		name = _setting_name
		default = _default_value

static var COMMAND_MANAGER_AUTOLOAD : String = "CommandLoader"
static var CONSOLE_AUTOLOAD : String = "DevConsole"

static var TOGGLE_CONSOLE : String = "toggle_console"
static var HISTORY_BACK : String = "console_history_back"
static var HISTORY_FORWARD : String = "console_history_forward"

## Console Settings
## - General

static var HISTORY_SIZE : Setting = Setting.new(
	"dev_console/console/general/history_size",
	100
)
static var CONSOLE_VERTICAL_SIZE : Setting = Setting.new(
	"dev_console/console/general/console_vertical_size",
	25
)
static var PAUSE_WHEN_VISIBLE : Setting = Setting.new(
	"dev_console/console/general/pause_when_visible",
	false
)

## - Console Features

static var CONSOLE_FEATURE_LOAD_LOCATION : Setting = Setting.new(
		"dev_console/console/console_feature/console_feature_load_location",
		"res://resources/console_features/"
)

## Command Settings

static var COMMAND_PREFIX : Setting = Setting.new(
		"dev_console/command/general/command_prefix",
		""
)

static var COMMAND_LOAD_LOCATION : Setting = Setting.new(
		"dev_console/command/general/command_load_location",
		"res://resources/commands/"
)


func _enable_plugin() -> void:
	_create_input_action(TOGGLE_CONSOLE, [KEY_QUOTELEFT])
	_create_input_action(HISTORY_BACK, [KEY_UP, KEY_PAGEDOWN])
	_create_input_action(HISTORY_FORWARD, [KEY_DOWN, KEY_PAGEDOWN])
	
	add_autoload_singleton(COMMAND_MANAGER_AUTOLOAD, "res://addons/dev_console/command/command_loader.gd")
	add_autoload_singleton(CONSOLE_AUTOLOAD, "res://addons/dev_console/console/dev_console.gd")

func _disable_plugin() -> void:
	remove_autoload_singleton(CONSOLE_AUTOLOAD)
	remove_autoload_singleton(COMMAND_MANAGER_AUTOLOAD)

func _enter_tree() -> void:
	_create_project_setting(HISTORY_SIZE, TYPE_INT)
	_create_project_setting(CONSOLE_VERTICAL_SIZE, TYPE_INT)
	_create_project_setting(PAUSE_WHEN_VISIBLE, TYPE_BOOL)
	
	_create_project_setting(CONSOLE_FEATURE_LOAD_LOCATION, TYPE_STRING)

	_create_project_setting(COMMAND_LOAD_LOCATION, TYPE_STRING)
	_create_project_setting(COMMAND_PREFIX, TYPE_STRING)

func _create_project_setting(
		setting : Setting,
		type : Variant.Type = TYPE_NIL, 
		hint : PropertyHint = PROPERTY_HINT_NONE,
		hint_string : String = "",
		basic : bool = true
	) -> void:
	
	if !ProjectSettings.has_setting(setting.name):
		ProjectSettings.set_setting(setting.name, setting.default)
	
	ProjectSettings.set_initial_value(setting.name, setting.default)
	ProjectSettings.add_property_info({
		"name" : setting.name,
		"type" : type if type != TYPE_NIL else typeof(setting.default),
		"hint" : hint,
		"hint_string" : hint_string
	})
	ProjectSettings.set_as_basic(setting.name, basic)
	ProjectSettings.save()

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
	return ProjectSettings.get_setting(setting.name, setting.default)
