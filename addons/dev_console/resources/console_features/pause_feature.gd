@tool
class_name PauseFeature extends ConsoleFeature

signal pause_requested(paused : bool)

static var PAUSE_WHEN_VISIBLE : Setting = Setting.new(
	["console", "console_features", "pause", "pause_when_visible"],
	false
)
static var USE_EXTERNAL_PAUSE : Setting = Setting.new(
	["console", "console_features", "pause", "use_external_pause"],
	false
)

var should_pause_on_visible : bool = false

var use_external_pause : bool = false

func _apply_settings() -> void:
	settings.append(PAUSE_WHEN_VISIBLE)
	settings.append(USE_EXTERNAL_PAUSE)

func _attach() -> void:
	should_pause_on_visible = _get_setting(PAUSE_WHEN_VISIBLE)
	use_external_pause = _get_setting(USE_EXTERNAL_PAUSE)
	console.visibility_changed.connect(_handle_pause)

func _detach() -> void:
	console.visibility_changed.disconnect(_handle_pause)
	_set_paused(false)

func _handle_pause() -> void:
	if should_pause_on_visible:
		_set_paused(console.visible)

func _set_paused(paused : bool) -> void:
	if use_external_pause:
		pause_requested.emit(paused)
	else:
		console.get_tree().paused = paused
