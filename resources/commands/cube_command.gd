extends CommandScript

func _build() -> CommandLiteral:
	return literal("cube").then(
		literal("name").then(
			argument("cube_name", STRING).executes(_set_cube_name)
		)
	).then(
		literal("speed").then(
			argument("cube_speed", FLOAT).executes(_set_cube_speed)
		)
	).then(
		literal("spin").executes(_set_cube_spin).then(
			argument("cube_spinning", BOOL).executes(_set_cube_spin)
		)
	)

func _set_cube_name(ctx : CommandContext) -> CommandResult:
	var _name : String = ctx.get_string("cube_name")
	
	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)
	
	if not cube is MyCube:
		return CommandResult.error(TextComponent.error("No cube found in scene"))
	
	cube.cube_name = _name
	cube.label.text = _name
	return CommandResult.success(TextComponent.new("Successfully changed the name of cube to: '%s'" % _name))

func _set_cube_speed(ctx : CommandContext) -> CommandResult:
	var speed : float = ctx.get_float("cube_speed")
	
	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)
	
	if !is_instance_of(cube, MyCube):
		return CommandResult.error(TextComponent.new("No cube found in scene"))
	
	cube.speed = speed
	return CommandResult.success(TextComponent.new("Successfully set speed of cube to %f" % speed))

func _set_cube_spin(ctx : CommandContext) -> CommandResult:
	var should_spin : bool = false

	var cube = ctx.scene_tree.root.find_child("DaCube", true, false)
	
	if ctx.has_arg("cube_spinning"):
		should_spin = ctx.get_bool("cube_spinning")
	else:
		should_spin = !cube.should_spin
	
	cube.should_spin = should_spin
	
	return CommandResult.success(TextComponent.new("Cube is now spinning" if should_spin else "Cube is no longer spinning"))
