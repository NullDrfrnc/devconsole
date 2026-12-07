@tool
class_name PauseFeature extends ConsoleFeature

static var PAUSE_WHEN_VISIBLE : Setting = Setting.new(
		["console", "console_features", "pause", "pause_when_visible"],
		false
)

var should_pause_on_visible : bool = false

func _apply_settings() -> void:
	settings.append(PAUSE_WHEN_VISIBLE)

func _attach() -> void:
	should_pause_on_visible = DevConsolePlugin.get_setting(PAUSE_WHEN_VISIBLE)
	console.visibility_changed.connect(_handle_pause)

func _detach() -> void:
	console.visibility_changed.disconnect(_handle_pause)
	console.get_tree().paused = false

func _handle_pause() -> void:
	if should_pause_on_visible:
		console.get_tree().paused = console.visible
