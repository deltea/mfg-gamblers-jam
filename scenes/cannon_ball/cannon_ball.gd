class_name CannonBall extends RigidBody3D
## A cannonball fired from a cannon. Deletes on impact, and can hit Targets.

func _on_hit(body :Node3D) -> void:
	
	# Try to tell the body if it's interested.
	
	var body_owner :Node = body
	while body_owner.get_script() == null and body_owner != null:
		body_owner = body_owner.get_parent()
	
	if body_owner is Target:
		body_owner.hit_target()
	
	queue_free()
