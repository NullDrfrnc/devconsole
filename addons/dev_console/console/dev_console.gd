class_name DevConsoleNode extends CanvasLayer

enum TokenState {
	BETWEEN_TOKENS,
	IN_WORD,
	IN_QUOTE
}

var _command_loader : Node:
	get: return get_node_or_null("/root/CommandLoader")

var _console_feature_loader : Node:
	get: return get_node_or_null("/root/ConsoleFeatureLoader")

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

var _features : Array[ConsoleFeature] = []

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100

func _ready() -> void:
	_setup_console()

func _exit_tree() -> void:
	for f in _features.duplicate():
		remove_feature(f)

## Features

func add_feature(feature : ConsoleFeature) -> void:
	feature.console = self
	_features.append(feature)
	feature._attach()

func remove_feature(feature : ConsoleFeature) -> void:
	if _features.has(feature):
		feature._detach()
		_features.erase(feature)
		feature.console = null

func _input(event : InputEvent) -> void:
	if event.is_action_pressed("toggle_console"):
		toggle_visible()
		get_viewport().set_input_as_handled()
		return
	
	if not visible:
		return
	
	## Update this to use the dispatch functionality, and use .cancel to handle input?
	for f in _features:
		if f._input(event):
			get_viewport().set_input_as_handled()
			return

func toggle_visible() -> void:
	visible = not visible
	if visible:
		cmd_input.grab_focus()

## Commands

func _process_cmd(cmd_str : String) -> void:
	var pipeline : ConsoleFeatureContext = ConsoleFeatureContext.new(
		cmd_str
	)
	
	if !_dispatch_hook(ConsoleFeature.HOOKS.BEFORE_PARSE, pipeline):
		_print_cancel(pipeline)
		return
	
	pipeline.tokens = _parse_tokens(pipeline.input)
	if pipeline.tokens.is_empty():
		print_result(CommandResult.error(TextComponent.error("Empty command")))
		return
	
	if !_dispatch_hook(ConsoleFeature.HOOKS.AFTER_PARSE, pipeline):
		_print_cancel(pipeline)
		return
	
	pipeline.command_context = CommandContext.new(
		self, 
		get_tree(), 
		" ".join(pipeline.tokens)
	)
	
	if !_dispatch_hook(ConsoleFeature.HOOKS.BEFORE_COMMAND, pipeline):
		_print_cancel(pipeline)
		return
	
	var result := _execute_command(_command_loader.loaded_commands, pipeline.tokens, pipeline.command_context)
	if !result:
		result = CommandResult.error(TextComponent.error("Command '%s' is not a known command." % pipeline.command_context.input))
	pipeline.result = result
	
	print_text([pipeline.result.message])
	
	_dispatch_hook(ConsoleFeature.HOOKS.AFTER_COMMAND, pipeline)

func _parse_tokens(cmd_string : String) -> PackedStringArray:
	return []

func _execute_command(nodes : Array[CommandNode], tokens : PackedStringArray, ctx : CommandContext, index : int = 0) -> CommandResult:
	for node in nodes:
		var args_before : Dictionary[String, Variant] = ctx.arguments.duplicate()
		
		if !node.parse(tokens[index], ctx):
			ctx.arguments = args_before
			continue
		
		if index == tokens.size() - 1:
			return _execute_node(node, ctx)
		
		var next_in_chain : CommandResult = _execute_command(node.children, tokens, ctx, index + 1)
		if next_in_chain:
			return next_in_chain
		
		ctx.arguments = args_before
	
	# No matches
	return null

func _execute_node(node : CommandNode, ctx : CommandContext) -> CommandResult:
	if !node.action:
		return CommandResult.error(TextComponent.error("Could not execute command '%s'" % ctx.input))
	return node.action.execute(ctx)

func _dispatch_hook(method : StringName, ctx : ConsoleFeatureContext) -> bool:
	for f in _features:
		f.call(method, ctx)
		if ctx.cancelled:
			return false
	return true

## Output

func _print_cancel(ctx : ConsoleFeatureContext) -> void:
	if ctx.reason:
		print_result(CommandResult.error(ctx.reason))

func print_text(lines : Array[TextComponent], print_to_godot : bool = false) -> void:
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

func _setup_console() -> void:
	hide()
	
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
	
	for feature in _console_feature_loader.loaded_console_features:
		add_feature(feature)
	
	_features.sort_custom(func (a, b): return a.priority > b.priority)
