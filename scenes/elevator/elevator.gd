class_name Elevator extends Node3D


@export var target_scene: PackedScene


@onready var door_left: CollisionShape3D = $DoorLeft
@onready var door_right: CollisionShape3D = $DoorRight
@onready var crank_point: CrankPoint = $CrankPoint


func _ready() -> void:
	
	if target_scene:
		crank_point.restriction = Vector2(0, PI * 2 * 2)
	else:
		crank_point.restriction = Vector2.ZERO
	
	door_left.show()
	door_right.show()


func _process(_dt: float) -> void:
	var progress = crank_point.total_rotation / (PI * 2)
	door_left.position.x = 3 - progress
	door_right.position.x = -3 + progress


func _on_crank_point_maxed_out() -> void:
	if not target_scene: return
	
	crank_point.restriction.x = PI * 2 * 2

	Events.cam_shake.emit(0.005, 0.1)
	

	await get_tree().create_timer(2.0).timeout
	
	$AudioStreamPlayer3D.play()

	Events.cam_shake.emit(0.02, 10.0)

	await get_tree().create_timer(2.0).timeout
	
	

	RoomManager.change_scene_to_packed(target_scene)
