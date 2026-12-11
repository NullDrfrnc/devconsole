@tool
class_name HistoryFeature extends ConsoleFeature

static var HISTORY_SIZE : Setting = Setting.new(
	["console", "console_features", "history", "history_size"],
	100
)

var MAX_SIZE : int = 0

var _history : Array[String] = []
var _index : int = -1

func _apply_settings() -> void:
	settings.append(HISTORY_SIZE)

func _attach() -> void:
	MAX_SIZE = DevConsolePlugin.get_setting(HISTORY_SIZE)
	priority = 100

func _input(event : InputEvent) -> bool:
	if event.is_action_pressed(DevConsolePlugin.HISTORY_BACK):
		_select_history(1)
		return true
	if event.is_action_pressed(DevConsolePlugin.HISTORY_FORWARD):
		_select_history(-1)
		return true
	
	return false

func _before_parse(ctx : ConsoleFeatureContext) -> void:
	_index = -1
	_history.push_front(ctx.raw_input)
	if _history.size() > MAX_SIZE:
		_history.pop_back()

func _select_history(amount : int) -> void:
	if _history.is_empty():
		return
	
	_index = clampi(_index + amount, -1, _history.size() -1)
	var cmd : String = ""
	if _index != -1:
		cmd = _history[_index]
	
	console.cmd_input.text = cmd
	console.cmd_input.caret_column = cmd.length()
