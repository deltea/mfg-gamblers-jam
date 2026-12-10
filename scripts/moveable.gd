class_name MoveablePlatform extends Node3D

@export var crank_point : CrankPoint
@export var start_pos : Vector3
@export var end_pos : Vector3
@export var mult : float = 1.0
var current_pos : Vector3

func _ready() -> void:
	current_pos = position

func _process(_delta: float) -> void:
	var progress = crank_point.total_rotation / (PI * 2) * mult

	position = lerp(start_pos, end_pos, progress) + current_pos
	#print(progress)

