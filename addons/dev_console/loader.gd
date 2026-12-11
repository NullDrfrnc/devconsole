class_name Loader extends Node

# I hate this but I gotta do something like this so it won't implode
var _devconsole : DevConsoleNode = null:
	get(): return get_node_or_null("/root/DevConsole")

func _load(dir : String, type : Variant, on_success : Callable = Callable()) -> Array[Resource]:
	var found : Array[Resource] = []
	for entry in ResourceLoader.list_directory(dir):
		if entry.ends_with('/'):
			found.append_array(_load(dir.path_join(entry.trim_suffix('/')), type, on_success))
			continue
		
		var resource : Resource = load(dir.path_join(entry))
		if is_instance_of(resource, type):
			if on_success:
				on_success.call(resource)
			found.append(resource);
	
	return found

func reload() -> void:
	pass

func _error(err_msg : String, log_to_dev_console : bool = true) -> void:
	var full : String = "[Loader] %s" % err_msg
	push_error(full)
	if log_to_dev_console:
		_devconsole.print_text([_devconsole._error_text(full)])
