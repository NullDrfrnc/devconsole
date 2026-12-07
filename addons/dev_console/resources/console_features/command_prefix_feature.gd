@tool
class_name CommandPrefixFeature extends ConsoleFeature

static var COMMAND_PREFIX : Setting = Setting.new(
		["command", "console_features", "command", "command_prefix"],
		""
)

var _prefix : String = ""

func _attach() -> void:
	_prefix = DevConsolePlugin.get_setting(COMMAND_PREFIX)

func _apply_settings() -> void:
	settings.append(COMMAND_PREFIX)

func _before_parse(ctx : ConsoleFeatureContext) -> void:
	var text : String = ctx.raw_input.strip_edges()
	
	if text.begins_with(_prefix):
		ctx.raw_input = text.trim_prefix(_prefix)
	else:
		ctx.cancel(TextComponent.error("Commands must start with '%s'" % _prefix))
