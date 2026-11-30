extends Control

# Control
# └─ VBoxContainer
#    ├─ Panel
#    │  └─ RichTextLabel
#    └─ LineEdit
var cmd_vbox   : VBoxContainer
var cmd_panel  : Panel
var cmd_output : RichTextLabel
var cmd_input  : LineEdit

const CONSOLE_THEME : Theme = preload("uid://bso8nb0ihyilr")

var _max_history_size : int
var _console_vertical_height : float

var _history : Array[String] = []
var _selected_history_index : int = -1

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_max_history_size = DevConsolePlugin.get_setting(DevConsolePlugin.HISTORY_SIZE)
	_console_vertical_height = DevConsolePlugin.get_setting(DevConsolePlugin.CONSOLE_VERTICAL_SIZE)
	if _console_vertical_height > 100:
		_console_vertical_height = 100
	_setup_nodes()

func _input(event : InputEvent) -> void:
	if event.is_action_pressed("toggle_console"):
		toggle_visible()
		get_viewport().set_input_as_handled()
	
	if not visible:
		return
	
	if event.is_action_pressed("console_history_back"):
		_select_history(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("console_history_forward"):
		_select_history(-1)
		get_viewport().set_input_as_handled()

func toggle_visible() -> void:
	visible = not visible
	if visible:
		cmd_input.grab_focus()
		if ProjectSettings.get("dev_console/console/pause_when_visible"):
			get_tree().paused = true
	elif ProjectSettings.get("dev_console/console/pause_when_visible"):
		get_tree().paused = false

func _process_cmd(cmd_str : String) -> void:
	var tokens : PackedStringArray = cmd_str.strip_edges().split(' ', false)
	if tokens.is_empty():
		return CommandResult.error(_error_text("Empty command"))
	
	var ctx = CommandContext.new(self, get_tree())
	ctx.input = _get_cmd_from_tokens(tokens)
	
	_add_cmd_to_history(ctx.input)
	var result : CommandResult = _parse_command(CommandManager.loaded_commands, tokens, ctx)
	
	print_text([result.message])

func print_text(lines : Array[TextComponent], print_to_godot : bool = false):
	var bbcode : String = ""
	var normal : String = ""
	
	for text in lines:
		bbcode += text.get_value() + "[br]"
		normal += text.get_value(false) + "\n"
	
	_print_to_console(bbcode)
	if print_to_godot:
		print(normal)

func _print_to_console(bbcode : String) -> void:
	cmd_output.text += bbcode

func _parse_command(
		nodes : Array[CommandNode], 
		tokens : PackedStringArray, 
		ctx : CommandContext,  
		index : int = 0
	) -> CommandResult:
	for node in nodes:
		if !node.parse(tokens[index], ctx):
			# Node doesn't match, continue searching
			continue
		
		# If the token is the last one in the chain, attempt to execute the command
		var is_last : bool = index == tokens.size() - 1
		if is_last:
			return _run(node, ctx)
		
		# Continue walking the chain untill you hit the end
		var next_in_chain = _parse_command(node.children, tokens, ctx, index + 1)
		if next_in_chain:
			return next_in_chain
	
	# Command was not in the list of loaded commands
	return CommandResult.error(_error_text("Command '%s' is not a known command." % ctx.input))

func _run(node : CommandNode, ctx : CommandContext) -> CommandResult:
	if !node.action:
		return CommandResult.error(_error_text("Could not execute command '%s'" % ctx.input))
	return node.action.execute(ctx)

func _error_text(text : String) -> TextComponent:
	return TextComponent.new(
		text,
		Color.RED,
		TextComponent.BOLD
	)

func _get_cmd_from_tokens(tokens : PackedStringArray) -> String:
	var cmd : String = ""
	for token in tokens:
		cmd += "%s " % token
	
	return cmd.trim_suffix(" ")

func _select_history(amount : int) -> void:
	if _history.is_empty():
		return
	
	_selected_history_index = clampi(
		_selected_history_index + amount, -1, _history.size() - 1
	)
	
	if _selected_history_index == -1:
		cmd_input.text = ""
	else:
		cmd_input.text = _history[_selected_history_index]
	cmd_input.caret_column = cmd_input.text.length()

func _add_cmd_to_history(cmd : String) -> void:
	_selected_history_index = -1
	
	_history.push_front(cmd)
	while _history.size() > _max_history_size:
		_history.pop_back()

# Big ugly method
func _setup_nodes():
	hide()
	
	set_anchors_preset(Control.PRESET_FULL_RECT)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	theme = CONSOLE_THEME
	
	cmd_vbox = VBoxContainer.new()
	cmd_vbox.anchor_top = 0
	cmd_vbox.anchor_bottom = _console_vertical_height / 100
	cmd_vbox.anchor_right = 1.0
	cmd_vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cmd_vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(cmd_vbox)
	
	cmd_panel = Panel.new()
	cmd_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cmd_vbox.add_child(cmd_panel)
	
	cmd_output = RichTextLabel.new()
	cmd_output.set_anchors_preset(Control.PRESET_FULL_RECT)
	cmd_output.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cmd_output.grow_vertical = Control.GROW_DIRECTION_BOTH
	cmd_output.bbcode_enabled = true
	cmd_output.scroll_following = true
	cmd_panel.add_child(cmd_output)
	
	cmd_input = LineEdit.new()
	cmd_input.keep_editing_on_text_submit = true
	cmd_input.caret_blink = true
	cmd_input.text_submitted.connect(cmd_input.clear.unbind(1)) # Clear console on enter
	cmd_input.text_submitted.connect(_process_cmd) # Process the command
	cmd_input.placeholder_text = "type 'help' for information."
	cmd_vbox.add_child(cmd_input)
