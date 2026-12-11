class_name Cannon extends Node3D
## A cannon that fires off cannonballs on being cranked, and can be aimed.

@onready var hori_crank :CrankPoint = $Horizontal
@onready var vert_crank :CrankPoint = $Vertical
@onready var fire_crank :CrankPoint = $Fire

@onready var cannon := $Cannon

func _process(_delta: float) -> void:
	cannon.rotation = Vector3(0.0, -hori_crank.total_rotation / 3., vert_crank.total_rotation / 3.)
