class_name DevConsoleNode extends CanvasLayer

# Control
# └─ VBoxContainer
#    ├─ Panel
#    │  └─ RichTextLabel
#    └─ LineEdit
var cmd_root   : Control
var cmd_vbox   : VBoxContainer
var cmd_output : RichTextLabel
var cmd_input  : LineEdit

const CONSOLE_SCENE : PackedScene = preload("uid://dcogg3f4njv4q")

var command_prefix : String

var _features : Array[ConsoleFeature] = []

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100

func _ready() -> void:
	_setup_console()

## Features

func add_feature(feature : ConsoleFeature) -> void:
	feature.console = self
	_features.append(feature)
	feature._attach()

func remove_feature() -> void:
	pass

func _input(event : InputEvent) -> void:
	if event.is_action_pressed("toggle_console"):
		toggle_visible()
		get_viewport().set_input_as_handled()
	
	if not visible:
		return
	
	for f in _features.duplicate():
		if f._input(event):
			get_viewport().set_input_as_handled()
			return

func _on_text_changed(new_text : String) -> void:
	for f in _features.duplicate():
		f._text_changed(new_text)

func toggle_visible() -> void:
	visible = not visible
	if visible:
		cmd_input.grab_focus()
	
	for f in _features.duplicate():
		f._visibility_changed(visible)

## Commands

func _process_cmd(cmd_str : String) -> void:
	if command_prefix != "" && !cmd_str.begins_with(command_prefix):
		print_result(CommandResult.error(TextComponent.error("Commands should start with the prefix: %s" % command_prefix)))
		return
	
	var tokens : PackedStringArray = cmd_str.trim_prefix(command_prefix).strip_edges().split(' ', false)
	if tokens.is_empty():
		print_result(CommandResult.error(TextComponent.error("Empty command")))
		return
	
	var ctx : CommandContext = CommandContext.new(self, get_tree())
	ctx.input = _get_cmd_from_tokens(tokens)
	
	for f in _features.duplicate():
		if !f._before_command(ctx):
			return
	
	var result : CommandResult = _parse_command(CommandLoader.loaded_commands, tokens, ctx)
	
	print_text([result.message])
	
	for f in _features.duplicate():
		f._after_command(ctx, result)

func _parse_command(nodes : Array[CommandNode], tokens : PackedStringArray, ctx : CommandContext, index : int = 0) -> CommandResult:
	for node in nodes:
		if !node.parse(tokens[index], ctx):
			# Node doesn't match, continue searching
			continue
		
		# If the token is the last one in the chain, attempt to execute the command
		var is_last : bool = index == tokens.size() - 1
		if is_last:
			return _run(node, ctx)
		
		# Continue walking the chain untill you hit the end
		var next_in_chain : CommandResult = _parse_command(node.children, tokens, ctx, index + 1)
		if next_in_chain:
			return next_in_chain
	
	# Command was not in the list of loaded commands
	return CommandResult.error(TextComponent.error("Command '%s' is not a known command." % ctx.input))

func _run(node : CommandNode, ctx : CommandContext) -> CommandResult:
	if !node.action:
		return CommandResult.error(TextComponent.error("Could not execute command '%s'" % ctx.input))
	return node.action.execute(ctx)

## Printing and Parsing

func print_text(lines : Array[TextComponent], print_to_godot : bool = false):
	var bbcode : String = ""
	var normal : String = ""
	
	for text in lines:
		bbcode += text.get_value() + "[br]"
		normal += text.get_value(false) + "\n"
	
	cmd_output.append_text(bbcode)
	if print_to_godot:
		print(normal)

func print_result(result : CommandResult) -> void:
	print_text([result.message])

func _get_cmd_from_tokens(tokens : PackedStringArray) -> String:
	var cmd : String = ""
	for token in tokens:
		cmd += "%s " % token
	
	return cmd.trim_suffix(" ")

func _setup_console() -> void:
	hide()
	
	for feature in ConsoleFeatureLoader.loaded_console_features.duplicate():
		add_feature(feature)
	
	command_prefix = DevConsolePlugin.get_setting(CommandPrefixFeature.COMMAND_PREFIX)
	
	cmd_root = CONSOLE_SCENE.instantiate()
	add_child(cmd_root)
	
	cmd_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	cmd_vbox = cmd_root.get_node("%VBoxContainer")
	cmd_output = cmd_root.get_node("%ConsoleOutput")
	cmd_input = cmd_root.get_node("%ConsoleInput")
	
	cmd_vbox.anchor_bottom = DevConsolePlugin.get_setting(DevConsolePlugin.CONSOLE_VERTICAL_SIZE) / 100.0
	cmd_vbox.offset_bottom = 0
	
	cmd_input.text_submitted.connect(cmd_input.clear.unbind(1))
	cmd_input.text_submitted.connect(_process_cmd)
