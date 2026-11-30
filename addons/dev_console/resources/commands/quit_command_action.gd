class_name QuitCommandAction extends CommandAction

func execute(ctx : CommandContext) -> CommandResult:
	ctx.source.get_tree().quit()
	return CommandResult.success(TextComponent.new("Exiting game!", Color.WHITE, TextComponent.ITALLIC))
