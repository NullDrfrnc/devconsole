class_name CubeNameCommand extends CommandAction

func execute(ctx : CommandContext) -> CommandResult:
	var _name : String = ctx.get_string("name")

	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)

	if !is_instance_of(cube, MyCube):
		return CommandResult.error(TextComponent.new("No cube found in scene"))

	cube.cube_name = _name
	cube.label.text = _name
	return CommandResult.success(TextComponent.new("Successfully changed the name of cube to: '%s'" % _name))