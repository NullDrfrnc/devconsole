class_name CubeSpeedCommand extends CommandAction

func execute(ctx : CommandContext) -> CommandResult:
	var speed : float = ctx.get_float("speed")
	
	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)
	
	if !is_instance_of(cube, MyCube):
		return CommandResult.error(TextComponent.new("No cube found in scene"))
	
	cube.speed = speed
	return CommandResult.success(TextComponent.new("Successfully set speed of cube to %f" % speed))
