class_name CrankPoint extends Marker3D
## A point within the world the player can attach a crank to and turn.

## How much this point... doesn't wanna be cranked.
@export_range(1.0, 15.0) var resistance := 4.0

## Restricts the angle the point can be cranked in to one direction.
## Leave at 0 for no restriction.
@export var ratchet_direction := 0:
	set(to):
		ratchet_direction = signi(to)

## The min and max restrictions for how far this crank goes.
@export var restriction := Vector2(-INF, INF)

## How fast this crank returns to zero, in radians/second,
## ignoring resistance.
@export var return_speed := 0.0
var held := false

## The basis of rotation this crank wants to be in.
var inertia :float

## A sum of the amount this crank point has been rotated.
var total_rotation := 0.0

func _process(delta: float) -> void:
	
	
	if inertia != 0:
		
		# If there's a rachet, restrict for it.
		if ratchet_direction != 0 and signf(inertia) != ratchet_direction and held:
			return
		
		# Apply the restriction by clamping the inertia
		# so it can't push the total rotation outside the given bounds.
		inertia = clampf(total_rotation + (inertia / resistance), restriction.x, restriction.y) - total_rotation
		
		# Apply the resistance.
		var this_angle := inertia / resistance
		
		rotate(basis.y, -this_angle)
		total_rotation += this_angle
		
		# inertia stores how much rotation remains to be applied.
		# update it.
		inertia -= this_angle
		
	
	if not held and return_speed > 0:
		inertia = -sign(total_rotation) * return_speed * resistance * delta
		
		# Clamp the inertia so it's guaranteed to not push total rotation over.
		inertia = clampf(total_rotation + (inertia / resistance), -total_rotation, total_rotation) - total_rotation
	

func on_interaction(player :Player, start :bool) -> void:
	
	if start:
		
		if not player.crank.is_attached(self):
			player.crank.attach(self)
		else:
			player.crank.detach()
