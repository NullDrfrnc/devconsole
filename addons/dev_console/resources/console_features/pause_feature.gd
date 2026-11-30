class_name PauseFeature extends ConsoleFeature

func _visibility_changed(is_visible : bool) -> void:
	console.get_tree().paused = is_visible

func _detach() -> void:
	console.get_tree().paused = false
