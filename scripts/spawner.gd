class_name Spawner extends Node3D
## A simple spawner to be used in conjunction with cranks (for example, to fire
## cannonballs o.o)

@export var scene :PackedScene


## The velocity each instance spawns with, if a Rigidbody.
@export var spawn_velocity := Vector3.UP
## Whether the above velocity is rotated by this spawner's global rotation.
@export var rotate_velocity := true

@export var indicator :VelocityIndicator

func _process(_delta: float) -> void:
	if indicator:
		indicator.velocity = spawn_velocity
		indicator.regenerate()

func spawn() -> void:
	
	if not scene: return
	
	var instance :Node3D = scene.instantiate()
	
	get_tree().current_scene.add_child(instance)
	
	instance.global_position = global_position
	
	
	
	if instance is RigidBody3D:
		instance.linear_velocity = spawn_velocity
		if rotate_velocity:
			instance.linear_velocity *= global_basis.inverse()
