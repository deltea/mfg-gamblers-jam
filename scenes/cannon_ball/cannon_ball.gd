class_name CannonBall extends RigidBody3D
## A cannonball fired from a cannon. Deletes on impact, and can hit Targets.

func _on_hit(body :Node3D) -> void:
	
	# Try to tell the body if it's interested.
	
	queue_free()
