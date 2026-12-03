class_name CubeSpinCommand extends CommandAction

func execute(ctx : CommandContext) -> CommandResult:
	var should_spin : bool = false

	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)
	
	if ctx.has_arg("should_spin"):
		should_spin = ctx.get_bool("should_spin")
	else:
		should_spin = !cube.should_spin
	
	cube.should_spin = should_spin
	
	return CommandResult.success(TextComponent.new("Cube is now spinning" if should_spin else "Cube is no longer spinning"))