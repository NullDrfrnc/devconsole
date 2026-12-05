@tool
class_name ConsoleFeature extends Resource

@export var settings : Array[Setting] = []

var console : DevConsole

func _apply_settings() -> void:
	pass

func _visibility_changed(is_visible : bool) -> void:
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
