extends CommandScript

func _build() -> CommandLiteral:
	return literal("quit").executes(_quit)

func _quit(ctx : CommandContext) -> CommandResult:
	ctx.source.get_tree().quit()
	return CommandResult.success(TextComponent.new("Exiting game!", Color.WHITE, TextComponent.ITALLIC))
