@tool
class_name ConsoleFeature extends Resource

class HOOKS:
	const VISIBILITY_CHANGED : StringName = &"_visibility_changed"
	const BEFORE_PARSE : StringName = &"_before_parse"
	const AFTER_PARSE : StringName = &"_after_parse"
	const BEFORE_COMMAND : StringName = &"_before_command"
	const AFTER_COMMAND : StringName = &"_after_command"

@export var settings : Array[Setting] = []

var console : DevConsoleNode
## Higher value == Earlier loaded
var priority : int = 0

func _apply_settings() -> void:
	pass

## Called when a feature is added/attached to the console. Connect signals, load settings etc in here
func _attach() -> void:
	pass

## Called when a feature is removed/detached from the console. Cleanup logic goes here.
func _detach() -> void:
	pass

## Called when the text changes within the input of the console
## return true to consume the event, thus preventing the event from being used any further
func _input(event : InputEvent) -> bool:
	return false

## Called before the initial parsing of the command string to tokens
func _before_parse(ctx : ConsoleFeatureContext) -> void:
	pass

## Called after the initial parsing of the command string to tokens
func _after_parse(ctx : ConsoleFeatureContext) -> void:
	pass

## Called before the execution of a command
func _before_command(ctx : ConsoleFeatureContext) -> void:
	pass

## Called after the execution of a command
func _after_command(ctx : ConsoleFeatureContext) -> void:
	pass

func _get_setting(setting : Setting) -> Variant:
	return DevConsolePlugin.get_setting(setting)
