class_name MyCube extends MeshInstance3D

@export var speed : float = 1.25
@export var label : Label3D
@export var cube_name : String = "Da Koob"
@export var should_spin : bool = true

func _ready() -> void:
	if label:
		label.text = cube_name

func _physics_process(delta: float) -> void:
	if !should_spin:
		return
	
	rotate_y(speed * delta)
	rotate_x(speed / 2.0 * delta)
	rotate_z(speed * 1.5 * delta)
	
