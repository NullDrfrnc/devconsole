class_name Setting extends Resource

@export var path : Array[String]
@export var default : Variant
@export var type : Variant.Type

func _init(_path : Array[String], _default_value : Variant, _type : Variant.Type = TYPE_NIL) -> void:
	path = _path
	default = _default_value
	type = _type
