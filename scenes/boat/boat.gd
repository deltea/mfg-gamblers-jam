class_name Boat extends CharacterBody3D
## A boat that can be driven around w/ the cranks.

@onready var speed_crank := $MeshInstance3D13/Speed
@onready var direc_crank := $MeshInstance3D13/Direction
@onready var player_dete :Area3D = $Area3D

@onready var height := global_position.y

func _physics_process(delta: float) -> void:
	
	global_rotation.x = 0.0
	global_rotation.z = 0.0
	
	# Only move if the player's in da boat.
	if player_dete.has_overlapping_bodies():
		velocity = -basis.z * speed_crank.total_rotation
		rotate(basis.y, -direc_crank.total_rotation * delta)
	else:
		velocity /= 1.05
	
	for body in player_dete.get_overlapping_bodies():
		body.rotate(basis.y, -direc_crank.total_rotation * delta)

	
	move_and_slide()
	
	global_position.y = height
