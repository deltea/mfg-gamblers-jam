class_name CrankPoint extends Marker3D
## A point within the world the player can attach a crank to and turn.

# Emitted whenever this point is cranked in any direction.
signal cranked(amount :float)

# Emitted when the crank is maxed out, ie it hits its upper bound.
signal maxed_out
# Emitted when the crank hits its lower bound.
signal mined_out

@onready var sfx := $AudioStreamPlayer3D

## How much this point... doesn't wanna be cranked.
@export_range(1.0, 15.0) var resistance := 2.0

## Restricts the angle the point can be cranked in to one direction.
## Leave at 0 for no restriction.
@export var ratchet_direction := 0:
	set(to):
		ratchet_direction = signi(to)

## The min and max restrictions for how far this crank goes.
@export var restriction := Vector2(-INF, INF)

## If this close to 0, just go to zero.
@export var zero_margin := 0.0

## How fast this crank returns to zero, in radians/second,
## ignoring resistance.
@export var return_speed := 0.0
var held := false

## The basis of rotation this crank wants to be in.
var inertia :float

## A sum of the amount this crank point has been rotated.
var total_rotation := 0.0

var tick_dist := 0.0

func _process(delta: float) -> void:
	
	if abs(tick_dist - total_rotation) > 0.2:
		sfx.play()
		tick_dist = total_rotation
	
	if inertia != 0:
		
		# If there's a rachet, restrict for it.
		if ratchet_direction != 0 and signf(inertia) != ratchet_direction and held:
			return
		
		# Apply the restriction by clamping the inertia
		# so it can't push the total rotation outside the given bounds.
		inertia = clampf(total_rotation + (inertia / resistance), restriction.x, restriction.y) - total_rotation
		
		# Apply the resistance.
		var this_angle := inertia / resistance
		
		# Do the actual rotation + update the running total.
		rotate(basis.y, -this_angle)
		total_rotation += this_angle
		
		# Detecting + emitting for hitting the bounds.
		if restriction != Vector2(-INF, INF) and abs(inertia) > 0.01:
			if abs(total_rotation - restriction.y) < 0.01:
				maxed_out.emit()
			elif abs(total_rotation - restriction.x) < 0.01:
				mined_out.emit()
		
		# inertia stores how much rotation remains to 
		# be applied. update it.
		inertia -= this_angle
		
		cranked.emit(this_angle)
	elif abs(total_rotation) <= zero_margin:
		rotate(basis.y, total_rotation)
		total_rotation = 0.0
	
	if not held and return_speed > 0:
		inertia = -sign(total_rotation) * return_speed * resistance * delta
		
		# Clamp the inertia so it's guaranteed to not push total rotation over.
		inertia = clampf(total_rotation + (inertia / resistance), -total_rotation, total_rotation) - total_rotation

# Ran when the player tries to interact w/ this crank point.
func on_interaction(player :Player, start :bool) -> void:
	
	if start:
		
		if not player.crank.is_attached(self):
			player.crank.attach(self)
		else:
			player.crank.detach()

## Returns the 'potential' of this crank, 0.0 - 1.0, if it has a
## restriction (total_rotation / restriction max). Good for activation.
## If no restriction, returns -1.0
func get_potential() -> float:
	if restriction == Vector2(-INF, INF):
		return -1.
	
	return (total_rotation - restriction.x) / (restriction.y - restriction.x)
