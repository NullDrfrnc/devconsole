@tool
class_name CommandPrefixFeature extends ConsoleFeature

static var COMMAND_PREFIX : Setting = Setting.new(
		["command", "console_features", "command", "command_prefix"],
		""
)

var cmd_prefix : String = ""

func _attach() -> void:
	cmd_prefix = DevConsolePlugin.get_setting(COMMAND_PREFIX)

func _apply_settings() -> void:
	settings.append(COMMAND_PREFIX)

func _before_parse(cmd_string : String) -> String:
	
	return cmd_string

func _before_command(ctx : CommandContext) -> bool:
	return !ctx.input.begins_with(cmd_prefix)
