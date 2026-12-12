class_name Cannon extends Node3D
## A cannon that fires off cannonballs on being cranked, and can be aimed.

@onready var hori_crank :CrankPoint = $Horizontal
@onready var vert_crank :CrankPoint = $Vertical
@onready var fire_crank :CrankPoint = $Fire

@onready var cannon :Node3D = $Cannon

@onready var initial_rot := cannon.rotation

func _process(_delta: float) -> void:
	cannon.rotation = Vector3(0.0, initial_rot.y - hori_crank.total_rotation, initial_rot.z + vert_crank.total_rotation / 3.)
