class_name PauseFeature extends ConsoleFeature

var should_pause_on_visible : bool = false

func _attach() -> void:
	should_pause_on_visible = DevConsolePlugin.get_setting(DevConsolePlugin.PAUSE_WHEN_VISIBLE)

func _visibility_changed(is_visible : bool) -> void:
	if should_pause_on_visible:
		console.get_tree().paused = is_visible

func _detach() -> void:
	console.get_tree().paused = false
