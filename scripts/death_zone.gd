class_name DeathZone extends CSGBox3D
## A zone where, if the player touches it, they'll respawn at some node's position.

@export var respawn_point :Node3D

@export_flags_3d_physics() var detection_mask :int = 1

## Make and set up the area3D actually used for player detection.
func _ready() -> void:
	
	hide()
	
	var area := Area3D.new()
	
	area.collision_mask = detection_mask
	area.collision_layer = 0
	
	add_child(area)
	
	var collider := CollisionShape3D.new()
	
	var shape := BoxShape3D.new()
	
	shape.size = size
	
	collider.shape = shape
	area.add_child(collider)
	
	collider.global_transform = global_transform
	
	area.body_entered.connect(respawn)

func respawn(body :Node3D) -> void:
	
	if body is Player and respawn_point:
		
		body.global_position = respawn_point.global_position
		
		Events.reset.emit()
